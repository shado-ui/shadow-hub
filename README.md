# AI Hub — Flutter App

Hybrid online/offline AI chat app for Android & iOS.

## Project Structure

```
lib/
├── main.dart                  # App entry
├── theme/
│   └── app_theme.dart         # Colors, fonts, theme
├── models/
│   └── chat_message.dart      # Message & mode models
├── services/
│   ├── connectivity_service.dart   # Internet check
│   ├── online_ai_service.dart      # Gemini API (Step 2)
│   ├── offline_ai_service.dart     # llama.cpp stub (Step 3)
│   ├── ai_router.dart              # Auto-switching brain
│   └── storage_service.dart        # Local chat history
├── screens/
│   └── chat_screen.dart       # Main screen
└── widgets/
    ├── message_bubble.dart    # Chat bubble
    ├── mode_selector.dart     # Auto/Online/Offline chips
    ├── status_bar.dart        # Connection status
    ├── chat_input.dart        # Text input + send
    └── typing_indicator.dart  # Animated dots
```

## Setup

### 1. Install Flutter
https://flutter.dev/docs/get-started/install

### 2. Install dependencies
```bash
cd ai_hub
flutter pub get
```

### 3. Add your Gemini API key
- Get a free key: https://aistudio.google.com/
- Open `lib/services/online_ai_service.dart`
- Replace `YOUR_GEMINI_API_KEY` with your actual key

### 4. Run the app
```bash
# Android
flutter run

# iOS (Mac only)
flutter run -d ios
```

## Steps Roadmap
- [x] Step 1 — Flutter Chat UI (done)
- [ ] Step 2 — Gemini API (add your API key, it's wired up)
- [ ] Step 3 — llama.cpp offline model integration
- [ ] Step 4 — Routing logic polish
- [ ] Step 5 — Model downloader + agents

## Notes
- Offline mode currently returns a stub. Step 3 will wire up llama.cpp.
- Long-press any message to copy it.
- Star icon on AI responses saves to favorites.
- Chat history is saved locally and persists between sessions.
