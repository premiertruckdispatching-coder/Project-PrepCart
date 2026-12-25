import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:harvestlist/models/saved_grocery_list.dart';
import 'package:harvestlist/widgets/location_zip_badge.dart';

// ignore: depend_on_referenced_packages
import 'package:harvestlist/screens/add_recipe_sheet.dart';
import 'package:harvestlist/screens/edit_saved_list_sheet.dart';

class SavedCollectionsScreen extends StatefulWidget {
  final int initialTabIndex;

  const SavedCollectionsScreen({super.key, this.initialTabIndex = 0});

  @override
  State<SavedCollectionsScreen> createState() => _SavedCollectionsScreenState();
}

class _SavedCollectionsScreenState extends State<SavedCollectionsScreen> with TickerProviderStateMixin {
  late final TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  String _recipeSearchQuery = '';

  final List<_MockRecipeCardData> _favoriteRecipes = [
    const _MockRecipeCardData(
      title: 'Spicy Thai Peanut Zucchini Noodles',
      imageUrl: 'https://images.unsplash.com/photo-1604908176997-125f25cc500f?auto=format&fit=crop&w=1200&q=80',
      subtitle: '25 min • 510 kcal',
    ),
    const _MockRecipeCardData(
      title: 'Chicken Caesar Salad',
      imageUrl: 'https://images.unsplash.com/photo-1551892374-ecf8754cf8b0?auto=format&fit=crop&w=1200&q=80',
      subtitle: '15 min • 420 kcal',
    ),
    const _MockRecipeCardData(
      title: 'Sheet Pan Lemon Herb Chicken',
      imageUrl: 'https://images.unsplash.com/photo-1604908554027-6a3d2b8f6f52?auto=format&fit=crop&w=1200&q=80',
      subtitle: '30 min • 610 kcal',
    ),
    const _MockRecipeCardData(
      title: 'Garlic Shrimp & Quinoa Bowl',
      imageUrl: 'https://images.unsplash.com/photo-1559847844-5315695dadae?auto=format&fit=crop&w=1200&q=80',
      subtitle: '20 min • 540 kcal',
    ),
    const _MockRecipeCardData(
      title: 'Turkey Chili Meal Prep',
      imageUrl: 'https://images.unsplash.com/photo-1547592166-23ac45744acd?auto=format&fit=crop&w=1200&q=80',
      subtitle: '40 min • 680 kcal',
    ),
  ];

  late final List<SavedGroceryList> _savedLists = [
    SavedGroceryList(
      id: 'weekly-staples',
      title: 'Standard Weekly Staples',
      subtitle: 'Saved 2 weeks ago',
      items: const [
        SavedGroceryListItem(id: 'milk', name: 'Milk'),
        SavedGroceryListItem(id: 'eggs', name: 'Eggs'),
        SavedGroceryListItem(id: 'bread', name: 'Bread'),
        SavedGroceryListItem(id: 'bananas', name: 'Bananas'),
        SavedGroceryListItem(id: 'chicken', name: 'Chicken breast'),
        SavedGroceryListItem(id: 'rice', name: 'Jasmine rice'),
        SavedGroceryListItem(id: 'yogurt', name: 'Greek yogurt'),
        SavedGroceryListItem(id: 'spinach', name: 'Baby spinach'),
        SavedGroceryListItem(id: 'tomatoes', name: 'Cherry tomatoes'),
        SavedGroceryListItem(id: 'cheese', name: 'Shredded cheese'),
        SavedGroceryListItem(id: 'oats', name: 'Oats'),
        SavedGroceryListItem(id: 'berries', name: 'Frozen berries'),
        SavedGroceryListItem(id: 'olive-oil', name: 'Olive oil'),
        SavedGroceryListItem(id: 'onions', name: 'Yellow onions'),
      ],
    ),
    SavedGroceryList(
      id: 'thanksgiving',
      title: 'Thanksgiving Prep',
      subtitle: 'Saved last month',
      items: const [
        SavedGroceryListItem(id: 'turkey', name: 'Turkey'),
        SavedGroceryListItem(id: 'cranberry', name: 'Cranberry sauce'),
        SavedGroceryListItem(id: 'potatoes', name: 'Yukon gold potatoes'),
        SavedGroceryListItem(id: 'gravy', name: 'Gravy mix'),
        SavedGroceryListItem(id: 'green-beans', name: 'Green beans'),
        SavedGroceryListItem(id: 'stuffing', name: 'Stuffing mix'),
        SavedGroceryListItem(id: 'pumpkin', name: 'Pumpkin purée'),
        SavedGroceryListItem(id: 'cream', name: 'Heavy cream'),
      ],
    ),
    SavedGroceryList(
      id: 'camping',
      title: 'Camping Trip',
      subtitle: 'Saved yesterday',
      items: const [
        SavedGroceryListItem(id: 'trail', name: 'Trail mix'),
        SavedGroceryListItem(id: 'marshmallows', name: 'Marshmallows'),
        SavedGroceryListItem(id: 'hot-dogs', name: 'Hot dogs'),
        SavedGroceryListItem(id: 'buns', name: 'Buns'),
        SavedGroceryListItem(id: 'chips', name: 'Chips'),
        SavedGroceryListItem(id: 'water', name: 'Water bottles'),
        SavedGroceryListItem(id: 'fruit', name: 'Apples'),
        SavedGroceryListItem(id: 'coffee', name: 'Instant coffee'),
      ],
    ),
  ];

