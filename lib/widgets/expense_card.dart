import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/expense_item.dart';

class ExpenseCard extends StatelessWidget {
  final ExpenseItem item;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onAddMore;

  const ExpenseCard({
    super.key,
    required this.item,
    required this.onEdit,
    required this.onDelete,
    required this.onAddMore,
  });

  Future<bool?> _showDeleteConfirmation(BuildContext context) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Deletion'),
        content: const Text('Are you sure you want to delete this expense?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Standard Card Replacement
          Card(
            elevation: 2,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            color: Colors.white.withOpacity(0.08),
            child: InkWell(
              onTap: () async {
                final confirmed = await _showDeleteConfirmation(context);
                if (confirmed == true) onDelete();
              },
              borderRadius: BorderRadius.circular(15),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Amount Hero Section
                    Text(
                      '₹${item.amount.toStringAsFixed(0)}',
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF00C853),
                      ),
                    ),
                    const SizedBox(height: 20),
                    // 2 Columns: Name and Date
                    Row(
                      children: [
                        Expanded(child: _buildColumn('NAME', item.name)),
                        _buildColumn('DATE',
                            DateFormat('dd MMM yy').format(item.date)),
                        const SizedBox(width: 40), // Spacing for edge
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          // Actions
          Positioned(
            right: 15,
            top: 15,
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.add_circle_outline,
                      size: 20, color: Color(0xFF00C853)),
                  onPressed: onAddMore,
                  constraints: const BoxConstraints(),
                  padding: const EdgeInsets.all(8),
                ),
                IconButton(
                  icon: const Icon(Icons.edit_outlined,
                      size: 20, color: Colors.white70),
                  onPressed: onEdit,
                  constraints: const BoxConstraints(),
                  padding: const EdgeInsets.all(8),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildColumn(String label, String value) {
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
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
      ],
    );
  }
}
