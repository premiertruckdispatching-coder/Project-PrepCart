import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/app_state_provider.dart';
import '../theme.dart';
import 'price_override_sheet.dart';

class GroceriesComparedResultsScreen extends StatelessWidget {
  const GroceriesComparedResultsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppStateProvider>();
    final payload = appState.priceResults;

    final stores = _parseStores(payload);
    const totalEstimatedCart = 17.14;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _Header(),
            Expanded(
              child: ListView(
                padding: AppSpacing.paddingLg,
                children: [
                  _TotalCard(total: totalEstimatedCart, storeCount: 3),
                  const SizedBox(height: AppSpacing.lg),
                  ...stores.map((store) => Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                    child: _StoreBlock(store: store),
                  )),
                  _ExportActionCard(itemCount: appState.groceryList.length),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: AppSpacing.paddingLg,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primaryContainer,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(AppRadius.xl),
          bottomRight: Radius.circular(AppRadius.xl),
        ),
      ),
      child: Row(
        children: [
          Icon(Icons.price_check, size: 30, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Groceries — Compared Results', style: context.textStyles.titleLarge!.bold.withColor(Theme.of(context).colorScheme.onPrimaryContainer)),
                const SizedBox(height: 4),
                Text('Grouped by store with low prices per item', style: context.textStyles.bodyMedium!.withColor(Theme.of(context).colorScheme.onPrimaryContainer.withValues(alpha: 0.8))),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TotalCard extends StatelessWidget {
  final double total;
  final int storeCount;

  const _TotalCard({required this.total, required this.storeCount});

  @override
  Widget build(BuildContext context) {
    final money = '\$${total.toStringAsFixed(2)}';
    return Container(
      padding: AppSpacing.paddingLg,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).colorScheme.shadow.withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.tertiaryContainer,
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Icon(Icons.shopping_cart_checkout, color: Theme.of(context).colorScheme.onTertiaryContainer),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Total Estimated Cart', style: context.textStyles.labelLarge!.withColor(Theme.of(context).colorScheme.onSurfaceVariant)),
                const SizedBox(height: 2),
                Text(money, style: context.textStyles.headlineSmall!.bold.withColor(Theme.of(context).colorScheme.onSurface)),
              ],
            ),
          ),
          Text('$storeCount stores', style: context.textStyles.labelLarge!.withColor(Theme.of(context).colorScheme.onSurfaceVariant)),
        ],
      ),
    );
  }
}

class _ExportActionCard extends StatefulWidget {
  final int itemCount;

  const _ExportActionCard({required this.itemCount});

  @override
  State<_ExportActionCard> createState() => _ExportActionCardState();
}

class _ExportActionCardState extends State<_ExportActionCard> {
  static const _stores = <String>['Walmart', 'Instacart', 'Target'];
  String _selectedStore = _stores.first;

  Future<void> _showSuccessBanner(BuildContext context, String message) async {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentMaterialBanner();
    messenger.showMaterialBanner(
      MaterialBanner(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
        content: Row(
          children: [
            Icon(Icons.check_circle, color: Theme.of(context).colorScheme.primary),
            const SizedBox(width: AppSpacing.md),
            Expanded(child: Text(message, style: context.textStyles.bodyMedium!.semiBold.withColor(Theme.of(context).colorScheme.onPrimaryContainer))),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => messenger.hideCurrentMaterialBanner(),
            child: Text('Dismiss', style: context.textStyles.labelLarge!.withColor(Theme.of(context).colorScheme.primary)),
          ),
        ],
      ),
    );

    await Future<void>.delayed(const Duration(seconds: 2));
    if (mounted) messenger.hideCurrentMaterialBanner();
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final onPrimary = Theme.of(context).colorScheme.onPrimary;

    return Container(
      padding: AppSpacing.paddingLg,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).colorScheme.shadow.withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.secondaryContainer,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Icon(Icons.shopping_bag_outlined, color: Theme.of(context).colorScheme.onSecondaryContainer),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(child: Text('Export Cart', style: context.textStyles.titleMedium!.bold.withColor(Theme.of(context).colorScheme.onSurface))),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedStore,
                    isDense: true,
                    icon: Icon(Icons.expand_more, color: Theme.of(context).colorScheme.onSurfaceVariant),
                    items: _stores.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(growable: false),
                    onChanged: (v) {
                      if (v == null) return;
                      setState(() => _selectedStore = v);
                    },
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: FilledButton.icon(
              onPressed: widget.itemCount == 0
                  ? null
                  : () => _showSuccessBanner(context, 'Mock Action: ${widget.itemCount} items sent to $_selectedStore Pickup Cart'),
              icon: Icon(Icons.local_mall, color: onPrimary),
              label: Text('Export Cart to $_selectedStore Pickup', style: context.textStyles.labelLarge!.semiBold.withColor(onPrimary)),
              style: FilledButton.styleFrom(backgroundColor: primary, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.lg))),
            ),
          ),
          const SizedBox(height: 6),
          Text('Tip: Choose a slightly pricier store to consolidate your trip.', style: context.textStyles.bodySmall!.withColor(Theme.of(context).colorScheme.onSurfaceVariant)),
        ],
      ),
    );
  }
}

