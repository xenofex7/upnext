import SwiftUI

struct ReminderView: View {
    let meeting: Meeting
    let onDismiss: () -> Void
    @Environment(\.openURL) private var openURL

    var body: some View {
        ZStack {
            Rectangle().fill(.ultraThinMaterial)
            Color.black.opacity(0.55)

            VStack(spacing: 28) {
                Capsule()
                    .fill(meeting.color)
                    .frame(width: 64, height: 6)

                TimelineView(.periodic(from: .now, by: 1)) { context in
                    Text(countdown(now: context.date))
                        .font(.system(size: 22, weight: .medium, design: .rounded))
                        .foregroundStyle(.white.opacity(0.7))
                        .monospacedDigit()
                }

                Text(meeting.title)
                    .font(.system(size: 64, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)
                    .lineLimit(3)
                    .padding(.horizontal, 80)

                Text(meeting.start.formatted(date: .omitted, time: .shortened)
                     + " - " + meeting.end.formatted(date: .omitted, time: .shortened))
                    .font(.system(size: 20, design: .rounded))
                    .foregroundStyle(.white.opacity(0.6))

                HStack(spacing: 16) {
                    Button("Dismiss", action: onDismiss)
                        .buttonStyle(ReminderButtonStyle(prominent: meeting.link == nil))
                        .keyboardShortcut(.cancelAction)

                    if let link = meeting.link {
                        Button("Join meeting") {
                            openURL(link)
                            onDismiss()
                        }
                        .buttonStyle(ReminderButtonStyle(prominent: true))
                        .keyboardShortcut(.defaultAction)
                    }
                }
                .padding(.top, 12)
            }
        }
        .ignoresSafeArea()
    }

    private func countdown(now: Date) -> String {
        let seconds = Int(meeting.start.timeIntervalSince(now).rounded())
        if seconds <= 0 { return "Starting now" }
        return "Starts in \(seconds / 60):\(String(format: "%02d", seconds % 60))"
    }
}

private struct ReminderButtonStyle: ButtonStyle {
    let prominent: Bool

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 20, weight: .semibold, design: .rounded))
            .foregroundStyle(prominent ? Color.black : Color.white)
            .padding(.horizontal, 36)
            .padding(.vertical, 16)
            .background(
                Capsule().fill(prominent ? Color.white : Color.white.opacity(0.15))
            )
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
    }
}
