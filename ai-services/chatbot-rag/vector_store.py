"""Vector store manager — indexes the product catalogue into ChromaDB.

On startup the service calls `ensure_index()` which:
1. Loads every Product from the database.
2. Embeds the product descriptions using sentence-transformers (local model).
3. Upserts the embeddings into a ChromaDB persistent collection.

At query time, `search(query, k)` returns the top-k most relevant products
so the LLM can reference real catalogue items in its answer (RAG).
"""

import os
from typing import Optional

import chromadb
from chromadb.config import Settings as ChromaSettings
from sentence_transformers import SentenceTransformer

from database import SessionLocal
from models import Product
from knowledge_base import get_knowledge_documents

CHROMA_DIR = os.environ.get("CHROMA_PERSIST_DIR", "./chroma_data")
EMBED_MODEL = os.environ.get("EMBEDDING_MODEL", "all-MiniLM-L6-v2")
COLLECTION_NAME = "mirora_products"

_embedder: Optional[SentenceTransformer] = None
_chroma_client: Optional[chromadb.ClientAPI] = None
_collection = None


def _get_embedder() -> SentenceTransformer:
    global _embedder
    if _embedder is None:
        print(f"VECTOR_STORE: Loading embedding model '{EMBED_MODEL}' …")
        _embedder = SentenceTransformer(EMBED_MODEL)
        print("VECTOR_STORE: Embedding model ready.")
    return _embedder


def _get_collection():
    global _chroma_client, _collection
    if _collection is None:
        os.makedirs(CHROMA_DIR, exist_ok=True)
        _chroma_client = chromadb.PersistentClient(
            path=CHROMA_DIR,
            settings=ChromaSettings(anonymized_telemetry=False),
        )
        _collection = _chroma_client.get_or_create_collection(
            name=COLLECTION_NAME,
            metadata={"hnsw:space": "cosine"},
        )
    return _collection


def ensure_index() -> int:
    """(Re-)index all products and fashion knowledge into the vector store.

    Returns the number of products indexed.
    """
    db = SessionLocal()
    try:
        try:
            products = db.query(Product).all()
        except Exception as exc:
            print(f"VECTOR_STORE: Could not query products ({exc}) — indexing knowledge only.")
            products = []

        embedder = _get_embedder()
        collection = _get_collection()

        ids: list[str] = []
        documents: list[str] = []
        metadatas: list[dict] = []

        for p in products:
            doc_text = p.to_embedding_text()
            ids.append(f"prod_{p.id}")
            documents.append(doc_text)
            metadatas.append(p.to_chroma_metadata())

        knowledge_docs = get_knowledge_documents()
        for entry in knowledge_docs:
            ids.append(f"fk_{entry['id']}")
            documents.append(entry["text"])
            metadatas.append({
                "id": entry["id"],
                "name": "Fashion Knowledge",
                "type": "knowledge",
                "text": entry["text"],
            })

        if not ids:
            return 0

        # Batch embed
        embeddings = embedder.encode(documents, show_progress_bar=False).tolist()

        # Upsert (safe to call repeatedly)
        collection.upsert(
            ids=ids,
            documents=documents,
            embeddings=embeddings,
            metadatas=metadatas,
        )
        n_products = len(products)
        print(
            f"VECTOR_STORE: Indexed {n_products} products + "
            f"{len(knowledge_docs)} knowledge entries into ChromaDB."
        )
        return n_products
    finally:
        db.close()


def search(query: str, k: int = 5, doc_type: Optional[str] = None) -> list[dict]:
    """Return the top-k most relevant items for a natural-language query.

    Args:
        query: Natural-language search query.
        k: Maximum number of results to return.
        doc_type: Optional filter — ``"product"`` or ``"knowledge"``.
    """
    collection = _get_collection()
    total = collection.count()
    if total == 0:
        return []

    embedder = _get_embedder()
    query_embedding = embedder.encode([query], show_progress_bar=False).tolist()

    query_kwargs: dict = {
        "query_embeddings": query_embedding,
        "n_results": min(k, total),
        "include": ["metadatas", "distances", "documents"],
    }
    if doc_type:
        query_kwargs["where"] = {"type": doc_type}

    try:
        results = collection.query(**query_kwargs)
    except Exception:
        # e.g. fewer matching items for `where` than `n_results` or empty slice
        if doc_type:
            matching = collection.get(where={"type": doc_type})
            n_match = len(matching.get("ids", []))
            if n_match == 0:
                return []
            query_kwargs["n_results"] = min(k, n_match)
            results = collection.query(**query_kwargs)
        else:
            return []

    hits: list[dict] = []
    if results and results.get("metadatas"):
        for meta, distance, doc in zip(
            results["metadatas"][0],
            results["distances"][0],
            results["documents"][0],
        ):
            hit = dict(meta)
            hit.setdefault("text", doc)
            # ChromaDB cosine distance: 0 = identical, 2 = opposite
            hit["relevance_score"] = round(1.0 - distance / 2.0, 4)
            hits.append(hit)

    return hits


def search_products(query: str, k: int = 6) -> list[dict]:
    """Return the top-k most relevant catalogue products."""
    return search(query=query, k=k, doc_type="product")


def search_knowledge(query: str, k: int = 3) -> list[dict]:
    """Return the top-k most relevant fashion knowledge entries."""
    return search(query=query, k=k, doc_type="knowledge")


def refresh_index() -> int:
    """Clear and rebuild the index (useful after product changes)."""
    collection = _get_collection()
    # Delete all, then re-index
    existing = collection.get()
    if existing["ids"]:
        collection.delete(ids=existing["ids"])
    return ensure_index()
