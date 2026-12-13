import AppKit
import IOKit.pwr_mgt

final class BlackWindow: NSWindow {
    override var canBecomeKey: Bool { true }
    override func keyDown(with event: NSEvent) {
        if event.keyCode == 53 { NSApp.terminate(nil) }
    }
    override func mouseDown(with event: NSEvent) {
        if event.clickCount >= 2 { NSApp.terminate(nil) }
    }
}
final class Night: NSObject, NSApplicationDelegate {
    var windows = [BlackWindow]()
    var ids = [IOPMAssertionID]()
    var hidden = false
    let test = CommandLine.arguments.contains("--check")
    func applicationDidFinishLaunching(_ note: Notification) {
        for kind in [kIOPMAssertionTypePreventUserIdleDisplaySleep, kIOPMAssertionTypePreventUserIdleSystemSleep] {
            var id: IOPMAssertionID = 0
            guard IOPMAssertionCreateWithName(kind as CFString, IOPMAssertionLevel(kIOPMAssertionLevelOn), "OLED Night" as CFString, &id) == kIOReturnSuccess else {
                let alert = NSAlert()
                alert.messageText = "잠자기 방지 기능을 시작할 수 없습니다."
                alert.runModal()
                NSApp.terminate(nil)
                return
            }
            ids.append(id)
        }
        drawScreens()
        if test {
            precondition(!windows.isEmpty && windows.allSatisfy { $0.backgroundColor == .black && !$0.isVisible })
            DispatchQueue.main.asyncAfter(deadline: .now()+3) {
                let esc = NSEvent.keyEvent(with: .keyDown, location: .zero, modifierFlags: [], timestamp: 0, windowNumber: self.windows[0].windowNumber, context: nil, characters: "\u{1b}", charactersIgnoringModifiers: "\u{1b}", isARepeat: false, keyCode: 53)!
                self.windows[0].keyDown(with: esc)
            }
            return
        }
        NSApp.activate(ignoringOtherApps: true)
        NSCursor.hide()
        hidden = true
        NotificationCenter.default.addObserver(self, selector: #selector(drawScreens), name: NSApplication.didChangeScreenParametersNotification, object: nil)
    }
    @objc func drawScreens() {
        let old = windows
        windows = NSScreen.screens.map { screen in
            let w = BlackWindow(contentRect: screen.frame, styleMask: .borderless, backing: .buffered, defer: false)
            w.isReleasedWhenClosed = false
            w.backgroundColor = .black
            w.isOpaque = true
            w.hasShadow = false
            w.level = .screenSaver
            w.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary, .ignoresCycle]
            w.animationBehavior = .none
            w.setFrame(screen.frame, display: false)
            if !test { w.orderFrontRegardless() }
            return w
        }
        if !test { windows.first?.makeKeyAndOrderFront(nil) }
        old.forEach { $0.orderOut(nil) }
    }
    func applicationDidResignActive(_ notification: Notification) {
        if hidden { NSApp.terminate(nil) }
    }
    func applicationWillTerminate(_ note: Notification) {
        if hidden { NSCursor.unhide() }
        for id in ids { IOPMAssertionRelease(id) }
        if test { print("Escape handled, released",ids.count,"assertions") }
    }
}
let app = NSApplication.shared
let delegate = Night()
app.delegate = delegate
app.setActivationPolicy(delegate.test ? .prohibited : .regular)
app.run()
