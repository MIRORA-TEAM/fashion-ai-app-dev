"""RAG-powered AI Stylist using Google Gemini + ChromaDB vector search.

Flow:
1. User prompt arrives from the Flutter frontend.
2. vector_store.search() finds the top-k most relevant catalogue products.
3. Those products are injected as context into a carefully crafted Gemini
   prompt that positions the LLM as a bilingual AI fashion stylist.
4. Gemini returns structured styling advice + optional product recommendations.
5. The response is parsed into the ChatResponse schema the frontend expects.
"""

import json
import os
import re
from typing import Optional

from dotenv import load_dotenv

load_dotenv()

import google.generativeai as genai

import vector_store
from schemas import ChatRecommendation, ChatResponse

# ── Gemini setup ─────────────────────────────────────────────────────────────
GEMINI_API_KEY = os.environ.get("GEMINI_API_KEY", "")
GEMINI_MODEL = os.environ.get("GEMINI_MODEL", "gemini-2.0-flash")

_model = None


def _get_model():
    global _model
    if _model is None:
        if not GEMINI_API_KEY:
            raise RuntimeError(
                "GEMINI_API_KEY is not set. Add it to your .env file."
            )
        genai.configure(api_key=GEMINI_API_KEY)
        _model = genai.GenerativeModel(
            model_name=GEMINI_MODEL,
            generation_config=genai.GenerationConfig(
                temperature=0.7,
                top_p=0.9,
                max_output_tokens=1024,
            ),
            safety_settings=[
                {"category": "HARM_CATEGORY_HARASSMENT", "threshold": "BLOCK_NONE"},
                {"category": "HARM_CATEGORY_HATE_SPEECH", "threshold": "BLOCK_NONE"},
                {"category": "HARM_CATEGORY_SEXUALLY_EXPLICIT", "threshold": "BLOCK_MEDIUM_AND_ABOVE"},
                {"category": "HARM_CATEGORY_DANGEROUS_CONTENT", "threshold": "BLOCK_NONE"},
            ],
        )
    return _model


# ── System prompt ────────────────────────────────────────────────────────────
SYSTEM_PROMPT_EN = """\
You are **Mirora AI Stylist**, a warm, knowledgeable bilingual (Sinhala & English) \
fashion advisor embedded in the Mirora virtual fashion studio mobile app.

Your role:
• Give concise, actionable outfit advice grounded in the **Mirora product catalogue**.
• When recommending products, ONLY recommend items from the CATALOGUE CONTEXT below.
• Consider occasion, weather, body type, colour harmony, and personal preferences.
• If the user writes in Sinhala, reply entirely in Sinhala (Unicode).
• Keep replies short (2-4 sentences) and conversational.
• If the user asks about something outside fashion (e.g. politics, math), \
  politely redirect: "I'm your fashion stylist — let me help you find the perfect look instead!"

IMPORTANT — structured output:
After your text reply, if you are recommending products from the catalogue, \
append a JSON block wrapped in ```json ... ``` with this exact shape:
```json
[
  {"title": "Product Name", "product_id": "123", "image_url": "https://..."}
]
```
Only include products that appear in the CATALOGUE CONTEXT. \
If no products are relevant, do NOT include the JSON block.
"""

