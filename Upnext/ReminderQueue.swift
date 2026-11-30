import Foundation

struct ReminderQueue {
    struct Entry: Equatable {
        let meeting: Meeting
        let template: ReminderTemplate
    }

    private(set) var visible: Meeting?
    private(set) var pending: [Entry] = []

    mutating func offer(_ entry: Entry, now: Date) -> Bool {
        guard let visible, visible.end > now else {
            visible = entry.meeting
            return true
        }
        if entry.meeting.id != visible.id, !pending.contains(where: { $0.meeting.id == entry.meeting.id }) {
            pending.append(entry)
        }
        return false
    }

    mutating func advance(scheduled: [Meeting], now: Date) -> Entry? {
        visible = nil
        while !pending.isEmpty {
            let next = pending.removeFirst()
            if let meeting = MeetingSchedule.stillDue(next.meeting, in: scheduled, now: now) {
                visible = meeting
                return Entry(meeting: meeting, template: next.template)
            }
        }
        return nil
    }

    mutating func clear() {
        visible = nil
        pending = []
    }
}
