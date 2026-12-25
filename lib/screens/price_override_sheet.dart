import 'package:flutter/material.dart';

class PriceOverrideOption {
  final String storeName;
  final double price;
  final bool isCurrent;

  const PriceOverrideOption({required this.storeName, required this.price, this.isCurrent = false});
}

class PriceOverrideResult {
  final PriceOverrideOption selected;

  const PriceOverrideResult({required this.selected});
}

class PriceOverrideSheet extends StatefulWidget {
  final String itemTitle;
  final List<PriceOverrideOption> options;
  final String confirmLabel;
  final ValueChanged<PriceOverrideResult>? onConfirm;

  const PriceOverrideSheet({super.key, this.itemTitle = 'Whole Milk 1 Gallon', this.options = const [PriceOverrideOption(storeName: 'Walmart', price: 2.99, isCurrent: true), PriceOverrideOption(storeName: 'Target', price: 3.15), PriceOverrideOption(storeName: 'Publix', price: 3.89)], this.confirmLabel = 'Confirm Store Change', this.onConfirm});

  static Future<PriceOverrideResult?> show(BuildContext context, {String itemTitle = 'Whole Milk 1 Gallon', List<PriceOverrideOption> options = const [PriceOverrideOption(storeName: 'Walmart', price: 2.99, isCurrent: true), PriceOverrideOption(storeName: 'Target', price: 3.15), PriceOverrideOption(storeName: 'Publix', price: 3.89)], String confirmLabel = 'Confirm Store Change'}) => showModalBottomSheet<PriceOverrideResult>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (context) => PriceOverrideSheet(itemTitle: itemTitle, options: options, confirmLabel: confirmLabel),
  );

  @override
  State<PriceOverrideSheet> createState() => _PriceOverrideSheetState();
}

class _PriceOverrideSheetState extends State<PriceOverrideSheet> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    final sorted = [...widget.options]..sort((a, b) => a.price.compareTo(b.price));
    if (_selectedIndex >= sorted.length) _selectedIndex = 0;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Container(
        decoration: BoxDecoration(
          color: cs.surface,
          borderRadius: const BorderRadius.only(topLeft: Radius.circular(28), topRight: Radius.circular(28)),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.10), blurRadius: 24, offset: const Offset(0, -8))],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 10),
            Container(width: 44, height: 5, decoration: BoxDecoration(color: cs.onSurface.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(999))),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Expanded(child: Text(widget.itemTitle, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800))),
                  IconButton(
                    tooltip: 'Close',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Icon(Icons.close_rounded, color: cs.onSurface.withValues(alpha: 0.75)),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
              child: Text(
                'Choose a store (lowest to highest). Paying a bit more can help consolidate your trip.',
                style: theme.textTheme.bodyMedium?.copyWith(color: cs.onSurface.withValues(alpha: 0.72), height: 1.35),
              ),
            ),
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                itemBuilder: (context, index) {
                  final opt = sorted[index];
                  final isSelected = index == _selectedIndex;
                  return _PriceOverrideStoreRow(
                    storeName: opt.storeName,
                    price: opt.price,
                    isCurrent: opt.isCurrent,
                    isSelected: isSelected,
                    onTap: () => setState(() => _selectedIndex = index),
                  );
                },
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemCount: sorted.length,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton.icon(
                  onPressed: sorted.isEmpty
                      ? null
                      : () {
                          final result = PriceOverrideResult(selected: sorted[_selectedIndex]);
                          widget.onConfirm?.call(result);
                          Navigator.of(context).pop(result);
                        },
                  icon: const Icon(Icons.check_circle_rounded),
                  label: Text(widget.confirmLabel),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PriceOverrideStoreRow extends StatelessWidget {
  final String storeName;
  final double price;
  final bool isCurrent;
  final bool isSelected;
  final VoidCallback onTap;

  const _PriceOverrideStoreRow({required this.storeName, required this.price, required this.isCurrent, required this.isSelected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Material(
      color: isSelected ? cs.primaryContainer.withValues(alpha: 0.55) : cs.surface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        splashFactory: NoSplash.splashFactory,
        highlightColor: cs.primary.withValues(alpha: 0.06),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: (isSelected ? cs.primary : cs.outlineVariant).withValues(alpha: isSelected ? 0.6 : 0.55)),
          ),
          child: Row(
            children: [
              Radio<int>(
                value: 1,
                groupValue: isSelected ? 1 : 0,
                onChanged: (_) => onTap(),
                activeColor: cs.primary,
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                        children: [
                          Flexible(child: Text(storeName, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700), overflow: TextOverflow.ellipsis)),
                          if (isCurrent) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(color: cs.primaryContainer.withValues(alpha: 0.9), borderRadius: BorderRadius.circular(999)),
                              child: Text('Current', style: theme.textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w800, color: cs.onPrimaryContainer)),
                            ),
                          ],
                        ],
                      ),
                    const SizedBox(height: 2),
                    Text('Estimated price', style: theme.textTheme.labelMedium?.copyWith(color: cs.onSurface.withValues(alpha: 0.62))),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(color: cs.surfaceContainerHighest.withValues(alpha: 0.7), borderRadius: BorderRadius.circular(999)),
                child: Text(
                  '\$${price.toStringAsFixed(2)}',
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800, color: cs.onSurface),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
