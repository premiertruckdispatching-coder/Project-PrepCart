import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter/material.dart'; // <--- Add this line

class GroceryItem {
  final String id;
  final String itemName;
  final String brandPreference;
  bool isBought;
  String lowestPrice;
  String storeName;

  GroceryItem({
    required this.id,
    required this.itemName,
    this.brandPreference = 'No Preference',
    this.isBought = false,
    this.lowestPrice = '',
    this.storeName = '',
  });
}

enum GroceryDepartment { produce, dairyEggs, meatSeafood, pantryDryGoods, snacks, beverages, frozen }

extension GroceryDepartmentUi on GroceryDepartment {
  String get label => switch (this) {
    GroceryDepartment.produce => 'Produce',
    GroceryDepartment.dairyEggs => 'Dairy & Eggs',
    GroceryDepartment.meatSeafood => 'Meat & Seafood',
    GroceryDepartment.pantryDryGoods => 'Pantry & Dry Goods',
    GroceryDepartment.snacks => 'Snacks',
    GroceryDepartment.beverages => 'Beverages',
    GroceryDepartment.frozen => 'Frozen',
  };

  IconData get icon => switch (this) {
    GroceryDepartment.produce => Icons.local_florist_rounded,
    GroceryDepartment.dairyEggs => Icons.egg_alt_rounded,
    GroceryDepartment.meatSeafood => Icons.set_meal_rounded,
    GroceryDepartment.pantryDryGoods => Icons.inventory_2_rounded,
    GroceryDepartment.snacks => Icons.cookie_rounded,
    GroceryDepartment.beverages => Icons.local_drink_rounded,
    GroceryDepartment.frozen => Icons.ac_unit_rounded,
  };
}

class GroceryCatalogItem {
  final String name;
  final GroceryDepartment department;

  const GroceryCatalogItem({required this.name, required this.department});
}

class GroceryProvider extends ChangeNotifier {
  static const List<String> fallbackSizeOptions = ['Standard Pack', 'Small', 'Medium', 'Large'];

  static const Map<String, List<String>> customSizeOptionsByItem = {
    'milk': ['Half Gallon', '1 Gallon', '2% Milk', 'Whole Milk', 'Lactose-Free'],
    'eggs': ['Dozen', '18 Count', 'Cage-Free', 'Organic'],
    'bread': ['Sandwich Loaf', 'Whole Wheat', 'Sourdough'],
    'chicken breast': ['1 lb', '2 lb', 'Family Pack'],
    'ground beef': ['1 lb', '2 lb', 'Lean 90/10', '80/20'],
  };

  List<String> sizeOptionsForItemName(String itemName) {
    final key = itemName.trim().toLowerCase();
    final match = customSizeOptionsByItem[key];
    return match ?? fallbackSizeOptions;
  }

