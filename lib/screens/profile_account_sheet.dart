import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'package:harvestlist/nav.dart';
import 'package:harvestlist/providers/app_state_provider.dart';
import 'package:harvestlist/theme.dart';

class ProfileAccountSheet extends StatelessWidget {
  const ProfileAccountSheet({super.key});

  static Future<void> show(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl))),
      builder: (context) => const SafeArea(child: ProfileAccountSheet()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final appState = context.watch<AppStateProvider>();

    final title = appState.isLoggedIn ? "${appState.displayName}'s Account" : 'Account';
    final badgeText = appState.isPro ? 'Pro Member' : 'Free Plan';

    return Padding(
      padding: EdgeInsets.only(
        left: AppSpacing.lg,
        right: AppSpacing.lg,
        top: AppSpacing.sm,
        bottom: MediaQuery.viewInsetsOf(context).bottom + AppSpacing.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(color: cs.primaryContainer, borderRadius: BorderRadius.circular(AppRadius.md)),
                child: Icon(Icons.person_rounded, color: cs.onPrimaryContainer),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: context.textStyles.titleLarge!.bold.withColor(cs.onSurface)),
                    const SizedBox(height: 6),
                    _PlanBadge(text: badgeText, isPro: appState.isPro),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Container(
            width: double.infinity,
            padding: AppSpacing.paddingLg,
            decoration: BoxDecoration(
              color: cs.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(AppRadius.lg),
              border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.7)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Plan & billing', style: context.textStyles.titleMedium!.bold.withColor(cs.onSurface)),
                const SizedBox(height: 6),
                Text(
                  appState.isPro ? 'You have access to Pro features.' : 'You are on the Free plan with limited features.',
                  style: context.textStyles.bodyMedium!.withColor(cs.onSurfaceVariant),
                ),
                if (!appState.isPro) ...[
                  const SizedBox(height: AppSpacing.md),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () {
                        final router = GoRouter.of(context);
                        context.pop();
                        Future.microtask(() => router.push(AppRoutes.premiumUpgrade));
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: cs.primary,
                        foregroundColor: cs.onPrimary,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
                      ),
                      icon: const Icon(Icons.workspace_premium_rounded),
                      label: Text('Upgrade to PrepCart Pro', style: context.textStyles.labelLarge!.bold),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () {
                try {
                  final router = GoRouter.of(context);
                  if (appState.isLoggedIn) appState.mockLogOut();

                  context.pop();
                  Future.microtask(() => router.push(AppRoutes.authentication));
                } catch (e) {
                  debugPrint('ProfileAccountSheet log out navigation failed: $e');
                }
              },
              style: OutlinedButton.styleFrom(
                foregroundColor: cs.onSurface,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
              ),
              icon: Icon(appState.isLoggedIn ? Icons.logout_rounded : Icons.login_rounded, color: cs.onSurface),
              label: Text(appState.isLoggedIn ? 'Log Out' : 'Log In / Create Account', style: context.textStyles.labelLarge!.bold.withColor(cs.onSurface)),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
      ),
    );
  }
}

class _PlanBadge extends StatelessWidget {
  final String text;
  final bool isPro;

  const _PlanBadge({required this.text, required this.isPro});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final bg = isPro ? cs.primary : cs.surfaceContainerHighest;
    final fg = isPro ? cs.onPrimary : cs.onSurfaceVariant;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(999), border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.7))),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(isPro ? Icons.verified_rounded : Icons.lock_open_rounded, size: 16, color: fg),
          const SizedBox(width: 6),
          Text(text, style: context.textStyles.labelMedium!.bold.withColor(fg)),
        ],
      ),
    );
  }
}
