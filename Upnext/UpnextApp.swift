import SwiftUI

@main
struct UpnextApp: App {
    @State private var store = CalendarStore()
    @State private var reminder = ReminderController()

    var body: some Scene {
        MenuBarExtra {
            MenuContentView(store: store)
        } label: {
            MenuBarLabel(meeting: store.nextMeeting)
                .task {
                    store.onMeetingImminent = { reminder.show($0) }
                    await store.start()
                }
        }
        .menuBarExtraStyle(.window)
    }
}
