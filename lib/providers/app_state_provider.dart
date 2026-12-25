import 'package:flutter/foundation.dart';

/// Lightweight app-wide state for simple cross-screen values.
///
/// Note: This is intentionally separate from [GroceryProvider], which manages
/// the richer grocery cart model (List<GroceryItem>, pricing, etc.).
class AppStateProvider extends ChangeNotifier {
  final List<String> _groceryList = [];
  final Map<String, int> _groceryQuantities = <String, int>{};
  final Set<String> _checkedGroceryItems = <String>{};

  bool _isCompared = false;
  final Map<String, String> _comparedStoreByItem = <String, String>{};
  final Map<String, double> _comparedPriceByItem = <String, double>{};

  Map<String, dynamic> _currentMealPlan = <String, dynamic>{};
  Map<String, dynamic> _priceResults = <String, dynamic>{};

  // Mock account state (no backend connected).
  bool _isLoggedIn = true;
  bool _isPro = false;
  String _displayName = 'Josh';

  // Mock location state (used for local store pricing).
  String _zipCode = '34711';

  // Mock onboarding/profile preferences.
  int _weeklyGrocerySpendDollars = 150;
  Set<String> _wholesaleClubMemberships = <String>{};

  List<String> get groceryList => List.unmodifiable(_groceryList);
  Map<String, int> get groceryQuantities => Map<String, int>.unmodifiable(_groceryQuantities);
  Set<String> get checkedGroceryItems => Set<String>.unmodifiable(_checkedGroceryItems);
  bool get isCompared => _isCompared;
  Map<String, String> get comparedStoreByItem => Map<String, String>.unmodifiable(_comparedStoreByItem);
  Map<String, double> get comparedPriceByItem => Map<String, double>.unmodifiable(_comparedPriceByItem);
  Map<String, dynamic> get currentMealPlan => Map<String, dynamic>.unmodifiable(_currentMealPlan);
  Map<String, dynamic> get priceResults => Map<String, dynamic>.unmodifiable(_priceResults);

  bool get isLoggedIn => _isLoggedIn;
  bool get isPro => _isPro;
  String get displayName => _displayName;
  String get zipCode => _zipCode;
  int get weeklyGrocerySpendDollars => _weeklyGrocerySpendDollars;
  Set<String> get wholesaleClubMemberships => Set<String>.unmodifiable(_wholesaleClubMemberships); void setWholesaleClubMemberships(Set<String> memberships) { _wholesaleClubMemberships = {...memberships}; notifyListeners(); } void toggleWholesaleClubMembership(String club) { final next = {..._wholesaleClubMemberships}; if (next.contains(club)) { next.remove(club); } else { next.add(club); } setWholesaleClubMemberships(next); }

  int quantityFor(String item) {
    final v = item.trim();
    if (v.isEmpty) return 1;
    final q = _groceryQuantities[v];
    return (q == null || q < 1) ? 1 : q;
  }

  void setQuantityFor(String item, int quantity) {
    final v = item.trim();
    if (v.isEmpty) return;
    final next = quantity < 1 ? 1 : quantity;
    _groceryQuantities[v] = next;
    notifyListeners();
  }

  void incrementQuantity(String item) => setQuantityFor(item, quantityFor(item) + 1);

  void decrementQuantity(String item) {
    final current = quantityFor(item);
    if (current <= 1) return;
    setQuantityFor(item, current - 1);
  }

  void setGroceryList(List<String> items) {
    final sanitized = items.map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
    _groceryList
      ..clear()
      ..addAll(sanitized);

    _isCompared = false;

    final keep = sanitized.toSet();
    _comparedStoreByItem.removeWhere((key, _) => !keep.contains(key));
    _comparedPriceByItem.removeWhere((key, _) => !keep.contains(key));

    // Ensure every item has a quantity.
    _groceryQuantities.removeWhere((key, _) => !keep.contains(key));
    for (final item in sanitized) {
      _groceryQuantities.putIfAbsent(item, () => 1);
    }

    // Remove checked state for items no longer present.
    _checkedGroceryItems.removeWhere((e) => !keep.contains(e));

    notifyListeners();
  }

  void addToGroceryList(String item) {
    final v = item.trim();
    if (v.isEmpty) return;
    _groceryList.add(v);
    _groceryQuantities.putIfAbsent(v, () => 1);
    _isCompared = false;
    _comparedStoreByItem.remove(v);
    _comparedPriceByItem.remove(v);
    notifyListeners();
  }

