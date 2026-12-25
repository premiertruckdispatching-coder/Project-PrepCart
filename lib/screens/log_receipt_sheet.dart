import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'package:harvestlist/theme.dart';

class LogReceiptResult {
  final double savedToday;
  final int scannedItems;
  final String store;
  final String referenceStore;

  const LogReceiptResult({required this.savedToday, required this.scannedItems, required this.store, required this.referenceStore});
}

class LogReceiptSheet extends StatefulWidget {
  const LogReceiptSheet({super.key});

  static Future<LogReceiptResult?> show(BuildContext context) => showModalBottomSheet<LogReceiptResult>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: Theme.of(context).colorScheme.surface,
    builder: (context) => const SafeArea(child: LogReceiptSheet()),
  );

  @override
  State<LogReceiptSheet> createState() => _LogReceiptSheetState();
}

class _LogReceiptSheetState extends State<LogReceiptSheet> with SingleTickerProviderStateMixin {
  var _isGenerating = false;

  final _manualSavedController = TextEditingController(text: '14.25');
  final _manualItemsController = TextEditingController(text: '8');
  final _storeController = TextEditingController(text: 'Aldi');
  final _referenceController = TextEditingController(text: 'Publix');

  @override
  void dispose() {
    _manualSavedController.dispose();
    _manualItemsController.dispose();
    _storeController.dispose();
    _referenceController.dispose();
    super.dispose();
  }

  Future<void> _mockScanReceipt() async {
    if (_isGenerating) return;
    setState(() => _isGenerating = true);
    try {
      await Future.delayed(const Duration(milliseconds: 950));
      if (!mounted) return;
      Navigator.of(context).pop(const LogReceiptResult(savedToday: 14.25, scannedItems: 8, store: 'Aldi', referenceStore: 'Publix'));
    } catch (e) {
      debugPrint('Mock scan receipt failed: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Something went wrong: $e')));
    } finally {
      if (mounted) setState(() => _isGenerating = false);
    }
  }

  Future<void> _submitManual() async {
    if (_isGenerating) return;

    final saved = double.tryParse(_manualSavedController.text.trim());
    final scanned = int.tryParse(_manualItemsController.text.trim());
    final store = _storeController.text.trim();
    final ref = _referenceController.text.trim();

    if (saved == null || scanned == null || store.isEmpty || ref.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please enter a valid saved amount, item count, and stores.'), backgroundColor: Theme.of(context).colorScheme.error),
      );
      return;
    }

    setState(() => _isGenerating = true);
    try {
      await Future.delayed(const Duration(milliseconds: 550));
      if (!mounted) return;
      Navigator.of(context).pop(LogReceiptResult(savedToday: saved, scannedItems: scanned, store: store, referenceStore: ref));
    } catch (e) {
      debugPrint('Mock manual receipt submit failed: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Something went wrong: $e')));
    } finally {
      if (mounted) setState(() => _isGenerating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Padding(
      padding: EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, MediaQuery.viewInsetsOf(context).bottom + AppSpacing.lg),
      child: DefaultTabController(
        length: 2,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: AppSpacing.sm),
            Text('Log Today\'s Receipt', style: context.textStyles.titleLarge!.bold.withColor(cs.onSurface)),
            const SizedBox(height: 6),
            Text('Mock scan or manual entry—no backend connected yet.', style: context.textStyles.bodySmall!.withColor(cs.onSurfaceVariant)),
            const SizedBox(height: AppSpacing.md),
            Container(
              decoration: BoxDecoration(color: cs.surfaceContainerHighest, borderRadius: BorderRadius.circular(999), border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.6))),
              child: TabBar(
                dividerColor: Colors.transparent,
                indicator: BoxDecoration(color: cs.surface, borderRadius: BorderRadius.circular(999), border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.6))),
                labelColor: cs.onSurface,
                unselectedLabelColor: cs.onSurfaceVariant,
                tabs: const [
                  Tab(text: 'Scan receipt'),
                  Tab(text: 'Manual entry'),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            SizedBox(
              height: 300,
              child: TabBarView(
                children: [
                  _ScanTab(isLoading: _isGenerating, onScan: _mockScanReceipt),
                  _ManualTab(
                    isLoading: _isGenerating,
                    savedController: _manualSavedController,
                    itemsController: _manualItemsController,
                    storeController: _storeController,
                    referenceController: _referenceController,
                    onSubmit: _submitManual,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ScanTab extends StatelessWidget {
  final bool isLoading;
  final VoidCallback onScan;

  const _ScanTab({required this.isLoading, required this.onScan});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: AppSpacing.paddingLg,
          decoration: BoxDecoration(color: cs.primaryContainer, borderRadius: BorderRadius.circular(AppRadius.xl), border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.6))),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(color: cs.primary.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(14)),
                child: Icon(Icons.receipt_long_rounded, color: cs.primary, size: 24),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text('Mock scan will generate today\'s savings automatically.', style: context.textStyles.bodyMedium!.withColor(cs.onPrimaryContainer)),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: isLoading ? null : onScan,
            icon: isLoading
                ? SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: cs.onPrimary))
                : Icon(Icons.camera_alt_outlined, color: cs.onPrimary),
            label: Text(isLoading ? 'Scanning…' : 'Scan Receipt', style: context.textStyles.labelLarge!.bold.withColor(cs.onPrimary)),
          ),
        ),
      ],
    );
  }
}

