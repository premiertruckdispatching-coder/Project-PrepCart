import 'package:flutter/material.dart';

import 'package:harvestlist/theme.dart';

class PriceComparisonResultsSection extends StatelessWidget {
  final PriceComparisonVm comparison;
  final VoidCallback onClear;

  const PriceComparisonResultsSection({super.key, required this.comparison, required this.onClear});

  @override
  Widget build(BuildContext context) {
    if (comparison.stores.isEmpty) return const SizedBox.shrink();

    return AnimatedSize(
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeOutCubic,
      child: Container(
        width: double.infinity,
        padding: AppSpacing.paddingMd,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          boxShadow: [
            BoxShadow(
              color: Theme.of(context).colorScheme.shadow.withValues(alpha: 0.04),
              blurRadius: 14,
              offset: const Offset(0, -2),
            ),
          ],
          border: Border(
            top: BorderSide(
              color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.6),
              width: 1,
            ),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text('Price comparison results', style: context.textStyles.titleMedium!.semiBold.withColor(Theme.of(context).colorScheme.onSurface)),
                ),
                TextButton.icon(
                  onPressed: onClear,
                  icon: Icon(Icons.close, size: 18, color: Theme.of(context).colorScheme.onSurfaceVariant),
                  label: Text('Clear', style: context.textStyles.labelLarge!.withColor(Theme.of(context).colorScheme.onSurfaceVariant)),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            SizedBox(
              height: 170,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemBuilder: (context, index) => StorePriceCard(store: comparison.stores[index]),
                separatorBuilder: (context, index) => const SizedBox(width: AppSpacing.md),
                itemCount: comparison.stores.length,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class StorePriceCard extends StatelessWidget {
  final StorePriceVm store;

  const StorePriceCard({super.key, required this.store});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: 280,
      padding: AppSpacing.paddingMd,
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(store.storeName, style: context.textStyles.titleMedium!.semiBold.withColor(scheme.onSurface), overflow: TextOverflow.ellipsis),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: scheme.primaryContainer,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  store.totalLabel,
                  style: context.textStyles.labelLarge!.semiBold.withColor(scheme.onPrimaryContainer),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Expanded(
            child: ListView.separated(
              itemCount: store.items.length,
              separatorBuilder: (context, index) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final item = store.items[index];
                return Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.name,
                        style: context.textStyles.bodyMedium!.withColor(scheme.onSurface),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Text(
                      item.priceLabel,
                      style: context.textStyles.bodyMedium!.semiBold.withColor(scheme.onSurfaceVariant),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class PriceComparisonVm {
  final List<StorePriceVm> stores;

  const PriceComparisonVm({required this.stores});

  static PriceComparisonVm fromWebhookResponse(dynamic decoded, List<String> cartItems) {
    // Supports a few common shapes:
    // 1) {"stores": [{"store": "Walmart", "total": 12.34, "items": [{"name": "Eggs", "price": 3.50}]}]}
    // 2) {"results": [...]}
    // 3) [{"store": "Walmart", "item": "Eggs", "price": 3.50}, ...]

    final Map<String, StorePriceVm> storesByName = {};

    void addItem({required String storeName, required String name, required String priceLabel}) {
      final key = storeName.trim().isEmpty ? 'Store' : storeName.trim();
      final existing = storesByName[key];
      if (existing == null) {
        storesByName[key] = StorePriceVm(storeName: key, items: [StoreItemVm(name: name, priceLabel: priceLabel)], totalLabel: 'Total: —');
      } else {
        storesByName[key] = existing.copyWith(items: [...existing.items, StoreItemVm(name: name, priceLabel: priceLabel)]);
      }
    }

    Iterable<dynamic> rows;
    if (decoded is Map<String, dynamic>) {
      final stores = decoded['stores'];
      if (stores is List) {
        // preferred format
        for (final s in stores) {
          if (s is! Map) continue;
          final m = Map<String, dynamic>.from(s);
          final storeName = (m['store'] ?? m['store_name'] ?? m['name'] ?? 'Store').toString();
          final totalRaw = m['total'] ?? m['total_cost'] ?? m['sum'];
          final totalLabel = _formatMoneyLabel(totalRaw, prefix: 'Total: ');

          final items = <StoreItemVm>[];
          final itemsRaw = m['items'] ?? m['item_prices'] ?? m['products'];
          if (itemsRaw is List) {
            for (final it in itemsRaw) {
              if (it is Map) {
                final im = Map<String, dynamic>.from(it);
                final name = (im['name'] ?? im['item'] ?? im['title'] ?? '').toString();
                final priceLabel = _formatMoneyLabel(im['price'] ?? im['cost'] ?? im['amount']);
                if (name.trim().isNotEmpty) items.add(StoreItemVm(name: name.trim(), priceLabel: priceLabel));
              }
            }
          }

          storesByName[storeName] = StorePriceVm(storeName: storeName, items: items.isNotEmpty ? items : cartItems.map((e) => StoreItemVm(name: e, priceLabel: '—')).toList(), totalLabel: totalLabel);
        }
        return PriceComparisonVm(stores: storesByName.values.toList(growable: false));
      }

      final candidate = decoded['results'] ?? decoded['prices'] ?? decoded['data'];
      rows = candidate is List ? candidate : const [];
    } else if (decoded is List) {
      rows = decoded;
    } else {
      rows = const [];
    }

    // Row-oriented fallback: one row per item/store.
    for (final r in rows) {
      if (r is! Map) continue;
      final m = Map<String, dynamic>.from(r);
      final store = (m['store'] ?? m['source'] ?? m['storeName'] ?? 'Store').toString();
      final name = (m['item'] ?? m['name'] ?? m['itemName'] ?? '').toString();
      final price = m['price'] ?? m['extracted_price'] ?? m['lowestPrice'];

      final safeName = name.trim().isNotEmpty ? name.trim() : '';
      final label = _formatMoneyLabel(price);
      if (safeName.isNotEmpty) {
        addItem(storeName: store, name: safeName, priceLabel: label);
      }
    }

    // If the webhook returns a simple per-index list, map it back to cartItems.
    if (storesByName.isEmpty && rows.isNotEmpty) {
      int i = 0;
      for (final r in rows) {
        if (r is! Map) continue;
        final m = Map<String, dynamic>.from(r);
        final store = (m['store'] ?? m['source'] ?? 'Store').toString();
        final price = m['price'] ?? m['extracted_price'] ?? m['lowestPrice'];
        final name = i < cartItems.length ? cartItems[i] : (m['item'] ?? '').toString();
        addItem(storeName: store, name: name, priceLabel: _formatMoneyLabel(price));
        i++;
      }
    }

    // Compute totals if possible.
    final computed = storesByName.values.map((s) {
      final sum = s.items.map((e) => _parseMoney(e.priceLabel)).fold<double?>(0, (prev, v) => prev == null || v == null ? null : prev + v);
      final totalLabel = sum == null ? s.totalLabel : 'Total: ${sum.toStringAsFixed(2)}';
      return s.copyWith(totalLabel: totalLabel);
    }).toList(growable: false);

    return PriceComparisonVm(stores: computed);
  }

  static String _formatMoneyLabel(dynamic raw, {String prefix = ''}) {
    if (raw == null) return '${prefix}—';
    if (raw is num) return '$prefix${raw.toStringAsFixed(2)}';
    final s = raw.toString().trim();
    if (s.isEmpty) return '${prefix}—';
    return '$prefix$s';
  }

  static double? _parseMoney(String label) {
    final cleaned = label.replaceAll(RegExp(r'[^0-9.]+'), '');
    if (cleaned.isEmpty) return null;
    return double.tryParse(cleaned);
  }
}

class StorePriceVm {
  final String storeName;
  final List<StoreItemVm> items;
  final String totalLabel;

  const StorePriceVm({required this.storeName, required this.items, required this.totalLabel});

  StorePriceVm copyWith({String? storeName, List<StoreItemVm>? items, String? totalLabel}) => StorePriceVm(
    storeName: storeName ?? this.storeName,
    items: items ?? this.items,
    totalLabel: totalLabel ?? this.totalLabel,
  );
}

class StoreItemVm {
  final String name;
  final String priceLabel;

  const StoreItemVm({required this.name, required this.priceLabel});
}
