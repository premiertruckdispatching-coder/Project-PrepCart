import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:harvestlist/nav.dart';
import 'package:harvestlist/theme.dart';

enum _ProBillingOption { monthly, annual }

class PremiumUpgradeScreen extends StatefulWidget {
  const PremiumUpgradeScreen({super.key});

  @override
  State<PremiumUpgradeScreen> createState() => _PremiumUpgradeScreenState();
}

class _PremiumUpgradeScreenState extends State<PremiumUpgradeScreen> {
  _ProBillingOption _selected = _ProBillingOption.annual;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    final proPrimaryLabel = _selected == _ProBillingOption.annual ? 'Subscribe for \$59.99/year' : 'Subscribe for \$7.99/month';

    return Scaffold(
      backgroundColor: cs.surfaceContainerLowest,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Container(
                decoration: BoxDecoration(
                  color: cs.primaryContainer,
                  borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(AppRadius.xl), bottomRight: Radius.circular(AppRadius.xl)),
                ),
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 18),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    IconButton(
                      onPressed: () => context.pop(),
                      icon: const Icon(Icons.arrow_back_rounded),
                      color: cs.onPrimaryContainer,
                      tooltip: 'Back',
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Unlock PrepCart Premium', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800, color: cs.onPrimaryContainer)),
                          const SizedBox(height: 4),
                          Text(
                            'Stop overpaying. Let AI plan your meals and split your carts.',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: cs.onPrimaryContainer.withValues(alpha: 0.78), height: 1.35),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              sliver: SliverToBoxAdapter(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final isWide = constraints.maxWidth >= 720;
                    final children = <Widget>[
                      Expanded(child: _PlanCard.basic(context)),
                      const SizedBox(width: 12, height: 12),
                      Expanded(
                        child: _ProPlanCard(
                          selected: _selected,
                          onSelected: (v) => setState(() => _selected = v),
                          primaryButtonLabel: proPrimaryLabel,
                        ),
                      ),
                    ];

                    return isWide
                        ? Row(crossAxisAlignment: CrossAxisAlignment.start, children: children)
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _PlanCard.basic(context),
                              const SizedBox(height: 12),
                              _ProPlanCard(
                                selected: _selected,
                                onSelected: (v) => setState(() => _selected = v),
                                primaryButtonLabel: proPrimaryLabel,
                              ),
                            ],
                          );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard._({required this.title, required this.priceLabel, required this.features, required this.isHighlighted, this.cta});

  final String title;
  final String priceLabel;
  final List<String> features;
  final bool isHighlighted;
  final Widget? cta;

  static Widget basic(BuildContext context) {
    return _PlanCard._(
      title: 'Basic',
      priceLabel: '\$0',
      features: const ['Manual Grocery List', 'Single Store Pricing'],
      isHighlighted: false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final borderColor = isHighlighted ? cs.primary : cs.outlineVariant;
    final bg = isHighlighted ? cs.primaryContainer.withValues(alpha: 0.22) : cs.surface;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: borderColor, width: isHighlighted ? 2 : 1),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 18, offset: const Offset(0, 10))],
      ),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                    const SizedBox(height: 6),
                    Text(priceLabel, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900, color: isHighlighted ? cs.primary : cs.onSurface)),
                  ],
                ),
              ),
              if (isHighlighted)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(color: cs.primary, borderRadius: BorderRadius.circular(999)),
                  child: Text('Best value', style: Theme.of(context).textTheme.labelSmall?.copyWith(color: cs.onPrimary, fontWeight: FontWeight.w700)),
                ),
            ],
          ),
          const SizedBox(height: 14),
          for (final f in features)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.check_circle_rounded, size: 18, color: isHighlighted ? cs.primary : cs.tertiary),
                  const SizedBox(width: 10),
                  Expanded(child: Text(f, style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.35))),
                ],
              ),
            ),
          if (cta != null) ...[
            const SizedBox(height: 10),
            cta!,
          ],
        ],
      ),
    );
  }
}

