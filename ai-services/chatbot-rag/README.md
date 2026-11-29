# Mirora AI Stylist - Chatbot RAG Service

Bilingual (**English & Sinhala**) AI fashion stylist backend powered by **FastAPI**, **ChromaDB**, **sentence-transformers**, and **Google Gemini**, grounded in the shared **MIRORA** product catalogue.

---

## Architecture

1. **Product & Knowledge Indexing (`vector_store.py`, `knowledge_base.py`)**
   - On startup (`lifespan`), reads `products` & `categories` from the shared MIRORA database (`../virtual-try-on/mirora.db` by default, or PostgreSQL via `DATABASE_URL`).
   - Embeds product descriptions and curated bilingual fashion styling knowledge using `sentence-transformers` (`all-MiniLM-L6-v2` by default) into a persistent **ChromaDB** vector store.
2. **Retrieval-Augmented Generation (`rag_engine.py`)**
   - `POST /chat` searches ChromaDB separately for top-k matching **products** and **fashion knowledge**, injects them alongside `current_look_context` and `conversation_history`, and prompts **Google Gemini** (`gemini-2.0-flash`).
   - Product recommendations returned by the LLM are grounded against the retrieved catalogue items (preventing hallucinated `product_id`s or broken image URLs).
   - If Gemini is unreachable or unconfigured, gracefully falls back to returning vector-matched catalogue items.

---

## API Endpoints

| Method | Path | Description |
| --- | --- | --- |
| `GET` | `/health` | Returns `{"ok": true, "indexed_products": <count>}` |
| `POST` | `/chat` | Returns `{"text": "...", "recommendations": [{"title": "...", "imageUrl": "...", "productId": "..."}]}` |
| `POST` | `/reindex` | Rebuilds the ChromaDB vector index from the database |

### `POST /chat` Request Body

```json
{
  "user_prompt": "Something elegant for a dinner.",
  "current_look_context": "Blazer + ivory trousers - Demo preview",
  "language": "English",
  "conversation_history": [
    {"sender": "ai", "text": "Good evening. Tell me the occasion and I will style your look."}
  ]
}
```

`language` accepts `"English"` or `"Sinhala"`.

---

## Setup & Running Locally

```bash
cd ai-services/chatbot-rag
cp .env.example .env
# Set GEMINI_API_KEY in .env

python -m venv venv
venv\Scripts\activate      # Windows
pip install -r requirements.txt
python main.py             # Runs on http://0.0.0.0:8001
```

Or on Windows, double-click / run `run_chatbot.bat`.

### Running Tests

```bash
pytest test_chatbot.py -v
```
