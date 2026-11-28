import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../shared/widgets/mirora_button.dart';
import '../../../shared/widgets/mirora_text_field.dart';
import '../../auth/providers/auth_provider.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _nameController = TextEditingController(text: 'Your Name');
  final _phoneController = TextEditingController(text: '071 234 5678');
  String _selectedStyle = 'Casual';
  String _selectedLanguage = 'English';

  static const List<(String, IconData)> _styles = [
    ('Casual', Icons.checkroom_outlined),
    ('Formal', Icons.business_center_outlined),
    ('Traditional', Icons.temple_buddhist_outlined),
  ];

  static const List<String> _languages = ['English', 'Sinhala'];

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.beige,
      appBar: AppBar(
        backgroundColor: AppColors.beige,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.textDark, size: 20),
          onPressed: () => context.pop(),
        ),
        title: const Text(
          'Edit Profile',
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
          vertical: 16,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Change Photo Header ────────────────────────────────────────
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFFE5D7BE),
                borderRadius: BorderRadius.circular(AppDimensions.cardRadius),
              ),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.gold, width: 1.5),
                      image: const DecorationImage(
                        image: NetworkImage(
                          'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=200&q=80',
                        ),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  const Icon(Icons.camera_alt_outlined, color: AppColors.gold, size: 20),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Change photo',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textDark,
                      ),
                    ),
                  ),
                  const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: AppColors.textDark),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // ── Full Name ──────────────────────────────────────────────────
            Row(
              children: [
                const Icon(Icons.person_outline, size: 18, color: AppColors.textMedium),
                const SizedBox(width: 8),
                Text('Full name', style: AppTextStyles.titleMedium),
              ],
            ),
            const SizedBox(height: 8),
            MiroraTextField(
              hint: 'Your name',
              controller: _nameController,
            ),
            const SizedBox(height: 20),

            // ── Phone Number ───────────────────────────────────────────────
            Row(
              children: [
                const Icon(Icons.phone_outlined, size: 18, color: AppColors.textMedium),
                const SizedBox(width: 8),
                Text('Phone number', style: AppTextStyles.titleMedium),
              ],
            ),
            const SizedBox(height: 8),
            MiroraTextField(
              hint: '07X XXX XXXX',
              controller: _phoneController,
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 24),

            // ── Style Preferences ──────────────────────────────────────────
            Row(
              children: [
                const Icon(Icons.checkroom_outlined, size: 18, color: AppColors.textMedium),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Style Preferences', style: AppTextStyles.titleMedium),
                    const Text(
                      'Choose your preferred style',
                      style: TextStyle(fontSize: 11, color: AppColors.textMedium),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: _styles.map((style) {
                final isSelected = _selectedStyle == style.$1;
                return GestureDetector(
                  onTap: () => setState(() => _selectedStyle = style.$1),
                  child: Container(
                    margin: const EdgeInsets.only(right: 10),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.goldButton : Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: isSelected
                          ? null
                          : Border.all(color: AppColors.divider),
                    ),
                    child: Row(
                      children: [
                        if (isSelected)
                          const Icon(Icons.check, size: 14, color: Colors.white)
                        else
                          Icon(style.$2, size: 14, color: AppColors.textDark),
                        const SizedBox(width: 6),
                        Text(
                          style.$1,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                            color: isSelected ? Colors.white : AppColors.textDark,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),

            // ── App Language ───────────────────────────────────────────────
            Row(
              children: [
                const Icon(Icons.language_rounded, size: 18, color: AppColors.textMedium),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('App Language', style: AppTextStyles.titleMedium),
                    const Text(
                      'Select your preferred language',
                      style: TextStyle(fontSize: 11, color: AppColors.textMedium),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: _languages.map((lang) {
                final isSelected = _selectedLanguage == lang;
                return GestureDetector(
                  onTap: () => setState(() => _selectedLanguage = lang),
                  child: Container(
                    margin: const EdgeInsets.only(right: 10),
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.goldButton : Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: isSelected
                          ? null
                          : Border.all(color: AppColors.divider),
                    ),
                    child: Row(
                      children: [
                        if (isSelected)
                          const Padding(
                            padding: EdgeInsets.only(right: 6),
                            child: Icon(Icons.check, size: 14, color: Colors.white),
                          ),
                        Text(
                          lang,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                            color: isSelected ? Colors.white : AppColors.textDark,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 36),

            // ── Save Changes ───────────────────────────────────────────────
            MiroraButton(
              label: 'Save Changes',
              onPressed: () {
                final currentUser = ref.read(authStateProvider).user;
                if (currentUser != null) {
                  ref.read(authStateProvider.notifier).updateUser(
                    currentUser.copyWith(
                      name: _nameController.text.trim(),
                      phone: _phoneController.text.trim(),
                      stylePreferences: [_selectedStyle],
                      preferredLanguage: _selectedLanguage,
                    ),
                  );
                }
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Profile updated successfully!'),
                    backgroundColor: AppColors.goldButton,
                  ),
                );
                context.pop();
              },
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}
