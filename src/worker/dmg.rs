use crate::build::{copy, execute, verify};
use anyhow::{Context, Result, ensure};
use std::fs;
use std::os::unix::fs::symlink;
use std::path::Path;
use std::process::Command;

const VOLUME: &str = "Minecraft Launcher";

pub fn create(app: &Path, output: &Path) -> Result<()> {
    verify(app)?;
    ensure!(
        !output.exists() && !output.is_symlink(),
        "Disk image already exists"
    );
    let parent = output.parent().context("Missing disk image parent")?;
    fs::create_dir_all(parent)?;
    let stage = tempfile::tempdir_in(parent)?;
    let folder = stage.path().join("Install");
    let app_name = app.file_name().context("Missing app name")?;
    copy(app, &folder.join(app_name))?;
    symlink("/Applications", folder.join("Applications"))?;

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
        set bounds of diskWindow to {100, 100, 820, 505}
        set viewOptions to icon view options of diskWindow
        set arrangement of viewOptions to not arranged
        set icon size of viewOptions to 96
        set background color of viewOptions to {4626, 3598, 7710}
        set position of item appName of volumeFolder to {180, 220}
        set position of item "Applications" of volumeFolder to {540, 220}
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
