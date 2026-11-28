enum MessageSender { user, ai }

class ChatRecommendation {
  final String title;
  final String imageUrl;
  final String productId;

  const ChatRecommendation({
    required this.title,
    required this.imageUrl,
    required this.productId,
  });
}

class ChatMessage {
  final String id;
  final MessageSender sender;
  final String text;
  final DateTime timestamp;
  final List<ChatRecommendation>? recommendations;
  final bool isTyping;

  const ChatMessage({
    required this.id,
    required this.sender,
    required this.text,
    required this.timestamp,
    this.recommendations,
    this.isTyping = false,
  });

  ChatMessage copyWith({
    String? id,
    MessageSender? sender,
    String? text,
    DateTime? timestamp,
    List<ChatRecommendation>? recommendations,
    bool? isTyping,
  }) {
    return ChatMessage(
      id: id ?? this.id,
      sender: sender ?? this.sender,
      text: text ?? this.text,
      timestamp: timestamp ?? this.timestamp,
      recommendations: recommendations ?? this.recommendations,
      isTyping: isTyping ?? this.isTyping,
    );
  }
}
