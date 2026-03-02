# Dump — AI Asset Vault

A cross-platform (Android, iOS, Web) offline-first Flutter application for high-fidelity archival of AI generation workflows.

## Architecture

### Triple-Lock Persistence
- **Tier 1 (Local):** Isar NoSQL database with WAL — fully offline functional
- **Tier 2 (Cloud):** Google Drive App Data Folder mirroring via `googleapis`
- **Tier 3 (Ledger):** Automated Gmail audit trail via `mailer` (SMTP)

### 5-Fold Navigation
1. **Intake** — Rapid single-action data dumping screen
2. **Vault** — Searchable lazy-loading grid of all entries
3. **Nexus** — Cloud sync health dashboard
4. **Lab** — AI model preset management
5. **Identity** — OAuth2 user profile & sign-out

## Tech Stack
- **Flutter** + Material 3
- **Riverpod** (state management)
- **Isar** (local NoSQL database)
- **Firebase Auth** (Google + Apple Sign-In)
- **go_router** (navigation)
- **googleapis** (Google Drive sync)
- **mailer** (Gmail Ledger SMTP)

## Setup

1. Install Flutter SDK (>=3.0.0)
2. Configure Firebase:
   - Create a Firebase project
   - Enable Google Sign-In and Apple Sign-In in Firebase Auth
   - Download `google-services.json` (Android) and `GoogleService-Info.plist` (iOS)
   - Place them in `android/app/` and `ios/Runner/` respectively
3. Run code generation:
   ```bash
   flutter pub get
   flutter pub run build_runner build --delete-conflicting-outputs
   ```
4. Run the app:
   ```bash
   flutter run
   ```

## Android Configuration
- `minSdkVersion`: 21
- `targetSdkVersion`: 34

## iOS Configuration
- Minimum iOS version: 12.0
- Add `NSPhotoLibraryUsageDescription` to `Info.plist`

## Cloud Sync Configuration (Nexus)
The Nexus sync stubs in `lib/features/nexus/domain/sync_notifier.dart` require:
- Google Drive API credentials (OAuth2 client ID)
- SMTP credentials for Gmail Ledger (App Password recommended)

These should be stored using `flutter_secure_storage` and configured in the Identity/Lab screens.
