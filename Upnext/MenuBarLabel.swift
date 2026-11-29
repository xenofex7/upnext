import SwiftUI

struct MenuBarLabel: View {
    let meeting: Meeting?

    var body: some View {
        if let meeting {
            TimelineView(.periodic(from: .now, by: 15)) { context in
                Text("\(meeting.title.truncated(to: 24)) \(RelativeTime.short(until: meeting, now: context.date))")
            }
        } else {
            Image(systemName: "calendar")
        }
    }
}

enum RelativeTime {
    static func short(until meeting: Meeting, now: Date) -> String {
        if meeting.isOngoing(at: now) { return "now" }
        let minutes = Int(ceil(meeting.start.timeIntervalSince(now) / 60))
        if minutes < 60 { return "in \(minutes)m" }
        return "in \(minutes / 60)h \(minutes % 60)m"
    }
}

extension String {
    func truncated(to length: Int) -> String {
        count > length ? prefix(length - 1) + "…" : self
    }
}