  void addManyToGroceryList(Iterable<String> items) {
    final sanitized = items.map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
    if (sanitized.isEmpty) return;
    _groceryList.addAll(sanitized);
    _isCompared = false;
    for (final item in sanitized) {
      _groceryQuantities.putIfAbsent(item, () => 1);
      _comparedStoreByItem.remove(item);
      _comparedPriceByItem.remove(item);
    }
    notifyListeners();
  }

  /// Normalizes recipe ingredient strings into clean grocery item names,
  /// then deduplicates against the existing list (based on the normalized value).
  ///
  /// Example: "1 cup chopped yellow onions" -> "Yellow Onions".
  void addManyToGroceryListNormalizedDedup(Iterable<String> rawIngredients) {
    final cleanedNames = rawIngredients.map(normalizeIngredientName);
    addManyToGroceryListCleanedDedup(cleanedNames);
  }

  /// Adds *already cleaned* item names, deduping against existing items (case-insensitive).
  void addManyToGroceryListCleanedDedup(Iterable<String> cleanedNames) {
    final existingLower = _groceryList.map((e) => e.trim().toLowerCase()).where((e) => e.isNotEmpty).toSet();
    final toAdd = <String>[];
    final batchLower = <String>{};

    for (final cleaned in cleanedNames) {
      final v = cleaned.trim();
      if (v.isEmpty) continue;
      final key = v.toLowerCase();
      if (existingLower.contains(key) || batchLower.contains(key)) continue;
      batchLower.add(key);
      toAdd.add(v);
    }

    if (toAdd.isEmpty) return;
    addManyToGroceryList(toAdd);
  }

  /// Strips measurements + prep adjectives from a recipe ingredient string.
  ///
  /// This is a best-effort, UI-focused normalizer (no backend/NLP).
  static String normalizeIngredientName(String raw) {
    var s = raw.trim();
    if (s.isEmpty) return '';

    // Remove parenthetical notes: "(diced)", "(optional)", etc.
    s = s.replaceAll(RegExp(r'\([^\)]*\)'), ' ');

    // Keep only the part before commas: "onion, diced" -> "onion".
    final commaSplit = s.split(',');
    if (commaSplit.isNotEmpty) s = commaSplit.first;

    s = s.replaceAll('+', '&');
    s = s.replaceAll(RegExp(r'\s+'), ' ').trim();

    // Remove leading counts / fractions / ranges: "1", "1/2", "1 1/2", "2-3".
    s = s.replaceFirst(RegExp(r'^\s*(?:\d+\s+\d+\/\d+|\d+\/\d+|\d+(?:\.\d+)?|\d+\s*[-–]\s*\d+)\s*'), '');

    // Remove common units right after the quantity (or at start if no quantity).
    const unitWords = [
      'cup', 'cups', 'tbsp', 'tablespoon', 'tablespoons', 'tsp', 'teaspoon', 'teaspoons',
      'oz', 'ounce', 'ounces', 'lb', 'lbs', 'pound', 'pounds', 'g', 'kg', 'mg', 'ml', 'l',
      'clove', 'cloves', 'slice', 'slices', 'can', 'cans', 'jar', 'jars', 'pouch', 'pouches',
      'package', 'packages', 'bunch', 'handful', 'pinch', 'dash', 'sprig', 'sprigs',
      'fillet', 'fillets',
    ];
    s = s.replaceFirst(RegExp('^(${unitWords.join('|')})\\b\\s*', caseSensitive: false), '');

    // Remove additional quantity patterns like "2x" or "x2" at the start.
    s = s.replaceFirst(RegExp(r'^\s*(?:x\s*\d+|\d+\s*x)\s*', caseSensitive: false), '');

    // Remove prep adjectives / descriptors anywhere in the string.
    const descriptors = [
      'chopped', 'diced', 'minced', 'sliced', 'shredded', 'grated', 'spiralized',
      'fresh', 'organic', 'frozen', 'lean', 'plain', 'mixed', 'raw', 'cooked',
      'boneless', 'skinless', 'large', 'medium', 'small',
      'optional',
    ];
    final descriptorPattern = RegExp('\\b(${descriptors.join('|')})\\b', caseSensitive: false);
    s = s.replaceAll(descriptorPattern, ' ');

    // Remove leftover measurement words that appear later: "1 lemon (zest + juice)" -> "lemon".
    s = s.replaceAll(RegExp(r'\b(zest|juice|to taste)\b', caseSensitive: false), ' ');

    s = s.replaceAll(RegExp(r'[^a-zA-Z0-9&\s\-]'), ' ');
    s = s.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (s.isEmpty) return '';

    // Title-case for display.
    final words = s.split(' ');
    final titled = words.map((w) {
      if (w.isEmpty) return w;
      final lower = w.toLowerCase();
      if (lower == 'and' || lower == '&' || lower == 'of' || lower == 'with') return lower;
      return lower.substring(0, 1).toUpperCase() + lower.substring(1);
    }).join(' ');

    return titled.replaceAll(' & ', ' & ');
  }

