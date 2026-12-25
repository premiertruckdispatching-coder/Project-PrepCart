import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class AddRecipeSheetResult {
  final String title;
  final String imageUrl;
  final String subtitle;
  final List<String> ingredients;
  final String instructions;

  const AddRecipeSheetResult({required this.title, required this.imageUrl, required this.subtitle, this.ingredients = const [], this.instructions = ''});
}

class AddRecipeSheet extends StatefulWidget {
  const AddRecipeSheet({super.key});

  static Future<AddRecipeSheetResult?> show(BuildContext context) => showModalBottomSheet<AddRecipeSheetResult>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => const AddRecipeSheet(),
  );

  @override
  State<AddRecipeSheet> createState() => _AddRecipeSheetState();
}

class _AddRecipeSheetState extends State<AddRecipeSheet> {
  final _linkController = TextEditingController();
  final _titleController = TextEditingController();
  final _ingredientsController = TextEditingController();
  final _instructionsController = TextEditingController();

  bool _isGenerating = false;

  @override
  void dispose() {
    _linkController.dispose();
    _titleController.dispose();
    _ingredientsController.dispose();
    _instructionsController.dispose();
    super.dispose();
  }

  Future<void> _generateMockRecipe() async {
    if (_isGenerating) return;

    setState(() => _isGenerating = true);

    try {
      await Future<void>.delayed(const Duration(milliseconds: 900));

      final ideas = <AddRecipeSheetResult>[
        const AddRecipeSheetResult(
          title: 'AI: Honey Sriracha Salmon Bowls',
          imageUrl: 'https://images.unsplash.com/photo-1546069901-ba9599a7e63c?auto=format&fit=crop&w=1200&q=80',
          subtitle: '25 min • 590 kcal',
        ),
        const AddRecipeSheetResult(
          title: 'AI: Creamy Pesto Chicken Pasta',
          imageUrl: 'https://images.unsplash.com/photo-1521389508051-d7ffb5dc8d54?auto=format&fit=crop&w=1200&q=80',
          subtitle: '30 min • 640 kcal',
        ),
        const AddRecipeSheetResult(
          title: 'AI: Crunchy BBQ Chickpea Wraps',
          imageUrl: 'https://images.unsplash.com/photo-1523986371872-9d3ba2e2f642?auto=format&fit=crop&w=1200&q=80',
          subtitle: '15 min • 510 kcal',
        ),
      ];

      final pick = ideas[Random().nextInt(ideas.length)];
      if (!mounted) return;
      context.pop(pick);
    } catch (e) {
      debugPrint('Failed to generate recipe: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Mock: generation failed. Please try again.'), behavior: SnackBarBehavior.floating),
      );
    } finally {
      if (mounted) setState(() => _isGenerating = false);
    }
  }

  void _submitManual() {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a recipe title.'), behavior: SnackBarBehavior.floating),
      );
      return;
    }

    final ingredients = _ingredientsController.text
        .split('\n')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList(growable: false);
    final instructions = _instructionsController.text.trim();

    context.pop(
      AddRecipeSheetResult(
        title: title,
        imageUrl: 'https://images.unsplash.com/photo-1512621776951-a57141f2eefd?auto=format&fit=crop&w=1200&q=80',
        subtitle: '30 min • 560 kcal',
        ingredients: ingredients,
        instructions: instructions,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
        child: Container(
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            border: Border.all(color: theme.colorScheme.outlineVariant.withValues(alpha: 0.6)),
          ),
          child: DefaultTabController(
            length: 2,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 42,
                      height: 5,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: Text('Add New Recipe', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
                      ),
                      IconButton(
                        onPressed: () => context.pop(),
                        icon: Icon(Icons.close_rounded, color: theme.colorScheme.onSurface),
                        tooltip: 'Close',
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Container(
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: theme.colorScheme.outlineVariant.withValues(alpha: 0.55)),
                    ),
                    padding: const EdgeInsets.all(6),
                    child: TabBar(
                      dividerColor: Colors.transparent,
                      labelColor: theme.colorScheme.onPrimaryContainer,
                      unselectedLabelColor: theme.colorScheme.onSurfaceVariant,
                      labelStyle: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w800),
                      unselectedLabelStyle: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
                      indicatorSize: TabBarIndicatorSize.tab,
                      indicator: BoxDecoration(
                        color: theme.colorScheme.primaryContainer,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      tabs: const [Tab(text: 'Paste Link'), Tab(text: 'Manual Entry')],
                    ),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    height: 420,
                    child: TabBarView(
                      children: [
                        _PasteLinkTab(
                          controller: _linkController,
                          isGenerating: _isGenerating,
                          onGenerate: _generateMockRecipe,
                        ),
                        _ManualEntryTab(
                          titleController: _titleController,
                          ingredientsController: _ingredientsController,
                          instructionsController: _instructionsController,
                          onSubmit: _submitManual,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PasteLinkTab extends StatelessWidget {
  final TextEditingController controller;
  final bool isGenerating;
  final VoidCallback onGenerate;

  const _PasteLinkTab({required this.controller, required this.isGenerating, required this.onGenerate});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: controller,
          textInputAction: TextInputAction.done,
          decoration: InputDecoration(
            labelText: 'Recipe link',
            hintText: 'Paste website, TikTok, or Instagram recipe link...',
            prefixIcon: const Icon(Icons.link_rounded),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
          ),
        ),
        const SizedBox(height: 14),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: isGenerating ? null : onGenerate,
            icon: isGenerating
                ? SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2.5, color: theme.colorScheme.onPrimary),
                  )
                : const Icon(Icons.auto_awesome_rounded, size: 18),
            label: Text(isGenerating ? 'Generating…' : 'Generate with Gemini AI'),
            style: FilledButton.styleFrom(
              backgroundColor: theme.colorScheme.primary,
              foregroundColor: theme.colorScheme.onPrimary,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'Mock flow: this will “generate” a saved recipe and add it to your Favorites.',
          style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
      ],
    );
  }
}

class _ManualEntryTab extends StatelessWidget {
  final TextEditingController titleController;
  final TextEditingController ingredientsController;
  final TextEditingController instructionsController;
  final VoidCallback onSubmit;

  const _ManualEntryTab({required this.titleController, required this.ingredientsController, required this.instructionsController, required this.onSubmit});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: titleController,
          textInputAction: TextInputAction.next,
          decoration: InputDecoration(
            labelText: 'Recipe title',
            hintText: 'e.g., High-Protein Taco Salad',
            prefixIcon: const Icon(Icons.restaurant_rounded),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: ingredientsController,
          maxLines: 5,
          textInputAction: TextInputAction.newline,
          decoration: InputDecoration(
            labelText: 'Ingredients (one per line)',
            hintText: 'e.g.\n1 lb ground turkey\n2 cups lettuce\n1 avocado',
            prefixIcon: const Icon(Icons.format_list_bulleted_rounded),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: instructionsController,
          maxLines: 5,
          textInputAction: TextInputAction.newline,
          decoration: InputDecoration(
            labelText: 'Cooking Instructions / Notes',
            hintText: 'Write quick steps or notes…',
            prefixIcon: const Icon(Icons.notes_rounded),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
          ),
        ),
        const SizedBox(height: 14),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: onSubmit,
            style: FilledButton.styleFrom(
              backgroundColor: theme.colorScheme.primary,
              foregroundColor: theme.colorScheme.onPrimary,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            child: const Text('Add Recipe'),
          ),
        ),
      ],
    );
  }
}
