# Feynman AI Backend

This service exposes the grounded note-generation endpoint used by the Flutter
app. The closed-test Android build should point to this API only when the
backend is backed by a real generation provider and returns transcript-grounded
results.

## Local run

```bash
cd backend
python -m venv .venv
. .venv/bin/activate
pip install -r requirements.txt
uvicorn app.main:app --reload --port 8080
```

Windows PowerShell:

```powershell
cd backend
python -m venv .venv
.venv\Scripts\Activate.ps1
pip install -r requirements.txt
uvicorn app.main:app --reload --port 8080
```

## Contract checks

```bash
cd backend
pip install -r requirements-dev.txt
pytest
```

Health check:

```bash
curl http://127.0.0.1:8080/healthz
```

Generation endpoint:

```bash
curl -X POST http://127.0.0.1:8080/v1/generate/note \
  -H "content-type: application/json" \
  -d @sample-request.json
```

## Flutter integration

Run the app with:

```powershell
$env:FEYNMAN_REMOTE_GENERATION_ENDPOINT="http://10.0.2.2:8080/v1/generate/note"
C:\Users\baran\OneDrive\Desktop\flutter-stable\bin\flutter.bat run -d emulator-5554
```

For Cloud Run, point the same variable to the deployed HTTPS endpoint.

## Closed-test contract

- `/healthz` must return `{"status":"ok"}`.
- `/v1/generate/note` must return grounded content for valid transcript/chunk
  payloads.
- Metadata-only payloads are rejected with `422`; this prevents empty PDF or
  missing-transcript YouTube requests from silently generating placeholder
  notes.
