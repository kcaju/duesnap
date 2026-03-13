import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/expense_provider.dart';

class SummaryTable extends StatelessWidget {
  const SummaryTable({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ExpenseProvider>(
      builder: (context, provider, child) {
        final summary = provider.consolidatedSummary;
        if (summary.isEmpty) return const SizedBox.shrink();

        final sortedNames = summary.keys.toList()..sort();

        return Container(
          margin: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white12),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                headingRowColor: WidgetStateProperty.all(
                  const Color(0xFF00C853).withOpacity(0.1),
                ),
                columnSpacing: 24,
                columns: const [
                  DataColumn(
                    label: Text(
                      'NAME',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF00C853),
                      ),
                    ),
                  ),
                  DataColumn(
                    label: Text(
                      'TOTAL',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  DataColumn(
                    label: Text(
                      'PAID',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.greenAccent,
                      ),
                    ),
                  ),
                  DataColumn(
                    label: Text(
                      'PENDING',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.redAccent,
                      ),
                    ),
                  ),
                ],
                rows: sortedNames.map((name) {
                  final data = summary[name]!;
                  return DataRow(
                    cells: [
                      DataCell(
                        Text(
                          name,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                      DataCell(Text('₹${data['total']!.toStringAsFixed(2)}')),
                      DataCell(
                        Text(
                          '₹${data['paid']!.toStringAsFixed(2)}',
                          style: const TextStyle(color: Colors.greenAccent),
                        ),
                      ),
                      DataCell(
                        Text(
                          '₹${data['pending']!.toStringAsFixed(2)}',
                          style: const TextStyle(color: Colors.redAccent),
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
          ),
        );
      },
    );
  }
}
