# Bita — Mentalismo AI Assistant

Mobile app for mentalism shows with a vocal scenic assistant.

## Setup

### 1. API Key (Required for AI improvisation)
Set your Anthropic API key at runtime via the Home screen banner,  
or inject at build time:
```
flutter run --dart-define=ANTHROPIC_KEY=sk-ant-api03-...
```
Without a key, Bita uses 8 pre-written theatrical fallback responses for improvisation — perfect for offline shows.

### 2. Run
```bash
flutter pub get
flutter run
```

### 3. Android Permissions
Ensure `android/app/src/main/AndroidManifest.xml` includes:
```xml
<uses-permission android:name="android.permission.RECORD_AUDIO"/>
<uses-permission android:name="android.permission.INTERNET"/>
```

## Architecture

| Layer | File | Role |
|---|---|---|
| Activation | `detection_service.dart` | Checks for Bita invocation in transcript |
| Classifier | `detection_service.dart` | Routes to exact revelation or AI improv |
| Revelation | `model/model.dart` (Routine) | Deterministic exact responses |
| Character | `anthropic_service.dart` | AI improvisation with persona prompt |
| Output | `tts_service.dart` | Text-to-speech with persona settings |
| Storage | `storage_service.dart` | JSON persistence + export/import |

## Screens

- **Home** — Dashboard, session control, API key setup
- **Script** — Routine CRUD with triggers and exact responses
- **Rehearsal** — Voice testing, confidence threshold, export/import
- **Scene** — Full performance mode, continuous listening
- **Character** — Persona name, tone, invocation word, TTS voice

## Changes vs original

- Fixed `Start Performance` button (was commented out)
- Fixed session timer (now powered by `Timer.periodic` in `AppState`)
- Fixed `performance_screen.dart` null safety double-`!` crash
- Fixed `persona_screen.dart` controller re-initialization on every rebuild
- Added runtime API key setup (no re-build required)
- Added 8-second HTTP timeout + offline fallback pool (8 theatrical lines)
- Added configurable confidence threshold slider in Rehearsal
- Added Export/Import routines as JSON (clipboard sharing)
- Added STT error recovery and microphone permission error banner
- Added TTS Spanish/English language auto-detection fallback
- Full error handling on all storage operations
- All 3 locales (en/es/ur) include new `warningNoApiKey` string
