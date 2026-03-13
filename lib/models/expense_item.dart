import 'package:cloud_firestore/cloud_firestore.dart';

class ExpenseItem {
  final String id;
  final String name;
  final double amount;
  final DateTime date;
  final bool isCompleted;

  ExpenseItem({
    required this.id,
    required this.name,
    required this.amount,
    required this.date,
    this.isCompleted = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'amount': amount,
      'date': Timestamp.fromDate(date),
      'isCompleted': isCompleted,
    };
  }

  factory ExpenseItem.fromMap(Map<String, dynamic> map, String id) {
    return ExpenseItem(
      id: id,
      name: map['name'] ?? '',
      amount: (map['amount'] ?? 0.0).toDouble(),
      date: (map['date'] as Timestamp).toDate(),
      isCompleted: map['isCompleted'] ?? false,
    );
  }

  ExpenseItem copyWith({
    String? id,
    String? name,
    double? amount,
    DateTime? date,
    bool? isCompleted,
  }) {
    return ExpenseItem(
      id: id ?? this.id,
      name: name ?? this.name,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}
