import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../services/saved_tryon_service.dart';
import '../models/saved_try_on_model.dart';
import '../providers/saved_try_on_provider.dart';

class SavedTryOnsScreen extends ConsumerStatefulWidget {
  const SavedTryOnsScreen({super.key});

  @override
  ConsumerState<SavedTryOnsScreen> createState() => _SavedTryOnsScreenState();
}

class _SavedTryOnsScreenState extends ConsumerState<SavedTryOnsScreen> {
  // Cache the token so every card can use it without re-reading secure storage.
  String? _token;

  @override
  void initState() {
    super.initState();
    _loadToken();
  }

  Future<void> _loadToken() async {
    final token = await ref.read(savedTryOnServiceProvider).getToken();
    if (mounted) setState(() => _token = token);
  }

  Future<void> _refresh() async {
    await ref.read(savedTryOnProvider.notifier).refresh();
    await _loadToken();
  }

  @override
  Widget build(BuildContext context) {
    final savedItems = ref.watch(savedTryOnProvider);
    final isLoading = ref.watch(savedTryOnLoadingProvider);
    final error = ref.watch(savedTryOnErrorProvider);

    return Scaffold(
      backgroundColor: AppColors.darkBg,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Top Navigation Bar ───────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(
                      Icons.chevron_left_rounded,
                      color: Colors.white,
                      size: 28,
                    ),
                    onPressed: () {
                      if (context.canPop()) {
                        context.pop();
                      } else {
                        context.go('/profile');
                      }
                    },
                  ),
                  Expanded(
                    child: Center(
                      child: Text(
                        'THE Mirora',
                        style: GoogleFonts.cormorantGaramond(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          letterSpacing: 2.0,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 48),
                ],
              ),
            ),

            // ── Header Text & Gold Underline ─────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${savedItems.length} looks saved',
                    style: GoogleFonts.dmSans(
                      fontSize: 12,
                      color: Colors.white.withValues(alpha: 0.5),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Saved try-ons',
                    style: GoogleFonts.dmSans(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    width: 46,
                    height: 3,
                    decoration: BoxDecoration(
                      color: AppColors.gold,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // ── Grid ─────────────────────────────────────────────────────────
            Expanded(
              child: isLoading && savedItems.isEmpty
                  ? const Center(
                      child: CircularProgressIndicator(color: AppColors.gold),
                    )
                  : error != null && savedItems.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            error,
                            textAlign: TextAlign.center,
                            style: GoogleFonts.dmSans(
                              color: Colors.white54,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextButton(
                            onPressed: _refresh,
                            child: const Text(
                              'Retry',
                              style: TextStyle(color: AppColors.gold),
                            ),
                          ),
                        ],
                      ),
                    )
                  : RefreshIndicator(
                      color: AppColors.gold,
                      backgroundColor: AppColors.darkBg,
                      onRefresh: _refresh,
                      child: GridView.builder(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppDimensions.pagePaddingH,
                          vertical: 8,
                        ),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              crossAxisSpacing: 14,
                              mainAxisSpacing: 18,
                              childAspectRatio: 0.72,
                            ),
                        itemCount: savedItems.length + 1,
                        itemBuilder: (context, index) {
                          if (index < savedItems.length) {
                            final item = savedItems[index];
                            return _SavedTryOnCard(
                              item: item,
                              token: _token,
                              onDelete: () async {
                                await ref
                                    .read(savedTryOnProvider.notifier)
                                    .remove(item.id);
                                if (!context.mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      '${item.garmentName} removed',
                                    ),
                                    backgroundColor: const Color(0xFF2D2520),
                                    behavior: SnackBarBehavior.floating,
                                  ),
                                );
                              },
                              onTap: () {
                                context.push(
                                  '/try-on-result',
                                  extra: {
                                    'garmentName': item.garmentName,
                                    'garmentImageUrl': item.imageUrl,
                                  },
                                );
                              },
                            );
                          }

                          return _NewTryOnActionCard(
                            onTap: () => context.push('/try-on'),
                          );
                        },
                      ),
                    ),
            ),

            // ── Bottom Disclaimer ─────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline_rounded,
                    size: 14,
                    color: Colors.white.withValues(alpha: 0.45),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Previews are AI estimates and may not match the real fit.',
                      style: GoogleFonts.dmSans(
                        fontSize: 11,
                        color: Colors.white.withValues(alpha: 0.45),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Saved Item Card ───────────────────────────────────────────────────────────

class _SavedTryOnCard extends StatelessWidget {
  const _SavedTryOnCard({
    required this.item,
    required this.token,
    required this.onDelete,
    required this.onTap,
  });

  final SavedTryOn item;
  final String? token;
  final VoidCallback onTap;
  final Future<void> Function() onDelete;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Image Container with Delete Button
        Expanded(
          child: GestureDetector(
            onTap: onTap,
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFFF3ECE1),
                borderRadius: BorderRadius.circular(16),
              ),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // Auth-aware image: backend /try-ons/{id}/image requires Bearer
                  token != null
                      ? Image.network(
                          item.imageUrl,
                          fit: BoxFit.cover,
                          headers: {'Authorization': 'Bearer $token'},
                          loadingBuilder: (context, child, progress) {
                            if (progress == null) return child;
                            return Container(
                              color: const Color(0xFF2A241F),
                              child: const Center(
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppColors.gold,
                                ),
                              ),
                            );
                          },
                          errorBuilder: (context, _, _) => Container(
                            color: const Color(0xFF2A241F),
                            child: const Icon(
                              Icons.checkroom_outlined,
                              color: AppColors.gold,
                              size: 32,
                            ),
                          ),
                        )
                      : Container(
                          color: const Color(0xFF2A241F),
                          child: const Center(
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.gold,
                            ),
                          ),
                        ),
                  // Delete Button on Top Right
                  Positioned(
                    top: 8,
                    right: 8,
                    child: GestureDetector(
                      onTap: onDelete,
                      child: Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.black.withValues(alpha: 0.65),
                        ),
                        child: const Icon(
                          Icons.delete_outline_rounded,
                          color: Colors.white,
                          size: 16,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),

        // Titles
        Text(
          item.garmentName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: GoogleFonts.dmSans(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          item.timeAgo,
          style: GoogleFonts.dmSans(
            fontSize: 11,
            color: Colors.white.withValues(alpha: 0.5),
          ),
        ),
      ],
    );
  }
}

// ── "New try-on" Action Card ──────────────────────────────────────────────────

class _NewTryOnActionCard extends StatelessWidget {
  const _NewTryOnActionCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: GestureDetector(
            onTap: onTap,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: const Color(0xFFF0EBE1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color(0xFF141414),
                    ),
                    child: const Icon(
                      Icons.add_rounded,
                      color: Colors.white,
                      size: 22,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'New try-on',
                    style: GoogleFonts.dmSans(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF1C1208),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Upload a full-body photo',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.dmSans(
                      fontSize: 10,
                      color: const Color(0xFF7A6B56),
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        // Empty space to align with other cards that have title + subtitle
        const SizedBox(height: 32),
      ],
    );
  }
}
