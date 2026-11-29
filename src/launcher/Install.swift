import AppKit
import Foundation
import SwiftUI

private enum InstallState: Equatable {
    case ready
    case copying
    case launching
    case failed(String)
}

private struct InstallFailure: LocalizedError {
    let message: String
    var errorDescription: String? { message }
}

@MainActor
final class Installer: ObservableObject {
    struct Installed {
        let destination: URL
        let backup: URL?
    }

    @Published private var state = InstallState.ready
    let source: URL
    let destination: URL

    init(source: URL = Bundle.main.bundleURL) {
        self.source = source.standardizedFileURL
        destination = FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent("Applications", isDirectory:true)
            .appendingPathComponent(source.lastPathComponent, isDirectory:true)
    }

    var required: Bool { Self.fromImage(source) }
    var busy: Bool { state == .copying || state == .launching }
    var error: String? { if case let .failed(message) = state { message } else { nil } }
    var status: String {
        switch state {
        case .ready, .failed: "Install in Applications"
        case .copying: "Copying verified app…"
        case .launching: "Opening installed app…"
        }
    }

    nonisolated static func fromImage(_ url: URL) -> Bool {
        let source = url.standardizedFileURL
        if source.path.hasPrefix("/Volumes/") { return true }
        // Gatekeeper may present mounted apps from a private read-only translocation
        return (try? source.resourceValues(forKeys:[.volumeIsReadOnlyKey]).volumeIsReadOnly) == true
    }

    func install() {
        guard !busy else { return }
        state = .copying
        let source = source, destination = destination
        DispatchQueue.global(qos:.userInitiated).async {
            let result = Result { try Self.copy(source:source,destination:destination) }
            DispatchQueue.main.async { self.launch(result) }
        }
    }

    private func launch(_ result: Result<Installed,Error>) {
        switch result {
        case let .failure(error):
            state = .failed(error.localizedDescription)
        case let .success(installed):
            state = .launching
            let configuration = NSWorkspace.OpenConfiguration()
            configuration.createsNewApplicationInstance = true
            NSWorkspace.shared.openApplication(at:installed.destination,configuration:configuration) { _,error in
                DispatchQueue.main.async {
                    if let error {
                        Self.restore(installed)
                        self.state = .failed("The app was restored because it could not open: \(error.localizedDescription)")
                    } else {
                        if let backup = installed.backup { try? FileManager.default.removeItem(at:backup) }
                        NSApp.terminate(nil)
                    }
                }
            }
        }
    }

    nonisolated private static func copy(source: URL, destination: URL) throws -> Installed {
        guard fromImage(source) else { throw InstallFailure(message:"Install from the mounted disk image") }
        let files = FileManager.default
        let parent = destination.deletingLastPathComponent()
        try files.createDirectory(at:parent,withIntermediateDirectories:true)
        if (try? destination.resourceValues(forKeys:[.isSymbolicLinkKey]).isSymbolicLink) == true {
            throw InstallFailure(message:"The Applications destination is a symbolic link")
        }

        let token = UUID().uuidString
        let temporary = parent.appendingPathComponent(".minecraft-install-\(token).app",isDirectory:true)
        let backup = parent.appendingPathComponent(".minecraft-backup-\(token).app",isDirectory:true)
        defer { try? files.removeItem(at:temporary) }

        // Copy and verify the complete signed bundle before replacing an installation
        try command("/usr/bin/ditto",["--rsrc","--extattr",source.path,temporary.path])
        try command("/usr/bin/codesign",["--verify","--deep","--strict",temporary.path])
        let executable = temporary.appendingPathComponent("Contents/MacOS/BedrockLauncher")
        guard files.isExecutableFile(atPath:executable.path) else {
            throw InstallFailure(message:"The copied launcher is incomplete")
        }

        var previous: URL?
        if files.fileExists(atPath:destination.path) {
            try files.moveItem(at:destination,to:backup)
            previous = backup
        }
        do {
            try files.moveItem(at:temporary,to:destination)
        } catch {
            if let previous { try? files.moveItem(at:previous,to:destination) }
            throw error
        }
        return Installed(destination:destination,backup:previous)
    }

    nonisolated private static func command(_ executable: String, _ arguments: [String]) throws {
        let process = Process()
        process.executableURL = URL(fileURLWithPath:executable)
        process.arguments = arguments
        process.standardOutput = FileHandle.nullDevice
        process.standardError = FileHandle.nullDevice
        try process.run()
        process.waitUntilExit()
        guard process.terminationReason == .exit && process.terminationStatus == 0 else {
            throw InstallFailure(message:"The app could not be copied and verified")
        }
    }

    nonisolated private static func restore(_ installed: Installed) {
        guard let backup = installed.backup else { return }
        let files = FileManager.default
        try? files.removeItem(at:installed.destination)
        try? files.moveItem(at:backup,to:installed.destination)
    }
}

struct InstallGate: View {
    @ObservedObject var launcher: Launcher
    @StateObject private var installer = Installer()
    @State private var continueFromImage = false

    var body: some View {
        if !installer.required || continueFromImage { LauncherView(launcher:launcher) }
        else {
            ZStack {
                InstallBackdrop()
                InstallPanel(installer:installer) { continueFromImage = true }
            }
        }
    }
}

