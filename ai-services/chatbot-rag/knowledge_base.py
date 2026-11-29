"""Fashion knowledge base — supplementary domain knowledge for the RAG chatbot.

This module provides structured fashion advice that gets embedded into
ChromaDB alongside the product catalogue, so the chatbot can answer
general styling questions even when no specific products match.
"""

FASHION_KNOWLEDGE = [
    {
        "id": "fk_color_harmony",
        "text": (
            "Color Harmony in Fashion: Complementary colors (opposite on the color wheel) "
            "create bold contrasts — navy with gold, burgundy with forest green. "
            "Analogous colors (next to each other) feel harmonious — olive with tan, "
            "blue with teal. Neutrals (black, white, grey, beige, navy) go with everything "
            "and form the foundation of a versatile wardrobe."
        ),
    },
    {
        "id": "fk_occasion_formal",
        "text": (
            "Formal and Office Wear Guide: For office settings, choose structured silhouettes — "
            "tailored trousers, pressed shirts, sheath dresses. Stick to neutral and muted tones. "
            "Fabrics like cotton poplin, wool blends, and structured linen work well. "
            "Avoid overly casual fabrics like jersey or heavily distressed denim."
        ),
    },
    {
        "id": "fk_occasion_casual",
        "text": (
            "Casual Wear Guide: Casual style balances comfort and aesthetics. "
            "Linen shirts, cotton tees, relaxed-fit chinos, and denim jeans are staples. "
            "Layer with lightweight jackets or cardigans. Sneakers and loafers complete the look."
        ),
    },
    {
        "id": "fk_occasion_party",
        "text": (
            "Party and Evening Wear Guide: For parties and evening events, choose richer fabrics "
            "like silk, satin, or velvet. Deeper colors (black, burgundy, emerald) or metallics work well. "
            "Statement accessories — bold earrings, a structured clutch — elevate the look. "
            "Dresses with draping, asymmetric hems, or embellishments are ideal."
        ),
    },
    {
        "id": "fk_tropical_climate",
        "text": (
            "Dressing for Sri Lanka's Tropical Climate: Choose breathable fabrics — linen, cotton, "
            "and lightweight blends. Light colors reflect heat. Avoid heavy wool or synthetic layers. "
            "During monsoon season, consider water-resistant outerwear and closed-toe shoes. "
            "Loose fits allow air circulation on hot days."
        ),
    },
    {
        "id": "fk_body_proportion",
        "text": (
            "Body Proportion Tips: Balance is key — if you wear something loose on top, "
            "pair it with something fitted on the bottom, and vice versa. "
            "High-waisted bottoms elongate legs. V-necklines elongate the torso. "
            "Monochrome outfits create a continuous vertical line."
        ),
    },
    {
        "id": "fk_accessories",
        "text": (
            "Accessory Styling: Minimalist gold or silver jewelry pairs well with most outfits. "
            "Match metals to your skin tone — gold for warm, silver for cool. "
            "Belts define the waist and add structure. A quality watch is versatile. "
            "Scarves add color without committing to a full garment change."
        ),
    },
    {
        "id": "fk_capsule_wardrobe",
        "text": (
            "Building a Capsule Wardrobe: Start with 30-40 interchangeable pieces. "
            "Essential tops: 2 neutral tees, 1 button-down, 1 blouse. "
            "Bottoms: 1 dark denim, 1 chino, 1 tailored trouser. "
            "Dresses: 1 casual, 1 work-appropriate. Outerwear: 1 blazer, 1 jacket. "
            "Every item should work with at least 3 others."
        ),
    },
    {
        "id": "fk_sinhala_greetings",
        "text": (
            "සිංහල fashion උපදෙස්: ශ්‍රී ලංකාවේ උණුසුම් දේශගුණය සඳහා "
            "ලිනන් සහ කපු රෙදි වඩාත් සුදුසුය. කාර්යාල ඇඳුම් සඳහා "
            "tailored trousers සහ pressed shirts නිර්දේශ කෙරේ. "
            "සාදයකට silk හෝ satin රෙදිවලින් සාදන ලද ඇඳුම් තෝරන්න. "
            "සරල දෛනික ඇඳුම් සඳහා comfortable cotton tees සහ chinos හොඳයි."
        ),
    },
]


def get_knowledge_documents() -> list[dict]:
    """Return fashion knowledge entries ready for embedding."""
    return FASHION_KNOWLEDGE
