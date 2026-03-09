from __future__ import annotations

import re

from app.schemas import CitationPayload, GenerateNoteRequest, GenerateNoteResponse


class NoteGenerationService:
    def generate(self, payload: GenerateNoteRequest) -> GenerateNoteResponse:
        transcript = self._resolve_transcript(payload)
        title = self._resolve_title(payload, transcript)
        summary = self._build_summary(transcript)
        key_points = self._build_key_points(payload, transcript)
        citations = self._build_citations(payload, transcript)
        metadata = self._build_metadata(payload)

        return GenerateNoteResponse(
            title=title,
            summary=summary,
            keyPoints=key_points,
            transcript=transcript,
            sourceMetadata=metadata,
            citations=citations,
        )

    def _resolve_transcript(self, payload: GenerateNoteRequest) -> str:
        transcript = payload.source.transcript.strip()
        if transcript:
            return transcript

        if payload.source.chunks:
            return "\n\n".join(chunk.text.strip() for chunk in payload.source.chunks)

        return "Transcript not available."

    def _resolve_title(self, payload: GenerateNoteRequest, transcript: str) -> str:
        title_hint = payload.source.title_hint.strip()
        if title_hint:
            return title_hint

        words = self._words(transcript)
        if not words:
            return "Generated Note"
        return " ".join(word.capitalize() for word in words[:6])

    def _build_summary(self, transcript: str) -> str:
        sentences = self._sentences(transcript)
        if sentences:
            return " ".join(sentences[:2])[:320].strip()

        words = self._words(transcript)
        if not words:
            return "No summary could be generated from the source."
        return self._clip(" ".join(words), max_words=42)

    def _build_key_points(
        self,
        payload: GenerateNoteRequest,
        transcript: str,
    ) -> list[str]:
        points: list[str] = []

        for point in payload.source.outline:
            normalized = point.strip()
            if normalized and normalized not in points:
                points.append(normalized)

        for chunk in payload.source.chunks:
            snippet = chunk.text.strip()
            if snippet:
                points.append(self._clip(snippet, max_words=16))
            if len(points) >= 4:
                break

        if not points:
            for sentence in self._sentences(transcript):
                if sentence not in points:
                    points.append(self._clip(sentence, max_words=16))
                if len(points) >= 4:
                    break

        return points[:4]

    def _build_citations(
        self,
        payload: GenerateNoteRequest,
        transcript: str,
    ) -> list[CitationPayload]:
        if payload.source.citations:
            return payload.source.citations[:4]

        citations: list[CitationPayload] = []
        for chunk in payload.source.chunks[:4]:
            snippet = chunk.text.strip()
            if snippet:
                citations.append(
                    CitationPayload(
                        label=chunk.label,
                        snippet=self._clip(snippet, max_words=24),
                    )
                )

        if citations:
            return citations

        if transcript.strip():
            return [
                CitationPayload(
                    label="Transcript excerpt",
                    snippet=self._clip(transcript, max_words=24),
                )
            ]

        return []

    def _build_metadata(self, payload: GenerateNoteRequest) -> dict[str, str]:
        metadata = dict(payload.source.metadata)
        metadata["Backend task"] = payload.task
        metadata["Backend source type"] = payload.request.input_type
        metadata["Backend output language"] = payload.request.output_language

        if payload.request.url:
            metadata["Backend URL"] = payload.request.url
        if payload.request.video_id:
            metadata["Backend video id"] = payload.request.video_id
        if payload.request.file_name:
            metadata["Backend file"] = payload.request.file_name

        return metadata

    def _sentences(self, text: str) -> list[str]:
        normalized = re.sub(r"\s+", " ", text).strip()
        if not normalized:
            return []
        return [
            sentence.strip()
            for sentence in re.split(r"(?<=[.!?])\s+", normalized)
            if sentence.strip()
        ]

    def _words(self, text: str) -> list[str]:
        return [word for word in re.split(r"\s+", text.strip()) if word]

    def _clip(self, text: str, max_words: int) -> str:
        words = self._words(text)
        if len(words) <= max_words:
            return " ".join(words)
        return f"{' '.join(words[:max_words])}..."
