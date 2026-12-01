import Foundation
import Testing
@testable import Upnext

struct MeetingScheduleTests {
    private let now = Date(timeIntervalSinceReferenceDate: 800_000_000)

    private func meeting(
        _ id: String, startsIn start: TimeInterval, endsIn end: TimeInterval, alarmOffsets: [TimeInterval] = []
    ) -> Meeting {
        Meeting(
            id: id,
            title: id,
            start: now.addingTimeInterval(start),
            end: now.addingTimeInterval(end),
            color: .blue,
            link: nil,
            alarmOffsets: alarmOffsets
        )
    }

    @Test func upcomingKeepsMeetingsThatHaveNotEnded() {
        let meetings = [
            meeting("ended", startsIn: -3600, endsIn: 0),
            meeting("ongoing", startsIn: -1800, endsIn: 1),
            meeting("later", startsIn: 3600, endsIn: 7200),
        ]
        #expect(MeetingSchedule.upcoming(meetings, now: now).map(\.id) == ["ongoing", "later"])
    }

    @Test func nextIsNilWithoutRemainingMeetings() {
        #expect(MeetingSchedule.next([], now: now) == nil)
        #expect(MeetingSchedule.next([meeting("ended", startsIn: -3600, endsIn: 0)], now: now) == nil)
    }

    @Test func longBlockDoesNotHideNextMeeting() {
        let meetings = [
            meeting("block", startsIn: -4 * 3600, endsIn: 5 * 3600),
            meeting("standup", startsIn: 1800, endsIn: 2700),
            meeting("review", startsIn: 7200, endsIn: 9000),
        ]
        #expect(MeetingSchedule.next(meetings, now: now)?.id == "standup")
    }

    @Test func ongoingMeetingIsShownUntilTenMinutesAfterStart() {
        let later = meeting("later", startsIn: 1800, endsIn: 3600)
        let justStarted = meeting("ongoing", startsIn: 0, endsIn: 3600)
        let almostTenMinutes = meeting("ongoing", startsIn: -599, endsIn: 3600)
        let tenMinutes = meeting("ongoing", startsIn: -600, endsIn: 3600)
        #expect(MeetingSchedule.next([justStarted, later], now: now)?.id == "ongoing")
        #expect(MeetingSchedule.next([almostTenMinutes, later], now: now)?.id == "ongoing")
        #expect(MeetingSchedule.next([tenMinutes, later], now: now)?.id == "later")
    }

    @Test func meetingStartingWithinFiveMinutesTakesOverFromRunningOne() {
        let justStarted = meeting("ongoing", startsIn: -120, endsIn: 3600)
        let inFiveMinutes = meeting("soon", startsIn: 300, endsIn: 3600)
        let inSixMinutes = meeting("soon", startsIn: 360, endsIn: 3600)
        #expect(MeetingSchedule.next([justStarted, inFiveMinutes], now: now)?.id == "soon")
        #expect(MeetingSchedule.next([justStarted, inSixMinutes], now: now)?.id == "ongoing")
    }

    @Test func mostRecentlyStartedOverlappingMeetingWins() {
        let meetings = [
            meeting("first", startsIn: -480, endsIn: 3600),
            meeting("second", startsIn: -120, endsIn: 1800),
            meeting("later", startsIn: 600, endsIn: 3600),
        ]
        #expect(MeetingSchedule.next(meetings, now: now)?.id == "second")
    }

    @Test func recentStartWinsOverLongBlock() {
        let meetings = [
            meeting("block", startsIn: -4 * 3600, endsIn: 5 * 3600),
            meeting("standup", startsIn: -60, endsIn: 840),
            meeting("later", startsIn: 3600, endsIn: 7200),
        ]
        #expect(MeetingSchedule.next(meetings, now: now)?.id == "standup")
    }

    @Test func fallsBackToMostRecentlyStartedOngoingMeeting() {
        let meetings = [
            meeting("ended", startsIn: -7200, endsIn: -3600),
            meeting("block", startsIn: -4 * 3600, endsIn: 3600),
            meeting("workshop", startsIn: -1800, endsIn: 1800),
        ]
        #expect(MeetingSchedule.next(meetings, now: now)?.id == "workshop")
    }

    @Test func imminentWindowWithoutLeadTime() {
        #expect(!MeetingSchedule.isImminent(meeting("m", startsIn: 1, endsIn: 3600), now: now, leadSeconds: 0))
        #expect(MeetingSchedule.isImminent(meeting("m", startsIn: 0, endsIn: 3600), now: now, leadSeconds: 0))
        #expect(MeetingSchedule.isImminent(meeting("m", startsIn: -59, endsIn: 3600), now: now, leadSeconds: 0))
        #expect(!MeetingSchedule.isImminent(meeting("m", startsIn: -60, endsIn: 3600), now: now, leadSeconds: 0))
    }

    @Test func imminentWindowWithFiveMinutesLeadTime() {
        #expect(!MeetingSchedule.isImminent(meeting("m", startsIn: 301, endsIn: 3600), now: now, leadSeconds: 300))
        #expect(MeetingSchedule.isImminent(meeting("m", startsIn: 300, endsIn: 3600), now: now, leadSeconds: 300))
        #expect(MeetingSchedule.isImminent(meeting("m", startsIn: -59, endsIn: 3600), now: now, leadSeconds: 300))
        #expect(!MeetingSchedule.isImminent(meeting("m", startsIn: -60, endsIn: 3600), now: now, leadSeconds: 300))
    }

