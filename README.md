# Feynman AI

Feynman AI is a Flutter study app prepared for an Android closed test on Google
Play. The release build is intentionally strict about the flows that are
actually enabled in the current build: live generation and public legal/account
links must be configured, while billing and optional release-only flows can be
left disabled until they are needed.

## Closed-test scope

- Android only
- Google Play closed testing track
- Live generation required for every visible create flow
- Billing is optional until live subscriptions are enabled in this build

## Release environment contract

The Android release build always validates these compile-time values:

- `FIREBASE_AI_ENABLED`
- `FEYNMAN_ACCOUNT_DELETION_URL`
- `FEYNMAN_PUBLIC_BASE_URL`
- `FEYNMAN_PLAY_STORE_PACKAGE_ID`
- `FEYNMAN_RELEASE_CHANNEL`

Then it validates only the active flow:

- If `FIREBASE_AI_ENABLED=true`: `FIREBASE_AI_MODEL`, `FIREBASE_AI_BACKEND`, `FIREBASE_AI_LOCATION`
- If `FIREBASE_AI_ENABLED=false`: `FEYNMAN_REMOTE_GENERATION_ENDPOINT`
- If live billing is enabled: `ADAPTY_PUBLIC_SDK_KEY`, `ADAPTY_PAYWALL_PLACEMENT_ID`, `ADAPTY_ACCESS_LEVEL_PREMIUM` together
- If release audio flows are enabled: `FEYNMAN_ENABLE_UPLOADED_AUDIO_FLOW`, `FEYNMAN_ENABLE_RECORDED_AUDIO_FLOW`
- If App Check is enabled: `FIREBASE_APP_CHECK_ENABLED`, `FIREBASE_APP_CHECK_ANDROID_PROVIDER`

## Android release setup

1. Create `android/key.properties` with your real release keystore details:

```properties
storePassword=...
keyPassword=...
keyAlias=...
storeFile=../app/feynman-release.jks
```

2. Register the Android package `ai.feynman.mobile` in the single Firebase
   project used for release.
3. Add release SHA fingerprints for Google Sign-In, Firebase Auth, and App
   Check.
4. Replace placeholder endpoints with owned production URLs for:
   - privacy policy
   - terms
   - support
   - account deletion
5. Configure Adapty products, placement, and premium access-level mapping only
   if live subscriptions are part of this release.
6. Copy `scripts/release.env.example` to `scripts/release.env` and fill in the
   required values for the flows you are actually shipping.
7. Build from an ASCII path outside OneDrive. The release script fails fast if
   the project still lives under a path like `OneDrive\Desktop\Yeni klasör`.
8. Re-download `android/app/google-services.json` after you add the release
   SHA-1 and SHA-256 fingerprints. The checked-in file must contain
   `oauth_client` entries for `ai.feynman.mobile`.

## Release app bundle

The release script validates signing, compile-time env values, `google-services`
coverage, App Check provider, and bundle output before it invokes Flutter.

```powershell
Copy-Item scripts\release.env.example scripts\release.env
# edit scripts\release.env with your production values first
pwsh -File scripts\build_release_appbundle.ps1
```

The script writes the signed bundle to:

```text
build/app/outputs/bundle/release/app-release.aab
```

## Local development

```powershell
flutter pub get
flutter analyze
flutter test test/unit
flutter test test/widget
```

## Backend

The backend lives in [`backend/`](./backend) and exposes:

- `GET /healthz`
- `POST /v1/generate/note`

Run it locally:

```powershell
cd backend
python -m venv .venv
.venv\Scripts\Activate.ps1
pip install -r requirements-dev.txt
pytest
uvicorn app.main:app --reload --port 8080
```

Then point Flutter to it:

```powershell
$env:FEYNMAN_REMOTE_GENERATION_ENDPOINT="http://10.0.2.2:8080/v1/generate/note"
flutter run -d emulator-5554
```

## Closed-test checklist

- Guest install opens successfully
- Google Sign-In works on the release package
- Paywall, purchase, and restore flows work with tester accounts
- Every visible create flow produces grounded output
- Library save/open, flashcards, quiz, and review flows work
- Reminder permissions and account deletion complete successfully
