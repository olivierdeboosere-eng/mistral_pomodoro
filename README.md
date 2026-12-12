# mistral_pomodoro

Application Pomodoro pour macOS.

## Version navigateur (fichier unique)

Ouvrir `index.html` dans Safari/Chrome : aucune installation requise.
Cycles 25/5/15 min, son, notifications, réglages persistés.

Tests : `node test-engine.mjs`

## Version native macOS (Apple Silicon)

Package SwiftPM (SwiftUI, macOS 13+). Depuis ce dépôt sur un Mac Apple Silicon :

```sh
swift test                 # tests du moteur (PomodoroCoreTests)
swift run                  # lance l'application
swift build -c release     # binaire release dans .build/release/Pomodoro
```

Ou ouvrir le package dans Xcode (File > Open...) puis Run.

Structure :

- `Sources/PomodoroCore` : moteur de minuterie (testable, horloge injectable)
- `Sources/PomodoroApp` : interface SwiftUI (anneau de progression, réglages, notifications)
- `Tests/PomodoroCoreTests` : tests XCTest du moteur
