import XCTest
@testable import PomodoroCore

final class PomodoroEngineTests: XCTestCase {
    var now: Date!
    var engine: PomodoroEngine!

    override func setUp() {
        super.setUp()
        now = Date(timeIntervalSince1970: 1_000_000)
        engine = PomodoroEngine(
            work: 1500,
            short: 300,
            long: 900,
            longEvery: 4,
            now: { [weak self] in self!.now }
        )
    }

    override func tearDown() {
        engine.pause()
        engine = nil
        now = nil
        super.tearDown()
    }

    private func advance(_ seconds: TimeInterval) {
        now = now.addingTimeInterval(seconds)
        engine.tick()
    }

    func testInitialState() {
        XCTAssertEqual(engine.phase, .work)
        XCTAssertEqual(engine.remaining, 1500)
        XCTAssertFalse(engine.isRunning)
    }

    func testTickDecreasesRemainingWhileRunning() {
        engine.start()
        advance(60)
        XCTAssertEqual(engine.remaining, 1440)
        XCTAssertTrue(engine.isRunning)
    }

    func testPauseFreezesRemaining() {
        engine.start()
        advance(60)
        engine.pause()
        XCTAssertEqual(engine.remaining, 1440)
        XCTAssertFalse(engine.isRunning)
        advance(10)
        XCTAssertEqual(engine.remaining, 1440)
    }

    func testWorkCompletionGoesToShortBreak() {
        engine.start()
        advance(1500)
        XCTAssertEqual(engine.phase, .shortBreak)
        XCTAssertEqual(engine.completedWorkSessions, 1)
        XCTAssertEqual(engine.remaining, 300)
        XCTAssertTrue(engine.isRunning)
    }

    func testShortBreakCompletionGoesBackToWork() {
        engine.start()
        advance(1500)
        advance(300)
        XCTAssertEqual(engine.phase, .work)
        XCTAssertEqual(engine.remaining, 1500)
    }

    func testFourthWorkSessionTriggersLongBreak() {
        engine.start()
        advance(1500); advance(300) // 1 -> short
        advance(1500); advance(300) // 2 -> short
        advance(1500); advance(300) // 3 -> short
        XCTAssertEqual(engine.completedWorkSessions, 3)
        advance(1500) // 4 -> long
        XCTAssertEqual(engine.phase, .longBreak)
        XCTAssertEqual(engine.remaining, 900)
        XCTAssertEqual(engine.completedWorkSessions, 4)
        advance(900)
        XCTAssertEqual(engine.phase, .work)
    }

    func testSkipDuringWorkCountsSession() {
        engine.skip()
        XCTAssertEqual(engine.phase, .shortBreak)
        XCTAssertEqual(engine.completedWorkSessions, 1)
        XCTAssertFalse(engine.isRunning)
        engine.skip()
        XCTAssertEqual(engine.phase, .work)
        XCTAssertFalse(engine.isRunning)
        XCTAssertEqual(engine.remaining, 1500)
    }

    func testOnPhaseChangeFiresOnTransition() {
        var notified: [PomodoroPhase] = []
        engine.onPhaseChange = { notified.append($0) }
        engine.skip()
        XCTAssertEqual(notified, [.shortBreak])
        engine.skip()
        XCTAssertEqual(notified, [.shortBreak, .work])
    }

    func testApplyDurationsResets() {
        engine.applyDurations(workMinutes: 50, shortMinutes: 10, longMinutes: 30)
        XCTAssertEqual(engine.workDuration, 3000)
        XCTAssertEqual(engine.phase, .work)
        XCTAssertEqual(engine.remaining, 3000)
        XCTAssertFalse(engine.isRunning)
    }

    func testDurationsArePersistedAndReloaded() {
        let defaults = UserDefaults.standard
        defaults.removeObject(forKey: "pomodoro.workMinutes")
        defaults.removeObject(forKey: "pomodoro.shortMinutes")
        defaults.removeObject(forKey: "pomodoro.longMinutes")
        engine.applyDurations(workMinutes: 50, shortMinutes: 10, longMinutes: 30)
        let reloaded = PomodoroEngine.loadSaved(now: { self.now })
        XCTAssertEqual(reloaded.workDuration, 3000)
        XCTAssertEqual(reloaded.shortBreakDuration, 600)
        XCTAssertEqual(reloaded.longBreakDuration, 1800)
        XCTAssertEqual(reloaded.remaining, 3000)
        defaults.removeObject(forKey: "pomodoro.workMinutes")
        defaults.removeObject(forKey: "pomodoro.shortMinutes")
        defaults.removeObject(forKey: "pomodoro.longMinutes")
    }
}
