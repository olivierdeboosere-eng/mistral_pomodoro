import SwiftUI
import PomodoroCore

@main
struct PomodoroApp: App {
    @StateObject private var engine = PomodoroEngine()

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
    }
}
