import SwiftUI

struct WhatsNewView: View {
    let isFirstLaunch: Bool
    let releases: [ChangelogRelease]
    let onContinue: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            VStack(spacing: 8) {
                Image(nsImage: NSApplication.shared.applicationIconImage)
                    .resizable()
                    .frame(width: 72, height: 72)
                Text(isFirstLaunch ? "Welcome to upnext" : "What's new in upnext")
                    .font(.title2.bold())
                Text(isFirstLaunch
                     ? "Your next meeting stays in the menu bar. Here is what this version brings."
                     : "Here is what changed since you last opened upnext.")
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding([.horizontal, .top], 28)
            .padding(.bottom, 16)

            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    ForEach(releases) { release in
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Version \(release.version)").font(.headline)
                            ForEach(release.sections, id: \.title) { section in
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(Self.label(for: section.title))
                                        .font(.subheadline.weight(.semibold))
                                        .foregroundStyle(Self.color(for: section.title))
                                    ForEach(section.items, id: \.self) { item in
                                        Label {
                                            Text(LocalizedStringKey(item), tableName: "Changelog")
                                        } icon: {
                                            Circle().fill(.secondary).frame(width: 4, height: 4)
                                        }
                                        .labelStyle(BulletLabelStyle())
                                    }
                                }
                            }
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 28)
            }
            .frame(maxHeight: 320)
            .fixedSize(horizontal: false, vertical: true)

            Divider().padding(.top, 16)
            HStack {
                Spacer()
                Button("Continue", action: onContinue)
                    .keyboardShortcut(.defaultAction)
                    .controlSize(.large)
            }
            .padding(16)
        }
        .frame(width: 460)
    }

    private static func label(for title: String) -> LocalizedStringKey {
        switch title.lowercased() {
        case "added": "New"
        case "changed": "Improved"
        case "fixed": "Fixed"
        default: LocalizedStringKey(title)
        }
    }

    private static func color(for title: String) -> Color {
        switch title.lowercased() {
        case "added": .green
        case "changed": .blue
        case "fixed": .orange
        default: .secondary
        }
    }
}

private struct BulletLabelStyle: LabelStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            configuration.icon.alignmentGuide(.firstTextBaseline) { $0[VerticalAlignment.center] + 4 }
            configuration.title.fixedSize(horizontal: false, vertical: true)
        }
    }
}
