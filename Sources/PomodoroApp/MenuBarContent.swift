import SwiftUI
import AppKit
import PomodoroCore

struct MenuBarContent: View {
    @ObservedObject var engine: PomodoroEngine

    private var progress: Double {
        guard engine.totalDuration > 0 else { return 0 }
        return engine.remaining / engine.totalDuration
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(engine.phase.label)
                    .bold()
                    .foregroundStyle(engine.phase == .work ? .orange : .green)
                Spacer()
                Text(timeString(engine.remaining))
                    .font(.system(.body, design: .monospaced))
            }
            ProgressView(value: progress)
                .progressViewStyle(.linear)
            Text("Cycles : \(engine.completedWorkSessions)")
                .font(.caption)
                .foregroundStyle(.secondary)

            Divider()

            Button(engine.isRunning ? "Pause" : (engine.remaining < engine.totalDuration ? "Reprendre" : "Démarrer")) {
                engine.toggle()
            }
            .keyboardShortcut(.space)
            Button("Réinitialiser") { engine.reset() }
            Button("Passer") { engine.skip() }
            Toggle("Son", isOn: $engine.soundEnabled)

            Divider()

            Button("Réglages…") {
                NSApp.windows.first?.makeKeyAndOrderFront(nil)
                NSApp.activate(ignoringOtherApps: true)
            }
            Button("Ouvrir la fenêtre") {
                NSApp.windows.first?.makeKeyAndOrderFront(nil)
                NSApp.activate(ignoringOtherApps: true)
            }
            Button("Quitter") {
                NSApp.terminate(nil)
            }
        }
        .padding(10)
        .frame(width: 240)
    }

    private func timeString(_ seconds: TimeInterval) -> String {
        let s = Int(seconds)
        return String(format: "%02d:%02d", s / 60, s % 60)
    }
}
