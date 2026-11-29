"""Unit & API tests for the Mirora Chatbot-RAG service."""

from types import SimpleNamespace
from unittest.mock import MagicMock, patch

from fastapi.testclient import TestClient

import models
import rag_engine
from main import app


# ── Model metadata tests ─────────────────────────────────────────────────────


def test_product_to_chroma_metadata_is_scalar_only():
    cat = models.Category(id=1, name="Tops")
    product = models.Product(
        id=42,
        name="Linen Camp Shirt",
        description="Breathable linen shirt",
        price=4500.0,
        image_url="https://example.com/shirt.jpg",
        stock=10,
        category_id=1,
        category=cat,
        gender="Men",
        style="Casual",
        fabric="Linen",
        sizes=["S", "M", "L"],
        colors=[0xFFF0E6D3, 0xFF1C1208],
    )
    meta = product.to_chroma_metadata()
    assert meta["id"] == "42"
    assert meta["type"] == "product"
    assert meta["sizes"] == "S, M, L"
    for key, val in meta.items():
        assert isinstance(val, (str, int, float, bool)), f"{key} has non-scalar type {type(val)}"


# ── Response parsing & grounding tests ───────────────────────────────────────


def test_parse_response_grounds_recommendations_to_catalogue():
    catalogue_hits = [
        {
            "id": "3",
            "name": "Silk Cami Top",
            "image_url": "https://example.com/silk.jpg",
        }
    ]
    raw = (
        "Here is a lovely option for an evening dinner:\n"
        "```json\n"
        '[{"title": "Silk Cami Top", "product_id": "3", "image_url": "https://wrong.url"},'
        ' {"title": "Hallucinated Item", "product_id": "999", "image_url": "https://fake.url"}]\n'
        "```"
    )
    parsed = rag_engine._parse_response(raw, catalogue_hits=catalogue_hits)
    assert parsed.text == "Here is a lovely option for an evening dinner:"
    assert len(parsed.recommendations) == 1
    assert parsed.recommendations[0].productId == "3"
    assert parsed.recommendations[0].imageUrl == "https://example.com/silk.jpg"


def test_parse_response_handles_malformed_json():
    raw = "Try pairing a white linen shirt with beige chinos.\n```json\n{not valid json\n```"
    parsed = rag_engine._parse_response(raw, catalogue_hits=[])
    assert parsed.text == "Try pairing a white linen shirt with beige chinos."
    assert parsed.recommendations == []


def test_parse_response_without_json_block():
    raw = "**Mirora AI Stylist:** Minimalist gold hoops will elevate this look."
    parsed = rag_engine._parse_response(raw)
    assert parsed.text == "Minimalist gold hoops will elevate this look."
    assert parsed.recommendations == []


# ── Prompt builder tests ─────────────────────────────────────────────────────


def test_build_prompt_includes_context_and_sinhala_system():
    prompt = rag_engine._build_prompt(
        user_prompt="රාත්‍රී සාදයකට ඇඳුමක්",
        catalogue_hits=[
            {
                "id": "3",
                "name": "Silk Cami Top",
                "price": 6800,
                "category": "Tops",
                "style": "Party Wear",
                "gender": "Women",
                "fabric": "Cotton",
                "stock": 12,
                "image_url": "https://example.com/silk.jpg",
            }
        ],
        knowledge_hits=[{"text": "Party Wear Guide: Choose silk or satin."}],
        language="Sinhala",
        current_look_context="Blazer + ivory trousers",
        conversation_history=[{"sender": "user", "text": "Hi"}],
    )
    assert "Silk Cami Top" in prompt
    assert "Party Wear Guide" in prompt
    assert "Blazer + ivory trousers" in prompt
    assert "Mirora AI ස්ටයිලිස්ට්" in prompt


# ── FastAPI endpoint tests ───────────────────────────────────────────────────


def test_health_and_chat_endpoints():
    fake_products = [
        {
            "id": "1",
            "name": "Linen Camp Shirt",
            "price": 4500,
            "category": "Tops",
            "style": "Casual",
            "gender": "Men",
            "fabric": "Linen",
            "stock": 24,
            "image_url": "https://example.com/linen.jpg",
        }
    ]
    fake_gemini_response = SimpleNamespace(
        text=(
            "A breathable Linen Camp Shirt is ideal for a casual afternoon.\n"
            "```json\n"
            '[{"title": "Linen Camp Shirt", "product_id": "1", "image_url": "https://example.com/linen.jpg"}]\n'
            "```"
        )
    )
    mock_model = MagicMock()
    mock_model.generate_content.return_value = fake_gemini_response

    with (
        patch("vector_store.ensure_index", return_value=13),
        patch("vector_store.search_products", return_value=fake_products),
        patch("vector_store.search_knowledge", return_value=[]),
        patch("rag_engine._get_model", return_value=mock_model),
    ):
        with TestClient(app) as client:
            health_res = client.get("/health")
            assert health_res.status_code == 200
            assert health_res.json() == {"ok": True, "indexed_products": 13}

            chat_res = client.post(
                "/chat",
                json={
                    "user_prompt": "Something casual for afternoon",
                    "language": "English",
                    "current_look_context": "Demo preview",
                },
            )
            assert chat_res.status_code == 200
            body = chat_res.json()
            assert "Linen Camp Shirt" in body["text"]
            assert len(body["recommendations"]) == 1
            assert body["recommendations"][0]["productId"] == "1"
            assert body["recommendations"][0]["imageUrl"] == "https://example.com/linen.jpg"


def test_chat_validation_rejects_invalid_language():
    with patch("vector_store.ensure_index", return_value=0):
        with TestClient(app) as client:
            res = client.post(
                "/chat",
                json={"user_prompt": "Hello", "language": "French"},
            )
            assert res.status_code == 422


def test_chat_fallback_when_gemini_fails():
    fake_products = [
        {
            "id": "2",
            "name": "Oxford Office Shirt",
            "price": 5200,
            "image_url": "https://example.com/oxford.jpg",
        }
    ]
    with (
        patch("vector_store.ensure_index", return_value=1),
        patch("vector_store.search_products", return_value=fake_products),
        patch("vector_store.search_knowledge", return_value=[]),
        patch("rag_engine._get_model", side_effect=RuntimeError("No API key")),
    ):
        with TestClient(app) as client:
            res = client.post(
                "/chat",
                json={"user_prompt": "Office shirt", "language": "English"},
            )
            assert res.status_code == 200
            body = res.json()
            assert "unable to reach" in body["text"]
            assert len(body["recommendations"]) == 1
            assert body["recommendations"][0]["productId"] == "2"
