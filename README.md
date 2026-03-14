# Feynman AI

Feynman AI is a Flutter study app prepared for an Android closed test on Google
Play. The release build is intentionally strict: if live generation, billing,
or account-deletion configuration is missing, the app fails fast instead of
shipping preview behavior.

## Closed-test scope

- Android only
- Google Play closed testing track
- Live generation required for every visible create flow
- Adapty-backed premium access required for release billing

## Release environment contract

The Android release build validates these compile-time values at startup:

- `ADAPTY_PUBLIC_SDK_KEY`
- `ADAPTY_PAYWALL_PLACEMENT_ID`
- `ADAPTY_ACCESS_LEVEL_PREMIUM`
- `FIREBASE_AI_ENABLED`
- `FIREBASE_AI_MODEL`
- `FIREBASE_AI_BACKEND`
- `FIREBASE_AI_LOCATION`
- `FEYNMAN_REMOTE_GENERATION_ENDPOINT`
- `FEYNMAN_ACCOUNT_DELETION_URL`
- `FEYNMAN_PUBLIC_BASE_URL`
- `FEYNMAN_PLAY_STORE_PACKAGE_ID`
- `FEYNMAN_RELEASE_CHANNEL`
- `FEYNMAN_ENABLE_UPLOADED_AUDIO_FLOW`
- `FEYNMAN_ENABLE_RECORDED_AUDIO_FLOW`

Use either Firebase AI or a production backend for note generation. Do not
enable audio flows in release unless the corresponding transcription path is
production-ready.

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
5. Configure Adapty products, placement, and premium access-level mapping for
   the closed-test package.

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
