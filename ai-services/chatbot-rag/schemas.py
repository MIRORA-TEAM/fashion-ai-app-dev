"""Pydantic schemas for the chatbot-rag API."""

from __future__ import annotations
from typing import Optional
from pydantic import BaseModel, Field


class ChatRecommendation(BaseModel):
    """A product recommendation card shown inside the chat bubble."""
    title: str
    imageUrl: str = Field(alias="image_url", default="")
    productId: str = Field(alias="product_id", default="")

    model_config = {"populate_by_name": True}


class ChatRequest(BaseModel):
    """Body sent by the Flutter app to get AI styling advice."""
    user_prompt: str = Field(..., min_length=1, max_length=2000)
    current_look_context: Optional[str] = None
    language: str = Field(default="English", pattern="^(English|Sinhala)$")
    conversation_history: Optional[list[dict]] = None


class ChatResponse(BaseModel):
    """Returned to the Flutter app — matches ChatMessage.fromJson."""
    text: str
    recommendations: list[ChatRecommendation] = []


class HealthResponse(BaseModel):
    ok: bool
    indexed_products: int = 0


class IndexResponse(BaseModel):
    indexed: int
    message: str
