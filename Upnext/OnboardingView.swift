import EventKit
import SwiftUI

enum OnboardingStep: Int, CaseIterable {
    case welcome, calendars, reminder, options, done

    var next: OnboardingStep? { OnboardingStep(rawValue: rawValue + 1) }
    var previous: OnboardingStep? { OnboardingStep(rawValue: rawValue - 1) }
}

struct OnboardingView: View {
    @Bindable var settings: AppSettings
    let store: CalendarStore
    let reminder: ReminderController
    let notifier: MeetingNotifier
    let onFinish: () -> Void
    @State private var step = OnboardingStep.welcome

    var body: some View {
        VStack(spacing: 0) {
            content
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            Divider()
            footer
        }
        .frame(width: 560, height: 600)
    }

    @ViewBuilder
    private var content: some View {
        switch step {
        case .welcome: WelcomeStep()
        case .calendars: CalendarAccessStep(store: store)
        case .reminder: ReminderStep(settings: settings, reminder: reminder)
        case .options: OptionsStep(settings: settings, notifier: notifier)
        case .done: DoneStep()
        }
    }

    private var footer: some View {
        ZStack {
            HStack(spacing: 6) {
                ForEach(OnboardingStep.allCases, id: \.self) { item in
                    Circle()
                        .fill(item == step ? Color.primary : Color.primary.opacity(0.2))
                        .frame(width: 6, height: 6)
                }
            }
            .accessibilityElement()
            .accessibilityLabel(Text("Step \(step.rawValue + 1) of \(OnboardingStep.allCases.count)"))

            HStack {
                if let previous = step.previous {
                    Button("Back") { step = previous }
                        .controlSize(.large)
                }
                Spacer()
                Button(primaryTitle) {
                    if step == .calendars { Task { await store.start() } }
                    if let next = step.next { step = next } else { onFinish() }
                }
                .keyboardShortcut(.defaultAction)
                .controlSize(.large)
            }
        }
        .padding(16)
    }

    private var primaryTitle: LocalizedStringKey {
        switch step {
        case .welcome: "Get started"
        case .done: "Done"
        default: "Continue"
        }
    }
}

private struct StepHeader: View {
    let symbol: String
    let title: LocalizedStringKey
    let text: LocalizedStringKey

    var body: some View {
        VStack(spacing: 10) {
            Image(systemName: symbol)
                .font(.system(size: 34))
                .foregroundStyle(.tint)
                .accessibilityHidden(true)
            Text(title).font(.title2.bold())
            Text(text)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 36)
        .padding(.top, 36)
        .padding(.bottom, 16)
    }
}

private struct WelcomeStep: View {
    var body: some View {
        VStack(spacing: 24) {
            VStack(spacing: 10) {
                Image(nsImage: NSApplication.shared.applicationIconImage)
                    .resizable()
                    .frame(width: 96, height: 96)
                    .accessibilityHidden(true)
                Text("Welcome to upnext").font(.title.bold())
                Text("Keeps your next meeting in sight. A few steps and you are set.")
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
            VStack(alignment: .leading, spacing: 16) {
                FeatureRow(symbol: "menubar.rectangle", title: "Next meeting in the menu bar", text: "Title and time left, plus today's meetings with one click.")
                FeatureRow(symbol: "rectangle.inset.filled", title: "Full-screen reminder", text: "Appears on every screen right before a meeting starts.")
                FeatureRow(symbol: "video", title: "Join with one click", text: "Links from Zoom, Google Meet, Teams, Webex and others are detected.")
            }
            .frame(maxWidth: 400, alignment: .leading)
        }
        .padding(.horizontal, 36)
        .padding(.top, 48)
    }
}

private struct FeatureRow: View {
    let symbol: String
    let title: LocalizedStringKey
    let text: LocalizedStringKey

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            Image(systemName: symbol)
                .font(.title2)
                .foregroundStyle(.tint)
                .frame(width: 32)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.headline)
                Text(text)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}

private struct CalendarAccessStep: View {
    let store: CalendarStore
    @State private var status = EKEventStore.authorizationStatus(for: .event)
    @Environment(\.openURL) private var openURL

    var body: some View {
        VStack(spacing: 0) {
            StepHeader(
                symbol: "calendar",
                title: "Calendar access",
                text: "upnext reads the calendars on this Mac to find your meetings. Nothing leaves your Mac."
            )
            Form {
                Section {
                    PermissionRow(title: "Calendar full access", detail: status.permissionDetail, isGranted: status == .fullAccess) {
                        if status == .notDetermined {
                            Button("Request access") {
                                Task {
                                    await store.start()
                                    status = EKEventStore.authorizationStatus(for: .event)
                                }
                            }
                        } else if status != .fullAccess {
                            Button("Open System Settings") {
                                if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Calendars") {
                                    openURL(url)
                                }
                            }
                        }
                    }
                } footer: {
                    Text("Calendars from other accounts, such as Exchange or Google, appear once the account is added under System Settings > Internet Accounts. Pick the calendars upnext watches under Settings > Calendars.")
                        .foregroundStyle(.secondary)
                }
            }
            .formStyle(.grouped)
            .scrollDisabled(true)
        }
        .onReceive(Timer.publish(every: 2, on: .main, in: .common).autoconnect()) { _ in
            status = EKEventStore.authorizationStatus(for: .event)
        }
    }
}

