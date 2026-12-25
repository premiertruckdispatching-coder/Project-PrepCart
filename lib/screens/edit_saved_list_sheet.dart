import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:harvestlist/models/saved_grocery_list.dart';

class EditSavedListSheet extends StatefulWidget {
  final SavedGroceryList initialList;

  const EditSavedListSheet({super.key, required this.initialList});

  static Future<SavedGroceryList?> show(BuildContext context, SavedGroceryList list) => showModalBottomSheet<SavedGroceryList>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => EditSavedListSheet(initialList: list),
  );

  @override
  State<EditSavedListSheet> createState() => _EditSavedListSheetState();
}

class _EditSavedListSheetState extends State<EditSavedListSheet> {
  late final TextEditingController _titleController;
  final TextEditingController _newItemController = TextEditingController();

  late List<SavedGroceryListItem> _items;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.initialList.title);
    _items = widget.initialList.items.map((e) => e).toList();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _newItemController.dispose();
    super.dispose();
  }

  void _toggleChecked(int index, bool? value) {
    setState(() {
      _items[index] = _items[index].copyWith(isChecked: value ?? false);
    });
  }

  void _deleteItem(int index) => setState(() => _items.removeAt(index));

  void _addItem() {
    final text = _newItemController.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _items.add(SavedGroceryListItem(id: DateTime.now().microsecondsSinceEpoch.toString(), name: text));
      _newItemController.clear();
    });
  }

  void _save() {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please enter a list title.'), behavior: SnackBarBehavior.floating));
      return;
    }

    context.pop(widget.initialList.copyWith(title: title, items: _items, subtitle: widget.initialList.subtitle));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final viewInsets = MediaQuery.viewInsetsOf(context);

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.only(bottom: viewInsets.bottom),
        child: Container(
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            border: Border.all(color: theme.colorScheme.outlineVariant.withValues(alpha: 0.6)),
          ),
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
                    Expanded(child: Text('Edit Saved List', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900))),
                    IconButton(onPressed: () => context.pop(), icon: const Icon(Icons.close_rounded), tooltip: 'Close'),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _titleController,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: 'List title',
                    prefixIcon: const Icon(Icons.edit_rounded),
                    filled: true,
                    fillColor: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.55),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                  ),
                ),
                const SizedBox(height: 12),
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: _items.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 6),
                    itemBuilder: (context, index) {
                      final item = _items[index];
                      return Container(
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: theme.colorScheme.outlineVariant.withValues(alpha: 0.55)),
                        ),
                        child: Row(
                          children: [
                            Checkbox(value: item.isChecked, onChanged: (v) => _toggleChecked(index, v)),
                            Expanded(
                              child: Text(
                                item.name,
                                style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            IconButton(
                              onPressed: () => _deleteItem(index),
                              icon: Icon(Icons.delete_outline_rounded, color: theme.colorScheme.error),
                              tooltip: 'Delete',
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _newItemController,
                        textInputAction: TextInputAction.done,
                        decoration: InputDecoration(
                          hintText: 'Add item…',
                          filled: true,
                          fillColor: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.55),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                        ),
                        onSubmitted: (_) => _addItem(),
                      ),
                    ),
                    const SizedBox(width: 10),
                    FilledButton.icon(
                      onPressed: _addItem,
                      icon: const Icon(Icons.add_rounded, size: 18),
                      label: const Text('Add Item'),
                      style: FilledButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999))),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _save,
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    child: const Text('Save Changes'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
