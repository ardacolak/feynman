from __future__ import annotations

from pydantic import BaseModel, ConfigDict, Field


class CitationPayload(BaseModel):
    label: str = "Reference"
    snippet: str = ""


class ChunkPayload(BaseModel):
    id: str
    label: str
    text: str


class GenerationRequestPayload(BaseModel):
    model_config = ConfigDict(populate_by_name=True)

    input_type: str = Field(alias="inputType")
    source_label: str = Field(alias="sourceLabel")
    output_language: str = Field(default="auto", alias="outputLanguage")
    url: str | None = None
    video_id: str | None = Field(default=None, alias="videoId")
    file_name: str | None = Field(default=None, alias="fileName")
    file_path: str | None = Field(default=None, alias="filePath")


class SourcePayload(BaseModel):
    model_config = ConfigDict(populate_by_name=True)

    title_hint: str = Field(alias="titleHint")
    transcript: str = ""
    outline: list[str] = Field(default_factory=list)
    metadata: dict[str, str] = Field(default_factory=dict)
    citations: list[CitationPayload] = Field(default_factory=list)
    chunks: list[ChunkPayload] = Field(default_factory=list)


class GenerateNoteRequest(BaseModel):
    model_config = ConfigDict(populate_by_name=True)

    schema_version: int = Field(default=1, alias="schemaVersion")
    task: str = "note"
    request: GenerationRequestPayload
    source: SourcePayload


class GenerateNoteResponse(BaseModel):
    model_config = ConfigDict(populate_by_name=True)

    title: str
    summary: str
    key_points: list[str] = Field(default_factory=list, alias="keyPoints")
    transcript: str
    source_metadata: dict[str, str] = Field(
        default_factory=dict,
        alias="sourceMetadata",
    )
    citations: list[CitationPayload] = Field(default_factory=list)
    model: str = "backend-scaffold"
    pipeline_version: str = Field(default="note-v1", alias="pipelineVersion")
