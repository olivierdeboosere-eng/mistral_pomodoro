import SwiftUI
import AppKit
import PomodoroCore

struct ContentView: View {
    @ObservedObject var engine: PomodoroEngine
    @State private var workMinutes: Int
    @State private var shortMinutes: Int
    @State private var longMinutes: Int
    @State private var settingsExpanded = false

    init(engine: PomodoroEngine) {
        self.engine = engine
        _workMinutes = State(initialValue: Int(engine.workDuration / 60))
        _shortMinutes = State(initialValue: Int(engine.shortBreakDuration / 60))
        _longMinutes = State(initialValue: Int(engine.longBreakDuration / 60))
    }

    private var progress: CGFloat {
        guard engine.totalDuration > 0 else { return 0 }
        return CGFloat(engine.remaining / engine.totalDuration)
    }

    private var accent: Color {
        engine.phase == .work ? .orange : .green
    }

    var body: some View {
        VStack(spacing: 16) {
            Text(engine.phase.label)
                .font(.title2.bold())
                .foregroundStyle(accent)

            ZStack {
                Circle()
                    .stroke(Color.secondary.opacity(0.2), lineWidth: 12)
                Circle()
                    .trim(from: 0, to: progress)
                    .stroke(accent, style: StrokeStyle(lineWidth: 12, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                    .animation(.linear(duration: 0.25), value: progress)
                Text(timeString(engine.remaining))
                    .font(.system(size: 48, weight: .light, design: .monospaced))
            }
            .frame(width: 220, height: 220)

            HStack(spacing: 6) {
                ForEach(0..<engine.longBreakEvery, id: \.self) { i in
                    Circle()
                        .fill(i < engine.completedWorkSessions % engine.longBreakEvery ? Color.green : Color.secondary.opacity(0.4))
                        .frame(width: 8, height: 8)
                }
            }
            Text("Cycles : \(engine.completedWorkSessions)")
                .font(.caption)
                .foregroundStyle(.secondary)

            HStack(spacing: 12) {
                Button(engine.isRunning ? "Pause" : (engine.remaining < engine.totalDuration ? "Reprendre" : "Démarrer")) {
                    requestNotificationPermission()
                    engine.toggle()
                }
                .buttonStyle(.borderedProminent)
                Button("Réinitialiser") { engine.reset() }
                Button("Passer") { engine.skip() }
            }

            DisclosureGroup("Réglages", isExpanded: $settingsExpanded) {
                VStack(spacing: 8) {
                    Stepper("Focus : \(workMinutes) min", value: $workMinutes, in: 1...120)
                    Stepper("Pause : \(shortMinutes) min", value: $shortMinutes, in: 1...60)
                    Stepper("Longue pause : \(longMinutes) min", value: $longMinutes, in: 1...60)
                    Toggle("Son", isOn: $engine.soundEnabled)
                    Button("Valider les réglages") {
                        engine.applyDurations(workMinutes: workMinutes, shortMinutes: shortMinutes, longMinutes: longMinutes)
                    }
                    .buttonStyle(.borderedProminent)
                    .frame(maxWidth: .infinity)
                }
                .padding(.top, 8)
            }
        }
        .padding()
        .frame(minWidth: 340)
        .onAppear { resizeWindowToFit() }
        .onChange(of: settingsExpanded) { _ in
            DispatchQueue.main.async { resizeWindowToFit() }
        }
    }

    private func resizeWindowToFit() {
        guard let window = NSApp.windows.first(where: { $0.contentView != nil }),
              let content = window.contentView else { return }
        let size = content.fittingSize
        guard size.width > 0, size.height > 0 else { return }
        window.setContentSize(size)
    }

    private func timeString(_ seconds: TimeInterval) -> String {
        let s = Int(seconds)
        return String(format: "%02d:%02d", s / 60, s % 60)
    }

    private func requestNotificationPermission() {
        AppNotifications.requestAuthorization()
    }
}
