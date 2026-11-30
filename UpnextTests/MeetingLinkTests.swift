import Testing
@testable import Upnext

struct MeetingLinkTests {
    @Test(arguments: [
        "https://example.zoom.us/j/123456789?pwd=abc",
        "https://meet.google.com/abc-defg-hij",
        "https://teams.microsoft.com/l/meetup-join/19%3ameeting_abc",
        "https://teams.live.com/meet/9312345678901?p=AbCdEfGh",
        "https://example.webex.com/meet/max.muster",
        "https://whereby.com/team-room",
        "https://meet.jit.si/SomeRoom",
        "https://facetime.apple.com/join#v=1&p=AbCdEfGhIjKlMnOp&k=QrStUvWx",
    ])
    func findsKnownProviders(link: String) {
        let notes = "Join here: \(link)\nSee you"
        #expect(MeetingLink.find(in: [nil, notes])?.absoluteString == link)
    }

    @Test func prefersFirstTextWithLink() {
        let found = MeetingLink.find(in: ["https://meet.google.com/aaa-bbbb-ccc", "https://example.zoom.us/j/1"])
        #expect(found?.absoluteString == "https://meet.google.com/aaa-bbbb-ccc")
    }

    @Test func ignoresUnrelatedLinks() {
        #expect(MeetingLink.find(in: ["Room 3, https://example.com/agenda"]) == nil)
    }
}
