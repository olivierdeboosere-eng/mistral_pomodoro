import Foundation
import Combine

public enum PomodoroPhase: String, Equatable, CaseIterable {
    case work, shortBreak, longBreak

    public var label: String {
        switch self {
        case .work: return "Focus"
        case .shortBreak: return "Pause courte"
        case .longBreak: return "Pause longue"
        }
    }
}

public final class PomodoroEngine: ObservableObject {
    @Published public private(set) var phase: PomodoroPhase = .work
    @Published public private(set) var remaining: TimeInterval = 0
    @Published public private(set) var isRunning = false
    @Published public private(set) var completedWorkSessions = 0
    @Published public var soundEnabled = true {
        didSet {
            UserDefaults.standard.set(soundEnabled, forKey: DefaultsKeys.soundEnabled)
        }
    }

    private enum DefaultsKeys {
        static let workMinutes = "pomodoro.workMinutes"
        static let shortMinutes = "pomodoro.shortMinutes"
        static let longMinutes = "pomodoro.longMinutes"
        static let soundEnabled = "pomodoro.soundEnabled"
    }

    public var onPhaseChange: ((PomodoroPhase) -> Void)?

    public var workDuration: TimeInterval
    public var shortBreakDuration: TimeInterval
    public var longBreakDuration: TimeInterval
    public let longBreakEvery: Int

    private let now: () -> Date
    private var endDate: Date?
    private var timer: Timer?

    public var totalDuration: TimeInterval {
        switch phase {
        case .work: return workDuration
        case .shortBreak: return shortBreakDuration
        case .longBreak: return longBreakDuration
        }
    }

    public init(
        work: TimeInterval = 25 * 60,
        short shortBreak: TimeInterval = 5 * 60,
        long longBreak: TimeInterval = 15 * 60,
        longEvery: Int = 4,
        now: @escaping () -> Date = Date.init
    ) {
        self.workDuration = work
        self.shortBreakDuration = shortBreak
        self.longBreakDuration = longBreak
        self.longBreakEvery = longEvery
        self.now = now
        self.remaining = work
    }

    public func start() {
        guard !isRunning else { return }
        isRunning = true
        endDate = now().addingTimeInterval(remaining)
        timer = Timer.scheduledTimer(withTimeInterval: 0.25, repeats: true) { [weak self] _ in
            self?.tick()
        }
    }

    public func pause() {
        guard isRunning else { return }
        if let endDate {
            remaining = max(0, endDate.timeIntervalSince(now()))
        }
        stopTimer()
        isRunning = false
    }

    public func toggle() {
        isRunning ? pause() : start()
    }

    public func reset() {
        stopTimer()
        isRunning = false
        remaining = totalDuration
    }

    public func skip() {
        if phase == .work {
            completedWorkSessions += 1
        }
        advance()
        stopTimer()
        isRunning = false
    }

    public func tick() {
        guard isRunning, let endDate else { return }
        remaining = max(0, endDate.timeIntervalSince(now()))
        if remaining <= 0 {
            if phase == .work {
                completedWorkSessions += 1
            }
            advance()
            self.endDate = now().addingTimeInterval(remaining)
        }
    }

    public func applyDurations(workMinutes: Int, shortMinutes: Int, longMinutes: Int) {
        workDuration = TimeInterval(max(1, workMinutes) * 60)
        shortBreakDuration = TimeInterval(max(1, shortMinutes) * 60)
        longBreakDuration = TimeInterval(max(1, longMinutes) * 60)
        let defaults = UserDefaults.standard
        defaults.set(workMinutes, forKey: DefaultsKeys.workMinutes)
        defaults.set(shortMinutes, forKey: DefaultsKeys.shortMinutes)
        defaults.set(longMinutes, forKey: DefaultsKeys.longMinutes)
        reset()
    }

    public static func loadSaved(now: @escaping () -> Date = Date.init) -> PomodoroEngine {
        let defaults = UserDefaults.standard
        let work = (defaults.object(forKey: DefaultsKeys.workMinutes) as? Int) ?? 25
        let short = (defaults.object(forKey: DefaultsKeys.shortMinutes) as? Int) ?? 5
        let long = (defaults.object(forKey: DefaultsKeys.longMinutes) as? Int) ?? 15
        let engine = PomodoroEngine(
            work: TimeInterval(work * 60),
            short: TimeInterval(short * 60),
            long: TimeInterval(long * 60),
            now: now
        )
        if let sound = defaults.object(forKey: DefaultsKeys.soundEnabled) as? Bool {
            engine.soundEnabled = sound
        }
        return engine
    }

    private func advance() {
        let previous = phase
        switch phase {
        case .work:
            phase = (completedWorkSessions % longBreakEvery == 0) ? .longBreak : .shortBreak
        case .shortBreak, .longBreak:
            phase = .work
        }
        remaining = totalDuration
        if phase != previous {
            onPhaseChange?(phase)
        }
    }

    private func stopTimer() {
        timer?.invalidate()
        timer = nil
        endDate = nil
    }
}
