import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/chat_message_model.dart';
import '../services/ai_stylist_service.dart';

final aiStylistServiceProvider = Provider<AiStylistService>((ref) {
  return MockAiStylistService();
});

class ChatState {
  final List<ChatMessage> messages;
  final bool isThinking;
  final String currentLookTitle;
  final String currentLookSubtitle;
  final String currentLookImage;
  final bool isOffline;
  final String language; // 'English' | 'Sinhala'

  const ChatState({
    required this.messages,
    this.isThinking = false,
    this.currentLookTitle = 'Current look',
    this.currentLookSubtitle = 'Blazer + ivory trousers - Demo preview',
    this.currentLookImage =
        'https://images.unsplash.com/photo-1591047139829-d91aecb6caea?w=200&q=80',
    this.isOffline = false,
    this.language = 'English',
  });

  ChatState copyWith({
    List<ChatMessage>? messages,
    bool? isThinking,
    String? currentLookTitle,
    String? currentLookSubtitle,
    String? currentLookImage,
    bool? isOffline,
    String? language,
  }) {
    return ChatState(
      messages: messages ?? this.messages,
      isThinking: isThinking ?? this.isThinking,
      currentLookTitle: currentLookTitle ?? this.currentLookTitle,
      currentLookSubtitle: currentLookSubtitle ?? this.currentLookSubtitle,
      currentLookImage: currentLookImage ?? this.currentLookImage,
      isOffline: isOffline ?? this.isOffline,
      language: language ?? this.language,
    );
  }
}

class ChatNotifier extends StateNotifier<ChatState> {
  ChatNotifier(this._stylistService)
      : super(
          ChatState(
            // Initial seed matching the exact Figma design conversation
            messages: [
              ChatMessage(
                id: 'm1',
                sender: MessageSender.ai,
                text: 'Good evening. Tell me the occasion and I will style your look.',
                timestamp: DateTime.now().subtract(const Duration(minutes: 5)),
              ),
              ChatMessage(
                id: 'm2',
                sender: MessageSender.user,
                text: 'Something elegant for a dinner.',
                timestamp: DateTime.now().subtract(const Duration(minutes: 4)),
              ),
              ChatMessage(
                id: 'm3',
                sender: MessageSender.ai,
                text: 'Here are two options in your colours:',
                timestamp: DateTime.now().subtract(const Duration(minutes: 3)),
                recommendations: const [
                  ChatRecommendation(
                    title: 'Silk Blouse',
                    imageUrl:
                        'https://images.unsplash.com/photo-1591047139829-d91aecb6caea?w=400&q=80',
                    productId: 'p1',
                  ),
                  ChatRecommendation(
                    title: 'Wrap Top',
                    imageUrl:
                        'https://images.unsplash.com/photo-1539109136881-3be0616acf4b?w=400&q=80',
                    productId: 'p2',
                  ),
                ],
              ),
            ],
          ),
        );

  final AiStylistService _stylistService;

  Future<void> sendMessage(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;

    final userMessage = ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      sender: MessageSender.user,
      text: trimmed,
      timestamp: DateTime.now(),
    );

    // Optimistically append user message & set loading state
    state = state.copyWith(
      messages: [...state.messages, userMessage],
      isThinking: true,
    );

    try {
      final aiReply = await _stylistService.getStylistAdvice(
        userPrompt: trimmed,
        currentLookContext: state.currentLookSubtitle,
      );

      state = state.copyWith(
        messages: [...state.messages, aiReply],
        isThinking: false,
      );
    } catch (_) {
      final errorReply = ChatMessage(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        sender: MessageSender.ai,
        text: 'I am momentarily unable to reach the styling studio. Please try again.',
        timestamp: DateTime.now(),
      );

      state = state.copyWith(
        messages: [...state.messages, errorReply],
        isThinking: false,
      );
    }
  }

  void setOffline(bool offline) {
    state = state.copyWith(isOffline: offline);
  }

  void setLanguage(String lang) {
    state = state.copyWith(language: lang);
  }

  Future<void> retryConnection() async {
    state = state.copyWith(isThinking: true);
    await Future.delayed(const Duration(milliseconds: 1200));
    state = state.copyWith(isOffline: false, isThinking: false);
  }

  void updateCurrentLook({
    required String title,
    required String subtitle,
    required String imageUrl,
  }) {
    state = state.copyWith(
      currentLookTitle: title,
      currentLookSubtitle: subtitle,
      currentLookImage: imageUrl,
    );
  }

  void resetChat() {
    state = ChatState(
      messages: [
        ChatMessage(
          id: 'm1',
          sender: MessageSender.ai,
          text: 'Good evening. Tell me the occasion and I will style your look.',
          timestamp: DateTime.now(),
        ),
      ],
      language: state.language,
    );
  }
}

final chatProvider = StateNotifierProvider<ChatNotifier, ChatState>((ref) {
  final service = ref.watch(aiStylistServiceProvider);
  return ChatNotifier(service);
});
