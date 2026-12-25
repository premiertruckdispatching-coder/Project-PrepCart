class GroceryItem {
  final String id;
  final String itemName;
  bool isBought;
  String brandPreference;
  String lowestPrice;
  String storeName;

  GroceryItem({
    required this.id,
    required this.itemName,
    this.isBought = false,
    this.brandPreference = 'No Preference',
    this.lowestPrice = '',
    this.storeName = '',
  });

  GroceryItem copyWith({
    String? id,
    String? itemName,
    bool? isBought,
    String? brandPreference,
    String? lowestPrice,
    String? storeName,
  }) {
    return GroceryItem(
      id: id ?? this.id,
      itemName: itemName ?? this.itemName,
      isBought: isBought ?? this.isBought,
      brandPreference: brandPreference ?? this.brandPreference,
      lowestPrice: lowestPrice ?? this.lowestPrice,
      storeName: storeName ?? this.storeName,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'itemName': itemName,
    'isBought': isBought,
    'brandPreference': brandPreference,
    'lowestPrice': lowestPrice,
    'storeName': storeName,
  };

  factory GroceryItem.fromJson(Map<String, dynamic> json) => GroceryItem(
    id: json['id'] as String,
    itemName: json['itemName'] as String,
    isBought: json['isBought'] as bool? ?? false,
    brandPreference: json['brandPreference'] as String? ?? 'No Preference',
    lowestPrice: json['lowestPrice'] as String? ?? '',
    storeName: json['storeName'] as String? ?? '',
  );
}
