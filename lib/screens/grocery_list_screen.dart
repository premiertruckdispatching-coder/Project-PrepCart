import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../nav.dart';
import '../providers/app_state_provider.dart';
import '../providers/grocery_provider.dart';
import '../services/serp_api_service.dart';
import '../theme.dart';
import 'package:harvestlist/screens/_price_comparison_widgets.dart';
import 'package:harvestlist/screens/price_override_sheet.dart';
import 'package:harvestlist/screens/manage_staples_sheet.dart';
import 'package:harvestlist/widgets/location_zip_badge.dart';

class GroceryListScreen extends StatefulWidget {
  const GroceryListScreen({super.key});

  @override
  State<GroceryListScreen> createState() => _GroceryListScreenState();
}

class _GroceryListScreenState extends State<GroceryListScreen> {
  final _itemController = TextEditingController();
  String _selectedBrand = 'No Preference';
  final Set<String> _selectedFilters = {};
  List<String> _flavorSuggestions = [];
  List<String> _sizesSuggestions = [];
  List<GroceryCatalogItem> _catalogSuggestions = const [];
  final Set<String> _selectedFlavors = {};
  final Set<String> _selectedSizes = {};
  bool _isComparingPrices = false;
  PriceComparisonVm? _priceComparison;

  void _prepareItemForAdd(String name) {
    final provider = context.read<GroceryProvider>();
    _itemController.text = name;
    _itemController.selection = TextSelection.fromPosition(TextPosition(offset: _itemController.text.length));
    setState(() {
      _catalogSuggestions = const [];
      _flavorSuggestions = SerpApiService.getFlavorSuggestions(name);
      _sizesSuggestions = provider.sizeOptionsForItemName(name);
      _selectedFlavors.clear();
      _selectedSizes.clear();
    });
  }

  @override
  void dispose() {
    _itemController.dispose();
    super.dispose();
  }

