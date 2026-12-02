import Foundation
import Testing
@testable import Upnext

struct MeetingCalendarURLTests {
    private func meeting(eventIdentifier: String?) -> Meeting {
        Meeting(id: "a", title: "Standup", start: Date(), end: Date(), color: .blue, link: nil, eventIdentifier: eventIdentifier)
    }

    @Test func calendarURLShowsTheEventInCalendar() {
        let url = meeting(eventIdentifier: "6A1F:B2/C3").calendarURL
        #expect(url?.absoluteString == "ical://ekevent/6A1F:B2%2FC3?method=show&options=more")
    }

    @Test func calendarURLIsNilWithoutEventIdentifier() {
        #expect(meeting(eventIdentifier: nil).calendarURL == nil)
    }
}