  static const List<GroceryCatalogItem> mockCatalog = [
    // Produce
    GroceryCatalogItem(name: 'Bananas', department: GroceryDepartment.produce),
    GroceryCatalogItem(name: 'Apples', department: GroceryDepartment.produce),
    GroceryCatalogItem(name: 'Blueberries', department: GroceryDepartment.produce),
    GroceryCatalogItem(name: 'Strawberries', department: GroceryDepartment.produce),
    GroceryCatalogItem(name: 'Grapes', department: GroceryDepartment.produce),
    GroceryCatalogItem(name: 'Oranges', department: GroceryDepartment.produce),
    GroceryCatalogItem(name: 'Lemons', department: GroceryDepartment.produce),
    GroceryCatalogItem(name: 'Limes', department: GroceryDepartment.produce),
    GroceryCatalogItem(name: 'Avocados', department: GroceryDepartment.produce),
    GroceryCatalogItem(name: 'Tomatoes', department: GroceryDepartment.produce),
    GroceryCatalogItem(name: 'Cherry Tomatoes', department: GroceryDepartment.produce),
    GroceryCatalogItem(name: 'Cucumbers', department: GroceryDepartment.produce),
    GroceryCatalogItem(name: 'Zucchini', department: GroceryDepartment.produce),
    GroceryCatalogItem(name: 'Bell Peppers', department: GroceryDepartment.produce),
    GroceryCatalogItem(name: 'Jalapeños', department: GroceryDepartment.produce),
    GroceryCatalogItem(name: 'Yellow Onions', department: GroceryDepartment.produce),
    GroceryCatalogItem(name: 'Red Onions', department: GroceryDepartment.produce),
    GroceryCatalogItem(name: 'Garlic', department: GroceryDepartment.produce),
    GroceryCatalogItem(name: 'Ginger', department: GroceryDepartment.produce),
    GroceryCatalogItem(name: 'Russet Potatoes', department: GroceryDepartment.produce),
    GroceryCatalogItem(name: 'Sweet Potatoes', department: GroceryDepartment.produce),
    GroceryCatalogItem(name: 'Carrots', department: GroceryDepartment.produce),
    GroceryCatalogItem(name: 'Celery', department: GroceryDepartment.produce),
    GroceryCatalogItem(name: 'Broccoli', department: GroceryDepartment.produce),
    GroceryCatalogItem(name: 'Cauliflower', department: GroceryDepartment.produce),
    GroceryCatalogItem(name: 'Spinach', department: GroceryDepartment.produce),
    GroceryCatalogItem(name: 'Romaine Lettuce', department: GroceryDepartment.produce),
    GroceryCatalogItem(name: 'Mixed Greens', department: GroceryDepartment.produce),
    GroceryCatalogItem(name: 'Kale', department: GroceryDepartment.produce),
    GroceryCatalogItem(name: 'Cilantro', department: GroceryDepartment.produce),
    GroceryCatalogItem(name: 'Parsley', department: GroceryDepartment.produce),
    GroceryCatalogItem(name: 'Basil', department: GroceryDepartment.produce),
    GroceryCatalogItem(name: 'Green Onions', department: GroceryDepartment.produce),
    GroceryCatalogItem(name: 'Mushrooms', department: GroceryDepartment.produce),
    GroceryCatalogItem(name: 'Asparagus', department: GroceryDepartment.produce),
    GroceryCatalogItem(name: 'Corn', department: GroceryDepartment.produce),
    GroceryCatalogItem(name: 'Cabbage', department: GroceryDepartment.produce),
    GroceryCatalogItem(name: 'Brussels Sprouts', department: GroceryDepartment.produce),
    GroceryCatalogItem(name: 'Pineapple', department: GroceryDepartment.produce),
    GroceryCatalogItem(name: 'Mango', department: GroceryDepartment.produce),

    // Dairy & Eggs
    GroceryCatalogItem(name: 'Milk', department: GroceryDepartment.dairyEggs),
    GroceryCatalogItem(name: 'Almond Milk', department: GroceryDepartment.dairyEggs),
    GroceryCatalogItem(name: 'Oat Milk', department: GroceryDepartment.dairyEggs),
    GroceryCatalogItem(name: 'Eggs', department: GroceryDepartment.dairyEggs),
    GroceryCatalogItem(name: 'Greek Yogurt', department: GroceryDepartment.dairyEggs),
    GroceryCatalogItem(name: 'Yogurt', department: GroceryDepartment.dairyEggs),
    GroceryCatalogItem(name: 'Butter', department: GroceryDepartment.dairyEggs),
    GroceryCatalogItem(name: 'Cream Cheese', department: GroceryDepartment.dairyEggs),
    GroceryCatalogItem(name: 'Sour Cream', department: GroceryDepartment.dairyEggs),
    GroceryCatalogItem(name: 'Heavy Cream', department: GroceryDepartment.dairyEggs),
    GroceryCatalogItem(name: 'Half & Half', department: GroceryDepartment.dairyEggs),
    GroceryCatalogItem(name: 'Cheddar Cheese', department: GroceryDepartment.dairyEggs),
    GroceryCatalogItem(name: 'Mozzarella Cheese', department: GroceryDepartment.dairyEggs),
    GroceryCatalogItem(name: 'Parmesan Cheese', department: GroceryDepartment.dairyEggs),
    GroceryCatalogItem(name: 'Feta Cheese', department: GroceryDepartment.dairyEggs),
    GroceryCatalogItem(name: 'Cottage Cheese', department: GroceryDepartment.dairyEggs),

    // Meat & Seafood
    GroceryCatalogItem(name: 'Chicken Breast', department: GroceryDepartment.meatSeafood),
    GroceryCatalogItem(name: 'Chicken Thighs', department: GroceryDepartment.meatSeafood),
    GroceryCatalogItem(name: 'Ground Beef', department: GroceryDepartment.meatSeafood),
    GroceryCatalogItem(name: 'Steak', department: GroceryDepartment.meatSeafood),
    GroceryCatalogItem(name: 'Pork Chops', department: GroceryDepartment.meatSeafood),
    GroceryCatalogItem(name: 'Bacon', department: GroceryDepartment.meatSeafood),
    GroceryCatalogItem(name: 'Sausage', department: GroceryDepartment.meatSeafood),
    GroceryCatalogItem(name: 'Deli Turkey', department: GroceryDepartment.meatSeafood),
    GroceryCatalogItem(name: 'Salmon', department: GroceryDepartment.meatSeafood),
    GroceryCatalogItem(name: 'Tilapia', department: GroceryDepartment.meatSeafood),
    GroceryCatalogItem(name: 'Shrimp', department: GroceryDepartment.meatSeafood),
    GroceryCatalogItem(name: 'Canned Tuna', department: GroceryDepartment.meatSeafood),

    // Pantry & Dry Goods
    GroceryCatalogItem(name: 'Rice', department: GroceryDepartment.pantryDryGoods),
    GroceryCatalogItem(name: 'Jasmine Rice', department: GroceryDepartment.pantryDryGoods),
    GroceryCatalogItem(name: 'Brown Rice', department: GroceryDepartment.pantryDryGoods),
    GroceryCatalogItem(name: 'Pasta', department: GroceryDepartment.pantryDryGoods),
    GroceryCatalogItem(name: 'Spaghetti', department: GroceryDepartment.pantryDryGoods),
    GroceryCatalogItem(name: 'Macaroni', department: GroceryDepartment.pantryDryGoods),
    GroceryCatalogItem(name: 'Flour', department: GroceryDepartment.pantryDryGoods),
    GroceryCatalogItem(name: 'Sugar', department: GroceryDepartment.pantryDryGoods),
    GroceryCatalogItem(name: 'Brown Sugar', department: GroceryDepartment.pantryDryGoods),
    GroceryCatalogItem(name: 'Baking Powder', department: GroceryDepartment.pantryDryGoods),
    GroceryCatalogItem(name: 'Baking Soda', department: GroceryDepartment.pantryDryGoods),
    GroceryCatalogItem(name: 'Olive Oil', department: GroceryDepartment.pantryDryGoods),
    GroceryCatalogItem(name: 'Vegetable Oil', department: GroceryDepartment.pantryDryGoods),
    GroceryCatalogItem(name: 'Vinegar', department: GroceryDepartment.pantryDryGoods),
    GroceryCatalogItem(name: 'Soy Sauce', department: GroceryDepartment.pantryDryGoods),
    GroceryCatalogItem(name: 'Hot Sauce', department: GroceryDepartment.pantryDryGoods),
    GroceryCatalogItem(name: 'Ketchup', department: GroceryDepartment.pantryDryGoods),
    GroceryCatalogItem(name: 'Mustard', department: GroceryDepartment.pantryDryGoods),
    GroceryCatalogItem(name: 'Mayonnaise', department: GroceryDepartment.pantryDryGoods),
    GroceryCatalogItem(name: 'Peanut Butter', department: GroceryDepartment.pantryDryGoods),
    GroceryCatalogItem(name: 'Jelly', department: GroceryDepartment.pantryDryGoods),
    GroceryCatalogItem(name: 'Oats', department: GroceryDepartment.pantryDryGoods),
    GroceryCatalogItem(name: 'Cereal', department: GroceryDepartment.pantryDryGoods),
    GroceryCatalogItem(name: 'Bread', department: GroceryDepartment.pantryDryGoods),
    GroceryCatalogItem(name: 'Tortillas', department: GroceryDepartment.pantryDryGoods),
    GroceryCatalogItem(name: 'Salsa', department: GroceryDepartment.pantryDryGoods),
    GroceryCatalogItem(name: 'Black Beans', department: GroceryDepartment.pantryDryGoods),
    GroceryCatalogItem(name: 'Chickpeas', department: GroceryDepartment.pantryDryGoods),
    GroceryCatalogItem(name: 'Lentils', department: GroceryDepartment.pantryDryGoods),
    GroceryCatalogItem(name: 'Chicken Broth', department: GroceryDepartment.pantryDryGoods),
    GroceryCatalogItem(name: 'Tomato Sauce', department: GroceryDepartment.pantryDryGoods),
    GroceryCatalogItem(name: 'Diced Tomatoes', department: GroceryDepartment.pantryDryGoods),
    GroceryCatalogItem(name: 'Salt', department: GroceryDepartment.pantryDryGoods),
    GroceryCatalogItem(name: 'Black Pepper', department: GroceryDepartment.pantryDryGoods),
    GroceryCatalogItem(name: 'Garlic Powder', department: GroceryDepartment.pantryDryGoods),
    GroceryCatalogItem(name: 'Chili Powder', department: GroceryDepartment.pantryDryGoods),
    GroceryCatalogItem(name: 'Cumin', department: GroceryDepartment.pantryDryGoods),
    GroceryCatalogItem(name: 'Paprika', department: GroceryDepartment.pantryDryGoods),

    // Snacks
    GroceryCatalogItem(name: 'Potato Chips', department: GroceryDepartment.snacks),
    GroceryCatalogItem(name: 'Tortilla Chips', department: GroceryDepartment.snacks),
    GroceryCatalogItem(name: 'Pretzels', department: GroceryDepartment.snacks),
    GroceryCatalogItem(name: 'Popcorn', department: GroceryDepartment.snacks),
    GroceryCatalogItem(name: 'Granola Bars', department: GroceryDepartment.snacks),
    GroceryCatalogItem(name: 'Crackers', department: GroceryDepartment.snacks),
    GroceryCatalogItem(name: 'Cookies', department: GroceryDepartment.snacks),
    GroceryCatalogItem(name: 'Chocolate', department: GroceryDepartment.snacks),
    GroceryCatalogItem(name: 'Trail Mix', department: GroceryDepartment.snacks),

    // Beverages
    GroceryCatalogItem(name: 'Coffee', department: GroceryDepartment.beverages),
    GroceryCatalogItem(name: 'Tea', department: GroceryDepartment.beverages),
    GroceryCatalogItem(name: 'Orange Juice', department: GroceryDepartment.beverages),
    GroceryCatalogItem(name: 'Apple Juice', department: GroceryDepartment.beverages),
    GroceryCatalogItem(name: 'Soda', department: GroceryDepartment.beverages),
    GroceryCatalogItem(name: 'Sparkling Water', department: GroceryDepartment.beverages),
    GroceryCatalogItem(name: 'Bottled Water', department: GroceryDepartment.beverages),

    // Frozen
    GroceryCatalogItem(name: 'Frozen Pizza', department: GroceryDepartment.frozen),
    GroceryCatalogItem(name: 'Frozen Vegetables', department: GroceryDepartment.frozen),
    GroceryCatalogItem(name: 'Frozen Berries', department: GroceryDepartment.frozen),
    GroceryCatalogItem(name: 'Ice Cream', department: GroceryDepartment.frozen),
    GroceryCatalogItem(name: 'Frozen Waffles', department: GroceryDepartment.frozen),
    GroceryCatalogItem(name: 'Frozen Chicken Nuggets', department: GroceryDepartment.frozen),
  ];