private struct ReminderStep: View {
    @Bindable var settings: AppSettings
    let reminder: ReminderController

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 12), count: 4)

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                StepHeader(
                    symbol: "rectangle.inset.filled",
                    title: "Full-screen reminder",
                    text: "Right before a meeting, a reminder covers every screen. Return joins, Esc dismisses, or snooze it for a few minutes."
                )
                Form {
                    Picker("Show reminder", selection: $settings.leadMinutes) {
                        ForEach(AppSettings.leadTimeOptions, id: \.self) { minutes in
                            Text(leadTimeLabel(minutes)).tag(minutes)
                        }
                    }
                    Section {
                        LazyVGrid(columns: columns, spacing: 12) {
                            ForEach(settings.allTemplates) { template in
                                Button { settings.templateID = template.id } label: {
                                    TemplateCard(template: template, isSelected: template.id == settings.templateID, width: 100)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.vertical, 6)
                        HStack {
                            Button("Show test reminder") {
                                reminder.show(.sample(), template: settings.selectedTemplate)
                            }
                            Spacer()
                        }
                    } header: {
                        Text("Reminder template")
                    } footer: {
                        Text("Create your own templates under Settings > Appearance.")
                            .foregroundStyle(.secondary)
                    }
                }
                .formStyle(.grouped)
                .scrollDisabled(true)
            }
        }
    }
}

private struct OptionsStep: View {
    @Bindable var settings: AppSettings
    let notifier: MeetingNotifier
    @State private var launchAtLogin = LaunchAtLogin.isOn
    @State private var notificationsDenied = false

    var body: some View {
        VStack(spacing: 0) {
            StepHeader(
                symbol: "slider.horizontal.3",
                title: "A few more options",
                text: "All optional. You can change them any time under Settings > General."
            )
            Form {
                Toggle(isOn: Binding(
                    get: { launchAtLogin },
                    set: { enabled in
                        LaunchAtLogin.set(enabled)
                        launchAtLogin = LaunchAtLogin.isOn
                    }
                )) {
                    Text("Launch at login")
                    Text("Keeps upnext running, so no meeting slips by.")
                }
                Toggle(isOn: Binding(
                    get: { settings.notifyAtCalendarAlerts },
                    set: { enabled in
                        settings.notifyAtCalendarAlerts = enabled
                        guard enabled else { return }
                        Task {
                            _ = await notifier.requestAuthorization()
                            notificationsDenied = await notifier.isDenied()
                        }
                    }
                )) {
                    Text("Notify at calendar alert times")
                    Text("Sends a notification at the alert times set on each event, for example 15 minutes before.")
                }
                if settings.notifyAtCalendarAlerts && notificationsDenied {
                    Text("Notifications are turned off for upnext in System Settings > Notifications.")
                        .font(.caption)
                        .foregroundStyle(.orange)
                }
                Toggle(isOn: $settings.hideWhileScreenSharing) {
                    Text("Hide meetings while screen sharing")
                    Text(ScreenShareMonitor.isCaptureDetectionAvailable
                         ? "While your screen is shared, recorded or mirrored, the menu bar shows only \"Up next\" and full-screen reminders are skipped."
                         : "Screen capture detection is not available on this macOS version. Only screen mirroring and macOS Screen Sharing are detected.")
                }
            }
            .formStyle(.grouped)
            .scrollDisabled(true)
        }
        .task { notificationsDenied = await notifier.isDenied() }
    }
}

private struct DoneStep: View {
    var body: some View {
        VStack(spacing: 0) {
            StepHeader(
                symbol: "checkmark.circle",
                title: "You're all set",
                text: "Your next meeting now shows in the menu bar. Click it for today's meetings, Join buttons and Settings."
            )
            VStack(alignment: .leading, spacing: 16) {
                FeatureRow(symbol: "gearshape", title: "Change anything later", text: "Lead time, calendars, templates and permissions are all in Settings.")
                FeatureRow(symbol: "eye.slash", title: "Private by design", text: "upnext reads your calendars on this Mac only. No accounts, no tracking.")
            }
            .frame(maxWidth: 400, alignment: .leading)
            .padding(.top, 8)
        }
    }
}
