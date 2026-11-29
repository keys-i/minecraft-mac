use crate::build::{copy, execute, verify};
use anyhow::{Context, Result, ensure};
use std::fs;
use std::os::unix::fs::symlink;
use std::path::Path;
use std::process::Command;

const VOLUME: &str = "Minecraft Launcher";

pub fn create(root: &Path, app: &Path, output: &Path) -> Result<()> {
    verify(app)?;
    ensure!(
        !output.exists() && !output.is_symlink(),
        "Disk image already exists"
    );
    let parent = output.parent().context("Missing disk image parent")?;
    fs::create_dir_all(parent)?;
    let stage = tempfile::tempdir_in(parent)?;
    let folder = stage.path().join("Install");
    let background = folder.join(".background/poster.png");
    fs::create_dir_all(
        background
            .parent()
            .context("Missing background directory")?,
    )?;
    let app_name = app.file_name().context("Missing app name")?;
    copy(app, &folder.join(app_name))?;
    symlink("/Applications", folder.join("Applications"))?;

    // Use hand-authored pixel art; Finder disk-image backgrounds cannot animate
    fs::copy(root.join("assets/dmg.png"), &background)
        .context("Could not copy disk image artwork")?;

    let writable = stage.path().join("install-rw.dmg");
    execute(
        Command::new("hdiutil")
            .arg("create")
            .arg("-srcfolder")
            .arg(&folder)
            .args(["-volname", VOLUME, "-format", "UDRW"])
            .arg(&writable),
    )?;
    let mount = stage.path().join("mount");
    fs::create_dir(&mount)?;
    execute(
        Command::new("hdiutil")
            .args(["attach", "-nobrowse", "-noverify", "-mountpoint"])
            .arg(&mount)
            .arg(&writable),
    )?;

    let script = r#"
on run argv
    set mountPath to item 1 of argv
    set appName to item 2 of argv
    set volumeFolder to POSIX file mountPath as alias
    tell application "Finder"
        open volumeFolder
        set diskWindow to container window of volumeFolder
        set current view of diskWindow to icon view
        set toolbar visible of diskWindow to false
        set statusbar visible of diskWindow to false
        set pathbar visible of diskWindow to false
        set bounds of diskWindow to {100, 100, 885, 552}
        set viewOptions to icon view options of diskWindow
        set arrangement of viewOptions to not arranged
        set icon size of viewOptions to 96
        set background picture of viewOptions to file ".background:poster.png" of volumeFolder
        set position of item appName of volumeFolder to {200, 245}
        set position of item "Applications" of volumeFolder to {590, 245}
        update volumeFolder without registering applications
        delay 1
        close diskWindow
    end tell
end run
"#;
    let decorated = execute(
        Command::new("osascript")
            .arg("-e")
            .arg(script)
            .arg(&mount)
            .arg(app_name),
    );
    let detached = execute(Command::new("hdiutil").arg("detach").arg(&mount));
    decorated?;
    detached?;

    execute(
        Command::new("hdiutil")
            .arg("convert")
            .arg(&writable)
            .args(["-format", "ULFO", "-o"])
            .arg(output),
    )?;
    execute(Command::new("hdiutil").arg("verify").arg(output))
}
