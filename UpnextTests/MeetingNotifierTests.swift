import Foundation
import Testing
@testable import Upnext

@MainActor
struct MeetingNotifierTests {
    @Test func describesLeadTime() {
        let meeting = Meeting.sample()
        #expect(MeetingNotifier.body(for: meeting, secondsBeforeStart: 900).hasPrefix("Starts in 15 min"))
        #expect(MeetingNotifier.body(for: meeting, secondsBeforeStart: 0).hasPrefix("Starting now"))
    }

    @Test func sampleMeetingIsMarked() {
        #expect(Meeting.sample().isSample)
    }
}
