import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../shared/widgets/mirora_button.dart';
import '../../../shared/widgets/mirora_text_field.dart';
import '../providers/auth_provider.dart';
import '../widgets/auth_header.dart';

/// Login screen matching the MIRORA Figma design.
/// Warm beige background, fashion banner header, email/password form.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _onLogin() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    await ref.read(authStateProvider.notifier).login(
          email: _emailController.text.trim(),
          password: _passwordController.text,
        );
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authStateProvider);

    // Navigate on successful auth based on role
    ref.listen<AuthState>(authStateProvider, (_, next) {
      if (next.isAuthenticated) {
        if (next.isSeller) {
          context.go('/seller/dashboard');
        } else {
          context.go('/home');
        }
      }
    });

    return Scaffold(
      backgroundColor: AppColors.beige,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Fashion Banner Header ───────────────────────────────────
            const FashionBannerHeader(),

            // ── Form Content ────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.pagePaddingH,
                vertical: AppDimensions.pagePaddingV,
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // "AI Virtual Fashion Studio" label
                    Text('AI Virtual Fashion Studio',
                        style: AppTextStyles.labelGold),
                    const SizedBox(height: 6),

                    // "Welcome Back" heading
                    RichText(
                      text: TextSpan(
                        style: AppTextStyles.headlineLarge,
                        children: const [
                          TextSpan(text: 'Welcome\n'),
                          TextSpan(
                            text: 'Back',
                            style: TextStyle(color: AppColors.gold),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Log in to try on clothes with AI.',
                      style: AppTextStyles.bodyMedium,
                    ),
                    const SizedBox(height: 28),

                    // Error banner
                    if (authState.status == AuthStatus.error) ...[
                      AuthErrorBanner(message: authState.errorMessage ?? ''),
                      const SizedBox(height: 16),
                    ],

                    // Email field
                    Text('Email', style: AppTextStyles.titleMedium),
                    const SizedBox(height: 8),
                    MiroraTextField(
                      hint: 'you@example.com',
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) {
                          return 'Email is required';
                        }
                        if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(v)) {
                          return 'Enter a valid email address';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // Password field + Forgot
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Password', style: AppTextStyles.titleMedium),
                        TextButton(
                          onPressed: () => context.push('/forgot-password'),
                          style: TextButton.styleFrom(
                            padding: EdgeInsets.zero,
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          child: Text('Forgot Password ?',
                              style: AppTextStyles.labelGold),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    MiroraTextField(
                      hint: '••••••••',
                      controller: _passwordController,
                      isPassword: true,
                      textInputAction: TextInputAction.done,
                      onFieldSubmitted: (_) => _onLogin(),
                      validator: (v) {
                        if (v == null || v.isEmpty) return 'Password is required';
                        if (v.length < 6) return 'Minimum 6 characters';
                        return null;
                      },
                    ),
                    const SizedBox(height: 28),

                    // Log In button
                    MiroraButton(
                      label: 'Log in',
                      onPressed: authState.isLoading ? null : _onLogin,
                      isLoading: authState.isLoading,
                      hasArrow: true,
                    ),
                    const SizedBox(height: 20),

                    // Divider
                    const OrDivider(),
                    const SizedBox(height: 20),

                    // Social login row
                    const SocialLoginRow(),
                    const SizedBox(height: 28),

                    // Sign Up link
                    Center(
                      child: RichText(
                        text: TextSpan(
                          style: AppTextStyles.bodyMedium,
                          children: [
                            const TextSpan(text: "Don't have an account ? "),
                            WidgetSpan(
                              child: GestureDetector(
                                onTap: () => context.go('/register'),
                                child: Text(
                                  'Sign Up',
                                  style: AppTextStyles.labelGold.copyWith(
                                    decoration: TextDecoration.underline,
                                    decorationColor: AppColors.gold,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