  void _addItem({required GroceryProvider groceryProvider, required AppStateProvider appState}) {
    final baseText = _itemController.text.trim();
    if (baseText.isEmpty) return;

    final flavorSuffix = _selectedFlavors.isNotEmpty ? ' ${_selectedFlavors.join(' ')}' : '';
    final sizeSuffix = _selectedSizes.isNotEmpty ? ' ${_selectedSizes.join(' ')}' : '';
    final fullName = '$baseText$flavorSuffix$sizeSuffix'.trim();
    if (fullName.isEmpty) return;

    appState.addToGroceryList(fullName);
    groceryProvider.addItem(fullName, _selectedBrand);

    // Auto-hide filters + reset selections after add.
    _itemController.clear();
    setState(() {
      _catalogSuggestions = const [];
      _flavorSuggestions = const [];
      _sizesSuggestions = const [];
      _selectedBrand = 'No Preference';
      _selectedFlavors.clear();
      _selectedSizes.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context),
            Expanded(
              child: Consumer2<GroceryProvider, AppStateProvider>(
                builder: (context, groceryProvider, appState, child) => Column(
                  children: [
                    Expanded(
                      child: Column(
                        children: [
                          Expanded(
                            child: BuildGroceryList(
                              items: appState.groceryList,
                              isCompared: appState.isCompared,
                              onDelete: (value) {
                                appState.removeFromGroceryList(value);
                                // Best-effort sync for the price-compare model list.
                                final match = groceryProvider.groceryList.where((e) => e.itemName == value).toList(growable: false);
                                for (final m in match) {
                                  groceryProvider.removeItem(m.id);
                                }

                                // If results are showing, keep them consistent with deletions.
                                setState(() => _priceComparison = null);
                              },
                            ),
                          ),
                          if (!appState.isCompared && _priceComparison != null)
                            PriceComparisonResultsSection(
                              comparison: _priceComparison!,
                              onClear: () {
                                context.read<AppStateProvider>().clearPriceResults();
                                setState(() => _priceComparison = null);
                              },
                            ),
                        ],
                      ),
                    ),
                    _buildBottomAction(context, groceryProvider, appState),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: AppSpacing.paddingLg,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primaryContainer,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(AppRadius.xl),
          bottomRight: Radius.circular(AppRadius.xl),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.shopping_basket, size: 32, color: Theme.of(context).colorScheme.primary),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  'PrepCart',
                  style: context.textStyles.headlineMedium!.bold.withColor(Theme.of(context).colorScheme.onPrimaryContainer),
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  LocationZipBadge(
                    foregroundColor: Theme.of(context).colorScheme.primary,
                    backgroundColor: Theme.of(context).colorScheme.surface,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  IconButton(
                    tooltip: 'Save List',
                    onPressed: () {
                      ScaffoldMessenger.of(context)
                        ..clearSnackBars()
                        ..showSnackBar(
                          const SnackBar(content: Text('List saved!'), behavior: SnackBarBehavior.floating),
                        );
                    },
                    icon: Icon(Icons.favorite_border, color: Theme.of(context).colorScheme.primary),
                    splashColor: Colors.transparent,
                    highlightColor: Colors.transparent,
                  ),
                  IconButton(
                    tooltip: 'Send List',
                    onPressed: () {
                      ScaffoldMessenger.of(context)
                        ..clearSnackBars()
                        ..showSnackBar(
                          const SnackBar(content: Text('Share coming soon'), behavior: SnackBarBehavior.floating),
                        );
                    },
                    icon: Icon(Icons.ios_share, color: Theme.of(context).colorScheme.primary),
                    splashColor: Colors.transparent,
                    highlightColor: Colors.transparent,
                  ),
                  IconButton(
                    tooltip: 'Import saved lists',
                    onPressed: () => context.push('${AppRoutes.home}saved?tab=lists'),
                    icon: Icon(Icons.folder_open_outlined, color: Theme.of(context).colorScheme.primary),
                    splashColor: Colors.transparent,
                    highlightColor: Colors.transparent,
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          _buildInputBar(context),
          const SizedBox(height: AppSpacing.md),
          _buildQuickAddStaples(context),
        ],
      ),
    );
  }

  Widget _buildInputBar(BuildContext context) {
    return Container(
      padding: AppSpacing.paddingMd,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Column(
        children: [
          TextField(
            controller: _itemController,
            onChanged: (text) {
              final provider = context.read<GroceryProvider>();
              setState(() {
                _catalogSuggestions = provider.searchCatalog(text, limit: 8);
                _flavorSuggestions = SerpApiService.getFlavorSuggestions(text);
                _sizesSuggestions = text.trim().isEmpty ? const [] : provider.sizeOptionsForItemName(text);
              });
            },
            decoration: InputDecoration(
              hintText: 'Add grocery item',
              prefixIcon: Icon(Icons.add_shopping_cart,
                  color: Theme.of(context).colorScheme.secondary),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: AppSpacing.md,
              ),
            ),
            onSubmitted: (_) => _addItem(groceryProvider: context.read<GroceryProvider>(), appState: context.read<AppStateProvider>()),
          ),
          if (_catalogSuggestions.isNotEmpty) ...[
            const SizedBox(height: 10),
            Align(alignment: Alignment.centerLeft, child: Text('Suggestions', style: context.textStyles.labelLarge!.semiBold.withColor(Theme.of(context).colorScheme.onSurfaceVariant))),
            const SizedBox(height: 6),
            Column(
              children: _catalogSuggestions.map((s) {
                return InkWell(
                  onTap: () => _prepareItemForAdd(s.name),
                  splashColor: Colors.transparent,
                  highlightColor: Colors.transparent,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      children: [
                        Container(
                          height: 32,
                          width: 32,
                          decoration: BoxDecoration(color: Theme.of(context).colorScheme.surfaceContainerHighest, borderRadius: BorderRadius.circular(10)),
                          child: Icon(s.department.icon, size: 18, color: Theme.of(context).colorScheme.primary),
                        ),
                        const SizedBox(width: 10),
                        Expanded(child: Text(s.name, style: context.textStyles.bodyMedium!.semiBold.withColor(Theme.of(context).colorScheme.onSurface))),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(color: Theme.of(context).colorScheme.surfaceContainerHighest, borderRadius: BorderRadius.circular(999)),
                          child: Text(s.department.label, style: context.textStyles.labelSmall!.semiBold.withColor(Theme.of(context).colorScheme.onSurfaceVariant)),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(growable: false),
            ),
          ],

          // 1. FLAVORS FILTER (Appears First)
          if (_flavorSuggestions.isNotEmpty) ...[
            const Text('Flavor:',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            Wrap(
              spacing: 6.0,
              children: _flavorSuggestions.map((flavor) {
                final isSelected = _selectedFlavors.contains(flavor);
                return FilterChip(
                  label: Text(flavor),
                  selected: isSelected,
                  onSelected: (selected) {
                    setState(() {
                      selected
                          ? _selectedFlavors.add(flavor)
                          : _selectedFlavors.remove(flavor);
                    });
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 12), // Spacing between rows
          ],

// 2. SIZES FILTER (Appears Second)
          if (_sizesSuggestions.isNotEmpty) ...[
            const Text('Size/Quantity:',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            Wrap(
              spacing: 6.0,
              children: _sizesSuggestions.map((size) {
                final isSelected = _selectedSizes.contains(size);
                return FilterChip(
                  label: Text(size),
                  selected: isSelected,
                  onSelected: (selected) {
                    setState(() {
                      selected
                          ? _selectedSizes.add(size)
                          : _selectedSizes.remove(size);
                    });
                  },
                );
              }).toList(),
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              ElevatedButton(
                onPressed: () => _addItem(groceryProvider: context.read<GroceryProvider>(), appState: context.read<AppStateProvider>()),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  foregroundColor: Theme.of(context).colorScheme.onPrimary,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.md)),
                  padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg, vertical: AppSpacing.md),
                ),
                child: const Text('Add'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickAddStaples(BuildContext context) {
    return Consumer2<GroceryProvider, AppStateProvider>(
      builder: (context, groceryProvider, appState, child) {
        final prefs = appState.dietPreferences;
        final staples = <(String, String)>[
          ('+ Eggs', 'Eggs'),
          ('+ Bread', 'Bread'),
          ('+ Bananas', 'Bananas'),
          if (!prefs.contains('Dairy-Free')) ('+ Milk', 'Milk'),
          if (!prefs.contains('Dairy-Free')) ('+ Butter', 'Butter'),
          if (prefs.contains('Dairy-Free')) ('+ Oat Milk', 'Oat milk'),
          if (prefs.contains('Budget-Friendly') || prefs.contains('Big-Batch Prep')) ('+ Rice', 'Rice'),
          if (prefs.contains('Budget-Friendly') || prefs.contains('Big-Batch Prep')) ('+ Black Beans', 'Black beans'),
          if (prefs.contains('Low-Carb')) ('+ Cauliflower Rice', 'Cauliflower rice'),
          if (prefs.contains('Mexican')) ('+ Tortillas', 'Tortillas'),
          if (prefs.contains('Mexican')) ('+ Salsa', 'Salsa'),
          if (prefs.contains('Mediterranean') && !prefs.contains('Dairy-Free')) ('+ Feta', 'Feta cheese'),
          if (prefs.contains('Mediterranean')) ('+ Olives', 'Olives'),
          if (prefs.contains('Mediterranean')) ('+ Chickpeas', 'Chickpeas'),
        ];

        return Container(
          padding: AppSpacing.paddingMd,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(child: Text('Quick Add Staples', style: context.textStyles.titleSmall!.semiBold.withColor(Theme.of(context).colorScheme.onSurface))),
                  IconButton(
                    tooltip: 'Manage staples',
                    onPressed: () => ManageStaplesSheet.show(context),
                    visualDensity: VisualDensity.compact,
                    constraints: const BoxConstraints.tightFor(width: 34, height: 34),
                    icon: Icon(Icons.settings_rounded, size: 18, color: Theme.of(context).colorScheme.onSurfaceVariant),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              SizedBox(
                height: 38,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: staples.length,
                  separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.sm),
                  itemBuilder: (context, index) {
                    final (label, value) = staples[index];
                    return ActionChip(
                      label: Text(label, style: context.textStyles.labelLarge!.semiBold),
                      visualDensity: VisualDensity.compact,
                      side: BorderSide(color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.18)),
                      backgroundColor: Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.35),
                      labelStyle: TextStyle(color: Theme.of(context).colorScheme.primary),
                      onPressed: () {
                        _prepareItemForAdd(value);
                        if (mounted) setState(() => _priceComparison = null);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBottomAction(BuildContext context, GroceryProvider provider, AppStateProvider appState) {
    return Container(
      padding: AppSpacing.paddingLg,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).colorScheme.shadow.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SizedBox(
        width: double.infinity,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: ElevatedButton(
            onPressed: _isComparingPrices
                ? null
                : () {
                    // In-place compare mode (no navigation). Switch app state so the list
                    // groups items under store headers with mock low prices.
                    appState.setIsCompared(true);
                    setState(() {
                      _priceComparison = null;
                      _isComparingPrices = false;
                    });
                  },
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.tertiary,
              foregroundColor: Theme.of(context).colorScheme.onTertiary,
              disabledBackgroundColor:
                  Theme.of(context).colorScheme.surfaceContainerHighest,
              disabledForegroundColor:
                  Theme.of(context).colorScheme.onSurfaceVariant,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md)),
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
            ),
            child: _isComparingPrices
                ? SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(
                          Theme.of(context).colorScheme.onTertiary),
                    ),
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.search,
                          color: Theme.of(context).colorScheme.onTertiary),
                      const SizedBox(width: AppSpacing.sm),
                      Text('Compare Prices',
                          style: context.textStyles.titleMedium!.semiBold),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

class ComparedGroceryList extends StatelessWidget {
  final List<String> items;
  final ValueChanged<String> onDelete;

  const ComparedGroceryList({super.key, required this.items, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppStateProvider>();

    final grouped = <String, List<_ComparedItem>>{
      'Walmart': <_ComparedItem>[],
      'Aldi': <_ComparedItem>[],
      'Publix': <_ComparedItem>[],
    };

    for (final item in items) {
      final resolved = _ComparedItem.resolve(item, appState);
      grouped.putIfAbsent(resolved.store, () => <_ComparedItem>[]).add(resolved);
    }

    final visibleStores = ['Walmart', 'Aldi', 'Publix'].where((s) => (grouped[s]?.isNotEmpty ?? false)).toList(growable: false);

    return ListView.builder(
      padding: AppSpacing.paddingMd,
      itemCount: visibleStores.length,
      itemBuilder: (context, storeIndex) {
        final store = visibleStores[storeIndex];
        final storeItems = grouped[store] ?? const <_ComparedItem>[];

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm, top: AppSpacing.sm),
              child: Row(
                children: [
                  Expanded(
                    child: Text(store, style: context.textStyles.titleMedium!.bold.withColor(Theme.of(context).colorScheme.onSurface)),
                  ),
                  FilledButton.icon(
                    onPressed: () {
                      final messenger = ScaffoldMessenger.of(context);
                      messenger.clearSnackBars();
                      messenger.showSnackBar(
                        SnackBar(
                          content: Text('Mock Action: Items successfully transferred to your $store pickup cart!'),
                          backgroundColor: Theme.of(context).colorScheme.primary,
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    },
                    style: FilledButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      shape: const StadiumBorder(),
                      backgroundColor: Theme.of(context).colorScheme.primary,
                      foregroundColor: Theme.of(context).colorScheme.onPrimary,
                      textStyle: context.textStyles.labelLarge!.semiBold,
                    ),
                    icon: const Icon(Icons.shopping_bag_outlined, size: 18),
                    label: const Text('Send to Cart'),
                  ),
                ],
              ),
            ),
            ...storeItems.map((e) => ComparedGroceryItemCard(item: e, onDelete: onDelete)),
            const SizedBox(height: AppSpacing.sm),
          ],
        );
      },
    );
  }
}

class ComparedGroceryItemCard extends StatelessWidget {
  final _ComparedItem item;
  final ValueChanged<String> onDelete;

  const ComparedGroceryItemCard({super.key, required this.item, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppStateProvider>();
    final quantity = appState.quantityFor(item.name);
    final isChecked = appState.isGroceryItemChecked(item.name);

    Future<void> onOverride() async {
      final allStores = const ['Aldi', 'Walmart', 'Publix'];
      final otherStores = allStores.where((s) => s != item.store).toList(growable: false);

      final options = <PriceOverrideOption>[
        PriceOverrideOption(storeName: item.store, price: item.price, isCurrent: true),
        if (otherStores.isNotEmpty) PriceOverrideOption(storeName: otherStores[0], price: (item.price + 0.27)),
        if (otherStores.length > 1) PriceOverrideOption(storeName: otherStores[1], price: (item.price + 0.62)),
      ];

      final result = await PriceOverrideSheet.show(
        context,
        itemTitle: item.name,
        options: options,
        confirmLabel: 'Confirm Change',
      );

      if (result == null) return;
      context.read<AppStateProvider>().setComparedOverride(item: item.name, store: result.selected.storeName, price: result.selected.price);
    }

    final baseTextStyle = context.textStyles.titleMedium!.withColor(Theme.of(context).colorScheme.onSurface);
    final textStyle = isChecked
        ? baseTextStyle.copyWith(
            decoration: TextDecoration.lineThrough,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          )
        : baseTextStyle;

    return AnimatedOpacity(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      opacity: isChecked ? 0.62 : 1.0,
      child: Card(
        margin: const EdgeInsets.only(bottom: AppSpacing.md),
        child: InkWell(
          onTap: onOverride,
          borderRadius: BorderRadius.circular(AppRadius.md),
          splashColor: Colors.transparent,
          highlightColor: Theme.of(context).colorScheme.primary.withValues(alpha: 0.04),
          child: Padding(
            padding: AppSpacing.paddingMd,
            child: Row(
              children: [
              InkWell(
                onTap: () {
                  context.read<AppStateProvider>().toggleGroceryItemChecked(item.name);
                  // Prevent card onTap from firing when toggling checkbox.
                },
                borderRadius: BorderRadius.circular(999),
                splashColor: Colors.transparent,
                highlightColor: Colors.transparent,
                child: Padding(
                  padding: const EdgeInsets.all(6),
                  child: Icon(
                    isChecked ? Icons.check_circle : Icons.radio_button_unchecked,
                    size: 22,
                    color: isChecked
                        ? Theme.of(context).colorScheme.primary
                        : Theme.of(context).colorScheme.primary.withValues(alpha: 0.65),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(child: Text(item.name, style: textStyle, overflow: TextOverflow.ellipsis)),
              const SizedBox(width: AppSpacing.sm),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.15)),
                ),
                child: Text(
                  '\$${item.price.toStringAsFixed(2)}',
                  style: context.textStyles.labelLarge!.semiBold.withColor(Theme.of(context).colorScheme.primary),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      constraints: const BoxConstraints.tightFor(width: 32, height: 32),
                      padding: EdgeInsets.zero,
                      onPressed: quantity <= 1 ? null : () => context.read<AppStateProvider>().decrementQuantity(item.name),
                      icon: Icon(Icons.remove, size: 18, color: Theme.of(context).colorScheme.onSurfaceVariant),
                      splashColor: Colors.transparent,
                      highlightColor: Colors.transparent,
                    ),
                    SizedBox(
                      width: 18,
                      child: Text(
                        '$quantity',
                        textAlign: TextAlign.center,
                        style: context.textStyles.labelLarge!.withColor(Theme.of(context).colorScheme.onSurface),
                      ),
                    ),
                    IconButton(
                      constraints: const BoxConstraints.tightFor(width: 32, height: 32),
                      padding: EdgeInsets.zero,
                      onPressed: () => context.read<AppStateProvider>().incrementQuantity(item.name),
                      icon: Icon(Icons.add, size: 18, color: Theme.of(context).colorScheme.onSurfaceVariant),
                      splashColor: Colors.transparent,
                      highlightColor: Colors.transparent,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              IconButton(
                onPressed: () => onDelete(item.name),
                icon: Icon(Icons.delete_outline, color: Theme.of(context).colorScheme.error),
                splashColor: Colors.transparent,
                highlightColor: Colors.transparent,
              ),
            ],
          ),
        ),
      ),
    ),
  );
  }
}

class _ComparedItem {
  final String name;
  final String store;
  final double price;

  const _ComparedItem({required this.name, required this.store, required this.price});

  factory _ComparedItem.resolve(String rawName, AppStateProvider appState) {
    final name = rawName.trim();
    final cleaned = name.toLowerCase();

    final overrideStore = appState.comparedStoreFor(name);
    final overridePrice = appState.comparedPriceFor(name);
    if (overrideStore != null && overridePrice != null) {
      return _ComparedItem(name: name, store: overrideStore, price: overridePrice);
    }

    if (cleaned.contains('milk')) return _ComparedItem(name: name, store: 'Walmart', price: 2.88);
    if (cleaned.contains('egg')) return _ComparedItem(name: name, store: 'Aldi', price: 1.99);
    if (cleaned.contains('steak')) return _ComparedItem(name: name, store: 'Publix', price: 7.59);

    // Reasonable defaults so every item gets a store/price and no placeholder tags are shown.
    return _ComparedItem(name: name, store: 'Walmart', price: 3.49);
  }
}

class BuildGroceryList extends StatelessWidget {
  final List<String> items;
  final bool isCompared;
  final ValueChanged<String> onDelete;

  const BuildGroceryList({super.key, required this.items, required this.isCompared, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.shopping_cart_outlined, size: 80, color: Theme.of(context).colorScheme.outline),
            const SizedBox(height: AppSpacing.lg),
            Text('No items yet', style: context.textStyles.titleLarge!.withColor(Theme.of(context).colorScheme.onSurface)),
            const SizedBox(height: AppSpacing.sm),
            Text('Add your first grocery item above', style: context.textStyles.bodyMedium!.withColor(Theme.of(context).colorScheme.onSurfaceVariant)),
          ],
        ),
      );
    }

    if (isCompared) return ComparedGroceryList(items: items, onDelete: onDelete);

    return ListView.builder(
      padding: AppSpacing.paddingMd,
      itemCount: items.length,
      itemBuilder: (context, index) {
        final value = items[index];
        final appState = context.watch<AppStateProvider>();
        final quantity = appState.quantityFor(value);

        final isChecked = appState.isGroceryItemChecked(value);
        final baseTextStyle = context.textStyles.titleMedium!.withColor(Theme.of(context).colorScheme.onSurface);
        final textStyle = isChecked
            ? baseTextStyle.copyWith(
                decoration: TextDecoration.lineThrough,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              )
            : baseTextStyle;
        final showEggsBadge = value.trim().toLowerCase() == 'eggs 60 pack';

        return AnimatedOpacity(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          opacity: isChecked ? 0.62 : 1.0,
          child: Card(
            margin: const EdgeInsets.only(bottom: AppSpacing.md),
            child: Padding(
              padding: AppSpacing.paddingMd,
              child: Row(
                children: [
                  InkWell(
                    onTap: () => context.read<AppStateProvider>().toggleGroceryItemChecked(value),
                    borderRadius: BorderRadius.circular(999),
                    splashColor: Colors.transparent,
                    highlightColor: Colors.transparent,
                    child: Padding(
                      padding: const EdgeInsets.all(6),
                      child: Icon(
                        isChecked ? Icons.check_circle : Icons.radio_button_unchecked,
                        size: 22,
                        color: isChecked
                            ? Theme.of(context).colorScheme.primary
                            : Theme.of(context).colorScheme.primary.withValues(alpha: 0.65),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(value, style: textStyle, overflow: TextOverflow.ellipsis),
                        if (showEggsBadge) ...[
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.lightBlue.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(color: Colors.lightBlue.withValues(alpha: 0.28)),
                            ),
                            child: Text(
                              'For: Salmon & Sweet Potato Tray Bake',
                              style: context.textStyles.labelMedium!.withColor(Theme.of(context).colorScheme.onSurfaceVariant),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          constraints: const BoxConstraints.tightFor(width: 32, height: 32),
                          padding: EdgeInsets.zero,
                          onPressed: quantity <= 1 ? null : () => context.read<AppStateProvider>().decrementQuantity(value),
                          icon: Icon(Icons.remove, size: 18, color: Theme.of(context).colorScheme.onSurfaceVariant),
                          splashColor: Colors.transparent,
                          highlightColor: Colors.transparent,
                        ),
                        SizedBox(
                          width: 18,
                          child: Text(
                            '$quantity',
                            textAlign: TextAlign.center,
                            style: context.textStyles.labelLarge!.withColor(Theme.of(context).colorScheme.onSurface),
                          ),
                        ),
                        IconButton(
                          constraints: const BoxConstraints.tightFor(width: 32, height: 32),
                          padding: EdgeInsets.zero,
                          onPressed: () => context.read<AppStateProvider>().incrementQuantity(value),
                          icon: Icon(Icons.add, size: 18, color: Theme.of(context).colorScheme.onSurfaceVariant),
                          splashColor: Colors.transparent,
                          highlightColor: Colors.transparent,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  IconButton(
                    onPressed: () => onDelete(value),
                    icon: Icon(Icons.delete_outline, color: Theme.of(context).colorScheme.error),
                    splashColor: Colors.transparent,
                    highlightColor: Colors.transparent,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
