import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../providers/chat_provider.dart';
import '../widgets/current_look_banner.dart';
import '../widgets/chat_message_bubble.dart';
import '../widgets/quick_prompt_pills.dart';
import '../widgets/chat_input_bar.dart';
import '../widgets/chatbot_unavailable_view.dart';

class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({super.key});

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final chatState = ref.watch(chatProvider);

    if (chatState.isOffline) {
      return ChatbotUnavailableView(
        onRetry: () => ref.read(chatProvider.notifier).retryConnection(),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.beige,
      // ── Dark Top Navigation Bar (Figma Reference) ───────────────────────
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(56),
        child: Container(
          color: const Color(0xFF1E1A16), // Dark fitting room header
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 18),
                    onPressed: () {
                      if (context.canPop()) {
                        context.pop();
                      } else {
                        context.go('/home');
                      }
                    },
                  ),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'THE Mirora',
                          style: GoogleFonts.cormorantGaramond(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                            letterSpacing: 2.0,
                          ),
                        ),
                        Text(
                          'VIRTUAL FITTING ROOM',
                          style: GoogleFonts.dmSans(
                            fontSize: 8,
                            fontWeight: FontWeight.w600,
                            color: AppColors.goldOnDark.withValues(alpha: 0.85),
                            letterSpacing: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.undo_rounded, color: Colors.white, size: 20),
                    tooltip: 'Reset Conversation',
                    onPressed: () {
                      ref.read(chatProvider.notifier).resetChat();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Chat conversation restarted'),
                          duration: Duration(seconds: 1),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.favorite_border_rounded, color: Colors.white, size: 20),
                    tooltip: 'Favorites',
                    onPressed: () => context.push('/profile/favorites'),
                  ),
                  PopupMenuButton<String>(
                    icon: const Icon(Icons.more_horiz_rounded, color: Colors.white, size: 20),
                    color: const Color(0xFF28221C),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    onSelected: (value) {
                      if (value == 'offline') {
                        ref.read(chatProvider.notifier).setOffline(true);
                      } else if (value == 'lang_en') {
                        ref.read(chatProvider.notifier).setLanguage('English');
                      } else if (value == 'lang_si') {
                        ref.read(chatProvider.notifier).setLanguage('Sinhala');
                      }
                    },
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        value: 'offline',
                        child: Text(
                          'Simulate Offline State',
                          style: GoogleFonts.dmSans(
                            color: Colors.white,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      PopupMenuItem(
                        value: chatState.language == 'English' ? 'lang_si' : 'lang_en',
                        child: Text(
                          chatState.language == 'English'
                              ? 'Switch to Sinhala (සිංහල)'
                              : 'Switch to English',
                          style: GoogleFonts.dmSans(
                            color: AppColors.goldOnDark,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),

      body: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.pagePaddingH,
            vertical: 10,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Top "Current look" Context Banner ────────────────────────
              CurrentLookBanner(
                title: chatState.currentLookTitle,
                subtitle: chatState.currentLookSubtitle,
                imageUrl: chatState.currentLookImage,
                onTap: () => context.push('/try-on'),
              ),
              const SizedBox(height: 12),

              // ── Main Large Dark Card ("Your AI Stylist") ─────────────────
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E1A16), // Dark container from Figma
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.15),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  child: Column(
                    children: [
                      // Header inside dark card
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 28,
                                height: 28,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: AppColors.goldOnDark.withValues(alpha: 0.7),
                                    width: 1,
                                  ),
                                ),
                                child: const Center(
                                  child: Icon(
                                    Icons.auto_awesome,
                                    color: AppColors.goldOnDark,
                                    size: 14,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Text(
                                'Your AI Stylist',
                                style: GoogleFonts.cormorantGaramond(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                  letterSpacing: 0.4,
                                ),
                              ),
                            ],
                          ),
                          Icon(
                            Icons.keyboard_arrow_down_rounded,
                            color: Colors.white.withValues(alpha: 0.7),
                            size: 20,
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),

                      // Messages List
                      Expanded(
                        child: ListView.builder(
                          controller: _scrollController,
                          itemCount: chatState.messages.length + (chatState.isThinking ? 1 : 0),
                          itemBuilder: (context, index) {
                            if (index < chatState.messages.length) {
                              return ChatMessageBubble(
                                message: chatState.messages[index],
                              );
                            }

                            // Thinking / Loading indicator bubble
                            return Align(
                              alignment: Alignment.centerLeft,
                              child: Container(
                                margin: const EdgeInsets.symmetric(vertical: 6),
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF28221C),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const SizedBox(
                                      width: 14,
                                      height: 14,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        valueColor: AlwaysStoppedAnimation<Color>(AppColors.gold),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Styling your recommendation...',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: Colors.white.withValues(alpha: 0.6),
                                        fontStyle: FontStyle.italic,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),

              // ── Suggested Quick-Prompt Pills ─────────────────────────────
              QuickPromptPills(
                onSelected: (prompt) {
                  ref.read(chatProvider.notifier).sendMessage(prompt);
                  _scrollToBottom();
                },
              ),
              const SizedBox(height: 10),

              // ── Message Input Bar ────────────────────────────────────────
              ChatInputBar(
                isLoading: chatState.isThinking,
                onSend: (text) {
                  ref.read(chatProvider.notifier).sendMessage(text);
                  _scrollToBottom();
                },
              ),
              const SizedBox(height: 80), // Room for bottom nav bar
            ],
          ),
        ),
      ),
    );
  }
}
