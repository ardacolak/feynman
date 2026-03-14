from fastapi.testclient import TestClient

from app.main import app


client = TestClient(app)


def test_healthz_reports_ok() -> None:
    response = client.get("/healthz")

    assert response.status_code == 200
    assert response.json() == {"status": "ok"}


def test_generate_note_returns_grounded_contract() -> None:
    response = client.post(
        "/v1/generate/note",
        json={
            "schemaVersion": 1,
            "task": "note",
            "request": {
                "inputType": "youtube",
                "sourceLabel": "Sample lecture",
                "outputLanguage": "en",
                "url": "https://youtu.be/example",
                "videoId": "example",
            },
            "source": {
                "titleHint": "Energy Transfer",
                "transcript": (
                    "Energy moves through systems via heat, work, and radiation. "
                    "Understanding those pathways helps explain why materials "
                    "change temperature and state."
                ),
                "outline": [
                    "Energy can move through multiple pathways.",
                    "Heat transfer changes system temperature.",
                ],
                "metadata": {
                    "channel": "Feynman AI QA",
                },
                "citations": [
                    {
                        "label": "Transcript excerpt",
                        "snippet": "Energy moves through systems via heat.",
                    }
                ],
            },
        },
    )

    assert response.status_code == 200

    body = response.json()
    assert body["title"] == "Energy Transfer"
    assert body["transcript"].startswith("Energy moves through systems")
    assert body["summary"]
    assert body["keyPoints"]
    assert body["sourceMetadata"]["Backend source type"] == "youtube"
    assert body["sourceMetadata"]["Backend URL"] == "https://youtu.be/example"
    assert body["model"] == "feynman-backend-v1"
    assert body["pipelineVersion"] == "feynman-note-pipeline-v1"


def test_generate_note_rejects_metadata_only_payloads() -> None:
    response = client.post(
        "/v1/generate/note",
        json={
            "schemaVersion": 1,
            "task": "note",
            "request": {
                "inputType": "pdf",
                "sourceLabel": "Empty PDF",
                "outputLanguage": "en",
                "fileName": "empty.pdf",
            },
            "source": {
                "titleHint": "Empty PDF",
                "transcript": "",
                "outline": [],
                "metadata": {
                    "pages": "12",
                },
                "citations": [],
                "chunks": [],
            },
        },
    )

    assert response.status_code == 422
    assert "Source transcript or chunks are required" in response.text
