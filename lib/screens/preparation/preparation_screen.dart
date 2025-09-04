import 'package:flutter/cupertino.dart';
import 'package:auto_route/auto_route.dart';

import 'package:provider/provider.dart';
import '../../database/database.dart';
import '../../providers/database_provider.dart';
import 'package:drift/drift.dart' as drift;

@RoutePage()
class PreparationScreen extends StatefulWidget {
  const PreparationScreen({super.key});

  @override
  State<PreparationScreen> createState() => _PreparationScreenState();
}

class _PreparationScreenState extends State<PreparationScreen> {
  final TextEditingController _textController = TextEditingController();
  String _selectedCategory = 'documents';

  final Map<String, String> _categories = {
    'documents': 'Documents',
    'grooming': 'Grooming',
    'food': 'Food',
    'accessories': 'Accessories',
    'other': 'Other',
  };

  @override
  void initState() {
    super.initState();
    _initializeDefaultItems();
  }

  Future<void> _initializeDefaultItems() async {
    final db = context.read<DatabaseProvider>().database;
    final existingItems = await db.getAllPreparationItems();
    
    if (existingItems.isEmpty) {
      // Добавляем стандартные элементы подготовки
              final defaultItems = [
          PreparationItemsCompanion(
            name: const drift.Value('Veterinary Passport'),
            category: const drift.Value('documents'),
          ),
          PreparationItemsCompanion(
            name: const drift.Value('Vaccination Certificate'),
            category: const drift.Value('documents'),
          ),
          PreparationItemsCompanion(
            name: const drift.Value('Cat Shampoo'),
            category: const drift.Value('grooming'),
          ),
          PreparationItemsCompanion(
            name: const drift.Value('Brush'),
            category: const drift.Value('grooming'),
          ),
          PreparationItemsCompanion(
            name: const drift.Value('Food'),
            category: const drift.Value('food'),
          ),
          PreparationItemsCompanion(
            name: const drift.Value('Water Bowl'),
            category: const drift.Value('accessories'),
          ),
          PreparationItemsCompanion(
            name: const drift.Value('Carrier'),
            category: const drift.Value('accessories'),
          ),
        ];

      for (final item in defaultItems) {
        await db.insertPreparationItem(item);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      navigationBar: const CupertinoNavigationBar(
        middle: Text('Show Preparation'),
        backgroundColor: CupertinoColors.black,
      ),
      child: SafeArea(
        child: Column(
          children: [
            // Add new item section
            Container(
              padding: const EdgeInsets.all(16.0),
              decoration: const BoxDecoration(
                color: CupertinoColors.black,
                border: Border(
                  bottom: BorderSide(
                    color: CupertinoColors.systemGrey6,
                    width: 0.5,
                  ),
                ),
              ),
              child: Column(
                children: [
                  // Category picker
                  CupertinoSlidingSegmentedControl<String>(
                    children: _categories.map((key, value) {
                      return MapEntry(
                        key,
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8.0),
                          child: Text(
                            value,
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                      );
                    }),
                    groupValue: _selectedCategory,
                    onValueChanged: (value) {
                      if (value != null) {
                        setState(() {
                          _selectedCategory = value;
                        });
                      }
                    },
                  ),
                  
                  const SizedBox(height: 12),
                  
                  // Text input and add button
                  Row(
                    children: [
                      Expanded(
                        child: CupertinoTextField(
                          controller: _textController,
                          placeholder: 'Add item...',
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12.0,
                            vertical: 8.0,
                          ),
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: CupertinoColors.systemGrey4,
                            ),
                            borderRadius: BorderRadius.circular(8.0),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8.0),
                      CupertinoButton.filled(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16.0,
                          vertical: 8.0,
                        ),
                        onPressed: _addItem,
                        child: const Text('Add'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            
            // Items list
            Expanded(
              child: Consumer<DatabaseProvider>(
                builder: (context, databaseProvider, child) {
                  return StreamBuilder<List<PreparationItem>>(
                    stream: databaseProvider.database.watchAllPreparationItems(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(
                          child: CupertinoActivityIndicator(),
                        );
                      }

                      if (snapshot.hasError) {
                        return Center(
                          child: Text(
                            'Ошибка: ${snapshot.error}',
                            style: const TextStyle(
                              color: CupertinoColors.systemRed,
                            ),
                          ),
                        );
                      }

                      final items = snapshot.data ?? [];
                      final groupedItems = _groupItemsByCategory(items);

                      if (groupedItems.isEmpty) {
                        return const Center(
                          child: Text(
                            'Preparation list is empty',
                            style: TextStyle(
                              color: CupertinoColors.systemGrey,
                              fontSize: 16,
                            ),
                          ),
                        );
                      }

                      return ListView.builder(
                        itemCount: groupedItems.length,
                        itemBuilder: (context, index) {
                          final category = groupedItems.keys.elementAt(index);
                          final categoryItems = groupedItems[category]!;

                          return _buildCategorySection(category, categoryItems);
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategorySection(String category, List<PreparationItem> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Category header
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16.0),
          color: CupertinoColors.black,
          child: Text(
            _categories[category] ?? category,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: CupertinoColors.white,
            ),
          ),
        ),
        
        // Items in category
        ...items.map((item) => _buildItemTile(item)),
      ]);
    
  }

  Widget _buildItemTile(PreparationItem item) {
    return Container(
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: CupertinoColors.systemGrey6,
            width: 0.5,
          ),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
        child: Row(
          children: [
            // Checkbox button
            CupertinoButton(
              padding: EdgeInsets.zero,
              onPressed: () => _toggleItem(item),
              child: Icon(
                item.isCompleted
                    ? CupertinoIcons.checkmark_circle_fill
                    : CupertinoIcons.circle,
                color: item.isCompleted
                    ? CupertinoColors.systemGreen
                    : CupertinoColors.systemGrey3,
                size: 24,
              ),
            ),
            
            const SizedBox(width: 12.0),
            
            // Item name
            Expanded(
              child: Text(
                item.name,
                style: TextStyle(
                  color: item.isCompleted
                      ? CupertinoColors.systemGrey
                      : CupertinoColors.white,
                  fontSize: 16,
                  fontWeight: item.isCompleted ? FontWeight.normal : FontWeight.w500,
                ),
              ),
            ),
            
            // Delete button
            CupertinoButton(
              padding: EdgeInsets.zero,
              onPressed: () => _deleteItem(item),
              child: const Icon(
                CupertinoIcons.trash,
                color: CupertinoColors.systemRed,
                size: 20,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Map<String, List<PreparationItem>> _groupItemsByCategory(
      List<PreparationItem> items) {
    final Map<String, List<PreparationItem>> grouped = {};
    
    for (final item in items) {
      if (!grouped.containsKey(item.category)) {
        grouped[item.category] = [];
      }
      grouped[item.category]!.add(item);
    }
    
    return grouped;
  }

  Future<void> _addItem() async {
    if (_textController.text.trim().isEmpty) return;

    final db = context.read<DatabaseProvider>().database;
    final newItem = PreparationItemsCompanion(
      name: drift.Value(_textController.text.trim()),
      category: drift.Value(_selectedCategory),
    );

    await db.insertPreparationItem(newItem);
    _textController.clear();
    
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _toggleItem(PreparationItem item) async {
    final db = context.read<DatabaseProvider>().database;
    final updatedItem = item.copyWith(
      isCompleted: !item.isCompleted,
      completedAt: !item.isCompleted ? drift.Value(DateTime.now()) : drift.Value(null),
    );

    await db.updatePreparationItem(updatedItem);
    
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _deleteItem(PreparationItem item) async {
    final confirmed = await showCupertinoDialog<bool>(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: const Text('Delete item?'),
        content: Text('Are you sure you want to delete "${item.name}"?'),
        actions: [
          CupertinoDialogAction(
            child: const Text('Cancel'),
            onPressed: () => Navigator.of(context).pop(false),
          ),
          CupertinoDialogAction(
            isDestructiveAction: true,
            child: const Text('Delete'),
            onPressed: () => Navigator.of(context).pop(true),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final db = context.read<DatabaseProvider>().database;
      await db.deletePreparationItem(item.id);
      
      if (mounted) {
        setState(() {});
      }
    }
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }
}
