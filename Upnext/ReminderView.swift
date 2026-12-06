import SwiftUI

struct ReminderView: View {
    let meeting: Meeting
    let template: ReminderTemplate
    var isInteractive = true
    var backgroundImage: String?
    var onSnooze: (Duration) -> Void = { _ in }
    let onDismiss: () -> Void
    @Environment(\.openURL) private var openURL
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.colorScheme) private var systemColorScheme
    @State private var isRevealed = false
    @State private var acceptsInput = false

    enum SnoozeOption: Hashable {
        case minutes(Int)
        case atStart
    }

    static let snoozeMinutes = [1, 3, 5]
    static let minimumSecondsForAtStart: TimeInterval = 15

    static func snoozeOptions(meetingStart: Date, meetingEnd: Date, now: Date) -> [SnoozeOption] {
        let secondsUntilStart = meetingStart.timeIntervalSince(now)
        guard secondsUntilStart > minimumSecondsForAtStart else {
            let secondsUntilEnd = meetingEnd.timeIntervalSince(now)
            return snoozeMinutes.filter { TimeInterval($0 * 60) < secondsUntilEnd }.map { .minutes($0) }
        }
        return snoozeMinutes.filter { TimeInterval($0 * 60) < secondsUntilStart }.map { .minutes($0) } + [.atStart]
    }

    private var colorScheme: ColorScheme { template.colorScheme(system: systemColorScheme) }
    private var textColor: RGBColor { template.resolvedTextColor(in: colorScheme) }
    private var text: Color { textColor.color }

    var body: some View {
        ZStack {
            background
            if let backgroundImage {
                Color.clear
                    .overlay(Image(backgroundImage).resizable().scaledToFill())
                    .clipped()
            }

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

                Text((meeting.calendarTitle.map { "\($0) • " } ?? "") + meeting.timeRange)
                    .font(.system(size: 20, design: template.fontStyle.design))
                    .foregroundStyle(text.opacity(0.6))

                HStack(spacing: 16) {
                    Button("Dismiss") {
                        guard acceptsInput else { return }
                        onDismiss()
                    }
                        .buttonStyle(ReminderButtonStyle(textColor: textColor, prominent: meeting.link == nil, design: template.fontStyle.design))
                        .keyboardShortcut(isInteractive ? .cancelAction : nil)

                    if let link = meeting.link {
                        Button("Join meeting") {
                            guard acceptsInput else { return }
                            if !meeting.isSample { openURL(link) }
                            onDismiss()
                        }
                        .buttonStyle(ReminderButtonStyle(textColor: textColor, prominent: true, design: template.fontStyle.design))
                        .keyboardShortcut(isInteractive ? .defaultAction : nil)
                    }
                }
                .padding(.top, 12)

                TimelineView(.periodic(from: .now, by: 1)) { context in
                    snoozeRow(now: context.date)
                }
                .font(.system(size: 15, weight: .medium, design: template.fontStyle.design))
            }
            .scaleEffect(isInteractive && !isRevealed && !reduceMotion ? 0.92 : 1)
        }
        .ignoresSafeArea()
        .environment(\.colorScheme, colorScheme)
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
    private func snoozeRow(now: Date) -> some View {
        let options = Self.snoozeOptions(meetingStart: meeting.start, meetingEnd: meeting.end, now: now)
        if !options.isEmpty {
            snoozeButtons(options)
        }
    }

    private func snoozeButtons(_ options: [SnoozeOption]) -> some View {
        HStack(spacing: 10) {
            Text("Remind again")
                .foregroundStyle(text.opacity(0.6))
                .accessibilityHidden(true)
            ForEach(options, id: \.self) { option in
                switch option {
                case .minutes(let minutes):
                    Button("\(minutes) min") {
                        guard acceptsInput else { return }
                        onSnooze(.seconds(minutes * 60))
                    }
                    .buttonStyle(SnoozeButtonStyle(textColor: textColor))
                    .accessibilityLabel(Text("Remind again in \(minutes) min"))
                case .atStart:
                    Button("At start") {
                        guard acceptsInput else { return }
                        onSnooze(.seconds(max(0, meeting.start.timeIntervalSinceNow)))
                    }
                    .buttonStyle(SnoozeButtonStyle(textColor: textColor))
                    .accessibilityLabel(Text("Remind again when the meeting starts"))
                }
            }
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
        case .tintedBlur:
            Rectangle().fill(.ultraThinMaterial)
            meeting.color.opacity(0.3)
            colorScheme == .dark ? Color.black.opacity(0.5) : Color.white.opacity(0.55)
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

private struct SnoozeButtonStyle: ButtonStyle {
    let textColor: RGBColor

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundStyle(textColor.color.opacity(0.8))
            .padding(.horizontal, 14)
            .padding(.vertical, 7)
            .background(Capsule().fill(textColor.color.opacity(configuration.isPressed ? 0.2 : 0.1)))
    }
}
