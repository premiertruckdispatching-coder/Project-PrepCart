import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:harvestlist/models/saved_grocery_list.dart';

class SavedListDetailsScreen extends StatefulWidget {
  final SavedGroceryList initialList;

  const SavedListDetailsScreen({super.key, required this.initialList});

  @override
  State<SavedListDetailsScreen> createState() => _SavedListDetailsScreenState();
}

class MissingSavedListArgsScreen extends StatelessWidget {
  const MissingSavedListArgsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: const Text('List Details'),
      ),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              'Missing list data. Please go back and select a saved list again.',
              style: theme.textTheme.bodyLarge,
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }
}

class _SavedListDetailsScreenState extends State<SavedListDetailsScreen> {
  late SavedGroceryList _list;
  late final TextEditingController _nameController;
  final TextEditingController _newItemController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _list = widget.initialList;
    _nameController = TextEditingController(text: _list.title);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _newItemController.dispose();
    super.dispose();
  }

  void _toggleItem(String itemId) {
    setState(() {
      _list = _list.copyWith(
        items: _list.items
            .map((i) => i.id == itemId ? i.copyWith(isChecked: !i.isChecked) : i)
            .toList(growable: false),
      );
    });
  }

  void _deleteItem(String itemId) {
    setState(() {
      _list = _list.copyWith(items: _list.items.where((i) => i.id != itemId).toList(growable: false));
    });
  }

  void _addItem() {
    final text = _newItemController.text.trim();
    if (text.isEmpty) return;

    setState(() {
      _list = _list.copyWith(
        items: [
          SavedGroceryListItem(id: DateTime.now().millisecondsSinceEpoch.toString(), name: text),
          ..._list.items,
        ],
      );
      _newItemController.clear();
    });
  }

  void _saveAndClose() {
    final updatedName = _nameController.text.trim();
    final updated = _list.copyWith(title: updatedName.isEmpty ? _list.title : updatedName);
    context.pop(updated);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_back_rounded),
          tooltip: 'Back',
        ),
        title: Text('List Details', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: TextButton(
              onPressed: _saveAndClose,
              child: const Text('Save'),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          children: [
            Text('Edit List Name', style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w900)),
            const SizedBox(height: 10),
            TextField(
              controller: _nameController,
              textInputAction: TextInputAction.done,
              decoration: InputDecoration(
                hintText: 'List name',
                filled: true,
                fillColor: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.55),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
              ),
              onChanged: (value) {
                setState(() => _list = _list.copyWith(title: value));
              },
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(child: Text('Items', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900))),
                Text('${_list.items.where((i) => i.isChecked).length}/${_list.items.length}', style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
              ],
            ),
            const SizedBox(height: 10),
            ..._list.items.map(
              (item) => Container(
                margin: const EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: theme.colorScheme.outlineVariant.withValues(alpha: 0.55)),
                ),
                child: CheckboxListTile(
                  value: item.isChecked,
                  onChanged: (_) => _toggleItem(item.id),
                  title: Text(item.name, style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w800)),
                  controlAffinity: ListTileControlAffinity.leading,
                  secondary: IconButton(
                    onPressed: () => _deleteItem(item.id),
                    icon: Icon(Icons.delete_outline_rounded, color: theme.colorScheme.error),
                    tooltip: 'Remove',
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: theme.colorScheme.outlineVariant.withValues(alpha: 0.55)),
              ),
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _newItemController,
                      textInputAction: TextInputAction.done,
                      decoration: const InputDecoration(
                        hintText: 'Add an item…',
                        border: InputBorder.none,
                      ),
                      onSubmitted: (_) => _addItem(),
                    ),
                  ),
                  FilledButton.icon(
                    onPressed: _addItem,
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: const Text('Add'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'Mock editor: edits are returned back to Saved Collections when you hit Save.',
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}
