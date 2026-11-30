import SwiftUI

struct ReminderView: View {
    let meeting: Meeting
    let template: ReminderTemplate
    var isInteractive = true
    let onDismiss: () -> Void
    @Environment(\.openURL) private var openURL
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isRevealed = false
    @State private var acceptsInput = false

    private var text: Color { template.textColor.color }

    var body: some View {
        ZStack {
            background

            VStack(spacing: 28) {
                if template.showAccent {
                    Capsule()
                        .fill(meeting.color)
                        .frame(width: 64, height: 6)
                }

                if template.showCountdown {
                    TimelineView(.periodic(from: .now, by: 1)) { context in
                        Text(countdown(now: context.date))
                            .font(.system(size: 22, weight: .medium, design: template.fontStyle.design))
                            .foregroundStyle(text.opacity(0.7))
                            .monospacedDigit()
                    }
                }

                Text(meeting.title)
                    .font(.system(size: template.titleSize, weight: .bold, design: template.fontStyle.design))
                    .foregroundStyle(text)
                    .multilineTextAlignment(.center)
                    .lineLimit(3)
                    .minimumScaleFactor(0.5)
                    .padding(.horizontal, 80)

                Text(meeting.start.formatted(date: .omitted, time: .shortened)
                     + " - " + meeting.end.formatted(date: .omitted, time: .shortened))
                    .font(.system(size: 20, design: template.fontStyle.design))
                    .foregroundStyle(text.opacity(0.6))

                HStack(spacing: 16) {
                    Button("Dismiss") {
                        guard acceptsInput else { return }
                        onDismiss()
                    }
                        .buttonStyle(ReminderButtonStyle(textColor: template.textColor, prominent: meeting.link == nil, design: template.fontStyle.design))
                        .keyboardShortcut(isInteractive ? .cancelAction : nil)

                    if let link = meeting.link {
                        Button("Join meeting") {
                            guard acceptsInput else { return }
                            if !meeting.isSample { openURL(link) }
                            onDismiss()
                        }
                        .buttonStyle(ReminderButtonStyle(textColor: template.textColor, prominent: true, design: template.fontStyle.design))
                        .keyboardShortcut(isInteractive ? .defaultAction : nil)
                    }
                }
                .padding(.top, 12)
            }
            .scaleEffect(isInteractive && !isRevealed && !reduceMotion ? 0.92 : 1)
        }
        .ignoresSafeArea()
        .onAppear {
            guard isInteractive else { return }
            withAnimation(.easeOut(duration: ReminderController.revealDuration)) { isRevealed = true }
        }
        .task {
            guard isInteractive else { return }
            try? await Task.sleep(for: .seconds(1))
            guard !Task.isCancelled else { return }
            acceptsInput = true
        }
    }

    @ViewBuilder
    private var background: some View {
        switch template.background {
        case .darkBlur:
            Rectangle().fill(.ultraThinMaterial)
            Color.black.opacity(0.55)
        case .lightBlur:
            Rectangle().fill(.ultraThinMaterial)
            Color.white.opacity(0.6)
        case .calendarColor:
            meeting.color
        case .solid:
            template.solidColor.color
        }
    }

    private func countdown(now: Date) -> String {
        let seconds = Int(meeting.start.timeIntervalSince(now).rounded())
        if seconds <= 0 { return String(localized: "Starting now") }
        return String(localized: "Starts in \(seconds / 60):\(String(format: "%02d", seconds % 60))")
    }
}

private struct ReminderButtonStyle: ButtonStyle {
    let textColor: RGBColor
    let prominent: Bool
    let design: Font.Design

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 20, weight: .semibold, design: design))
            .foregroundStyle(prominent ? (textColor.isLight ? Color.black : Color.white) : textColor.color)
            .padding(.horizontal, 36)
            .padding(.vertical, 16)
            .background(
                Capsule().fill(prominent ? textColor.color : textColor.color.opacity(0.15))
            )
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
    }
}
