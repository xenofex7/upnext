import AppKit
import SwiftUI
import Testing
@testable import Upnext

@MainActor
struct ReminderViewTests {
    private func keyDown(_ keyCode: UInt16, _ characters: String, in window: NSWindow) -> NSEvent? {
        NSEvent.keyEvent(
            with: .keyDown, location: .zero, modifierFlags: [],
            timestamp: ProcessInfo.processInfo.systemUptime, windowNumber: window.windowNumber,
            context: nil, characters: characters, charactersIgnoringModifiers: characters, isARepeat: false, keyCode: keyCode
        )
    }

    @Test(arguments: [(UInt16(36), "\r"), (UInt16(53), "\u{1b}")])
    func keysRespondOnlyAfterOneSecond(keyCode: UInt16, characters: String) async throws {
        var dismissals = 0
        let window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 900, height: 600), styleMask: [.titled], backing: .buffered, defer: false)
        window.isReleasedWhenClosed = false
        window.contentView = NSHostingView(rootView: ReminderView(meeting: .sample(), template: .midnight) { dismissals += 1 })
        window.orderFrontRegardless()
        defer { window.orderOut(nil) }
        let event = try #require(keyDown(keyCode, characters, in: window))

        try await Task.sleep(for: .milliseconds(100))
        _ = window.performKeyEquivalent(with: event)
        #expect(dismissals == 0)

        try await Task.sleep(for: .milliseconds(1200))
        _ = window.performKeyEquivalent(with: event)
        #expect(dismissals == 1)
    }
}
