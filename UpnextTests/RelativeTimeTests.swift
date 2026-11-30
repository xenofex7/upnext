import Foundation
import Testing
@testable import Upnext

struct RelativeTimeTests {
    private let now = Date(timeIntervalSinceReferenceDate: 800_000_000)

    private func meeting(startsIn start: TimeInterval) -> Meeting {
        Meeting(
            id: "m",
            title: "Planning",
            start: now.addingTimeInterval(start),
            end: now.addingTimeInterval(start + 1800),
            color: .blue,
            link: nil
        )
    }

    @Test func showsNowForOngoingMeeting() {
        #expect(RelativeTime.short(until: meeting(startsIn: 0), now: now) == String(localized: "now"))
        #expect(RelativeTime.short(until: meeting(startsIn: -600), now: now) == String(localized: "now"))
    }

    @Test func showsMinutesRoundedUp() {
        #expect(RelativeTime.short(until: meeting(startsIn: 30), now: now) == String(localized: "in \(1)m"))
        #expect(RelativeTime.short(until: meeting(startsIn: 300), now: now) == String(localized: "in \(5)m"))
        #expect(RelativeTime.short(until: meeting(startsIn: 59 * 60), now: now) == String(localized: "in \(59)m"))
    }

    @Test func showsHoursAndMinutes() {
        #expect(RelativeTime.short(until: meeting(startsIn: 3600), now: now) == String(localized: "in \(1)h \(0)m"))
        #expect(RelativeTime.short(until: meeting(startsIn: 90 * 60), now: now) == String(localized: "in \(1)h \(30)m"))
    }
}
