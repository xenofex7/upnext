import Foundation

enum MeetingLink {
    private static let patterns = [
        #"https://([a-z0-9-]+\.)?zoom\.us/(j|my|s|w)/[^\s"<>]+"#,
        #"https://meet\.google\.com/[a-z0-9-]+"#,
        #"https://teams\.microsoft\.com/l/meetup-join/[^\s"<>]+"#,
        #"https://teams\.live\.com/meet/[^\s"<>]+"#,
        #"https://([a-z0-9-]+\.)?webex\.com/[^\s"<>]+"#,
        #"https://whereby\.com/[^\s"<>]+"#,
        #"https://meet\.jit\.si/[^\s"<>]+"#,
        #"https://facetime\.apple\.com/join[^\s"<>]+"#,
    ].compactMap { try? NSRegularExpression(pattern: $0, options: .caseInsensitive) }

    static func find(in texts: [String?]) -> URL? {
        for text in texts.compactMap({ $0 }) {
            let range = NSRange(text.startIndex..., in: text)
            for pattern in patterns {
                if let match = pattern.firstMatch(in: text, range: range),
                   let matchRange = Range(match.range, in: text),
                   let url = URL(string: String(text[matchRange])) {
                    return url
                }
            }
        }
        return nil
    }
}
