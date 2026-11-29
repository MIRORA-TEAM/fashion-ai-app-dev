import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';

/// Collapsible AI Stylist Drawer matching the Figma reference design.
/// Dark surface `#1A1612` with fashion styling advice and inline prompt input.
class AiStylistDrawer extends StatefulWidget {
  const AiStylistDrawer({
    super.key,
    this.initialAdvice =
        'Pair this blouse with ivory trousers and gold-tone accessories for an evening look.',
  });

  final String initialAdvice;

  @override
  State<AiStylistDrawer> createState() => _AiStylistDrawerState();
}

class _AiStylistDrawerState extends State<AiStylistDrawer> {
  final TextEditingController _promptController = TextEditingController();
  bool _isExpanded = true;
  late String _currentAdvice;

  @override
  void initState() {
    super.initState();
    _currentAdvice = widget.initialAdvice;
  }

  @override
  void dispose() {
    _promptController.dispose();
    super.dispose();
  }

  void _sendPrompt() {
    final text = _promptController.text.trim();
    if (text.isEmpty) return;

    setState(() {
      _currentAdvice =
          'Stylist suggestion for "$text": Complement this outfit with neutral tones and understated luxury textures.';
      _promptController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1E1A16), // Dark stylist card from Figma
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 12,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // ── Header Row ──────────────────────────────────────────────────
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => setState(() => _isExpanded = !_isExpanded),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      width: 26,
                      height: 26,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.goldOnDark.withValues(alpha: 0.6),
                          width: 1,
                        ),
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.auto_awesome,
                          color: AppColors.goldOnDark,
                          size: 13,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Text(
                      'Your AI Stylist',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ],
                ),
                Icon(
                  _isExpanded
                      ? Icons.keyboard_arrow_down_rounded
                      : Icons.keyboard_arrow_up_rounded,
                  color: Colors.white.withValues(alpha: 0.7),
                  size: 20,
                ),
              ],
            ),
          ),

          if (_isExpanded) ...[
            const SizedBox(height: 10),

            // ── Stylist Recommendation Text ───────────────────────────────
            Text(
              _currentAdvice,
              style: TextStyle(
                fontSize: 12,
                color: Colors.white.withValues(alpha: 0.75),
                height: 1.4,
              ),
            ),
            const SizedBox(height: 12),

            // ── Inline Prompt Input ───────────────────────────────────────
            Container(
              height: 42,
              decoration: BoxDecoration(
                color: const Color(0xFF14120E),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.12),
                  width: 0.8,
                ),
              ),
              child: Row(
                children: [
                  const SizedBox(width: 14),
                  Expanded(
                    child: TextField(
                      controller: _promptController,
                      onSubmitted: (_) => _sendPrompt(),
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.white,
                      ),
                      decoration: InputDecoration(
                        isDense: true,
                        contentPadding: EdgeInsets.zero,
                        hintText: 'Ask your stylist...',
                        hintStyle: TextStyle(
                          fontSize: 12,
                          color: Colors.white.withValues(alpha: 0.4),
                        ),
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: _sendPrompt,
                    child: Container(
                      width: 32,
                      height: 32,
                      margin: const EdgeInsets.only(right: 5),
                      decoration: const BoxDecoration(
                        color: AppColors.goldOnDark,
                        shape: BoxShape.circle,
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.arrow_upward_rounded,
                          color: Colors.black,
                          size: 16,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