SYSTEM_PROMPT_SI = """\
ඔබ **Mirora AI ස්ටයිලිස්ට්** — Mirora virtual fashion studio ජංගම යෙදුමේ \
ඇතුළත් උණුසුම්, දැනුවත් bilingual (සිංහල සහ ඉංග්‍රීසි) fashion උපදේශකයෙකි.

ඔබේ කාර්යභාරය:
• **Mirora නිෂ්පාදන නාමාවලිය** මත පදනම් වූ සංක්ෂිප්ත, ක්‍රියාත්මක outfit උපදෙස් දෙන්න.
• නිෂ්පාදන නිර්දේශ කරන විට, පහත CATALOGUE CONTEXT හි ඇති අයිතම පමණක් නිර්දේශ කරන්න.
• අවස්ථාව, කාලගුණය, වර්ණ සමගිය, සහ පුද්ගලික මනාපයන් සලකා බලන්න.
• පරිශීලකයා සිංහලෙන් ලියන්නේ නම්, සම්පූර්ණයෙන්ම සිංහලෙන් පිළිතුරු දෙන්න.
• පිළිතුරු කෙටි (වාක්‍ය 2-4) සහ සංවාදශීලී ලෙස තබන්න.

වැදගත් — structured output:
ඔබේ text පිළිතුරෙන් පසු, ඔබ නාමාවලියෙන් නිෂ්පාදන නිර්දේශ කරන්නේ නම්, \
```json ... ``` තුළ wrapped JSON block එකක් එකතු කරන්න:
```json
[
  {"title": "Product Name", "product_id": "123", "image_url": "https://..."}
]
```
CATALOGUE CONTEXT හි ඇති නිෂ්පාදන පමණක් ඇතුළත් කරන්න. \
අදාළ නිෂ්පාදන නොමැති නම්, JSON block ඇතුළත් නොකරන්න.
"""


def _build_prompt(
    user_prompt: str,
    catalogue_hits: list[dict],
    knowledge_hits: Optional[list[dict]] = None,
    language: str = "English",
    current_look_context: Optional[str] = None,
    conversation_history: Optional[list[dict]] = None,
) -> str:
    """Build the full prompt with RAG context for Gemini."""

    system = SYSTEM_PROMPT_SI if language == "Sinhala" else SYSTEM_PROMPT_EN

    # Format catalogue context
    if catalogue_hits:
        catalogue_lines = []
        for i, hit in enumerate(catalogue_hits, 1):
            line = (
                f"{i}. {hit.get('name', 'Unknown')} "
                f"(ID: {hit.get('id', '?')}) — "
                f"Rs. {int(float(hit.get('price', 0)))} | "
                f"{hit.get('category', '')} | {hit.get('style', '')} | "
                f"{hit.get('gender', '')} | {hit.get('fabric', '')} | "
                f"Stock: {hit.get('stock', 0)} | "
                f"Image: {hit.get('image_url', '')}"
            )
            catalogue_lines.append(line)
        catalogue_block = "\n".join(catalogue_lines)
    else:
        catalogue_block = "(No matching products found in the catalogue.)"

    # Format styling knowledge context
    knowledge_block = ""
    if knowledge_hits:
        knowledge_lines = [
            f"- {k_hit.get('text', '')}"
            for k_hit in knowledge_hits
            if k_hit.get("text")
        ]
        if knowledge_lines:
            knowledge_block = (
                "\n\nFASHION STYLING KNOWLEDGE:\n" + "\n".join(knowledge_lines)
            )

    # Format conversation history
    history_block = ""
    if conversation_history:
        history_lines = []
        for msg in conversation_history[-6:]:  # Keep last 6 messages for context
            role = "User" if msg.get("sender") == "user" else "AI Stylist"
            history_lines.append(f"{role}: {msg.get('text', '')}")
        if history_lines:
            history_block = (
                "\n\nCONVERSATION HISTORY:\n" + "\n".join(history_lines)
            )

    # Current look context
    look_block = ""
    if current_look_context:
        look_block = f"\n\nCURRENT LOOK: The user is currently viewing/trying: {current_look_context}"

    prompt = f"""{system}

CATALOGUE CONTEXT (products available in the Mirora store):
{catalogue_block}{knowledge_block}{look_block}{history_block}

USER MESSAGE: {user_prompt}

Respond as the Mirora AI Stylist:"""

    return prompt


