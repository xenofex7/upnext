import SwiftUI

@main
struct UpnextApp: App {
    @NSApplicationDelegateAdaptor private var appDelegate: AppDelegate

    var body: some Scene {
        MenuBarExtra {
            MenuContentView(store: appDelegate.store)
        } label: {
            MenuBarLabel(store: appDelegate.store)
        }
        .menuBarExtraStyle(.window)
    }
}

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    let store = CalendarStore()
    private let reminder = ReminderController()

    func applicationDidFinishLaunching(_ notification: Notification) {
        store.onMeetingImminent = { [reminder] in reminder.show($0) }
        Task { await store.start() }
    }
}
