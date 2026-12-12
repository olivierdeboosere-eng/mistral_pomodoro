import SwiftUI
import AppKit
import UserNotifications
import PomodoroCore

@main
struct PomodoroApp: App {
    @StateObject private var engine: PomodoroEngine

    init() {
        let engine = PomodoroEngine()
        _engine = StateObject(wrappedValue: engine)
        engine.onPhaseChange = { phase in
            if engine.soundEnabled {
                NSSound.beep()
            }
            let content = UNMutableNotificationContent()
            content.title = phase.label
            content.body = phase == .work ? "C'est parti !" : "Prends une pause."
            UNUserNotificationCenter.current().add(
                UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: nil)
            )
        }
    }

    var body: some Scene {
        WindowGroup {
            ContentView(engine: engine)
        }
        .windowResizability(.contentSize)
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
