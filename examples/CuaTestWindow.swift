import AppKit

final class TestDelegate: NSObject, NSApplicationDelegate {
    var window: NSWindow!
    var countLabel: NSTextField!
    var clicks = 0

    func applicationDidFinishLaunching(_ notification: Notification) {
        let frame = NSRect(x: 260, y: 240, width: 460, height: 300)
        window = NSWindow(contentRect: frame, styleMask: [.titled, .closable], backing: .buffered, defer: false)
        window.title = "CUA macOS 13 Test Window"
        let view = NSView(frame: NSRect(x: 0, y: 0, width: 460, height: 300))
        view.wantsLayer = true
        view.layer?.backgroundColor = NSColor(calibratedRed: 0.09, green: 0.35, blue: 0.38, alpha: 1).cgColor
        let label = NSTextField(labelWithString: "macOS 13 CUA screenshot verification")
        label.frame = NSRect(x: 28, y: 200, width: 410, height: 32)
        label.font = NSFont.systemFont(ofSize: 20)
        label.textColor = .white
        view.addSubview(label)
        countLabel = NSTextField(labelWithString: "clicks: 0")
        countLabel.frame = NSRect(x: 28, y: 140, width: 200, height: 28)
        countLabel.font = NSFont.systemFont(ofSize: 16)
        countLabel.textColor = .white
        view.addSubview(countLabel)
        let button = NSButton(title: "增加计数", target: self, action: #selector(clicked))
        button.frame = NSRect(x: 28, y: 78, width: 140, height: 34)
        view.addSubview(button)
        window.contentView = view
        window.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }

    @objc func clicked() {
        clicks += 1
        countLabel.stringValue = "clicks: \(clicks)"
    }
}

let delegate = TestDelegate()
let app = NSApplication.shared
app.setActivationPolicy(.regular)
app.delegate = delegate
app.run()
