import Foundation
import Testing
@testable import Upnext

struct ReminderQueueTests {
    private let now = Date(timeIntervalSinceReferenceDate: 800_000_000)

    private func meeting(_ id: String, startsIn start: TimeInterval = 60, lasts duration: TimeInterval = 1800) -> Meeting {
        Meeting(
            id: id,
            title: id,
            start: now.addingTimeInterval(start),
            end: now.addingTimeInterval(start + duration),
            color: .blue,
            link: nil
        )
    }

    private func entry(_ meeting: Meeting) -> ReminderQueue.Entry {
        .init(meeting: meeting, template: .midnight)
    }

    @Test func presentsFirstMeetingImmediately() {
        var queue = ReminderQueue()
        let first = meeting("a")
        let presented = queue.offer(entry(first), now: now)
        #expect(presented)
        #expect(queue.visible == first)
        #expect(queue.pending.isEmpty)
    }

    @Test func queuesSecondMeetingBehindVisibleOne() {
        var queue = ReminderQueue()
        let (first, second) = (meeting("a"), meeting("b"))
        _ = queue.offer(entry(first), now: now)
        let presented = queue.offer(entry(second), now: now)
        #expect(!presented)
        #expect(queue.visible == first)
        #expect(queue.pending == [entry(second)])
    }

    @Test func ignoresMeetingsAlreadyVisibleOrQueued() {
        var queue = ReminderQueue()
        let (first, second) = (meeting("a"), meeting("b"))
        _ = queue.offer(entry(first), now: now)
        _ = queue.offer(entry(second), now: now)
        let firstAgain = queue.offer(entry(first), now: now)
        #expect(!firstAgain)
        let secondAgain = queue.offer(entry(second), now: now)
        #expect(!secondAgain)
        #expect(queue.pending == [entry(second)])
    }

    @Test func replacesVisibleMeetingThatHasEnded() {
        var queue = ReminderQueue()
        let stale = meeting("a", startsIn: -3600, lasts: 1800)
        let fresh = meeting("b")
        _ = queue.offer(entry(stale), now: now.addingTimeInterval(-3660))
        let presented = queue.offer(entry(fresh), now: now)
        #expect(presented)
        #expect(queue.visible == fresh)
    }

    @Test func advancesToNextQueuedMeetingInOrder() {
        var queue = ReminderQueue()
        let (first, second, third) = (meeting("a"), meeting("b"), meeting("c"))
        _ = queue.offer(entry(first), now: now)
        _ = queue.offer(entry(second), now: now)
        _ = queue.offer(entry(third), now: now)
        let afterFirst = queue.advance(scheduled: [first, second, third], now: now)
        #expect(afterFirst == entry(second))
        #expect(queue.visible == second)
        let afterSecond = queue.advance(scheduled: [first, second, third], now: now)
        #expect(afterSecond == entry(third))
        let afterThird = queue.advance(scheduled: [first, second, third], now: now)
        #expect(afterThird == nil)
        #expect(queue.visible == nil)
    }

    @Test func skipsQueuedMeetingsThatWereRemovedOrEnded() {
        var queue = ReminderQueue()
        let first = meeting("a")
        let removed = meeting("b")
        let ended = meeting("c", startsIn: 60, lasts: 60)
        let moved = meeting("d")
        let movedLater = meeting("d", startsIn: 600)
        for item in [first, removed, ended, moved] { _ = queue.offer(entry(item), now: now) }
        let later = now.addingTimeInterval(300)
        let next = queue.advance(scheduled: [first, ended, movedLater], now: later)
        #expect(next == entry(movedLater))
        #expect(queue.pending.isEmpty)
    }

    @Test func clearDropsVisibleAndQueuedMeetings() {
        var queue = ReminderQueue()
        _ = queue.offer(entry(meeting("a")), now: now)
        _ = queue.offer(entry(meeting("b")), now: now)
        queue.clear()
        #expect(queue.visible == nil)
        #expect(queue.pending.isEmpty)
        let presented = queue.offer(entry(meeting("c")), now: now)
        #expect(presented)
    }
}
