from __future__ import annotations

from fastapi import FastAPI

from app.schemas import GenerateNoteRequest, GenerateNoteResponse
from app.service import NoteGenerationService

app = FastAPI(
    title="Feynman AI Generation API",
    version="0.1.0",
)
service = NoteGenerationService()


@app.get("/healthz")
def healthz() -> dict[str, str]:
    return {"status": "ok"}


@app.post("/v1/generate/note", response_model=GenerateNoteResponse)
def generate_note(payload: GenerateNoteRequest) -> GenerateNoteResponse:
    return service.generate(payload)
