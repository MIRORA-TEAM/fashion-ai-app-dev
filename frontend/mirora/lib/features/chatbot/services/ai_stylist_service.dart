import '../models/chat_message_model.dart';

/// Clean interface for the AI Stylist service.
/// Connects to a future RAG / LLM backend (e.g. Gemini, OpenAI, Sinhala/English vector search).
abstract class AiStylistService {
  Future<ChatMessage> getStylistAdvice({
    required String userPrompt,
    String? currentLookContext,
    String language = 'English',
  });
}

/// Offline / Demo mock implementation of the AI Stylist service.
/// Returns curated fashion recommendations grounded in the catalogue.
class MockAiStylistService implements AiStylistService {
  @override
  Future<ChatMessage> getStylistAdvice({
    required String userPrompt,
    String? currentLookContext,
    String language = 'English',
  }) async {
    // Simulate neural network / RAG retrieval latency
    await Future.delayed(const Duration(milliseconds: 1200));

    final promptLower = userPrompt.toLowerCase();

    // Occasion: Dinner / Evening / Elegant
    if (promptLower.contains('dinner') ||
        promptLower.contains('evening') ||
        promptLower.contains('elegant') ||
        promptLower.contains('party')) {
      return ChatMessage(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        sender: MessageSender.ai,
        text: 'Here are two options in your colours:',
        timestamp: DateTime.now(),
        recommendations: const [
          ChatRecommendation(
            title: 'Silk Blouse',
            imageUrl: 'https://images.unsplash.com/photo-1591047139829-d91aecb6caea?w=400&q=80',
            productId: 'p1',
          ),
          ChatRecommendation(
            title: 'Wrap Top',
            imageUrl: 'https://images.unsplash.com/photo-1539109136881-3be0616acf4b?w=400&q=80',
            productId: 'p2',
          ),
        ],
      );
    }

    // Accessories query
    if (promptLower.contains('accessor') || promptLower.contains('jewelry')) {
      return ChatMessage(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        sender: MessageSender.ai,
        text: 'For this look, choose minimalist gold hoop earrings and a structured clutch.',
        timestamp: DateTime.now(),
      );
    }

    // Casual query
    if (promptLower.contains('casual')) {
      return ChatMessage(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        sender: MessageSender.ai,
        text: 'Swap the tailored trousers for relaxed wide-leg chinos or a clean linen button-down.',
        timestamp: DateTime.now(),
        recommendations: const [
          ChatRecommendation(
            title: 'Linen Shirt',
            imageUrl: 'https://images.unsplash.com/photo-1596755094514-f87e34085b2c?w=400&q=80',
            productId: 'p3',
          ),
          ChatRecommendation(
            title: 'Chino Trousers',
            imageUrl: 'https://images.unsplash.com/photo-1624378439575-d8705ad7ae80?w=400&q=80',
            productId: 'p5',
          ),
        ],
      );
    }

    // Sinhala prompt handling
    if (promptLower.contains('kohomada') ||
        promptLower.contains('sinhala') ||
        promptLower.contains('party ekata') ||
        promptLower.contains('adinna')) {
      return ChatMessage(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        sender: MessageSender.ai,
        text: 'රාත්‍රී භෝජන සංග්‍රහයක් සඳහා සැහැල්ලු සිල්ක් බ්ලවුසයක් සහ අයිවරි කලිසමක් වඩාත් ගැලපේ.',
        timestamp: DateTime.now(),
      );
    }

    // Default intelligent styling response
    return ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      sender: MessageSender.ai,
      text: 'To balance this silhouette, I recommend structured tailoring with subtle gold accents.',
      timestamp: DateTime.now(),
    );
  }
}