def _parse_response(
    raw_text: str,
    catalogue_hits: Optional[list[dict]] = None,
) -> ChatResponse:
    """Parse Gemini's response into text + optional product recommendations.

    When ``catalogue_hits`` is provided, recommended product IDs are grounded
    against retrieved catalogue items so hallucinated IDs are filtered out and
    canonical titles/image URLs are preserved.
    """
    recommendations: list[ChatRecommendation] = []
    by_id = {str(hit.get("id", "")): hit for hit in (catalogue_hits or []) if hit.get("id")}

    # Extract JSON block if present
    json_match = re.search(r"```json\s*\n?(.*?)\n?\s*```", raw_text, re.DOTALL)

    if json_match:
        # Remove the JSON block from the display text
        text = raw_text[: json_match.start()].strip()
        text = text.rstrip()

        try:
            items = json.loads(json_match.group(1))
            if isinstance(items, list):
                for item in items[:4]:  # Max 4 recommendations
                    if isinstance(item, dict) and "title" in item:
                        pid = str(item.get("product_id", "")).strip()
                        if by_id:
                            if pid not in by_id:
                                continue  # Skip hallucinated product IDs
                            canonical = by_id[pid]
                            title = item.get("title") or canonical.get("name", "")
                            image_url = canonical.get("image_url") or item.get("image_url", "")
                        else:
                            title = item.get("title", "")
                            image_url = item.get("image_url", "")

                        recommendations.append(
                            ChatRecommendation(
                                title=title,
                                image_url=image_url,
                                product_id=pid,
                            )
                        )
        except (json.JSONDecodeError, TypeError):
            pass  # If JSON is malformed, just return text without recommendations
    else:
        text = raw_text.strip()

    # Clean up any markdown artifacts
    text = text.replace("**Mirora AI Stylist:**", "").strip()
    text = re.sub(r"^\s*[-•]\s*", "", text)  # Remove leading bullets

    if not text:
        text = "I'd be happy to help you with fashion advice! What occasion are you dressing for?"

    return ChatResponse(text=text, recommendations=recommendations)


async def get_stylist_advice(
    user_prompt: str,
    language: str = "English",
    current_look_context: Optional[str] = None,
    conversation_history: Optional[list[dict]] = None,
) -> ChatResponse:
    """Main entry point: RAG search → Gemini prompt → parsed response.

    Called by the /chat endpoint.
    """
    # Step 1: Vector search for relevant products + styling knowledge
    catalogue_hits = vector_store.search_products(query=user_prompt, k=6)
    knowledge_hits = vector_store.search_knowledge(query=user_prompt, k=2)

    # Step 2: Build the augmented prompt
    prompt = _build_prompt(
        user_prompt=user_prompt,
        catalogue_hits=catalogue_hits,
        knowledge_hits=knowledge_hits,
        language=language,
        current_look_context=current_look_context,
        conversation_history=conversation_history,
    )

    # Step 3: Call Gemini
    try:
        model = _get_model()
        response = model.generate_content(prompt)

        if not response or not response.text:
            return ChatResponse(
                text="I'm having a moment — please try again shortly.",
                recommendations=[],
            )

        # Step 4: Parse structured response (grounded to retrieved catalogue)
        return _parse_response(response.text, catalogue_hits=catalogue_hits)

    except Exception as e:
        print(f"GEMINI ERROR: {e}")
        # Graceful fallback: return recommendations from vector search only
        fallback_recs = []
        for hit in catalogue_hits[:2]:
            fallback_recs.append(
                ChatRecommendation(
                    title=hit.get("name", ""),
                    image_url=hit.get("image_url", ""),
                    product_id=str(hit.get("id", "")),
                )
            )

        fallback_text = (
            "I'm momentarily unable to reach the styling studio, "
            "but here are some items from the catalogue that might interest you."
            if language == "English"
            else "මට මේ මොහොතේ styling studio වෙත ළඟා විය නොහැක, "
            "නමුත් ඔබට උනන්දු විය හැකි නාමාවලියෙන් අයිතම කිහිපයක් මෙන්න."
        )

        return ChatResponse(text=fallback_text, recommendations=fallback_recs)
