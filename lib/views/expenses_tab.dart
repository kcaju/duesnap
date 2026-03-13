import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/expense_provider.dart';
import '../widgets/expense_card.dart';
import '../models/expense_category.dart';
import '../models/expense_item.dart';

class ExpensesTab extends StatelessWidget {
  const ExpensesTab({super.key});

  @override
  Widget build(BuildContext context) {
    final expenseProvider = Provider.of<ExpenseProvider>(context);

    return Scaffold(
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: expenseProvider.categories.length,
        itemBuilder: (context, index) {
          final category = expenseProvider.categories[index];
          return _CategorySection(category: category);
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddCategoryDialog(context),
        label: const Text(
          'Add Category',
          style: TextStyle(color: Colors.white),
        ),
        icon: const Icon(Icons.add_business_outlined, color: Colors.white),
      ),
    );
  }

  void _showAddCategoryDialog(BuildContext context) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('New Category'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'Category Name (e.g., Tea, Food)',
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: Colors.white)),
          ),
          ElevatedButton(
            onPressed: () {
              if (controller.text.isNotEmpty) {
                Provider.of<ExpenseProvider>(
                  context,
                  listen: false,
                ).addCategory(controller.text);
                Navigator.pop(context);
              }
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
  }
}

class _CategorySection extends StatelessWidget {
  final ExpenseCategory category;

  const _CategorySection({required this.category});

