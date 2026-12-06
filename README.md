# RTB CHESS

**Tagline:** *Think Strategically. Play Brilliantly.*

A premium, 100% offline Android chess application built with **Flutter**, **Dart**, **Stockfish (UCI)**, and **SQLite**.

---

## Features

1. **Two Dedicated Game Modes**
   - **Pass N Play:** Local two-player mode on a single device with custom player names, optional chess timers (5, 10, 15, 30 min), auto-rotate board option, undo, and restart.
   - **Play Against Computer:** Powered by the native **Stockfish** chess engine via the UCI protocol with three distinct difficulty levels:
     - **Easy** (Skill Level 2, Depth 3)
     - **Medium** (Skill Level 10, Depth 8)
     - **Hard** (Skill Level 20, Depth 15)
2. **Complete Standard Chess Rules**
   - Full validation for legal moves, check, checkmate, stalemate, castling (kingside & queenside), en passant, pawn promotion, threefold repetition, fifty-move rule, and insufficient material.
3. **Premium UI/UX & Customization**
   - Deep Navy, Matte Black, Metallic Gold, and Ivory luxury palette.
   - Four selectable board themes: *Classic Wooden*, *Royal Marble*, *Obsidian & Gold*, and *Tournament Green*.
   - Move history ribbon, captured piece tracking, and file/rank coordinates.
4. **Offline SQLite Persistence**
   - Automatically saves match records, PGN move history, game duration, player statistics, and user preferences locally on device.

---

## Project Structure

```text
rtb_chess/
├── android/
│   └── app/
│       └── build.gradle
├── assets/
│   ├── fonts/
│   ├── images/
│   ├── logos/
│   │   └── rtb_chess_logo.svg
│   ├── pieces/
│   └── sounds/
├── lib/
│   ├── main.dart
│   ├── app/
│   │   └── theme.dart
│   ├── core/
│   │   ├── constants/
│   │   │   ├── board_themes.dart
│   │   │   └── difficulty_config.dart
│   │   └── widgets/
│   │       └── rtb_logo.dart
│   ├── database/
│   │   ├── database_helper.dart
│   │   └── game_record.dart
│   └── features/
│       ├── welcome/
│       │   └── welcome_screen.dart
│       ├── home/
│       │   └── home_screen.dart
│       ├── game/
│       │   ├── controllers/
│       │   │   └── game_controller.dart
│       │   ├── engine/
│       │   │   └── stockfish_service.dart
│       │   ├── screens/
│       │   │   └── game_screen.dart
│       │   └── widgets/
│       │       └── chess_board_widget.dart
│       ├── history/
│       │   └── history_screen.dart
│       └── settings/
│           └── settings_screen.dart
├── pubspec.yaml
└── README.md
```

---

## Setup & Installation Instructions

### Prerequisites
- Flutter SDK (`>=3.2.0`)
- Android SDK (`minSdkVersion 21`, `targetSdkVersion 34`)
- Java JDK 17

### Step 1: Initialize Platform Folders
If running from this extracted source archive, generate the standard Android runner files inside the project root:
```bash
flutter create . --platforms=android
```

### Step 2: Install Dependencies
```bash
flutter pub get
```

### Step 3: Verify `android/app/build.gradle`
Ensure `minSdk` is set to at least `21` (required for the native Stockfish NDK library and SQLite):
```groovy
defaultConfig {
    applicationId "com.rtb.chess"
    minSdk = 21
    targetSdk = 34
    versionCode 1
    versionName "1.0.0"
}
```

### Step 4: Run or Build Release APK
To test on a connected Android device or emulator:
```bash
flutter run
```

To build the standalone release APK for sharing and installation:
```bash
flutter build apk --release
```
The compiled APK will be generated at:
`build/app/outputs/flutter-apk/app-release.apk`

---

## Licensing & Attribution
- **RTB Chess** original branding, UI architecture, and application logic.
- **Stockfish** chess engine integrated under the GNU General Public License v3.0 (GPLv3).
