import EventKit
import SwiftUI

struct CalendarInfo: Identifiable, Hashable {
    let id: String
    let title: String
    let source: String
    let color: Color
}

@MainActor
@Observable
final class CalendarStore {
    enum Access { case unknown, granted, denied }

    private(set) var access: Access = .unknown
    private(set) var calendars: [CalendarInfo] = []
    private(set) var todaysMeetings: [Meeting] = []
    private(set) var now = Date()
    @ObservationIgnored var onMeetingImminent: ((Meeting) -> Bool)?
    @ObservationIgnored var onCalendarAlert: ((Meeting, TimeInterval) -> Void)?

    @ObservationIgnored private let settings: AppSettings
    @ObservationIgnored private let eventStore = EKEventStore()
    @ObservationIgnored private var remindedIDs: Set<String> = []
    @ObservationIgnored private var alertedKeys: Set<String> = []
    @ObservationIgnored private var loadedDay: Date?
    @ObservationIgnored private var timer: Timer?

    init(settings: AppSettings) {
        self.settings = settings
    }

    var nextMeeting: Meeting? {
        todaysMeetings.first { $0.end > now }
    }

    var upcomingMeetings: [Meeting] {
        todaysMeetings.filter { $0.end > now }
    }

    func start() async {
        guard timer == nil else { return }
        await requestAccess()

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

    func requestAccess() async {
        let granted = await withCheckedContinuation { continuation in
            eventStore.requestFullAccessToEvents { @Sendable granted, _ in
                continuation.resume(returning: granted)
            }
        }
        access = granted ? .granted : .denied
        reload()
    }

    func reload() {
        guard access == .granted else { return }
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: Date())
        guard let endOfDay = calendar.date(byAdding: .day, value: 1, to: startOfDay) else { return }
        loadedDay = startOfDay

        let eventCalendars = eventStore.calendars(for: .event)
        calendars = eventCalendars
            .map { CalendarInfo(id: $0.calendarIdentifier, title: $0.title, source: $0.source.title, color: Color(cgColor: $0.cgColor)) }
            .sorted { ($0.source, $0.title) < ($1.source, $1.title) }

        let included = eventCalendars.filter { !settings.excludedCalendarIDs.contains($0.calendarIdentifier) }
        guard !included.isEmpty else {
            todaysMeetings = []
            tick()
            return
        }
        let predicate = eventStore.predicateForEvents(withStart: startOfDay, end: endOfDay, calendars: included)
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
            if onMeetingImminent?(meeting) == true {
                remindedIDs.insert(meeting.id)
            }
        }
        if settings.notifyAtCalendarAlerts {
            sendDueCalendarAlerts()
        }
    }

    private func sendDueCalendarAlerts() {
        for meeting in todaysMeetings {
            for offset in meeting.alarmOffsets {
                let fireDate = meeting.start.addingTimeInterval(-offset)
                let key = "\(meeting.id)-\(offset)"
                guard now >= fireDate, now.timeIntervalSince(fireDate) < 60, !alertedKeys.contains(key) else { continue }
                alertedKeys.insert(key)
                onCalendarAlert?(meeting, offset)
            }
        }
    }

    private func isImminent(_ meeting: Meeting) -> Bool {
        let secondsUntilStart = meeting.start.timeIntervalSince(now)
        return secondsUntilStart <= TimeInterval(settings.leadMinutes * 60) && secondsUntilStart > -60
    }

    private func isDeclined(_ event: EKEvent) -> Bool {
        event.attendees?.first(where: \.isCurrentUser)?.participantStatus == .declined
    }

    private static func meeting(from event: EKEvent) -> Meeting {
        Meeting(
            id: "\(event.calendarItemIdentifier)-\(event.startDate.timeIntervalSince1970)",
            title: event.title ?? String(localized: "Untitled"),
            start: event.startDate,
            end: event.endDate,
            color: Color(cgColor: event.calendar.cgColor),
            link: MeetingLink.find(in: [event.url?.absoluteString, event.location, event.notes]),
            alarmOffsets: (event.alarms ?? []).map { alarm in
                alarm.absoluteDate.map { event.startDate.timeIntervalSince($0) } ?? -alarm.relativeOffset
            }
        )
    }
}
