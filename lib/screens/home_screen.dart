import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'package:harvestlist/nav.dart';
import 'package:harvestlist/providers/app_state_provider.dart';
import 'package:harvestlist/theme.dart';
import 'package:harvestlist/screens/profile_account_sheet.dart';
import 'package:harvestlist/widgets/location_zip_badge.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: cs.surfaceContainerLowest.withValues(alpha: 0.75),
      body: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: AppSpacing.paddingLg,
              decoration: BoxDecoration(
                color: cs.primaryContainer,
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(AppRadius.xl),
                  bottomRight: Radius.circular(AppRadius.xl),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(color: cs.surface.withValues(alpha: 0.45), borderRadius: BorderRadius.circular(AppRadius.md)),
                    child: Icon(Icons.home_rounded, color: cs.onPrimaryContainer),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('PrepCart', style: context.textStyles.headlineMedium!.bold.withColor(cs.onPrimaryContainer)),
                        const SizedBox(height: 4),
                        Text('Your week at a glance', style: context.textStyles.bodyMedium!.withColor(cs.onPrimaryContainer.withValues(alpha: 0.8))),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  LocationZipBadge(
                    foregroundColor: cs.onPrimaryContainer,
                    backgroundColor: cs.surface.withValues(alpha: 0.28),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    onPressed: () => ProfileAccountSheet.show(context),
                    icon: Icon(Icons.person_outline_rounded, color: cs.onPrimaryContainer),
                    tooltip: 'Profile & Plan',
                    splashColor: Colors.transparent,
                    highlightColor: Colors.transparent,
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: AppSpacing.paddingLg,
                children: [
                  DashboardCard(
                    title: 'Quick Savings',
                    subtitle: "This week\'s estimated savings",
                    leadingIcon: Icons.savings_outlined,
                    onTap: () => context.go(AppRoutes.savings),
                    child: const _QuickSavingsCardBody(),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  DashboardCard(
                    title: 'Current Grocery List',
                    subtitle: 'Next items to buy',
                    leadingIcon: Icons.shopping_basket_outlined,
                    onTap: () => context.go(AppRoutes.groceries),
                    child: const _GroceryPreviewCardBody(),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  DashboardCard(
                    title: "Today\'s Meals",
                    subtitle: 'Breakfast · Lunch · Dinner',
                    leadingIcon: Icons.calendar_month_outlined,
                    onTap: () => context.go(AppRoutes.mealPlanner),
                    child: const _TodaysMealsCardBody(),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DashboardCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData leadingIcon;
  final Widget child;
  final VoidCallback onTap;

  const DashboardCard({super.key, required this.title, required this.subtitle, required this.leadingIcon, required this.child, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Material(
      color: cs.surface,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: InkWell(
        onTap: onTap,
        splashColor: Colors.transparent,
        highlightColor: Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: Container(
          padding: AppSpacing.paddingLg,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.6)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(color: cs.primaryContainer, borderRadius: BorderRadius.circular(AppRadius.md)),
                    child: Icon(leadingIcon, color: cs.onPrimaryContainer),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: context.textStyles.titleMedium!.bold.withColor(cs.onSurface)),
                        const SizedBox(height: 2),
                        Text(subtitle, style: context.textStyles.bodySmall!.withColor(cs.onSurfaceVariant)),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right, color: cs.onSurfaceVariant),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              child,
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickSavingsCardBody extends StatelessWidget {
  const _QuickSavingsCardBody();

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Container(
      padding: AppSpacing.paddingMd,
      decoration: BoxDecoration(color: cs.primaryContainer.withValues(alpha: 0.35), borderRadius: BorderRadius.circular(AppRadius.md)),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('\$58.30', style: context.textStyles.headlineSmall!.bold.withColor(cs.onSurface)),
                const SizedBox(height: 2),
                Text('Estimated saved vs. last week', style: context.textStyles.bodySmall!.withColor(cs.onSurfaceVariant)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(color: cs.surface, borderRadius: BorderRadius.circular(999), border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.6))),
            child: Row(
              children: [
                Icon(Icons.trending_up, size: 18, color: cs.tertiary),
                const SizedBox(width: 6),
                Text('+12%', style: context.textStyles.labelLarge!.bold.withColor(cs.onSurface)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GroceryPreviewCardBody extends StatelessWidget {
  const _GroceryPreviewCardBody();

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Consumer<AppStateProvider>(
      builder: (context, appState, _) {
        final items = appState.groceryList;
        final preview = items.take(3).toList();
        final progress = items.isEmpty ? 0.0 : (preview.length / items.length).clamp(0.0, 1.0);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (items.isEmpty)
              InkWell(
                onTap: () => context.go(AppRoutes.groceries),
                splashColor: Colors.transparent,
                highlightColor: Colors.transparent,
                borderRadius: BorderRadius.circular(AppRadius.md),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.lg),
                  decoration: BoxDecoration(
                    color: cs.primaryContainer.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    border: Border.all(color: cs.primary.withValues(alpha: 0.25)),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(color: cs.surface.withValues(alpha: 0.65), borderRadius: BorderRadius.circular(18)),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Icon(Icons.shopping_bag_outlined, color: cs.primary, size: 28),
                            Positioned(
                              right: 10,
                              bottom: 10,
                              child: Container(
                                width: 18,
                                height: 18,
                                decoration: BoxDecoration(color: cs.primary, borderRadius: BorderRadius.circular(9)),
                                alignment: Alignment.center,
                                child: Icon(Icons.add, size: 14, color: cs.onPrimary),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text('No items on your list yet', style: context.textStyles.titleMedium!.bold.withColor(cs.onSurface), textAlign: TextAlign.center),
                      const SizedBox(height: 6),
                      Text('Tap to start building your groceries.', style: context.textStyles.bodySmall!.withColor(cs.onSurfaceVariant), textAlign: TextAlign.center),
                      const SizedBox(height: AppSpacing.md),
                      FilledButton.icon(
                        onPressed: () => context.go(AppRoutes.groceries),
                        style: FilledButton.styleFrom(
                          backgroundColor: cs.primary,
                          foregroundColor: cs.onPrimary,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          elevation: 0,
                        ),
                        icon: const Icon(Icons.add_rounded, size: 18),
                        label: Text('Create First List', style: context.textStyles.labelLarge!.bold),
                      ),
                    ],
                  ),
                ),
              )
            else
              ...[
                for (final item in preview) ...[
                  _PreviewRow(icon: Icons.check_box_outline_blank, text: item),
                  const SizedBox(height: 8),
                ],
              ],
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: items.isEmpty ? 0 : progress,
                      minHeight: 8,
                      backgroundColor: cs.surfaceContainerHighest,
                      valueColor: AlwaysStoppedAnimation(cs.primary),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Text('${items.length} items', style: context.textStyles.labelMedium!.withColor(cs.onSurfaceVariant)),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _PreviewRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const _PreviewRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Row(
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(color: cs.surfaceContainerHighest.withValues(alpha: 0.55), borderRadius: BorderRadius.circular(10)),
          alignment: Alignment.center,
          child: Icon(icon, size: 16, color: cs.onSurfaceVariant),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(child: Text(text, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.textStyles.bodyMedium!.withColor(cs.onSurface))),
      ],
    );
  }
}

class _TodaysMealsCardBody extends StatelessWidget {
  const _TodaysMealsCardBody();

  @override
  Widget build(BuildContext context) {
    return Consumer<AppStateProvider>(
      builder: (context, appState, _) {
        final meals = _mealsForToday(appState.currentMealPlan);
        return Column(
          children: [
            _MealPreviewTile(label: 'Breakfast', title: meals.breakfastTitle, imageUrl: meals.breakfastImageUrl),
            const SizedBox(height: AppSpacing.sm),
            _MealPreviewTile(label: 'Lunch', title: meals.lunchTitle, imageUrl: meals.lunchImageUrl),
            const SizedBox(height: AppSpacing.sm),
            _MealPreviewTile(label: 'Dinner', title: meals.dinnerTitle, imageUrl: meals.dinnerImageUrl),
          ],
        );
      },
    );
  }

  _TodayMealsVm _mealsForToday(Map<String, dynamic> plan) {
    const fallback = _TodayMealsVm(
      breakfastTitle: 'Greek Yogurt Parfait (Berry + Granola)',
      breakfastImageUrl: 'https://images.unsplash.com/photo-1505253213348-cea5f9b28366?auto=format&fit=crop&w=900&q=80',
      lunchTitle: 'Turkey & Avocado Wrap + Side Salad',
      lunchImageUrl: 'https://images.unsplash.com/photo-1523986371872-9d3ba2e2f642?auto=format&fit=crop&w=900&q=80',
      dinnerTitle: 'Sheet Pan Lemon Herb Chicken & Veggies',
      dinnerImageUrl: 'https://images.unsplash.com/photo-1543353071-873f17a7a088?auto=format&fit=crop&w=900&q=80',
    );

    if (plan.isEmpty) return fallback;

    // Supports either {days:[{day:'Mon', meals:{breakfast:{...}}}]} OR {week:{Mon:{breakfast:{...}}}}
    final dayKey = _weekdayKey(DateTime.now().weekday);
    Map<String, dynamic>? dayJson;

    final days = plan['days'];
    if (days is List) {
      for (final d in days) {
        if (d is Map && (d['day']?.toString().toLowerCase() == dayKey.toLowerCase() || d['dayOfWeek']?.toString().toLowerCase() == dayKey.toLowerCase())) {
          dayJson = Map<String, dynamic>.from(d);
          break;
        }
      }
    }

    dayJson ??= (plan['week'] is Map ? (plan['week'] as Map)[dayKey] as Map<String, dynamic>? : null);
    dayJson ??= plan[dayKey] is Map ? Map<String, dynamic>.from(plan[dayKey] as Map) : null;
    if (dayJson == null) return fallback;

    Map<String, dynamic>? breakfast;
    Map<String, dynamic>? lunch;
    Map<String, dynamic>? dinner;

    final meals = dayJson['meals'];
    if (meals is Map) {
      breakfast = meals['breakfast'] is Map ? Map<String, dynamic>.from(meals['breakfast'] as Map) : null;
      lunch = meals['lunch'] is Map ? Map<String, dynamic>.from(meals['lunch'] as Map) : null;
      dinner = meals['dinner'] is Map ? Map<String, dynamic>.from(meals['dinner'] as Map) : null;
    } else {
      breakfast = dayJson['breakfast'] is Map ? Map<String, dynamic>.from(dayJson['breakfast'] as Map) : null;
      lunch = dayJson['lunch'] is Map ? Map<String, dynamic>.from(dayJson['lunch'] as Map) : null;
      dinner = dayJson['dinner'] is Map ? Map<String, dynamic>.from(dayJson['dinner'] as Map) : null;
    }

    return _TodayMealsVm(
      breakfastTitle: (breakfast?['title'] ?? breakfast?['name'] ?? fallback.breakfastTitle).toString(),
      breakfastImageUrl: (breakfast?['imageUrl'] ?? breakfast?['image'] ?? fallback.breakfastImageUrl).toString(),
      lunchTitle: (lunch?['title'] ?? lunch?['name'] ?? fallback.lunchTitle).toString(),
      lunchImageUrl: (lunch?['imageUrl'] ?? lunch?['image'] ?? fallback.lunchImageUrl).toString(),
      dinnerTitle: (dinner?['title'] ?? dinner?['name'] ?? fallback.dinnerTitle).toString(),
      dinnerImageUrl: (dinner?['imageUrl'] ?? dinner?['image'] ?? fallback.dinnerImageUrl).toString(),
    );
  }

  String _weekdayKey(int weekday) {
    switch (weekday) {
      case DateTime.monday:
        return 'Mon';
      case DateTime.tuesday:
        return 'Tue';
      case DateTime.wednesday:
        return 'Wed';
      case DateTime.thursday:
        return 'Thu';
      case DateTime.friday:
        return 'Fri';
      case DateTime.saturday:
        return 'Sat';
      case DateTime.sunday:
        return 'Sun';
      default:
        return 'Mon';
    }
  }
}

class _MealPreviewTile extends StatelessWidget {
  final String label;
  final String title;
  final String imageUrl;

  const _MealPreviewTile({required this.label, required this.title, required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(color: cs.surfaceContainerHighest.withValues(alpha: 0.35), borderRadius: BorderRadius.circular(AppRadius.md)),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.md),
            child: Image.network(imageUrl, width: 54, height: 54, fit: BoxFit.cover, errorBuilder: (_, __, ___) {
              return Container(width: 54, height: 54, color: cs.surfaceContainerHighest, child: Icon(Icons.image_not_supported_outlined, color: cs.onSurfaceVariant));
            }),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: context.textStyles.labelSmall!.bold.withColor(cs.onSurfaceVariant)),
                const SizedBox(height: 2),
                Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.textStyles.bodyMedium!.bold.withColor(cs.onSurface)),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
        ],
      ),
    );
  }
}

class _TodayMealsVm {
  final String breakfastTitle;
  final String breakfastImageUrl;
  final String lunchTitle;
  final String lunchImageUrl;
  final String dinnerTitle;
  final String dinnerImageUrl;

  const _TodayMealsVm({required this.breakfastTitle, required this.breakfastImageUrl, required this.lunchTitle, required this.lunchImageUrl, required this.dinnerTitle, required this.dinnerImageUrl});
}