  static const _tabs = [
    Tab(text: 'Favorite Recipes'),
    Tab(text: 'Saved Lists'),
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: _tabs.length,
      initialIndex: widget.initialTabIndex.clamp(0, _tabs.length - 1),
      vsync: this,
    );
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) setState(() {});
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  List<_MockRecipeCardData> get _filteredRecipes {
    final q = _recipeSearchQuery.trim().toLowerCase();
    if (q.isEmpty) return List<_MockRecipeCardData>.from(_favoriteRecipes);
    return _favoriteRecipes.where((r) => r.title.toLowerCase().contains(q)).toList();
  }

  Future<void> _openAddRecipeSheet() async {
    final result = await AddRecipeSheet.show(context);
    if (!mounted || result == null) return;

    setState(() {
      _recipeSearchQuery = '';
      _searchController.clear();
      _favoriteRecipes.insert(0, _MockRecipeCardData(title: result.title, imageUrl: result.imageUrl, subtitle: result.subtitle));
    });

    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Saved: ${result.title}'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _promptCreateNewList() async {
    final theme = Theme.of(context);
    final controller = TextEditingController();

    final name = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: theme.colorScheme.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) {
        final viewInsets = MediaQuery.viewInsetsOf(context);
        return Padding(
          padding: EdgeInsets.fromLTRB(16, 14, 16, 16 + viewInsets.bottom),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text('New List', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
                  ),
                  IconButton(
                    onPressed: () => context.pop(),
                    icon: const Icon(Icons.close_rounded),
                    tooltip: 'Close',
                  ),
                ],
              ),
              const SizedBox(height: 10),
              TextField(
                controller: controller,
                textInputAction: TextInputAction.done,
                decoration: InputDecoration(
                  hintText: 'e.g., Costco Run',
                  filled: true,
                  fillColor: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.55),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                ),
                onSubmitted: (_) => context.pop(controller.text.trim()),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () => context.pop(controller.text.trim()),
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('Create List'),
                ),
              ),
            ],
          ),
        );
      },
    );

    controller.dispose();
    final trimmed = name?.trim() ?? '';
    if (!mounted || trimmed.isEmpty) return;

    setState(() {
      _savedLists.insert(
        0,
        SavedGroceryList(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          title: trimmed,
          subtitle: 'Just now',
          items: const [
            SavedGroceryListItem(id: 'example-1', name: 'Example item 1'),
            SavedGroceryListItem(id: 'example-2', name: 'Example item 2'),
          ],
        ),
      );
    });

    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Created list: $trimmed'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _openEditSavedListSheet(int index) async {
    final list = _savedLists[index];
    final result = await EditSavedListSheet.show(context, list);
    if (!mounted || result == null) return;

    setState(() {
      _savedLists[index] = result;
    });

    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Saved changes to “${result.title}”'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _mergeListIntoActive(SavedGroceryList list) {
    final theme = Theme.of(context);
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Mock Action: ${list.itemCount} items from ${list.title} successfully merged into your active Groceries list!'),
        behavior: SnackBarBehavior.floating,
        backgroundColor: theme.colorScheme.primary,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final showFab = _tabController.index == 0;

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      floatingActionButton: showFab
          ? FloatingActionButton(
              onPressed: _openAddRecipeSheet,
              backgroundColor: theme.colorScheme.primary,
              foregroundColor: theme.colorScheme.onPrimary,
              child: const Icon(Icons.add_rounded),
            )
          : null,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  IconButton(
                    onPressed: () => context.pop(),
                    icon: Icon(Icons.arrow_back, color: theme.colorScheme.onSurface),
                    tooltip: 'Back',
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Saved Collections',
                      style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const LocationZipBadge(),
                ],
              ),
              const SizedBox(height: 10),
              Container(
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: theme.colorScheme.outlineVariant.withValues(alpha: 0.55)),
                ),
                padding: const EdgeInsets.all(6),
                child: TabBar(
                  controller: _tabController,
                  tabs: _tabs,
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
                ),
              ),
              const SizedBox(height: 14),
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _FavoriteRecipesTab(
                      recipes: _filteredRecipes,
                      searchController: _searchController,
                      searchQuery: _recipeSearchQuery,
                      onSearchChanged: (value) => setState(() => _recipeSearchQuery = value),
                      onClear: () => setState(() {
                        _recipeSearchQuery = '';
                        _searchController.clear();
                      }),
                    ),
                    _SavedListsTab(
                      lists: _savedLists,
                      onCreateNewList: _promptCreateNewList,
                      onEditList: _openEditSavedListSheet,
                      onMerge: _mergeListIntoActive,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FavoriteRecipesTab extends StatelessWidget {
  final List<_MockRecipeCardData> recipes;
  final TextEditingController searchController;
  final String searchQuery;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onClear;

  const _FavoriteRecipesTab({required this.recipes, required this.searchController, required this.searchQuery, required this.onSearchChanged, required this.onClear});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      children: [
        Container(
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: theme.colorScheme.outlineVariant.withValues(alpha: 0.55)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 18,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Row(
            children: [
              Icon(Icons.search_rounded, color: theme.colorScheme.onSurfaceVariant),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: searchController,
                  onChanged: onSearchChanged,
                  decoration: const InputDecoration(
                    hintText: 'Search saved recipes...',
                    border: InputBorder.none,
                  ),
                ),
              ),
              if (searchQuery.trim().isNotEmpty)
                IconButton(
                  onPressed: onClear,
                  icon: Icon(Icons.close_rounded, color: theme.colorScheme.onSurfaceVariant),
                  tooltip: 'Clear',
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.only(bottom: 8),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 0.78,
            ),
            itemCount: recipes.length,
            itemBuilder: (context, index) => _FavoriteRecipeCard(data: recipes[index]),
          ),
        ),
      ],
    );
  }
}

