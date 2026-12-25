import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../theme.dart';
import 'package:harvestlist/models/recipe_ingredient.dart';

class RecipeDetailArgs {
  final String title;
  final String imageUrl;
  final List<RecipeIngredient> ingredients;
  final List<String> recipeSteps;

  const RecipeDetailArgs({required this.title, required this.imageUrl, required this.ingredients, required this.recipeSteps});
}

class RecipeDetailScreen extends StatelessWidget {
  final RecipeDetailArgs args;

  const RecipeDetailScreen({super.key, required this.args});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              pinned: true,
              backgroundColor: scheme.surface,
              surfaceTintColor: scheme.surface,
              leading: IconButton(
                onPressed: () => context.pop(),
                icon: Icon(Icons.arrow_back_rounded, color: scheme.onSurface),
                splashColor: Colors.transparent,
                highlightColor: Colors.transparent,
                tooltip: 'Back',
              ),
              title: Text(
                args.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.textStyles.titleLarge!.semiBold.withColor(scheme.onSurface),
              ),
            ),
            SliverPadding(
              padding: AppSpacing.paddingMd,
              sliver: SliverList(
                delegate: SliverChildListDelegate(
                  [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadius.xl),
                      child: AspectRatio(
                        aspectRatio: 16 / 9,
                        child: Image.network(
                          args.imageUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            debugPrint('Recipe image failed to load: $error');
                            return Container(
                              color: scheme.surfaceContainerHighest,
                              child: Center(child: Icon(Icons.image_not_supported_outlined, color: scheme.onSurfaceVariant)),
                            );
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    _SectionCard(
                      title: 'Ingredients',
                      icon: Icons.shopping_cart_outlined,
                      child: Column(
                        children: args.ingredients.isEmpty
                            ? [Text('No ingredients found.', style: context.textStyles.bodyMedium!.withColor(scheme.onSurfaceVariant))]
                            : args.ingredients
                                .map(
                                  (e) => Padding(
                                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                                    child: Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Icon(Icons.check_circle_outline, size: 18, color: scheme.primary),
                                        const SizedBox(width: AppSpacing.sm),
                                        Expanded(child: Text(e.rawText, style: context.textStyles.bodyMedium!.withColor(scheme.onSurface))),
                                      ],
                                    ),
                                  ),
                                )
                                .toList(),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    _SectionCard(
                      title: 'Recipe Steps',
                      icon: Icons.format_list_numbered_rounded,
                      child: Column(
                        children: args.recipeSteps.isEmpty
                            ? [Text('No steps found.', style: context.textStyles.bodyMedium!.withColor(scheme.onSurfaceVariant))]
                            : List.generate(
                                args.recipeSteps.length,
                                (index) => Padding(
                                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                                  child: Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Container(
                                        width: 24,
                                        height: 24,
                                        decoration: BoxDecoration(
                                          color: scheme.primaryContainer,
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        alignment: Alignment.center,
                                        child: Text(
                                          '${index + 1}',
                                          style: context.textStyles.labelMedium!.semiBold.withColor(scheme.onPrimaryContainer),
                                        ),
                                      ),
                                      const SizedBox(width: AppSpacing.sm),
                                      Expanded(
                                        child: Text(
                                          args.recipeSteps[index],
                                          style: context.textStyles.bodyMedium!.withColor(scheme.onSurface),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class MissingRecipeDetailArgsScreen extends StatelessWidget {
  const MissingRecipeDetailArgsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: AppSpacing.paddingLg,
          child: Center(
            child: Text(
              'Recipe details are unavailable (missing navigation args).',
              textAlign: TextAlign.center,
              style: context.textStyles.bodyLarge!.withColor(scheme.onSurface),
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Widget child;

  const _SectionCard({required this.title, required this.icon, required this.child});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: scheme.outline.withValues(alpha: 0.25)),
      ),
      padding: AppSpacing.paddingMd,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: scheme.tertiary),
              const SizedBox(width: AppSpacing.sm),
              Expanded(child: Text(title, style: context.textStyles.titleMedium!.semiBold.withColor(scheme.onSurface))),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          child,
        ],
      ),
    );
  }
}
