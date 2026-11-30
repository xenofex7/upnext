import Testing
@testable import Upnext

struct OnboardingStepTests {
    @Test func walksThroughEveryStepInOrder() {
        var visited = [OnboardingStep.welcome]
        while let next = visited.last?.next { visited.append(next) }
        #expect(visited == [.welcome, .calendars, .reminder, .options, .done])
    }

    @Test func goesBackToThePreviousStep() {
        #expect(OnboardingStep.welcome.previous == nil)
        #expect(OnboardingStep.calendars.previous == .welcome)
        #expect(OnboardingStep.done.previous == .options)
        #expect(OnboardingStep.done.next == nil)
    }
}
