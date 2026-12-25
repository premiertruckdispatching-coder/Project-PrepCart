import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'package:harvestlist/providers/app_state_provider.dart';
import 'package:harvestlist/providers/grocery_provider.dart';
import 'package:harvestlist/theme.dart';

class UpdateZipSheet {
  static Future<void> show(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const _UpdateZipSheetBody(),
    );
  }
}

class _UpdateZipSheetBody extends StatefulWidget {
  const _UpdateZipSheetBody();

  @override
  State<_UpdateZipSheetBody> createState() => _UpdateZipSheetBodyState();
}

class _UpdateZipSheetBodyState extends State<_UpdateZipSheetBody> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    final current = context.read<AppStateProvider>().zipCode;
    _controller = TextEditingController(text: current.isEmpty ? '34711' : current);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        decoration: BoxDecoration(
          color: cs.surface,
          borderRadius: const BorderRadius.only(topLeft: Radius.circular(AppRadius.xl), topRight: Radius.circular(AppRadius.xl)),
        ),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text('Update ZIP code', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900))),
                IconButton(
                  onPressed: () => context.pop(),
                  icon: const Icon(Icons.close_rounded),
                  splashColor: Colors.transparent,
                  highlightColor: Colors.transparent,
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text('Used for local store pricing and comparisons.', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant)),
            const SizedBox(height: 14),
            TextField(
              controller: _controller,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                hintText: 'e.g., 34711',
                prefixIcon: const Icon(Icons.location_on_rounded),
                filled: true,
                fillColor: cs.surfaceContainerHighest.withValues(alpha: 0.55),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppRadius.lg), borderSide: BorderSide.none),
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () {
                  final zip = _controller.text.trim();
                  context.read<AppStateProvider>().setZipCode(zip);
                  context.read<GroceryProvider>().setZipCode(zip);
                  context.pop();
                  ScaffoldMessenger.of(context)
                    ..clearSnackBars()
                    ..showSnackBar(
                      SnackBar(
                        content: Text('ZIP updated to $zip'),
                        backgroundColor: cs.primary,
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                },
                icon: const Icon(Icons.check_rounded),
                label: const Text('Save ZIP'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
