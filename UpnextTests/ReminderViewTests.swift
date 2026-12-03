import AppKit
import SwiftUI
import Testing
@testable import Upnext

@MainActor
@Suite(.serialized)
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

    @Test func snoozeOffersAtStartAndOnlyMinutesBeforeTheStart() {
        let now = Date()
        func options(startsIn seconds: TimeInterval) -> [ReminderView.SnoozeOption] {
            ReminderView.snoozeOptions(meetingStart: now.addingTimeInterval(seconds), meetingEnd: now.addingTimeInterval(seconds + 1800), now: now)
        }
        #expect(options(startsIn: 600) == [.minutes(1), .minutes(3), .minutes(5), .atStart])
        #expect(options(startsIn: 240) == [.minutes(1), .minutes(3), .atStart])
        #expect(options(startsIn: 180) == [.minutes(1), .atStart])
        #expect(options(startsIn: 30) == [.atStart])
        #expect(options(startsIn: 15) == [.minutes(1), .minutes(3), .minutes(5)])
        #expect(options(startsIn: -120) == [.minutes(1), .minutes(3), .minutes(5)])
    }

    @Test func snoozeOffersOnlyMinutesBeforeTheEnd() {
        let now = Date()
        func options(endsIn seconds: TimeInterval) -> [ReminderView.SnoozeOption] {
            ReminderView.snoozeOptions(meetingStart: now.addingTimeInterval(-600), meetingEnd: now.addingTimeInterval(seconds), now: now)
        }
        #expect(options(endsIn: 600) == [.minutes(1), .minutes(3), .minutes(5)])
        #expect(options(endsIn: 240) == [.minutes(1), .minutes(3)])
        #expect(options(endsIn: 60) == [])
        #expect(options(endsIn: -60) == [])
    }

    private func reminderPanels() -> Set<ObjectIdentifier> {
        Set(NSApp.windows.filter { $0.level == .screenSaver }.map(ObjectIdentifier.init))
    }

    @Test func snoozedReminderComesBack() async throws {
        let controller = ReminderController()
        let before = reminderPanels()
        controller.show(.sample(), template: .midnight)
        let first = reminderPanels().subtracting(before)
        #expect(!first.isEmpty)

        controller.snooze(.sample(), template: .midnight, for: .milliseconds(100))
        #expect(reminderPanels().subtracting(before) == first)
        try await Task.sleep(for: .milliseconds(500))
        let second = reminderPanels().subtracting(before).subtracting(first)
        #expect(!second.isEmpty)
        controller.dismissAll()
    }

    @Test func snoozeIsDroppedWhenEverythingIsDismissed() async throws {
        let controller = ReminderController()
        let before = reminderPanels()
        controller.show(.sample(), template: .midnight)
        let first = reminderPanels().subtracting(before)
        controller.snooze(.sample(), template: .midnight, for: .milliseconds(100))
        controller.dismissAll()
        try await Task.sleep(for: .milliseconds(500))
        #expect(reminderPanels().subtracting(before).subtracting(first).isEmpty)
    }

    @Test func snoozedReminderIsDroppedWhenMeetingWasRemoved() async throws {
        let controller = ReminderController()
        let start = Date().addingTimeInterval(60)
        let meeting = Meeting(id: "removed", title: "Removed", start: start, end: start.addingTimeInterval(1800), color: .blue, link: nil)
        let before = reminderPanels()
        controller.show(meeting, template: .midnight)
        let first = reminderPanels().subtracting(before)
        controller.snooze(meeting, template: .midnight, for: .milliseconds(100))
        try await Task.sleep(for: .milliseconds(500))
        #expect(reminderPanels().subtracting(before).subtracting(first).isEmpty)
        controller.dismissAll()
    }

    @Test func snoozingAgainReplacesTheEarlierSnooze() async throws {
        let controller = ReminderController()
        let before = reminderPanels()
        controller.show(.sample(), template: .midnight)
        let first = reminderPanels().subtracting(before)
        controller.snooze(.sample(), template: .midnight, for: .milliseconds(300))
        controller.snooze(.sample(), template: .midnight, for: .milliseconds(100))
        try await Task.sleep(for: .milliseconds(700))
        let returned = reminderPanels().subtracting(before).subtracting(first)
        #expect(returned.count == first.count)
        controller.dismissAll()
    }

    @Test func snoozedReminderStaysAwayWhileMeetingsAreHidden() async throws {
        let controller = ReminderController()
        controller.maySurface = { false }
        let before = reminderPanels()
        controller.show(.sample(), template: .midnight)
        let first = reminderPanels().subtracting(before)
        controller.snooze(.sample(), template: .midnight, for: .milliseconds(100))
        try await Task.sleep(for: .milliseconds(500))
        #expect(reminderPanels().subtracting(before).subtracting(first).isEmpty)
        controller.dismissAll()
    }
}
