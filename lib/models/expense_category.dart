import 'expense_item.dart';

class ExpenseCategory {
  final String categoryName;
  final List<ExpenseItem> items;

  ExpenseCategory({
    required this.categoryName,
    required this.items,
  });

  double get totalAmount {
    return items.fold(0, (sum, item) => sum + item.amount);
  }

  // To help with grouping by name as requested: "new amount added to the old amount of that name in the same date"
}
