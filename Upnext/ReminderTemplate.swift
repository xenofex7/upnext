import AppKit
import SwiftUI

struct RGBColor: Codable, Hashable {
    var red: Double
    var green: Double
    var blue: Double

    init(red: Double, green: Double, blue: Double) {
        self.red = red
        self.green = green
        self.blue = blue
    }

    init(_ color: Color) {
        let srgb = NSColor(color).usingColorSpace(.sRGB) ?? .white
        self.init(red: srgb.redComponent, green: srgb.greenComponent, blue: srgb.blueComponent)
    }

    var color: Color { Color(red: red, green: green, blue: blue) }

    var isLight: Bool { 0.299 * red + 0.587 * green + 0.114 * blue > 0.6 }

    static let white = RGBColor(red: 1, green: 1, blue: 1)
    static let ink = RGBColor(red: 0.08, green: 0.08, blue: 0.1)
    static let indigo = RGBColor(red: 0.13, green: 0.07, blue: 0.3)
}

struct ReminderTemplate: Codable, Identifiable, Hashable {
    enum Background: String, Codable, CaseIterable, Identifiable {
        case darkBlur, lightBlur, calendarColor, solid

        var id: Self { self }

        var label: String {
            switch self {
            case .darkBlur: "Dark blur"
            case .lightBlur: "Light blur"
            case .calendarColor: "Calendar color"
            case .solid: "Solid color"
            }
        }
    }

    enum FontStyle: String, Codable, CaseIterable, Identifiable {
        case rounded, standard, serif, monospaced

        var id: Self { self }

        var label: String { rawValue.capitalized }

        var design: Font.Design {
            switch self {
            case .rounded: .rounded
            case .standard: .default
            case .serif: .serif
            case .monospaced: .monospaced
            }
        }
    }

    var id: UUID
    var name: String
    var background: Background
    var solidColor: RGBColor
    var textColor: RGBColor
    var fontStyle: FontStyle
    var titleSize: Double
    var showCountdown: Bool
    var showAccent: Bool

    var isBuiltIn: Bool { Self.builtIns.contains { $0.id == id } }

    func duplicated(named name: String) -> ReminderTemplate {
        var copy = self
        copy.id = UUID()
        copy.name = name
        return copy
    }

    static let midnight = ReminderTemplate(
        id: UUID(uuidString: "00000000-0000-0000-0000-000000000001")!,
        name: "Midnight", background: .darkBlur, solidColor: .indigo, textColor: .white,
        fontStyle: .rounded, titleSize: 64, showCountdown: true, showAccent: true
    )

    static let daylight = ReminderTemplate(
        id: UUID(uuidString: "00000000-0000-0000-0000-000000000002")!,
        name: "Daylight", background: .lightBlur, solidColor: .white, textColor: .ink,
        fontStyle: .standard, titleSize: 60, showCountdown: true, showAccent: true
    )

    static let calendar = ReminderTemplate(
        id: UUID(uuidString: "00000000-0000-0000-0000-000000000003")!,
        name: "Calendar color", background: .calendarColor, solidColor: .indigo, textColor: .white,
        fontStyle: .rounded, titleSize: 72, showCountdown: true, showAccent: false
    )

    static let minimal = ReminderTemplate(
        id: UUID(uuidString: "00000000-0000-0000-0000-000000000004")!,
        name: "Minimal", background: .solid, solidColor: .ink, textColor: .white,
        fontStyle: .monospaced, titleSize: 48, showCountdown: false, showAccent: false
    )

    static let builtIns = [midnight, daylight, calendar, minimal]
}
