import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/expense_provider.dart';

class PendingTab extends StatelessWidget {
  const PendingTab({super.key});

  @override
  Widget build(BuildContext context) {
    final expenseProvider = Provider.of<ExpenseProvider>(context);
    final groupedPending = expenseProvider.groupedPendingItems;

    if (groupedPending.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.check_circle_outline, size: 60, color: Colors.green),
            SizedBox(height: 16),
            Text(
              'No Pending Items.',
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
            // SizedBox(height: 8),
            // Text(
            //   'Items added in Expenses will appear here.',
            //   style: TextStyle(fontSize: 12, color: Colors.grey),
            // ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: groupedPending.keys.length,
      itemBuilder: (context, index) {
        final categoryName = groupedPending.keys.elementAt(index);
        final monthData = groupedPending[categoryName]!;

        // Sort months descending
        final sortedMonthKeys = monthData.keys.toList()
          ..sort((a, b) => b.compareTo(a));

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    categoryName.toUpperCase(),
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.5,
                    ),
                  ),
                ],
              ),
            ),
            ...sortedMonthKeys.map((monthKey) {
              final nameData = monthData[monthKey]!;

              // Live Month Total: Only sum items that ARE NOT completed
              final totalMonthPending = nameData.values.fold(0.0, (sum, data) {
                return (data['isCompleted'] as bool)
                    ? sum
                    : sum + (data['amount'] as double);
              });

              // Format month key "yyyy-MM" to "MMMM yyyy"
              DateTime displayDate = DateFormat('yyyy-MM').parse(monthKey);
              String monthName = DateFormat(
                'MMMM yyyy',
              ).format(displayDate).toUpperCase();

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(left: 8, top: 8, bottom: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          monthName,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF00C853),
                          ),
                        ),
                        Text(
                          '₹${totalMonthPending.toStringAsFixed(2)}',
                          style: const TextStyle(
                            color: Colors.redAccent,
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  ...nameData.entries.map(
                    (entry) => _PendingNameCard(
                      categoryName: categoryName,
                      monthKey: monthKey,
                      name: entry.key,
                      amount: entry.value['amount'] as double,
                      isCompleted: entry.value['isCompleted'] as bool,
                    ),
                  ),
                ],
              );
            }),
            const Divider(height: 40, thickness: 1, color: Colors.white12),
          ],
        );
      },
    );
  }
}

class _PendingNameCard extends StatelessWidget {
  final String categoryName;
  final String monthKey;
  final String name;
  final double amount;
  final bool isCompleted;

  const _PendingNameCard({
    required this.categoryName,
    required this.monthKey,
    required this.name,
    required this.amount,
    required this.isCompleted,
  });
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        color: Colors.white.withOpacity(0.08),
        child: InkWell(
          onTap: () => _handleDelete(context),
          borderRadius: BorderRadius.circular(15),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Amount Hero Section
                Text(
                  '₹${amount.toStringAsFixed(0)}',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                    color: isCompleted ? Colors.grey : const Color(0xFF00C853),
                  ),
                ),
                const SizedBox(height: 20),
                // 3 Columns: Name, Status, Checkbox
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: _buildColumn('NAME', name)),
                    Expanded(
                      child: _buildColumn(
                        'STATUS',
                        isCompleted ? 'PAID' : 'PENDING',
                        valueColor: isCompleted
                            ? Colors.grey
                            : const Color(0xFF00C853),
                      ),
                    ),
                    Checkbox(
                      value: isCompleted,
                      activeColor: const Color(0xFF00C853),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(4),
                      ),
                      onChanged: (value) async {
                        await HapticFeedback.selectionClick();
                        if (context.mounted) {
                          Provider.of<ExpenseProvider>(
                            context,
                            listen: false,
                          ).toggleCompletionByName(
                            categoryName,
                            name,
                            monthKey: monthKey,
                          );
                        }
                      },
                    ),
                    const SizedBox(width: 10),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildColumn(String label, String value, {Color? valueColor}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 10,
            color: Colors.white38,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.1,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: valueColor ?? Colors.white,
          ),
        ),
      ],
    );
  }

  Future<void> _handleDelete(BuildContext context) async {
    final confirmed = await _showDeleteConfirmation(context);
    if (confirmed == true && context.mounted) {
      Provider.of<ExpenseProvider>(
        context,
        listen: false,
      ).deleteExpensesByName(categoryName, name, monthKey: monthKey);
    }
  }

  Future<bool?> _showDeleteConfirmation(BuildContext context) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Deletion'),
        content: Text('Delete entries for "$name" in $monthKey?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