  final List<GroceryItem> _groceryList = [];
  String _zipCode = '';
  bool _isLoading = false;

  List<GroceryItem> get groceryList => List.unmodifiable(_groceryList);
  String get zipCode => _zipCode;
  bool get isLoading => _isLoading;

  void setZipCode(String code) {
    _zipCode = code.trim();
    notifyListeners();
  }

  List<GroceryCatalogItem> searchCatalog(String query, {int limit = 10}) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return const [];

    bool matches(GroceryCatalogItem item) {
      final name = item.name.toLowerCase();
      return name.contains(q);
    }

    final startsWith = <GroceryCatalogItem>[];
    final contains = <GroceryCatalogItem>[];

    for (final item in mockCatalog) {
      if (!matches(item)) continue;
      final name = item.name.toLowerCase();
      (name.startsWith(q) ? startsWith : contains).add(item);
    }

    int byName(GroceryCatalogItem a, GroceryCatalogItem b) => a.name.compareTo(b.name);
    startsWith.sort(byName);
    contains.sort(byName);

    final combined = <GroceryCatalogItem>[...startsWith, ...contains];
    if (combined.length <= limit) return combined;
    return combined.sublist(0, limit);
  }

  void addItem(String name, [String brand = 'No Preference']) {
    if (name.trim().isEmpty) return;

    _groceryList.add(
      GroceryItem(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        itemName: name.trim(),
        brandPreference: brand,
      ),
    );
    notifyListeners();
  }

  void toggleBought(String id) {
    final index = _groceryList.indexWhere((item) => item.id == id);
    if (index != -1) {
      _groceryList[index].isBought = !_groceryList[index].isBought;
      notifyListeners();
    }
  }

  void removeItem(String id) {
    _groceryList.removeWhere((item) => item.id == id);
    notifyListeners();
  }

  Future<void> comparePrices() async {
    if (_groceryList.isEmpty) return;

    _isLoading = true;
    notifyListeners();

    try {
      final cartQuery = _groceryList.map((i) => i.itemName.trim()).where((s) => s.isNotEmpty).join(', ');
      if (cartQuery.isEmpty) return;

      final response = await http.post(
        Uri.parse('https://hook.us2.make.com/xmfttagkxtf859y164ho5js8hizdurq9'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'query': cartQuery, 'location': _zipCode}),
      );

      if (response.statusCode != 200) {
        debugPrint('comparePrices() failed: ${response.statusCode} ${response.reasonPhrase}');
        return;
      }

      final decodedBody = utf8.decode(response.bodyBytes);
      final decoded = jsonDecode(decodedBody);

      List<dynamic> results;
      if (decoded is List) {
        results = decoded;
      } else if (decoded is Map<String, dynamic>) {
        final dynamic listCandidate = decoded['results'] ?? decoded['prices'] ?? decoded['data'];
        results = listCandidate is List ? listCandidate : const [];
      } else {
        results = const [];
      }

      for (int i = 0; i < _groceryList.length; i++) {
        final item = _groceryList[i];
        final dynamic raw = i < results.length ? results[i] : null;

        if (raw is Map) {
          final map = Map<String, dynamic>.from(raw);
          final price = map['price']?.toString();
          final store = map['store']?.toString();

          item.lowestPrice = (price != null && price.trim().isNotEmpty) ? price.trim() : '';
          item.storeName = (store != null && store.trim().isNotEmpty) ? store.trim() : '';
        } else {
          item.lowestPrice = '';
          item.storeName = '';
        }
      }
    } catch (e) {
      debugPrint('Error comparing prices: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  } // Closes comparePrices() method
} // Closes the entire GroceryProvider class