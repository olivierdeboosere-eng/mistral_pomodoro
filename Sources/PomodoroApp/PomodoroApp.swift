import SwiftUI
import AppKit
import PomodoroCore

@main
struct PomodoroApp: App {
    @StateObject private var engine: PomodoroEngine

    init() {
        let engine = PomodoroEngine.loadSaved()
        _engine = StateObject(wrappedValue: engine)
        engine.onPhaseChange = { phase in
            if engine.soundEnabled {
                NSSound.beep()
            }
            AppNotifications.send(
                title: phase.label,
                body: phase == .work ? "C'est parti !" : "Prends une pause."
            )
        }
    }

    var body: some Scene {
        WindowGroup(id: "main") {
            ContentView(engine: engine)
        }
        .windowResizability(.contentMinSize)
        .defaultSize(width: 380, height: 600)
        .commands {
            CommandMenu("Minuteur") {
                Button("Démarrer / Pause") {
                    engine.toggle()
                }
                .keyboardShortcut(.space)
                Button("Réinitialiser") {
                    engine.reset()
                }
                Button("Passer") {
                    engine.skip()
                }
            }
        }

        MenuBarExtra("Pomodoro", systemImage: "timer") {
            MenuBarContent(engine: engine)
        }
    }
}
