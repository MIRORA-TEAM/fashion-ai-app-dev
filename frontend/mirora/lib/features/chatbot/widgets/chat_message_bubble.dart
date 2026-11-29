import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../core/constants/app_colors.dart';
import '../models/chat_message_model.dart';

class ChatMessageBubble extends StatelessWidget {
  const ChatMessageBubble({super.key, required this.message});

  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final isUser = message.sender == MessageSender.user;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Align(
        alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width * (message.recommendations != null ? 0.92 : 0.82),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: isUser
                ? const Color(0xFFDCC8B0) // Tan/gold user bubble from Figma
                : const Color(0xFF28221C), // Dark brown/black AI bubble
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Message Text ─────────────────────────────────────────────
              Text(
                message.text,
                style: TextStyle(
                  fontSize: 12.5,
                  height: 1.35,
                  fontWeight: isUser ? FontWeight.w500 : FontWeight.w400,
                  color: isUser
                      ? AppColors.textDark
                      : Colors.white.withValues(alpha: 0.9),
                ),
              ),

              // ── Recommendations (Silk Blouse & Wrap Top Cards) ───────────
              if (message.recommendations != null &&
                  message.recommendations!.isNotEmpty) ...[
                const SizedBox(height: 10),
                Row(
                  children: message.recommendations!.map((rec) {
                    return Expanded(
                      child: Container(
                        margin: const EdgeInsets.only(right: 8),
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1E1812),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.08),
                            width: 0.8,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Photo Area
                            ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: Container(
                                height: 78,
                                width: double.infinity,
                                color: const Color(0xFF14100C),
                                child: CachedNetworkImage(
                                  imageUrl: rec.imageUrl,
                                  fit: BoxFit.cover,
                                  placeholder: (_, _) => const Center(
                                    child: Text(
                                      'Photo',
                                      style: TextStyle(
                                        fontSize: 10,
                                        color: Colors.white38,
                                      ),
                                    ),
                                  ),
                                  errorWidget: (_, _, _) => const Center(
                                    child: Icon(
                                      Icons.checkroom_outlined,
                                      color: Colors.white24,
                                      size: 24,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 6),

                            // Garment Title
                            Text(
                              rec.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 4),

                            // Actions: "Try on" & "Match outfits"
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                GestureDetector(
                                  onTap: () {
                                    context.push('/try-on?productId=${rec.productId}');
                                  },
                                  child: const Text(
                                    'Try on',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFFC9972A),
                                    ),
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () {
                                    context.push('/matching-outfits/${rec.productId}');
                                  },
                                  child: const Text(
                                    'Match ➔',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white70,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
