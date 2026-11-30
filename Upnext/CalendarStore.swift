import EventKit
import SwiftUI

@MainActor
@Observable
final class CalendarStore {
    enum Access { case unknown, granted, denied }

    private(set) var access: Access = .unknown
    private(set) var todaysMeetings: [Meeting] = []
    private(set) var now = Date()
    @ObservationIgnored var onMeetingImminent: ((Meeting) -> Void)?

    private let eventStore = EKEventStore()
    private let reminderLeadTime: TimeInterval = 60
    private var remindedIDs: Set<String> = []
    private var loadedDay: Date?
    private var timer: Timer?

    var nextMeeting: Meeting? {
        todaysMeetings.first { $0.end > now }
    }

    var upcomingMeetings: [Meeting] {
        todaysMeetings.filter { $0.end > now }
    }

    func start() async {
        guard timer == nil else { return }
        let granted = await withCheckedContinuation { continuation in
            eventStore.requestFullAccessToEvents { granted, _ in
                continuation.resume(returning: granted)
            }
        }
        access = granted ? .granted : .denied

        NotificationCenter.default.addObserver(
            forName: .EKEventStoreChanged, object: eventStore, queue: .main
        ) { [weak self] _ in
            Task { @MainActor in self?.reload() }
        }
        timer = Timer.scheduledTimer(withTimeInterval: 15, repeats: true) { [weak self] _ in
            Task { @MainActor in self?.tick() }
        }
        reload()
    }

    private func reload() {
        guard access == .granted else { return }
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: Date())
        guard let endOfDay = calendar.date(byAdding: .day, value: 1, to: startOfDay) else { return }
        loadedDay = startOfDay

        let predicate = eventStore.predicateForEvents(withStart: startOfDay, end: endOfDay, calendars: nil)
        todaysMeetings = eventStore.events(matching: predicate)
            .filter { !$0.isAllDay && $0.status != .canceled && !isDeclined($0) }
            .sorted { $0.startDate < $1.startDate }
            .map(Self.meeting(from:))
        tick()
    }

    private func tick() {
        now = Date()
        if access != .granted, EKEventStore.authorizationStatus(for: .event) == .fullAccess {
            access = .granted
            reload()
            return
        }
        if let loadedDay, loadedDay != Calendar.current.startOfDay(for: now) {
            reload()
            return
        }
        if let meeting = todaysMeetings.first(where: { isImminent($0) && !remindedIDs.contains($0.id) }) {
            remindedIDs.insert(meeting.id)
            onMeetingImminent?(meeting)
        }
    }

    private func isImminent(_ meeting: Meeting) -> Bool {
        let secondsUntilStart = meeting.start.timeIntervalSince(now)
        return secondsUntilStart <= reminderLeadTime && secondsUntilStart > -reminderLeadTime
    }

    private func isDeclined(_ event: EKEvent) -> Bool {
        event.attendees?.first(where: \.isCurrentUser)?.participantStatus == .declined
    }

    private static func meeting(from event: EKEvent) -> Meeting {
        Meeting(
            id: "\(event.calendarItemIdentifier)-\(event.startDate.timeIntervalSince1970)",
            title: event.title ?? "Untitled",
            start: event.startDate,
            end: event.endDate,
            color: Color(cgColor: event.calendar.cgColor),
            link: MeetingLink.find(in: [event.url?.absoluteString, event.location, event.notes])
        )
    }
}
