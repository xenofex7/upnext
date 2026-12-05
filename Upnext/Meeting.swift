import SwiftUI

struct Meeting: Identifiable, Equatable {
    let id: String
    let title: String
    let start: Date
    let end: Date
    let color: Color
    let link: URL?
    var alarmOffsets: [TimeInterval] = []
    var eventIdentifier: String?
    var calendarTitle: String?

    var isSample: Bool { id == Self.sampleID }

    private static let sampleID = "sample"

    var calendarURL: URL? {
        guard let eventIdentifier,
              let encoded = eventIdentifier.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed.subtracting(["/"]))
        else { return nil }
        return URL(string: "ical://ekevent/\(encoded)?method=show&options=more")
    }

    var timeRange: String {
        start.formatted(date: .omitted, time: .shortened) + " - " + end.formatted(date: .omitted, time: .shortened)
    }

    func isOngoing(at now: Date) -> Bool {
        start <= now && now < end
    }

    static func sample(now: Date = Date()) -> Meeting {
        Meeting(
            id: sampleID,
            title: String(localized: "Weekly sync"),
            start: now.addingTimeInterval(60),
            end: now.addingTimeInterval(31 * 60),
            color: .indigo,
            link: URL(string: "https://meet.google.com/abc-defg-hij"),
            calendarTitle: String(localized: "Work")
        )
    }
}
