# mistral_pomodoro

Application Pomodoro pour macOS.

## Version navigateur (fichier unique)

Ouvrir `index.html` dans Safari/Chrome : aucune installation requise.
Cycles 25/5/15 min, son, notifications, réglages persistés.

Tests : `node test-engine.mjs`

## Version native macOS (Apple Silicon)

Package SwiftPM (SwiftUI, macOS 14+). Depuis ce dépôt sur un Mac Apple Silicon :

```sh
swift test                 # tests du moteur (PomodoroCoreTests)
swift run                  # lance l'application (sans bundle .app : les notifications sont ignorées)
./scripts/build-app.sh     # crée Pomodoro.app (vraie app macOS, icône + notifications actives)
open Pomodoro.app          # lance l'app depuis le Finder
```

Ou ouvrir le package dans Xcode (File > Open...) puis Run.

> `UNUserNotificationCenter` exige un bundle `.app` : lancer via `swift run` (binaire nu)
> ne plante plus (garde-fou en place) mais les notifications ne sont envoyées qu'avec `Pomodoro.app`.

Structure :

- `Sources/PomodoroCore` : moteur de minuterie (testable, horloge injectable)
- `Sources/PomodoroApp` : interface SwiftUI (anneau, bouton « Valider les réglages », MenuBarExtra, notifications)
- `assets/AppIcon.iconset` : icône tomate, intégrée à `Pomodoro.app` via `iconutil`
- `Tests/PomodoroCoreTests` : tests XCTest du moteur
