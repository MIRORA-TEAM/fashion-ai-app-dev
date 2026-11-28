import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  static const List<_FaqItem> _faqs = [
    _FaqItem(
      question: 'How does Virtual Try-On work?',
      answer: 'Upload a photo of yourself and select any garment. Our AI model digitally places the item on your photo so you can see how it looks before buying — no fitting room needed.',
    ),
    _FaqItem(
      question: 'Can I return an item?',
      answer: 'Yes! We offer free returns within 7 days of delivery. Go to My Orders, select the order, and tap "Need Help?" to start a return request.',
    ),
    _FaqItem(
      question: 'How long does delivery take?',
      answer: 'Standard delivery takes 2–4 working days (Rs. 350). Express delivery arrives the next day (Rs. 750). Both options are available at checkout.',
    ),
    _FaqItem(
      question: 'How do I track my order?',
      answer: 'Go to Profile → My Orders, select your order, and tap "Track Order". You\'ll see a live status of where your package is.',
    ),
    _FaqItem(
      question: 'What payment methods do you accept?',
      answer: 'We accept Credit/Debit Cards, Cash on Delivery, and Mobile Wallets. All card transactions are secured via SSL encryption.',
    ),
    _FaqItem(
      question: 'How do I become a seller on MIRORA?',
      answer: 'Go to Profile → Seller Portal and set up your seller account. You can list products, manage inventory, and track orders all from the seller dashboard.',
    ),
    _FaqItem(
      question: 'Is my payment information safe?',
      answer: 'Yes. We never store raw card details. All transactions go through a PCI-DSS compliant payment gateway.',
    ),
    _FaqItem(
      question: 'Can I change or cancel my order?',
      answer: 'Orders can be cancelled before they are shipped. Go to My Orders and tap "Contact Seller" or "Need Help?" for assistance with changes.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.beige,
      appBar: AppBar(
        backgroundColor: AppColors.beige,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: AppColors.textDark,
            size: 20,
          ),
          onPressed: () => context.pop(),
        ),
        title: const Text(
          'Help & Support',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.textDark,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.pagePaddingH,
          vertical: 8,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Hero Banner ────────────────────────────────────────────────
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFF1E1A16),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.headset_mic_rounded,
                    color: AppColors.goldOnDark,
                    size: 32,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'How can we help?',
                    style: GoogleFonts.cormorantGaramond(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Browse FAQs below or reach out directly.',
                    style: GoogleFonts.dmSans(
                      fontSize: 13,
                      color: Colors.white.withValues(alpha: 0.65),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // ── Quick Contact Buttons ──────────────────────────────────────
            Text(
              'CONTACT US',
              style: GoogleFonts.dmSans(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.2,
                color: AppColors.textMedium,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _ContactButton(
                    icon: Icons.chat_bubble_outline_rounded,
                    label: 'Live Chat',
                    subtitle: 'Avg. 2 min reply',
                    onTap: () => context.push('/chat'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _ContactButton(
                    icon: Icons.email_outlined,
                    label: 'Email Us',
                    subtitle: 'support@mirora.lk',
                    onTap: () {},
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _ContactButton(
                    icon: Icons.phone_outlined,
                    label: 'Call Us',
                    subtitle: '+94 11 234 5678',
                    onTap: () {},
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _ContactButton(
                    icon: Icons.inventory_2_outlined,
                    label: 'My Orders',
                    subtitle: 'Track & manage',
                    onTap: () => context.push('/orders'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 28),

            // ── FAQs ───────────────────────────────────────────────────────
            Text(
              'FREQUENTLY ASKED QUESTIONS',
              style: GoogleFonts.dmSans(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.2,
                color: AppColors.textMedium,
              ),
            ),
            const SizedBox(height: 10),
            ..._faqs.map((faq) => _FaqTile(item: faq)),
            const SizedBox(height: 28),

            // ── App Version ────────────────────────────────────────────────
            Center(
              child: Text(
                'MIRORA v1.0.0  •  SE303.3 Project',
                style: GoogleFonts.dmSans(
                  fontSize: 11,
                  color: AppColors.textMedium,
                ),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}

// ── Contact Button ───────────────────────────────────────────────────────────

class _ContactButton extends StatelessWidget {
  const _ContactButton({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFFEFE6D5),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.divider),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: AppColors.gold, size: 22),
            const SizedBox(height: 8),
            Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: const TextStyle(fontSize: 11, color: AppColors.textMedium),
            ),
          ],
        ),
      ),
    );
  }
}

// ── FAQ Tile ─────────────────────────────────────────────────────────────────

class _FaqItem {
  const _FaqItem({required this.question, required this.answer});
  final String question;
  final String answer;
}

class _FaqTile extends StatefulWidget {
  const _FaqTile({required this.item});
  final _FaqItem item;

  @override
  State<_FaqTile> createState() => _FaqTileState();
}

class _FaqTileState extends State<_FaqTile> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => setState(() => _expanded = !_expanded),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: _expanded ? const Color(0xFFE9DEC9) : const Color(0xFFEFE6D5),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: _expanded ? AppColors.gold : AppColors.divider,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    widget.item.question,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: _expanded
                          ? AppColors.textDark
                          : AppColors.textDark,
                    ),
                  ),
                ),
                Icon(
                  _expanded
                      ? Icons.keyboard_arrow_up_rounded
                      : Icons.keyboard_arrow_down_rounded,
                  color: AppColors.gold,
                  size: 20,
                ),
              ],
            ),
            if (_expanded) ...[
              const SizedBox(height: 10),
              const Divider(height: 1, color: AppColors.divider),
              const SizedBox(height: 10),
              Text(
                widget.item.answer,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.textMedium,
                  height: 1.55,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
