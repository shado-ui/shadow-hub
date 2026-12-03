# Shadow Hub

A Flutter application for hybrid online and offline AI chat workflows.

## Overview

Shadow Hub is a cross-platform client built with Flutter. Its dependency stack includes HTTP networking, local persistence, connectivity awareness, Markdown rendering, file and image selection, PDF handling, and sharing integrations.

## Technology

- **Framework:** Flutter / Dart
- **Networking:** Dio and HTTP
- **Local data:** SQLite and shared preferences
- **Connectivity:** connectivity_plus
- **Content:** flutter_markdown, PDF and archive tooling
- **Device integrations:** file and image pickers, share_plus, url_launcher

## Requirements

- Flutter SDK compatible with the constraints in `pubspec.yaml`
- Dart SDK
- Platform-specific toolchains for the target platform

## Getting started

```bash
git clone https://github.com/shado-ui/shadow-hub.git
cd shadow-hub
flutter pub get
```

Create a local `.env` file based on `.env.example` and add only the API credentials required for the providers you configure. The project includes `.env` as a Flutter asset, so ensure the local file exists before building.

```bash
flutter run
```

## Validation

```bash
flutter analyze
flutter test
```

## Security

- Never commit real API keys, tokens, passwords, or production configuration.
- Keep `.env` local; use placeholders in `.env.example`.
- Treat provider credentials embedded in a distributed client as recoverable by users. Use a trusted backend when a secret must remain confidential.
- Review permissions and file-handling behavior before distributing builds.

## Project status

Refer to the application source for the current feature set and supported platforms. This README documents the repository's setup and dependency architecture without claiming unverified capabilities.

## License

No license file was identified during this documentation update. Unless a license is added, standard copyright applies and reuse is not automatically permitted.
