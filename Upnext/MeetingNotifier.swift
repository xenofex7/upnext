import Foundation
@preconcurrency import UserNotifications

@MainActor
final class MeetingNotifier {
    private let center = UNUserNotificationCenter.current()
    private let presenter = ForegroundPresenter()

    init() {
        center.delegate = presenter
    }

    func requestAuthorization() async -> Bool {
        (try? await center.requestAuthorization(options: [.alert, .sound])) ?? false
    }

    func isDenied() async -> Bool {
        await authorizationStatus() == .denied
    }

    func authorizationStatus() async -> UNAuthorizationStatus {
        await center.notificationSettings().authorizationStatus
    }

    func post(_ meeting: Meeting, secondsBeforeStart: TimeInterval) {
        let content = UNMutableNotificationContent()
        content.title = meeting.title
        content.body = Self.body(for: meeting, secondsBeforeStart: secondsBeforeStart)
        content.sound = .default
        let request = UNNotificationRequest(
            identifier: "\(meeting.id)-\(secondsBeforeStart)",
            content: content,
            trigger: nil
        )
        center.add(request)
    }

    static func body(for meeting: Meeting, secondsBeforeStart: TimeInterval) -> String {
        let time = meeting.start.formatted(date: .omitted, time: .shortened)
            + " - " + meeting.end.formatted(date: .omitted, time: .shortened)
        let minutes = Int((secondsBeforeStart / 60).rounded())
        return minutes <= 0 ? String(localized: "Starting now, \(time)") : String(localized: "Starts in \(minutes) min, \(time)")
    }
}

private final class ForegroundPresenter: NSObject, UNUserNotificationCenterDelegate {
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification
    ) async -> UNNotificationPresentationOptions {
        [.banner, .sound]
    }
}