    @Test func imminentWindowWithSecondsLeadTime() {
        #expect(!MeetingSchedule.isImminent(meeting("m", startsIn: 16, endsIn: 3600), now: now, leadSeconds: 15))
        #expect(MeetingSchedule.isImminent(meeting("m", startsIn: 15, endsIn: 3600), now: now, leadSeconds: 15))
    }

    @Test func nextReminderDateIsTheEarliestUpcomingLeadTime() {
        let meetings = [
            meeting("reminded", startsIn: 20, endsIn: 3600),
            meeting("due", startsIn: 10, endsIn: 3600),
            meeting("later", startsIn: 600, endsIn: 3600),
            meeting("soon", startsIn: 120, endsIn: 3600),
        ]
        let date = MeetingSchedule.nextReminderDate(meetings, now: now, leadSeconds: 15, remindedIDs: ["reminded"])
        #expect(date == now.addingTimeInterval(105))
        #expect(MeetingSchedule.nextReminderDate([], now: now, leadSeconds: 15, remindedIDs: []) == nil)
    }

    @Test func remindsAllMeetingsStartingAtTheSameTime() {
        let meetings = [
            meeting("a", startsIn: 60, endsIn: 3600),
            meeting("b", startsIn: 60, endsIn: 1800),
            meeting("later", startsIn: 3600, endsIn: 7200),
        ]
        let due = MeetingSchedule.dueReminders(meetings, now: now, leadSeconds: 60, remindedIDs: [])
        #expect(due.map(\.id) == ["a", "b"])
    }

    @Test func dueRemindersAreInStartOrder() {
        let meetings = [
            meeting("second", startsIn: 240, endsIn: 3600),
            meeting("first", startsIn: 120, endsIn: 3600),
        ]
        let due = MeetingSchedule.dueReminders(meetings, now: now, leadSeconds: 300, remindedIDs: [])
        #expect(due.map(\.id) == ["first", "second"])
    }

    @Test func skipsAlreadyRemindedMeetings() {
        let meetings = [
            meeting("a", startsIn: 60, endsIn: 3600),
            meeting("b", startsIn: 60, endsIn: 1800),
        ]
        #expect(MeetingSchedule.dueReminders(meetings, now: now, leadSeconds: 60, remindedIDs: ["a"]).map(\.id) == ["b"])
        #expect(MeetingSchedule.dueReminders(meetings, now: now, leadSeconds: 60, remindedIDs: ["a", "b"]).isEmpty)
    }

    @Test func queuedReminderIsDroppedWhenNoLongerScheduled() {
        let queued = meeting("moved", startsIn: 180, endsIn: 1800)
        let other = meeting("other", startsIn: 180, endsIn: 1800)
        #expect(MeetingSchedule.stillDue(queued, in: [other], now: now) == nil)
        #expect(MeetingSchedule.stillDue(queued, in: [], now: now) == nil)
    }

    @Test func queuedReminderUsesCurrentCalendarData() {
        let queued = meeting("m", startsIn: 180, endsIn: 1800)
        let shortened = meeting("m", startsIn: 180, endsIn: 900)
        #expect(MeetingSchedule.stillDue(queued, in: [shortened], now: now) == shortened)
    }

    @Test func queuedReminderIsDroppedOnceEnded() {
        let ended = meeting("m", startsIn: -1800, endsIn: 0)
        #expect(MeetingSchedule.stillDue(ended, in: [ended], now: now) == nil)
    }

    @Test func queuedSampleReminderNeedsNoCalendarEntry() {
        let sample = Meeting.sample(now: now)
        #expect(MeetingSchedule.stillDue(sample, in: [], now: now) == sample)
    }

    @Test func alertsFireWithinSixtySecondsAfterFireDate() {
        let notYet = meeting("notYet", startsIn: 901, endsIn: 3600, alarmOffsets: [900])
        let exact = meeting("exact", startsIn: 900, endsIn: 3600, alarmOffsets: [900])
        let late = meeting("late", startsIn: 841, endsIn: 3600, alarmOffsets: [900])
        let tooLate = meeting("tooLate", startsIn: 840, endsIn: 3600, alarmOffsets: [900])
        let due = MeetingSchedule.dueAlerts([notYet, exact, late, tooLate], now: now, alertedKeys: [])
        #expect(due.map(\.meeting.id) == ["exact", "late"])
        #expect(due.map(\.offset) == [900, 900])
    }

    @Test func alertsCarryOneKeyPerMeetingAndOffset() {
        let both = meeting("m", startsIn: 300, endsIn: 3600, alarmOffsets: [300, 900, 300])
        let due = MeetingSchedule.dueAlerts([both], now: now, alertedKeys: [])
        #expect(due.map(\.key) == [MeetingSchedule.alertKey(for: both, offset: 300)])
        #expect(due.first?.key == "m-300.0")
    }

    @Test func skipsAlreadyAlertedKeys() {
        let a = meeting("a", startsIn: 300, endsIn: 3600, alarmOffsets: [300])
        let b = meeting("b", startsIn: 0, endsIn: 3600, alarmOffsets: [0])
        let alerted: Set = [MeetingSchedule.alertKey(for: a, offset: 300)]
        #expect(MeetingSchedule.dueAlerts([a, b], now: now, alertedKeys: alerted).map(\.meeting.id) == ["b"])
    }
}