class _StoreBlock extends StatelessWidget {
  final _StoreResult store;

  const _StoreBlock({required this.store});

  @override
  Widget build(BuildContext context) {
    final headerTotal = store.total == null ? '—' : '\$${store.total!.toStringAsFixed(2)}';

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: AppSpacing.paddingLg,
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    '${store.name} — $headerTotal',
                    style: context.textStyles.titleMedium!.bold.withColor(Theme.of(context).colorScheme.onSurface),
                  ),
                ),
                Icon(Icons.storefront, color: Theme.of(context).colorScheme.primary),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(left: AppSpacing.lg, right: AppSpacing.lg, bottom: AppSpacing.lg),
            child: Column(
              children: store.items.map((e) => _ItemRow(name: e.name, price: e.price, currentStore: store.name)).toList(growable: false),
            ),
          ),
        ],
      ),
    );
  }
}

class _ItemRow extends StatelessWidget {
  final String name;
  final double? price;
  final String currentStore;

  const _ItemRow({required this.name, required this.price, required this.currentStore});

  List<PriceOverrideOption> _buildOverrideOptions() {
    final base = price ?? 0;
    final allStores = <String>['Aldi', 'Walmart', 'Publix'];
    final others = allStores.where((e) => e != currentStore).toList(growable: false);

    final current = PriceOverrideOption(storeName: '$currentStore: \$${base.toStringAsFixed(2)}', price: base, isCurrent: true);
    final opt1 = PriceOverrideOption(storeName: '${others[0]}: \$${(base + 0.27).toStringAsFixed(2)}', price: base + 0.27);
    final opt2 = PriceOverrideOption(storeName: '${others[1]}: \$${(base + 0.62).toStringAsFixed(2)}', price: base + 0.62);
    return <PriceOverrideOption>[current, opt1, opt2];
  }

  Future<void> _openOverrideSheet(BuildContext context) async {
    await PriceOverrideSheet.show(context, itemTitle: name, options: _buildOverrideOptions(), confirmLabel: 'Confirm Change');
  }

  @override
  Widget build(BuildContext context) {
    final p = price == null ? '—' : '\$${price!.toStringAsFixed(2)}';
    final cs = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _openOverrideSheet(context),
          splashFactory: NoSplash.splashFactory,
          highlightColor: cs.primary.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.textStyles.bodyMedium!.withColor(cs.onSurface),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: cs.secondaryContainer,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  child: Text(p, style: context.textStyles.labelLarge!.semiBold.withColor(cs.onSecondaryContainer)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 48),
      child: Column(
        children: [
          Icon(Icons.receipt_long, size: 72, color: Theme.of(context).colorScheme.outline),
          const SizedBox(height: AppSpacing.md),
          Text('No comparison results yet', style: context.textStyles.titleLarge!.withColor(Theme.of(context).colorScheme.onSurface)),
          const SizedBox(height: 6),
          Text('Go back to Groceries and tap Compare Prices to generate a comparison.', textAlign: TextAlign.center, style: context.textStyles.bodyMedium!.withColor(Theme.of(context).colorScheme.onSurfaceVariant)),
        ],
      ),
    );
  }
}

class _StoreResult {
  final String name;
  final double? total;
  final List<_StoreItem> items;

  const _StoreResult({required this.name, required this.total, required this.items});
}

class _StoreItem {
  final String name;
  final double? price;

  const _StoreItem({required this.name, required this.price});
}

List<_StoreResult> _parseStores(Map<String, dynamic> payload) {
  // Fixed mock dataset: each grocery item appears exactly once across the screen.
  // Requested grouping:
  // - Walmart: Milk ( 2.88), Flour ( 3.69)
  // - Aldi: Eggs ( 1.99), Yogurt ( 0.99)
  // - Publix: Steak ( 7.59)
  return const <_StoreResult>[
    _StoreResult(
      name: 'Walmart',
      total: 6.57,
      items: <_StoreItem>[
        _StoreItem(name: 'Milk', price: 2.88),
        _StoreItem(name: 'Flour', price: 3.69),
      ],
    ),
    _StoreResult(
      name: 'Aldi',
      total: 2.98,
      items: <_StoreItem>[
        _StoreItem(name: 'Eggs', price: 1.99),
        _StoreItem(name: 'Yogurt', price: 0.99),
      ],
    ),
    _StoreResult(
      name: 'Publix',
      total: 7.59,
      items: <_StoreItem>[
        _StoreItem(name: 'Steak', price: 7.59),
      ],
    ),
  ];
}
