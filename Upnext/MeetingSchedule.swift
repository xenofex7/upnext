import Foundation

enum MeetingSchedule {
    struct DueAlert: Equatable {
        let meeting: Meeting
        let offset: TimeInterval
        let key: String
    }

    static let ongoingDisplayDuration: TimeInterval = 10 * 60
    static let startingSoonWindow: TimeInterval = 5 * 60
    static let lateReminderTolerance: TimeInterval = 60
    static let alertWindow: TimeInterval = 60

    static func upcoming(_ meetings: [Meeting], now: Date) -> [Meeting] {
        meetings.filter { $0.end > now }
    }

    static func next(_ meetings: [Meeting], now: Date) -> Meeting? {
        let firstNotStarted = meetings.filter { $0.start > now && $0.end > now }.min { $0.start < $1.start }
        if let firstNotStarted, firstNotStarted.start.timeIntervalSince(now) <= startingSoonWindow {
            return firstNotStarted
        }
        let ongoing = meetings.filter { $0.isOngoing(at: now) }
        let mostRecentlyStarted = ongoing.max { $0.start < $1.start }
        if let mostRecentlyStarted, now.timeIntervalSince(mostRecentlyStarted.start) < ongoingDisplayDuration {
            return mostRecentlyStarted
        }
        return firstNotStarted ?? mostRecentlyStarted
    }

    static func isImminent(_ meeting: Meeting, now: Date, leadSeconds: Int) -> Bool {
        let secondsUntilStart = meeting.start.timeIntervalSince(now)
        return secondsUntilStart <= TimeInterval(leadSeconds) && secondsUntilStart > -lateReminderTolerance
    }

    static func dueReminders(_ meetings: [Meeting], now: Date, leadSeconds: Int, remindedIDs: Set<String>) -> [Meeting] {
        meetings
            .filter { isImminent($0, now: now, leadSeconds: leadSeconds) && !remindedIDs.contains($0.id) }
            .sorted { $0.start < $1.start }
    }

    static func nextReminderDate(_ meetings: [Meeting], now: Date, leadSeconds: Int, remindedIDs: Set<String>) -> Date? {
        meetings
            .filter { !remindedIDs.contains($0.id) }
            .map { $0.start.addingTimeInterval(-TimeInterval(leadSeconds)) }
            .filter { $0 > now }
            .min()
    }

    static func stillDue(_ queued: Meeting, in scheduled: [Meeting], now: Date) -> Meeting? {
        let current = queued.isSample ? queued : scheduled.first { $0.id == queued.id }
        guard let current, current.end > now else { return nil }
        return current
    }

    static func dueAlerts(_ meetings: [Meeting], now: Date, alertedKeys: Set<String>) -> [DueAlert] {
        var seenKeys = alertedKeys
        var due: [DueAlert] = []
        for meeting in meetings {
            for offset in meeting.alarmOffsets {
                let fireDate = meeting.start.addingTimeInterval(-offset)
                let key = alertKey(for: meeting, offset: offset)
                guard now >= fireDate, now.timeIntervalSince(fireDate) < alertWindow, !seenKeys.contains(key) else { continue }
                seenKeys.insert(key)
                due.append(DueAlert(meeting: meeting, offset: offset, key: key))
            }
        }
        return due
    }

    static func alertKey(for meeting: Meeting, offset: TimeInterval) -> String {
        "\(meeting.id)-\(offset)"
    }
}
