"""Mirora Chatbot-RAG Service — FastAPI entry point.

A bilingual (Sinhala/English) AI fashion stylist powered by:
  • Google Gemini 2.0 Flash — LLM for natural-language fashion advice
  • ChromaDB — local vector store for catalogue similarity search (RAG)
  • sentence-transformers — local embedding model (all-MiniLM-L6-v2)
  • SQLAlchemy — reads products from the shared MIRORA database

Endpoints:
  POST /chat        → main chatbot endpoint (called by Flutter)
  GET  /health      → liveness + readiness check
  POST /reindex     → rebuild the vector index after product changes
"""

import os
from contextlib import asynccontextmanager

from dotenv import load_dotenv
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

load_dotenv()

import vector_store
from rag_engine import get_stylist_advice
from schemas import (
    ChatRequest,
    ChatResponse,
    HealthResponse,
    IndexResponse,
)

# ── Lifespan: index products on startup ──────────────────────────────────────

_indexed_count = 0


@asynccontextmanager
async def lifespan(_app: FastAPI):
    global _indexed_count
    print("CHATBOT-RAG: Starting up …")
    _indexed_count = vector_store.ensure_index()
    print(f"CHATBOT-RAG: Ready — {_indexed_count} items indexed.")
    yield
    print("CHATBOT-RAG: Shutting down.")


# ── FastAPI app ──────────────────────────────────────────────────────────────

app = FastAPI(
    title="Mirora AI Stylist — Chatbot RAG",
    description=(
        "Bilingual AI fashion chatbot with Retrieval-Augmented Generation. "
        "Provides catalogue-grounded styling advice in Sinhala and English."
    ),
    version="1.0.0",
    lifespan=lifespan,
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_methods=["*"],
    allow_headers=["*"],
)


# ── Routes ───────────────────────────────────────────────────────────────────


@app.get("/health", response_model=HealthResponse)
def health():
    """Liveness / readiness check."""
    return HealthResponse(ok=True, indexed_products=_indexed_count)


@app.post("/chat", response_model=ChatResponse)
async def chat(req: ChatRequest):
    """Main chatbot endpoint.

    Accepts a user prompt, retrieves relevant products from the vector
    store, augments a Gemini prompt with catalogue context, and returns
    structured styling advice + optional product recommendation cards.
    """
    response = await get_stylist_advice(
        user_prompt=req.user_prompt,
        language=req.language,
        current_look_context=req.current_look_context,
        conversation_history=req.conversation_history,
    )
    return response


@app.post("/reindex", response_model=IndexResponse)
def reindex():
    """Rebuild the vector index (call after adding / updating products)."""
    global _indexed_count
    _indexed_count = vector_store.refresh_index()
    return IndexResponse(
        indexed=_indexed_count,
        message=f"Re-indexed {_indexed_count} products successfully.",
    )


# ── Standalone run ───────────────────────────────────────────────────────────

if __name__ == "__main__":
    import uvicorn

    host = os.environ.get("HOST", "0.0.0.0")
    port = int(os.environ.get("PORT", "8001"))
    uvicorn.run("main:app", host=host, port=port, reload=True)
