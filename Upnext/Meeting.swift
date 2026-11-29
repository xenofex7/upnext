import SwiftUI

struct Meeting: Identifiable, Equatable {
    let id: String
    let title: String
    let start: Date
    let end: Date
    let color: Color
    let link: URL?

    func isOngoing(at now: Date) -> Bool {
        start <= now && now < end
    }
}
