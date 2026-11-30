import SwiftUI

struct Meeting: Identifiable, Equatable {
    let id: String
    let title: String
    let start: Date
    let end: Date
    let color: Color
    let link: URL?

    func isOngoing(at now: Date) -> Bool {
        start <= now && now < end
    }

    static func sample(now: Date = Date()) -> Meeting {
        Meeting(
            id: "sample",
            title: "Weekly sync",
            start: now.addingTimeInterval(60),
            end: now.addingTimeInterval(31 * 60),
            color: .indigo,
            link: URL(string: "https://meet.google.com/abc-defg-hij")
        )
    }
}