class _ManualTab extends StatelessWidget {
  final bool isLoading;
  final TextEditingController savedController;
  final TextEditingController itemsController;
  final TextEditingController storeController;
  final TextEditingController referenceController;
  final VoidCallback onSubmit;

  const _ManualTab({
    required this.isLoading,
    required this.savedController,
    required this.itemsController,
    required this.storeController,
    required this.referenceController,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return SingleChildScrollView(
      child: Column(
        children: [
          TextField(
            controller: storeController,
            decoration: InputDecoration(
              labelText: 'Store',
              hintText: 'e.g., Aldi',
              filled: true,
              fillColor: cs.surfaceContainerHighest,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppRadius.lg), borderSide: BorderSide(color: cs.outlineVariant.withValues(alpha: 0.6))),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(AppRadius.lg), borderSide: BorderSide(color: cs.outlineVariant.withValues(alpha: 0.6))),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          TextField(
            controller: referenceController,
            decoration: InputDecoration(
              labelText: 'Reference store',
              hintText: 'e.g., Publix',
              filled: true,
              fillColor: cs.surfaceContainerHighest,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppRadius.lg), borderSide: BorderSide(color: cs.outlineVariant.withValues(alpha: 0.6))),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(AppRadius.lg), borderSide: BorderSide(color: cs.outlineVariant.withValues(alpha: 0.6))),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: itemsController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Items scanned',
                    filled: true,
                    fillColor: cs.surfaceContainerHighest,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppRadius.lg), borderSide: BorderSide(color: cs.outlineVariant.withValues(alpha: 0.6))),
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(AppRadius.lg), borderSide: BorderSide(color: cs.outlineVariant.withValues(alpha: 0.6))),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: TextField(
                  controller: savedController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText: 'Saved today (\$)',
                    filled: true,
                    fillColor: cs.surfaceContainerHighest,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppRadius.lg), borderSide: BorderSide(color: cs.outlineVariant.withValues(alpha: 0.6))),
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(AppRadius.lg), borderSide: BorderSide(color: cs.outlineVariant.withValues(alpha: 0.6))),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: isLoading ? null : onSubmit,
              icon: isLoading
                  ? SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: cs.onPrimary))
                  : Icon(Icons.check_rounded, color: cs.onPrimary),
              label: Text(isLoading ? 'Saving…' : 'Save Trip', style: context.textStyles.labelLarge!.bold.withColor(cs.onPrimary)),
            ),
          ),
        ],
      ),
    );
  }
}