  @override
  Widget build(BuildContext context) {
    // Grouping by Month
    final Map<String, List<ExpenseItem>> monthGroups = {};
    for (var item in category.items) {
      String monthKey =
          "${item.date.year}-${item.date.month.toString().padLeft(2, '0')}";
      monthGroups.putIfAbsent(monthKey, () => []).add(item);
    }

    // Sort month keys in descending order
    final sortedMonthKeys = monthGroups.keys.toList()
      ..sort((a, b) => b.compareTo(a));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  category.categoryName.toUpperCase(),
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.5,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Row(
                children: [
                  IconButton(
                    icon: const Icon(
                      Icons.delete_sweep_outlined,
                      color: Colors.redAccent,
                      size: 20,
                    ),
                    onPressed: () => _showDeleteCategoryDialog(
                      context,
                      category.categoryName,
                    ),
                    tooltip: 'Delete Category',
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.add_box_outlined,
                      color: Color(0xFF00C853),
                    ),
                    onPressed: () =>
                        _showAddExpenseDialog(context, category.categoryName),
                    tooltip: 'Add Expense',
                  ),
                ],
              ),
            ],
          ),
        ),
        if (category.items.isEmpty)
          const Padding(
            padding: EdgeInsets.only(left: 8, bottom: 20),
            child: Text(
              'No expenses yet',
              style: TextStyle(color: Colors.grey),
            ),
          ),
        ...sortedMonthKeys.map((monthKey) {
          final List<ExpenseItem> items = monthGroups[monthKey]!;
          // Sort items within month by date descending
          items.sort((a, b) => b.date.compareTo(a.date));

          DateTime displayDate = items.first.date;
          String monthName = DateFormat(
            'MMMM yyyy',
          ).format(displayDate).toUpperCase();

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 8, top: 12, bottom: 8),
                child: Text(
                  monthName,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF00C853),
                    letterSpacing: 1.2,
                  ),
                ),
              ),
              ...items.map(
                (item) => ExpenseCard(
                  item: item,
                  onEdit: () => _showEditExpenseDialog(
                    context,
                    category.categoryName,
                    item,
                  ),
                  onDelete: () => Provider.of<ExpenseProvider>(
                    context,
                    listen: false,
                  ).deleteExpense(category.categoryName, item.id),
                  onAddMore: () => _showAddMoreDialog(
                    context,
                    category.categoryName,
                    item.name,
                    item.date,
                  ),
                ),
              ),
            ],
          );
        }),
        const Divider(height: 40, thickness: 1, color: Colors.white12),
      ],
    );
  }

  void _showDeleteCategoryDialog(BuildContext context, String categoryName) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Category'),
        content: Text(
          'Are you sure you want to delete "$categoryName" and all its expenses?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Provider.of<ExpenseProvider>(
                context,
                listen: false,
              ).deleteCategory(categoryName);
              Navigator.pop(context);
            },
            child: const Text(
              'Delete All',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  void _showAddExpenseDialog(BuildContext context, String categoryName) {
    final nameController = TextEditingController();
    final amountController = TextEditingController();
    DateTime selectedDate = DateTime.now();

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text('Add to $categoryName'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Name'),
              ),
              TextField(
                controller: amountController,
                decoration: const InputDecoration(labelText: 'Amount'),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Date: ${selectedDate.day}/${selectedDate.month}/${selectedDate.year}',
                  ),
                  TextButton.icon(
                    onPressed: () async {
                      final DateTime? picked = await showDatePicker(
                        context: context,
                        initialDate: selectedDate,
                        firstDate: DateTime(2000),
                        lastDate: DateTime(2101),
                      );
                      if (picked != null && picked != selectedDate) {
                        setDialogState(() {
                          selectedDate = picked;
                        });
                      }
                    },
                    icon: const Icon(Icons.calendar_today_outlined, size: 18),
                    label: const Text('Change'),
                  ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                'Cancel',
                style: TextStyle(color: Colors.white),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                final amount = double.tryParse(amountController.text) ?? 0;
                if (nameController.text.isNotEmpty && amount > 0) {
                  Provider.of<ExpenseProvider>(
                    context,
                    listen: false,
                  ).addOrUpdateExpense(
                    categoryName: categoryName,
                    name: nameController.text,
                    amount: amount,
                    date: selectedDate,
                  );
                  Navigator.pop(context);
                }
              },
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );
  }

  void _showEditExpenseDialog(
    BuildContext context,
    String categoryName,
    var item,
  ) {
    final nameController = TextEditingController(text: item.name);
    final amountController = TextEditingController(
      text: item.amount.toString(),
    );
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Expense'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'Name'),
            ),
            TextField(
              controller: amountController,
              decoration: const InputDecoration(labelText: 'Amount'),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: Colors.white)),
          ),
          ElevatedButton(
            onPressed: () {
              final amount = double.tryParse(amountController.text) ?? 0;
              if (nameController.text.isNotEmpty && amount > 0) {
                Provider.of<ExpenseProvider>(
                  context,
                  listen: false,
                ).editExpense(
                  categoryName: categoryName,
                  itemId: item.id,
                  newName: nameController.text,
                  newAmount: amount,
                );
                Navigator.pop(context);
              }
            },
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }

  void _showAddMoreDialog(
    BuildContext context,
    String categoryName,
    String name,
    DateTime initialDate,
  ) {
    final amountController = TextEditingController();
    DateTime selectedDate = initialDate;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text('Add more for $name'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: amountController,
                decoration: const InputDecoration(
                  labelText: 'Additional Amount',
                ),
                keyboardType: TextInputType.number,
                autofocus: true,
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Date: ${selectedDate.day}/${selectedDate.month}/${selectedDate.year}',
                  ),
                  TextButton.icon(
                    onPressed: () async {
                      final DateTime? picked = await showDatePicker(
                        context: context,
                        initialDate: selectedDate,
                        firstDate: DateTime(2000),
                        lastDate: DateTime(2101),
                      );
                      if (picked != null && picked != selectedDate) {
                        setDialogState(() {
                          selectedDate = picked;
                        });
                      }
                    },
                    icon: const Icon(
                      Icons.calendar_today_outlined,
                      size: 18,
                      color: Colors.white,
                    ),
                    label: const Text('Change'),
                  ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                'Cancel',
                style: TextStyle(color: Colors.white),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                final amount = double.tryParse(amountController.text) ?? 0;
                if (amount > 0) {
                  Provider.of<ExpenseProvider>(
                    context,
                    listen: false,
                  ).addOrUpdateExpense(
                    categoryName: categoryName,
                    name: name,
                    amount: amount,
                    date: selectedDate,
                  );
                  Navigator.pop(context);
                }
              },
              child: const Text('Add Amount'),
            ),
          ],
        ),
      ),
    );
  }
}
