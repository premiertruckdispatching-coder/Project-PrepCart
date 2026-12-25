import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:harvestlist/providers/app_state_provider.dart';
import 'package:harvestlist/screens/update_zip_sheet.dart';
import 'package:harvestlist/theme.dart';

class LocationZipBadge extends StatelessWidget {
  final Color? foregroundColor;
  final Color? backgroundColor;

  const LocationZipBadge({super.key, this.foregroundColor, this.backgroundColor});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final appState = context.watch<AppStateProvider>();
    final zip = appState.zipCode;

    return InkWell(
      onTap: () => UpdateZipSheet.show(context),
      borderRadius: BorderRadius.circular(999),
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: (backgroundColor ?? cs.surface).withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.7)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.location_on_rounded, size: 16, color: foregroundColor ?? cs.primary),
            const SizedBox(width: 6),
            Text(
              zip.isEmpty ? 'Set ZIP' : zip,
              style: context.textStyles.labelLarge!.semiBold.withColor(foregroundColor ?? cs.onSurface),
            ),
          ],
        ),
      ),
    );
  }
}
