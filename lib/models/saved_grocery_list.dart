class SavedGroceryList {
  final String id;
  final String title;
  final List<SavedGroceryListItem> items;
  final String subtitle;

  const SavedGroceryList({required this.id, required this.title, required this.items, required this.subtitle});

  int get itemCount => items.length;

  SavedGroceryList copyWith({String? id, String? title, List<SavedGroceryListItem>? items, String? subtitle}) {
    return SavedGroceryList(id: id ?? this.id, title: title ?? this.title, items: items ?? this.items, subtitle: subtitle ?? this.subtitle);
  }
}

class SavedGroceryListItem {
  final String id;
  final String name;
  final bool isChecked;

  const SavedGroceryListItem({required this.id, required this.name, this.isChecked = false});

  SavedGroceryListItem copyWith({String? id, String? name, bool? isChecked}) {
    return SavedGroceryListItem(id: id ?? this.id, name: name ?? this.name, isChecked: isChecked ?? this.isChecked);
  }
}