class _ProPlanCard extends StatelessWidget {
  const _ProPlanCard({required this.selected, required this.onSelected, required this.primaryButtonLabel});

  final _ProBillingOption selected;
  final ValueChanged<_ProBillingOption> onSelected;
  final String primaryButtonLabel;

  @override
  Widget build(BuildContext context) {
    return _PlanCard._(
      title: 'Pro',
      priceLabel: selected == _ProBillingOption.annual ? '\$59.99/year' : '\$7.99/month',
      features: const ['AI Weekly Meal Plans', 'Auto-Price Grouping', 'One-Tap Store Cart Export', 'Savings Dashboard'],
      isHighlighted: true,
      cta: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _BillingToggle(
            selected: selected,
            onSelected: onSelected,
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: () => context.push(AppRoutes.onboardingQuiz),
            child: Text(primaryButtonLabel),
          ),
        ],
      ),
    );
  }
}

class _BillingToggle extends StatelessWidget {
  const _BillingToggle({required this.selected, required this.onSelected});

  final _ProBillingOption selected;
  final ValueChanged<_ProBillingOption> onSelected;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Billing', style: Theme.of(context).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: 10),
        _BillingOptionCard(
          title: 'Monthly',
          price: '\$7.99/mo',
          isSelected: selected == _ProBillingOption.monthly,
          isBestValue: false,
          badgeText: null,
          subtext: null,
          onTap: () => onSelected(_ProBillingOption.monthly),
        ),
        const SizedBox(height: 10),
        _BillingOptionCard(
          title: 'Annual',
          price: '\$59.99/yr',
          isSelected: selected == _ProBillingOption.annual,
          isBestValue: true,
          badgeText: 'SAVE 37%',
          subtext: 'Just \$4.99/month, billed annually',
          onTap: () => onSelected(_ProBillingOption.annual),
        ),
        const SizedBox(height: 2),
        Text(
          'You can cancel anytime (mock).',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant.withValues(alpha: 0.85)),
        ),
      ],
    );
  }
}

class _BillingOptionCard extends StatelessWidget {
  const _BillingOptionCard({required this.title, required this.price, required this.isSelected, required this.isBestValue, required this.badgeText, required this.subtext, required this.onTap});

  final String title;
  final String price;
  final bool isSelected;
  final bool isBestValue;
  final String? badgeText;
  final String? subtext;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    final borderColor = isSelected ? cs.primary : cs.outlineVariant;
    final bg = isSelected ? cs.primaryContainer.withValues(alpha: 0.16) : cs.surface;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: borderColor, width: isSelected ? 2 : 1),
        ),
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 22,
              height: 22,
              margin: const EdgeInsets.only(top: 2),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: isSelected ? cs.primary : cs.outlineVariant, width: 2),
                color: isSelected ? cs.primary : Colors.transparent,
              ),
              child: isSelected ? Icon(Icons.check_rounded, size: 16, color: cs.onPrimary) : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(title, style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w900)),
                      const SizedBox(width: 8),
                      if (isBestValue)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(color: cs.primary, borderRadius: BorderRadius.circular(999)),
                          child: Text('Best Value', style: Theme.of(context).textTheme.labelSmall?.copyWith(color: cs.onPrimary, fontWeight: FontWeight.w800)),
                        ),
                      const Spacer(),
                      if (badgeText != null)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: cs.tertiaryContainer,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(color: cs.tertiary.withValues(alpha: 0.35)),
                          ),
                          child: Text(badgeText!, style: Theme.of(context).textTheme.labelSmall?.copyWith(color: cs.onTertiaryContainer, fontWeight: FontWeight.w900, letterSpacing: 0.2)),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(price, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900, color: cs.onSurface)),
                  if (subtext != null) ...[
                    const SizedBox(height: 4),
                    Text(subtext!, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant.withValues(alpha: 0.9), height: 1.25)),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