  bool isGroceryItemChecked(String item) {
    final v = item.trim();
    if (v.isEmpty) return false;
    return _checkedGroceryItems.contains(v);
  }

  void toggleGroceryItemChecked(String item) {
    final v = item.trim();
    if (v.isEmpty) return;
    if (_checkedGroceryItems.contains(v)) _checkedGroceryItems.remove(v);
    else _checkedGroceryItems.add(v);
    notifyListeners();
  }

  void removeFromGroceryList(String item) {
    final v = item.trim();
    if (v.isEmpty) return;
    _groceryList.removeWhere((e) => e == v);
    _groceryQuantities.remove(v);
    _checkedGroceryItems.remove(v);
    _comparedStoreByItem.remove(v);
    _comparedPriceByItem.remove(v);
    _isCompared = false;
    notifyListeners();
  }

  void clearGroceryList() {
    _groceryList.clear();
    _groceryQuantities.clear();
    _checkedGroceryItems.clear();
    _comparedStoreByItem.clear();
    _comparedPriceByItem.clear();
    _isCompared = false;
    notifyListeners();
  }

  void setCurrentMealPlan(Map<String, dynamic> json) {
    _currentMealPlan = Map<String, dynamic>.from(json);
    notifyListeners();
  }

  void clearCurrentMealPlan() {
    _currentMealPlan = <String, dynamic>{};
    notifyListeners();
  }

  void setPriceResults(Map<String, dynamic> json) {
    _priceResults = Map<String, dynamic>.from(json);
    notifyListeners();
  }

  void clearPriceResults() {
    _priceResults = <String, dynamic>{};
    notifyListeners();
  }

  String? comparedStoreFor(String item) {
    final v = item.trim();
    if (v.isEmpty) return null;
    return _comparedStoreByItem[v];
  }

  double? comparedPriceFor(String item) {
    final v = item.trim();
    if (v.isEmpty) return null;
    return _comparedPriceByItem[v];
  }

  void setComparedOverride({required String item, required String store, required double price}) {
    final v = item.trim();
    if (v.isEmpty) return;
    _comparedStoreByItem[v] = store;
    _comparedPriceByItem[v] = price;
    notifyListeners();
  }

  void clearComparedOverrides() {
    _comparedStoreByItem.clear();
    _comparedPriceByItem.clear();
    notifyListeners();
  }

  void setIsCompared(bool value) {
    if (_isCompared == value) return;
    _isCompared = value;
    notifyListeners();
  }

  void mockLogIn({String displayName = 'Josh'}) {
    _isLoggedIn = true;
    _displayName = displayName.trim().isEmpty ? 'Josh' : displayName.trim();
    notifyListeners();
  }

  void mockLogOut() {
    _isLoggedIn = false;
    _isPro = false;
    notifyListeners();
  }

  void mockSetPro(bool value) {
    if (_isPro == value) return;
    _isPro = value;
    notifyListeners();
  }

  void setZipCode(String zip) {
    final next = zip.trim();
    if (_zipCode == next) return;
    _zipCode = next;
    notifyListeners();
  }

  void setWeeklyGrocerySpendDollars(int dollars) {
    final next = dollars < 0 ? 0 : dollars;
    if (_weeklyGrocerySpendDollars == next) return;
    _weeklyGrocerySpendDollars = next;
    notifyListeners();
  }

  static Set<String> _normalizeDietPreferences(Set<String> prefs) {
    final next = <String>{};
    for (final p in prefs) {
      final trimmed = p.trim();
      if (trimmed.isEmpty) continue;
      if (trimmed == 'One-Pot / Sheet Pan') {
        next.add('One-Pot');
      } else {
        next.add(trimmed);
      }
    }
    return next;
  }

  Set<String> _dietPreferences = {'Toddler-Friendly', 'Quick Prep'};
  Set<String> get dietPreferences => Set<String>.unmodifiable(_dietPreferences);
  void setDietPreferences(Set<String> prefs) {
    _dietPreferences = _normalizeDietPreferences(prefs);
    notifyListeners();
  }

  void toggleDietPreference(String pref) {
    final normalizedSet = _normalizeDietPreferences({pref});
    final normalized = normalizedSet.isEmpty ? pref.trim() : normalizedSet.first;
    final next = {..._dietPreferences};
    if (next.contains(normalized)) {
      next.remove(normalized);
    } else {
      next.add(normalized);
    }
    setDietPreferences(next);
  }
}
