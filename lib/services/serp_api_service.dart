import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class SerpApiService {
  static const String _webhookUrl = 'https://hook.us2.make.com/xmfttagkxtf859y164ho5js8hizdurq9';

  // List of delivery services to filter out
  static const List<String> _excludedVendors = [
    'instacart',
    'shipt',
    'doordash',
    'ubereats',
    'gopuff',
    'cornershop',
    'dumpling',
    'instacart express',
  ];

  // Unit suggestions mapping for common search terms
  // Unit suggestions mapping for common search terms
  // Categorized unit suggestions mapping keyword lists to units
  static const Map<List<String>, List<String>> categorizedSuggestions = {
    // Soda & Soft Drinks
    ['soda', 'coke', 'pepsi', 'sprite', 'dr pepper', 'cola', 'fanta', 'dew', '7up', 'root beer']: 
      ['12 pack', '2 Liter', '24 pack', '6 pack'],

    // Liquids / Dairy
    ['milk', 'juice', 'oil', 'creamer', 'half and half']: 
      ['1 Pint', '1 Quart', 'Half Gallon', '1 Gallon'],

    // Produce
    ['apple', 'banana', 'orange', 'potato', 'onion', 'tomato', 'berry', 'berries', 'fruit', 'vegetable']: 
      ['1 lb', '2 lbs', '3 lbs', '5 lbs', '1 Pint', '1 bunch'],

    // Meats, Poultry & Seafood
    ['beef', 'ground beef', 'chicken', 'pork', 'steak', 'turkey', 'fish', 'shrimp']: 
      ['16 oz', '1 lb', '2 lbs', '3 lbs', 'Family Pack'],

    // Dry Goods
    ['rice', 'flour', 'sugar', 'cereal', 'oats']:
      ['1 cup', '2 cups', '4 cups', 'Family Size'],

    // Canned Goods
    ['can', 'soup', 'beans']:
      ['14.5 oz', '15 oz', '28 oz'],

    // Eggs & Count-Based
    ['egg', 'eggs', 'water']:
      ['12 pack', '18 Count', 'Large', 'Jumbo', '24 pack', '32 pack', '60 pack'],

      ['crunchy peanut butter', 'creamy peanut butter', 'nutella']:
  ['16 oz', '40 oz', '80 oz'],

      // Fish & Seafood (Specific Species)
['fish', 'salmon', 'tilapia', 'tuna', 'cod', 'halibut', 'trout', 'shrimp', 'crab', 'lobster']: 
  ['1 lb', '2 lbs', 'Fresh', 'Frozen', 'Fillet'],

// Brand-Specific Pantry / Canned Items
['campbell', 'progresso', 'heinz', 'goya', 'barilla']:
  ['14.5 oz', '15 oz', '28 oz', 'Family Size'],

// Brand-Specific Household & Cleaning
['tide', 'bounty', 'charmin', 'dawn', 'clorox']:
  ['32 oz', '64 oz', '12 pack', 'Mega Roll'],
  };

// Map keyword lists to flavor suggestions
static const Map<List<String>, List<String>> categorizedFlavors = {
  // Soda & Soft Drinks
  ['soda', 'coke', 'pepsi', 'sprite', 'dr pepper', 'cola', 'fanta', 'dew', '7up', 'root beer']:
  ['Regular', 'Diet', 'Zero Sugar', 'Cherry', 'Cream Soda', 'Caffeine Free'],
};

static List<String> getFlavorSuggestions(String input) {
  final cleanInput = input.trim().toLowerCase();
  if (cleanInput.isEmpty) return [];

  for (final entry in categorizedFlavors.entries) {
    if (entry.key.any((keyword) => cleanInput.contains(keyword))) {
      return entry.value;
    }
  }
  return [];
}

  static List<String> getSuggestions(String input) {
    final cleanInput = input.trim().toLowerCase();
    if (cleanInput.isEmpty) return [];

    for (final entry in categorizedSuggestions.entries) {
      if (entry.key.any((keyword) => cleanInput.contains(keyword))) {
        return entry.value;
      }
    }

    return [];
  }

  static Future<Map<String, String>> searchProduct({
    required String query,
    required String location,
    String? size,
    String? quantity,
  }) async {
    try {
      // 1. Build a refined combined search query
      final queryParts = <String>[];
      if (quantity != null && quantity.trim().isNotEmpty) queryParts.add(quantity.trim());
      if (size != null && size.trim().isNotEmpty) queryParts.add(size.trim());
      queryParts.add(query.trim());

      final String fullQuery = queryParts
    .join(' ')
    .replaceAll('(', '')
    .replaceAll(')', '')
    .trim();

      // 2. Clean Location to keep 5-digit ZIP codes local
      final String formattedLocation = (RegExp(r'^\d{5}$').hasMatch(location.trim()))
          ? '${location.trim()}, United States'
          : location;

      // 3. Build Webhook URI
      final proxiedUri = Uri.parse(
        '$_webhookUrl?query=${Uri.encodeComponent(fullQuery)}&location=${Uri.encodeComponent(formattedLocation)}',
      );

      debugPrint('SerpApi Search Query: $fullQuery');

      final response = await http.get(proxiedUri);
      if (response.statusCode != 200) {
        return {'price': 'N/A', 'store': 'Not Found', 'brand': 'Unknown'};
      }

      final decodedBody = utf8.decode(response.bodyBytes);
      final data = json.decode(decodedBody) as Map<String, dynamic>;

      final rawResults = (data['shopping_results'] as List?)?.cast<dynamic>() ??
          (data['inline_shopping_results'] as List?)?.cast<dynamic>() ?? [];

      // 4. Filter out Instacart & third-party delivery competitors
      final validResults = rawResults.where((item) {
        if (item is! Map) return false;
        final source = (item['source'] as String? ?? '').toLowerCase();
        return !_excludedVendors.any((vendor) => source.contains(vendor));
      }).toList();

      if (validResults.isEmpty) {
        debugPrint('No results remaining after vendor exclusion filter.');
        return {'price': 'N/A', 'store': 'Not Found', 'brand': 'Unknown'};
      }

      final first = Map<String, dynamic>.from(validResults.first as Map);

      // 5. Extract Price
      final extractedPrice = first['extracted_price'];
      final rawPrice = extractedPrice ?? first['price'];
      final String price = _formatPrice(rawPrice);

      // 6. Extract Store & Brand
      final String store = (first['source'] as String?) ?? 'Unknown Store';

      String brand = (first['brand'] as String?) ?? '';
      if (brand.isEmpty) {
        final title = (first['title'] as String?) ?? '';
        brand = title.isNotEmpty ? title.split(' ').first : 'Unknown Brand';
      }

      return {
        'price': price,
        'store': store,
        'brand': brand,
      };
    } catch (e) {
      debugPrint('SerpApi Exception: $e');
      return {'price': 'Error', 'store': 'Error', 'brand': 'Error'};
    }
  }

  static String _formatPrice(dynamic raw) {
    if (raw == null) return 'N/A';
    if (raw is num) return '\$${raw.toStringAsFixed(2)}';

    final s = raw.toString().trim();
    if (s.isEmpty) return 'N/A';
    if (s.startsWith(r'$')) return s;

    final numeric = num.tryParse(s.replaceAll(RegExp(r'[^0-9\.]'), ''));
    if (numeric != null) return '\$${numeric.toStringAsFixed(2)}';

    return s;
  }
}