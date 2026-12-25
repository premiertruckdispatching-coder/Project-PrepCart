import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../theme.dart';

@immutable
class FavoriteRecipeOption {
  final String title;
  final String imageUrl;
  final String prepTime;
  final String macros;
  final List<String> ingredients;
  final List<String> recipeSteps;

  const FavoriteRecipeOption({required this.title, required this.imageUrl, required this.prepTime, required this.macros, required this.ingredients, required this.recipeSteps});
}

class FavoriteSwapSheet extends StatefulWidget {
  final String mealSlotLabel;
  final List<FavoriteRecipeOption> favorites;

  const FavoriteSwapSheet({super.key, required this.mealSlotLabel, required this.favorites});

  static Future<FavoriteRecipeOption?> show(BuildContext context, {required String mealSlotLabel, required List<FavoriteRecipeOption> favorites}) => showModalBottomSheet<FavoriteRecipeOption>(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (ctx) => FavoriteSwapSheet(mealSlotLabel: mealSlotLabel, favorites: favorites),
      );

  @override
  State<FavoriteSwapSheet> createState() => _FavoriteSwapSheetState();
}

class _FavoriteSwapSheetState extends State<FavoriteSwapSheet> {
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: Container(
          decoration: BoxDecoration(
            color: scheme.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.12), blurRadius: 22, offset: const Offset(0, -10))],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 10),
              Container(width: 44, height: 5, decoration: BoxDecoration(color: scheme.outlineVariant.withValues(alpha: 0.7), borderRadius: BorderRadius.circular(999))),
              const SizedBox(height: 14),
              Padding(
                padding: AppSpacing.horizontalMd,
                child: Row(
                  children: [
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('Swap ${widget.mealSlotLabel}', style: context.textStyles.titleLarge!.bold.withColor(scheme.onSurface)),
                        const SizedBox(height: 4),
                        Text('Pick from your favorites', style: context.textStyles.bodyMedium!.withColor(scheme.onSurfaceVariant)),
                      ]),
                    ),
                    IconButton(
                      onPressed: () => context.pop(),
                      icon: Icon(Icons.close_rounded, color: scheme.onSurfaceVariant),
                      splashColor: Colors.transparent,
                      highlightColor: Colors.transparent,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.md),
                  itemCount: widget.favorites.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final fav = widget.favorites[index];
                    return _FavoriteRecipeRow(
                      option: fav,
                      onTap: () => context.pop(fav),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FavoriteRecipeRow extends StatelessWidget {
  final FavoriteRecipeOption option;
  final VoidCallback onTap;

  const _FavoriteRecipeRow({required this.option, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Material(
      color: scheme.surfaceContainerHighest.withValues(alpha: 0.55),
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        splashColor: Colors.transparent,
        highlightColor: Colors.transparent,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(option.imageUrl, width: 56, height: 44, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Container(width: 56, height: 44, color: scheme.surfaceContainerHighest)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(option.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: context.textStyles.titleSmall!.semiBold.withColor(scheme.onSurface)),
                    const SizedBox(height: 4),
                    Text('${option.prepTime} • ${option.macros}', maxLines: 1, overflow: TextOverflow.ellipsis, style: context.textStyles.bodySmall!.withColor(scheme.onSurfaceVariant)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(Icons.chevron_right_rounded, color: scheme.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}