private struct InstallBackdrop: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    private static let blocks: [(CGFloat,CGFloat,CGFloat,Double,Color)] = [
        (0.08,0.22,42,0.0,.green),(0.18,0.68,30,1.1,.brown),(0.31,0.16,24,2.2,.cyan),
        (0.72,0.18,38,0.7,.purple),(0.86,0.64,46,1.8,.green),(0.95,0.31,25,2.7,.yellow),
        (0.62,0.77,28,3.3,.indigo),(0.42,0.82,34,4.1,.mint)
    ]

    var body: some View {
        TimelineView(.animation(minimumInterval:1.0/30,paused:reduceMotion)) { timeline in
            Canvas { context,size in
                let bounds = CGRect(origin:.zero,size:size)
                context.fill(Path(bounds),with:.linearGradient(
                    Gradient(colors:[Color(red:0.03,green:0.05,blue:0.12),Color(red:0.08,green:0.18,blue:0.24)]),
                    startPoint:.zero,endPoint:.init(x:size.width,y:size.height)))
                let time = timeline.date.timeIntervalSinceReferenceDate
                for index in 0..<26 {
                    let x = (CGFloat(index*137 % 997)/997)*size.width
                    let y = (CGFloat(index*83 % 613)/613)*size.height
                    let glow = 0.25+0.25*sin(time*0.8+Double(index))
                    context.fill(Path(CGRect(x:x,y:y,width:index%4 == 0 ? 4 : 2,height:index%4 == 0 ? 4 : 2)),
                                 with:.color(.white.opacity(glow)))
                }
                for block in Self.blocks {
                    let x = block.0*size.width
                    let y = block.1*size.height+CGFloat(sin(time*0.7+block.3))*13
                    cube(&context,at:.init(x:x,y:y),size:block.2,colour:block.4)
                }
                let ground = Path { path in
                    path.move(to:.init(x:0,y:size.height*0.84))
                    path.addLine(to:.init(x:size.width*0.2,y:size.height*0.77))
                    path.addLine(to:.init(x:size.width*0.36,y:size.height*0.86))
                    path.addLine(to:.init(x:size.width*0.55,y:size.height*0.78))
                    path.addLine(to:.init(x:size.width*0.76,y:size.height*0.88))
                    path.addLine(to:.init(x:size.width,y:size.height*0.79))
                    path.addLine(to:.init(x:size.width,y:size.height))
                    path.addLine(to:.init(x:0,y:size.height))
                    path.closeSubpath()
                }
                context.fill(ground,with:.color(Color(red:0.06,green:0.1,blue:0.13)))
            }
        }
        .overlay(LinearGradient(colors:[.clear,.black.opacity(0.32)],startPoint:.top,endPoint:.bottom))
        .ignoresSafeArea()
        .accessibilityHidden(true)
    }

    private func cube(_ context: inout GraphicsContext, at centre: CGPoint, size: CGFloat, colour: Color) {
        let top = Path { path in
            path.move(to:.init(x:centre.x,y:centre.y-size))
            path.addLine(to:.init(x:centre.x+size,y:centre.y-size*0.5))
            path.addLine(to:centre)
            path.addLine(to:.init(x:centre.x-size,y:centre.y-size*0.5))
            path.closeSubpath()
        }
        let left = Path { path in
            path.move(to:.init(x:centre.x-size,y:centre.y-size*0.5))
            path.addLine(to:centre)
            path.addLine(to:.init(x:centre.x,y:centre.y+size))
            path.addLine(to:.init(x:centre.x-size,y:centre.y+size*0.5))
            path.closeSubpath()
        }
        let right = Path { path in
            path.move(to:centre)
            path.addLine(to:.init(x:centre.x+size,y:centre.y-size*0.5))
            path.addLine(to:.init(x:centre.x+size,y:centre.y+size*0.5))
            path.addLine(to:.init(x:centre.x,y:centre.y+size))
            path.closeSubpath()
        }
        context.fill(top,with:.color(colour.opacity(0.95)))
        context.fill(left,with:.color(colour.opacity(0.48)))
        context.fill(right,with:.color(colour.opacity(0.7)))
    }
}

private struct InstallPanel: View {
    @ObservedObject var installer: Installer
    let continueFromImage: () -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var pulse = false

    var body: some View {
        VStack(spacing:18) {
            Image(nsImage:NSWorkspace.shared.icon(forFile:installer.source.path))
                .resizable().interpolation(.high).frame(width:112,height:112)
                .scaleEffect(pulse ? 1.045 : 0.97)
                .shadow(color:.green.opacity(0.55),radius:24)
                .onAppear {
                    guard !reduceMotion else { return }
                    withAnimation(.easeInOut(duration:1.25).repeatForever(autoreverses:true)) { pulse = true }
                }
            Text("READY TO BUILD?")
                .font(.custom("Monocraft",size:28,relativeTo:.title)).fontWeight(.bold)
            Text("Install the verified native launcher in your Applications folder. Your worlds, settings and sign-in stay in your home folder.")
                .font(.system(size:15,weight:.medium)).multilineTextAlignment(.center)
                .foregroundStyle(.secondary).frame(maxWidth:430)
            if installer.busy { ProgressView().controlSize(.large).padding(.vertical,4) }
            if let error = installer.error {
                Text(error).font(.callout).foregroundStyle(.red).multilineTextAlignment(.center).frame(maxWidth:430)
            }
            Button(installer.status) { installer.install() }
                .buttonStyle(.borderedProminent).controlSize(.large).tint(.green)
                .disabled(installer.busy).keyboardShortcut(.defaultAction)
            Button("Continue from Disk Image",action:continueFromImage)
                .buttonStyle(.plain).foregroundStyle(.secondary).disabled(installer.busy)
            Text("Installs to ~/Applications")
                .font(.caption.monospaced()).foregroundStyle(.tertiary)
        }
        .padding(.vertical,34).padding(.horizontal,42).frame(width:540)
        .background(.ultraThickMaterial,in:RoundedRectangle(cornerRadius:24,style:.continuous))
        .overlay(RoundedRectangle(cornerRadius:24,style:.continuous).stroke(.white.opacity(0.22)))
        .shadow(color:.black.opacity(0.45),radius:40,y:18)
        .accessibilityElement(children:.contain)
    }
}