class _SavedListsTab extends StatelessWidget {
  final List<SavedGroceryList> lists;
  final VoidCallback onCreateNewList;
  final ValueChanged<int> onEditList;
  final ValueChanged<SavedGroceryList> onMerge;

  const _SavedListsTab({required this.lists, required this.onCreateNewList, required this.onEditList, required this.onMerge});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Row(
            children: [
              Expanded(
                child: Text('Saved Lists', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900)),
              ),
              OutlinedButton.icon(
                onPressed: onCreateNewList,
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('New List'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.only(bottom: 8),
            itemCount: lists.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final list = lists[index];
              final icon = switch (list.id) {
                'weekly-staples' => Icons.shopping_basket_outlined,
                'thanksgiving' => Icons.local_dining_outlined,
                'camping' => Icons.terrain_outlined,
                _ => Icons.list_alt_rounded,
              };
              return _SavedListCard(
                list: list,
                icon: icon,
                onTap: () => onEditList(index),
                onMerge: () => onMerge(list),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _FavoriteRecipeCard extends StatelessWidget {
  final _MockRecipeCardData data;

  const _FavoriteRecipeCard({required this.data});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return InkWell(
      onTap: () {
        ScaffoldMessenger.of(context).clearSnackBars();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Mock: would open “${data.title}”'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      },
      borderRadius: BorderRadius.circular(18),
      child: Container(
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: theme.colorScheme.outlineVariant.withValues(alpha: 0.55)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 22,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 1.35,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(data.imageUrl, fit: BoxFit.cover),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withValues(alpha: 0.0),
                          Colors.black.withValues(alpha: 0.32),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    right: 10,
                    top: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surface.withValues(alpha: 0.92),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: theme.colorScheme.outlineVariant.withValues(alpha: 0.4)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.favorite_border, size: 16, color: theme.colorScheme.primary),
                          const SizedBox(width: 6),
                          Text('Saved', style: theme.textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w800)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    data.title,
                    style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w900, height: 1.15),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    data.subtitle,
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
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

class _SavedListCard extends StatelessWidget {
  final SavedGroceryList list;
  final IconData icon;
  final VoidCallback onTap;
  final VoidCallback onMerge;

  const _SavedListCard({required this.list, required this.icon, required this.onTap, required this.onMerge});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: theme.colorScheme.outlineVariant.withValues(alpha: 0.55)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: theme.colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: theme.colorScheme.onPrimaryContainer),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            list.title,
                            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 10),
                        OutlinedButton.icon(
                          onPressed: onMerge,
                          icon: const Icon(Icons.add_shopping_cart_rounded, size: 18),
                          label: const Text('Merge'),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
                            side: BorderSide(color: theme.colorScheme.outlineVariant.withValues(alpha: 0.75)),
                            foregroundColor: theme.colorScheme.onSurface,
                            textStyle: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w800),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${list.itemCount} items • ${list.subtitle}',
                      style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(Icons.tap_and_play_rounded, size: 16, color: theme.colorScheme.onSurfaceVariant),
                        const SizedBox(width: 6),
                        Text('Tap to view & edit', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MockRecipeCardData {
  final String title;
  final String imageUrl;
  final String subtitle;

  const _MockRecipeCardData({required this.title, required this.imageUrl, required this.subtitle});
}

