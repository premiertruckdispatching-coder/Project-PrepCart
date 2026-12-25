import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'package:harvestlist/nav.dart';
import 'package:harvestlist/providers/app_state_provider.dart';
import 'package:harvestlist/theme.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key, this.initialTabIndex = 0});

  final int initialTabIndex;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _emailController = TextEditingController(text: 'josh@example.com');
  final _passwordController = TextEditingController(text: 'password123');

  bool _obscure = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  String _displayNameFromEmail(String email) {
    final trimmed = email.trim();
    if (trimmed.isEmpty) return 'Josh';
    final local = trimmed.split('@').first;
    if (local.trim().isEmpty) return 'Josh';
    final withSpaces = local.replaceAll(RegExp(r'[._-]+'), ' ').trim();
    if (withSpaces.isEmpty) return 'Josh';
    return withSpaces.split(' ').where((p) => p.isNotEmpty).map((p) => p[0].toUpperCase() + p.substring(1)).join(' ');
  }

  void _showMockSnack(String message) {
    final cs = Theme.of(context).colorScheme;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: cs.secondaryContainer,
        showCloseIcon: true,
        closeIconColor: cs.onSecondaryContainer,
      ),
    );
  }

  Future<void> _continue() async {
    final appState = context.read<AppStateProvider>();
    final tabIndex = DefaultTabController.of(context).index;
    try {
      final email = _emailController.text;
      final displayName = _displayNameFromEmail(email);

      appState.mockLogIn(displayName: displayName);
      appState.mockSetPro(false);

      if (!mounted) return;
      _showMockSnack(tabIndex == 1 ? 'Mock Action: Free account created. Welcome, $displayName!' : 'Mock Action: Signed in successfully.');
      context.go(AppRoutes.home);
    } catch (e) {
      debugPrint('AuthScreen continue failed: $e');
      if (!mounted) return;
      _showMockSnack('Mock Action: Authentication failed. Please try again.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return DefaultTabController(
      length: 2,
      initialIndex: widget.initialTabIndex.clamp(0, 1),
      child: Scaffold(
        backgroundColor: cs.surface,
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        IconButton(
                          onPressed: () => context.go(AppRoutes.home),
                          icon: Icon(Icons.close_rounded, color: cs.onSurface),
                          tooltip: 'Close',
                        ),
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: cs.primary,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(Icons.shopping_basket_rounded, color: cs.onPrimary),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('PrepCart', style: context.textStyles.headlineSmall!.bold.withColor(cs.onSurface)),
                              const SizedBox(height: 2),
                              Text('Smart Meal Planning & Grocery Savings', style: context.textStyles.bodySmall!.withColor(cs.onSurfaceVariant)),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Container(
                      decoration: BoxDecoration(
                        color: cs.surfaceContainerLowest,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.6)),
                      ),
                      child: TabBar(
                        dividerColor: Colors.transparent,
                        indicatorSize: TabBarIndicatorSize.tab,
                        indicator: BoxDecoration(color: cs.primary, borderRadius: BorderRadius.circular(999)),
                        labelColor: cs.onPrimary,
                        unselectedLabelColor: cs.onSurfaceVariant,
                        labelStyle: context.textStyles.labelLarge!.bold,
                        unselectedLabelStyle: context.textStyles.labelLarge!.bold,
                        tabs: const [
                          Tab(text: 'Log In'),
                          Tab(text: 'Create Account'),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: TabBarView(
                  children: [
                    _AuthBody(
                      emailController: _emailController,
                      passwordController: _passwordController,
                      obscurePassword: _obscure,
                      onToggleObscure: () => setState(() => _obscure = !_obscure),
                      onApple: () => _showMockSnack('Mock Action: Apple sign-in tapped.'),
                      onGoogle: () => _showMockSnack('Mock Action: Google sign-in tapped.'),
                      onContinue: _continue,
                      footerText: "By signing up, you agree to PrepCart's Terms of Service and Privacy Policy.",
                    ),
                    _AuthBody(
                      emailController: _emailController,
                      passwordController: _passwordController,
                      obscurePassword: _obscure,
                      onToggleObscure: () => setState(() => _obscure = !_obscure),
                      onApple: () => _showMockSnack('Mock Action: Apple sign-up tapped.'),
                      onGoogle: () => _showMockSnack('Mock Action: Google sign-up tapped.'),
                      onContinue: _continue,
                      footerText: "By signing up, you agree to PrepCart's Terms of Service and Privacy Policy.",
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AuthBody extends StatelessWidget {
  const _AuthBody({
    required this.emailController,
    required this.passwordController,
    required this.obscurePassword,
    required this.onToggleObscure,
    required this.onApple,
    required this.onGoogle,
    required this.onContinue,
    required this.footerText,
  });

  final TextEditingController emailController;
  final TextEditingController passwordController;
  final bool obscurePassword;
  final VoidCallback onToggleObscure;
  final VoidCallback onApple;
  final VoidCallback onGoogle;
  final VoidCallback onContinue;
  final String footerText;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return ListView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.lg),
      children: [
        const SizedBox(height: AppSpacing.md),
        _SocialButton(
          label: 'Continue with Apple',
          icon: Icons.apple,
          onPressed: onApple,
        ),
        const SizedBox(height: AppSpacing.md),
        _SocialButton(
          label: 'Continue with Google',
          icon: Icons.g_mobiledata_rounded,
          onPressed: onGoogle,
        ),
        const SizedBox(height: AppSpacing.lg),
        Row(
          children: [
            Expanded(child: Divider(color: cs.outlineVariant.withValues(alpha: 0.8), height: 1)),
            const SizedBox(width: AppSpacing.md),
            Text('or continue with email', style: context.textStyles.labelMedium!.withColor(cs.onSurfaceVariant)),
            const SizedBox(width: AppSpacing.md),
            Expanded(child: Divider(color: cs.outlineVariant.withValues(alpha: 0.8), height: 1)),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        _AuthField(
          label: 'Email Address',
          controller: emailController,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
          prefixIcon: Icons.alternate_email_rounded,
        ),
        const SizedBox(height: AppSpacing.md),
        _AuthField(
          label: 'Password',
          controller: passwordController,
          obscureText: obscurePassword,
          textInputAction: TextInputAction.done,
          prefixIcon: Icons.lock_outline_rounded,
          suffixIcon: obscurePassword ? Icons.visibility_rounded : Icons.visibility_off_rounded,
          onSuffixTap: onToggleObscure,
        ),
        const SizedBox(height: AppSpacing.lg),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: onContinue,
            style: FilledButton.styleFrom(
              backgroundColor: cs.primary,
              foregroundColor: cs.onPrimary,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
            ),
            child: Text('Continue', style: context.textStyles.labelLarge!.bold),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
          child: Text(
            'Free account includes: Unlimited Grocery Lists & Single-Store Comparisons.',
            style: context.textStyles.bodySmall!.withColor(cs.onSurfaceVariant).copyWith(height: 1.35),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
          child: Text(
            footerText,
            style: context.textStyles.bodySmall!.withColor(cs.onSurfaceVariant).copyWith(height: 1.35),
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }
}

class _SocialButton extends StatelessWidget {
  const _SocialButton({required this.label, required this.icon, required this.onPressed});

  final String label;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return OutlinedButton.icon(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: cs.onSurface,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
        side: BorderSide(color: cs.outlineVariant.withValues(alpha: 0.8)),
      ),
      icon: Icon(icon, color: cs.onSurface, size: 22),
      label: Text(label, style: context.textStyles.labelLarge!.bold.withColor(cs.onSurface)),
    );
  }
}

class _AuthField extends StatelessWidget {
  const _AuthField({
    required this.label,
    required this.controller,
    this.keyboardType,
    this.textInputAction,
    this.obscureText = false,
    required this.prefixIcon,
    this.suffixIcon,
    this.onSuffixTap,
  });

  final String label;
  final TextEditingController controller;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final bool obscureText;
  final IconData prefixIcon;
  final IconData? suffixIcon;
  final VoidCallback? onSuffixTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      obscureText: obscureText,
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: cs.surfaceContainerLowest,
        prefixIcon: Icon(prefixIcon, color: cs.onSurfaceVariant),
        suffixIcon: suffixIcon == null
            ? null
            : IconButton(
                onPressed: onSuffixTap,
                icon: Icon(suffixIcon, color: cs.onSurfaceVariant),
                tooltip: obscureText ? 'Show password' : 'Hide password',
              ),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppRadius.lg), borderSide: BorderSide(color: cs.outlineVariant.withValues(alpha: 0.6))),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(AppRadius.lg), borderSide: BorderSide(color: cs.outlineVariant.withValues(alpha: 0.6))),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(AppRadius.lg), borderSide: BorderSide(color: cs.primary.withValues(alpha: 0.8), width: 1.4)),
      ),
    );
  }
}
