import SwiftUI
import Combine
import PomodoroCore
import UserNotifications

struct ContentView: View {
    @ObservedObject var engine: PomodoroEngine
    @State private var workMinutes = 25
    @State private var shortMinutes = 5
    @State private var longMinutes = 15
    @State private var soundEnabled = true
    @State private var lastPhase: PomodoroPhase?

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

            DisclosureGroup("Réglages") {
                VStack(spacing: 8) {
                    Stepper("Focus : \(workMinutes) min", value: $workMinutes, in: 1...120)
                    Stepper("Pause : \(shortMinutes) min", value: $shortMinutes, in: 1...60)
                    Stepper("Longue pause : \(longMinutes) min", value: $longMinutes, in: 1...60)
                    Toggle("Son", isOn: $soundEnabled)
                    Button("Appliquer") {
                        engine.applyDurations(workMinutes: workMinutes, shortMinutes: shortMinutes, longMinutes: longMinutes)
                    }
                }
                .padding(.top, 8)
            }
        }
        .padding()
        .frame(width: 360)
        .onAppear {
            lastPhase = engine.phase
        }
        .onChange(of: engine.phase) { phase in
            guard phase != lastPhase else { return }
            lastPhase = phase
            if soundEnabled {
                NSSound.beep()
            }
            sendNotification(title: phase.label, body: phase == .work ? "C'est parti !" : "Prends une pause.")
        }
    }

    private func timeString(_ seconds: TimeInterval) -> String {
        let s = Int(seconds)
        return String(format: "%02d:%02d", s / 60, s % 60)
    }

    private func requestNotificationPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { _, _ in }
    }

    private func sendNotification(title: String, body: String) {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        let request = UNNotificationRequest(
            identifier: UUID().uuidString,
            content: content,
            trigger: nil
        )
        UNUserNotificationCenter.current().add(request)
    }
}
