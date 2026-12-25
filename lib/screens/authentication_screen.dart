import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'package:harvestlist/nav.dart';
import 'package:harvestlist/providers/app_state_provider.dart';
import 'package:harvestlist/theme.dart';

class AuthenticationScreen extends StatefulWidget {
  const AuthenticationScreen({super.key, this.initialTabIndex = 0});

  final int initialTabIndex;

  @override
  State<AuthenticationScreen> createState() => _AuthenticationScreenState();
}

class _AuthenticationScreenState extends State<AuthenticationScreen> {
  final _loginEmailController = TextEditingController(text: 'josh@example.com');
  final _loginPasswordController = TextEditingController(text: 'password123');

  final _signupEmailController = TextEditingController(text: 'josh@example.com');
  final _signupPasswordController = TextEditingController(text: 'password123');

  bool _obscureLogin = true;
  bool _obscureSignup = true;

  @override
  void dispose() {
    _loginEmailController.dispose();
    _loginPasswordController.dispose();
    _signupEmailController.dispose();
    _signupPasswordController.dispose();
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

  Future<void> _completeAuth({required String email, required bool isSignup}) async {
    final appState = context.read<AppStateProvider>();
    try {
      final displayName = _displayNameFromEmail(email);
      appState.mockLogIn(displayName: displayName);
      appState.mockSetPro(false);

      if (!mounted) return;
      _showMockSnack(isSignup ? 'Mock Action: Free account created. Welcome, $displayName!' : 'Mock Action: Signed in successfully.');
      context.go(AppRoutes.home);
    } catch (e) {
      debugPrint('AuthenticationScreen auth failed: $e');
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
        appBar: AppBar(
          backgroundColor: cs.surface,
          foregroundColor: cs.onSurface,
          elevation: 0,
          centerTitle: false,
          title: Text('Account', style: context.textStyles.titleLarge!.bold.withColor(cs.onSurface)),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(54),
            child: Padding(
              padding: const EdgeInsets.only(left: AppSpacing.lg, right: AppSpacing.lg, bottom: AppSpacing.sm),
              child: Container(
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
                    Tab(text: 'Create Free Account'),
                  ],
                ),
              ),
            ),
          ),
        ),
        body: TabBarView(
          children: [
            _AuthTab(
              title: 'Welcome back',
              subtitle: 'Sign in to continue planning meals and building carts.',
              emailController: _loginEmailController,
              passwordController: _loginPasswordController,
              obscurePassword: _obscureLogin,
              onToggleObscure: () => setState(() => _obscureLogin = !_obscureLogin),
              primaryLabel: 'Log In',
              onPrimaryPressed: () => _completeAuth(email: _loginEmailController.text, isSignup: false),
              onApple: () => _showMockSnack('Mock Action: Apple sign-in tapped.'),
              onGoogle: () => _showMockSnack('Mock Action: Google sign-in tapped.'),
            ),
            _AuthTab(
              title: 'Create your free account',
              subtitle: 'Get started in under a minute — upgrade anytime.',
              emailController: _signupEmailController,
              passwordController: _signupPasswordController,
              obscurePassword: _obscureSignup,
              onToggleObscure: () => setState(() => _obscureSignup = !_obscureSignup),
              primaryLabel: 'Create Free Account',
              onPrimaryPressed: () => _completeAuth(email: _signupEmailController.text, isSignup: true),
              onApple: () => _showMockSnack('Mock Action: Apple sign-up tapped.'),
              onGoogle: () => _showMockSnack('Mock Action: Google sign-up tapped.'),
            ),
          ],
        ),
        bottomNavigationBar: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.lg),
            child: Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: cs.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(AppRadius.lg),
                border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.6)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline_rounded, color: cs.onSurfaceVariant, size: 18),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      'Free account includes: Unlimited Grocery Lists & Single-Store Comparisons.',
                      style: context.textStyles.bodySmall!.withColor(cs.onSurfaceVariant).copyWith(height: 1.35),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AuthTab extends StatelessWidget {
  const _AuthTab({
    required this.title,
    required this.subtitle,
    required this.emailController,
    required this.passwordController,
    required this.obscurePassword,
    required this.onToggleObscure,
    required this.primaryLabel,
    required this.onPrimaryPressed,
    required this.onApple,
    required this.onGoogle,
  });

  final String title;
  final String subtitle;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final bool obscurePassword;
  final VoidCallback onToggleObscure;
  final String primaryLabel;
  final VoidCallback onPrimaryPressed;
  final VoidCallback onApple;
  final VoidCallback onGoogle;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return SafeArea(
      top: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, 120),
        children: [
          Text(title, style: context.textStyles.headlineSmall!.bold.withColor(cs.onSurface)),
          const SizedBox(height: 6),
          Text(subtitle, style: context.textStyles.bodyMedium!.withColor(cs.onSurfaceVariant)),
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
              onPressed: onPrimaryPressed,
              style: FilledButton.styleFrom(
                backgroundColor: cs.primary,
                foregroundColor: cs.onPrimary,
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
              ),
              child: Text(primaryLabel, style: context.textStyles.labelLarge!.bold),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onApple,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: cs.onSurface,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
                  ),
                  icon: Icon(Icons.apple, color: cs.onSurface),
                  label: Text('Apple', style: context.textStyles.labelLarge!.bold.withColor(cs.onSurface)),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onGoogle,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: cs.onSurface,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
                  ),
                  icon: Icon(Icons.g_mobiledata_rounded, color: cs.onSurface),
                  label: Text('Google', style: context.textStyles.labelLarge!.bold.withColor(cs.onSurface)),
                ),
              ),
            ],
          ),
        ],
      ),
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
