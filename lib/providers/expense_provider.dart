import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/expense_item.dart';
import '../models/expense_category.dart';

class ExpenseProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  List<ExpenseCategory> _categories = [];

  List<ExpenseCategory> get categories => _categories;

  bool _isTableVisible = true;
  bool get isTableVisible => _isTableVisible;

  ExpenseProvider() {
    _listenToExpenses();
  }

  void toggleTableVisibility() {
    _isTableVisible = !_isTableVisible;
    notifyListeners();
  }

  void _listenToExpenses() {
    _firestore.collection('Expense').snapshots().listen((snapshot) {
      _categories = snapshot.docs.map((doc) {
        final data = doc.data();
        final List<dynamic> itemsData = data['items'] ?? [];
        final items = itemsData.map((itemMap) {
          return ExpenseItem.fromMap(
            Map<String, dynamic>.from(itemMap),
            itemMap['id'] ?? '',
          );
        }).toList();
        return ExpenseCategory(categoryName: doc.id, items: items);
      }).toList();
      notifyListeners();
    });
  }

  Future<void> addCategory(String categoryName) async {
    await _firestore.collection('Expense').doc(categoryName).set({
      'items': [],
    }, SetOptions(merge: true));
  }

  Future<void> deleteCategory(String categoryName) async {
    await _firestore.collection('Expense').doc(categoryName).delete();
  }

  Future<void> addOrUpdateExpense({
    required String categoryName,
    required String name,
    required double amount,
    required DateTime date,
  }) async {
    // Normalize name: trim and Title Case
    final normalizedName = name
        .trim()
        .split(' ')
        .map((word) {
          if (word.isEmpty) return word;
          return word[0].toUpperCase() + word.substring(1).toLowerCase();
        })
        .join(' ');

    final docRef = _firestore.collection('Expense').doc(categoryName);
    final doc = await docRef.get();

    if (!doc.exists) return;

    List<dynamic> items = List.from(doc.data()?['items'] ?? []);

    // Check if entry for same name and date exists
    int existingIndex = items.indexWhere((item) {
      DateTime itemDate = (item['date'] as Timestamp).toDate();
      return item['name'].toString().toLowerCase() ==
              normalizedName.toLowerCase() &&
          itemDate.year == date.year &&
          itemDate.month == date.month &&
          itemDate.day == date.day;
    });

    if (existingIndex != -1) {
      // Update amount and ensure name is normalized
      items[existingIndex]['name'] = normalizedName;
      items[existingIndex]['amount'] =
          (items[existingIndex]['amount'] as num) + amount;
    } else {
      // Add new entry
      final newItem = ExpenseItem(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: normalizedName,
        amount: amount,
        date: date,
      );
      items.add(newItem.toMap());
    }

    await docRef.update({'items': items});
  }

  Future<void> editExpense({
    required String categoryName,
    required String itemId,
    required String newName,
    required double newAmount,
  }) async {
    final docRef = _firestore.collection('Expense').doc(categoryName);
    final doc = await docRef.get();
    if (!doc.exists) return;

    List<dynamic> items = List.from(doc.data()?['items'] ?? []);
    int index = items.indexWhere((item) => item['id'] == itemId);

    if (index != -1) {
      // Normalize new name
      final normalizedName = newName
          .trim()
          .split(' ')
          .map((word) {
            if (word.isEmpty) return word;
            return word[0].toUpperCase() + word.substring(1).toLowerCase();
          })
          .join(' ');

      items[index]['name'] = normalizedName;
      items[index]['amount'] = newAmount;
      await docRef.update({'items': items});
    }
  }

  Future<void> deleteExpense(String categoryName, String itemId) async {
    final docRef = _firestore.collection('Expense').doc(categoryName);
    final doc = await docRef.get();
    if (!doc.exists) return;

    List<dynamic> items = List.from(doc.data()?['items'] ?? []);
    items.removeWhere((item) => item['id'] == itemId);

    if (items.isEmpty) {
      await docRef.delete();
    } else {
      await docRef.update({'items': items});
    }
  }

  Future<void> deleteExpensesByName(
    String categoryName,
    String name, {
    String? monthKey,
  }) async {
    final docRef = _firestore.collection('Expense').doc(categoryName);
    final doc = await docRef.get();
    if (!doc.exists) return;

    List<dynamic> items = List.from(doc.data()?['items'] ?? []);
    items.removeWhere((item) {
      if (item['name'].toString().toLowerCase() != name.toLowerCase())
        return false;
      if (monthKey != null) {
        DateTime date = (item['date'] as Timestamp).toDate();
        String itemMonthKey =
            "${date.year}-${date.month.toString().padLeft(2, '0')}";
        return itemMonthKey == monthKey;
      }
      return true;
    });

    if (items.isEmpty) {
      await docRef.delete();
    } else {
      await docRef.update({'items': items});
    }
  }

  Future<void> toggleCompletion(String categoryName, String itemId) async {
    final docRef = _firestore.collection('Expense').doc(categoryName);
    final doc = await docRef.get();
    if (!doc.exists) return;

    List<dynamic> items = List.from(doc.data()?['items'] ?? []);
    int index = items.indexWhere((item) => item['id'] == itemId);

    if (index != -1) {
      items[index]['isCompleted'] = !(items[index]['isCompleted'] ?? false);
      await docRef.update({'items': items});
    }
  }

  Future<void> toggleCompletionByName(
    String categoryName,
    String name, {
    String? monthKey,
  }) async {
    final docRef = _firestore.collection('Expense').doc(categoryName);
    final doc = await docRef.get();
    if (!doc.exists) return;

    List<dynamic> items = List.from(doc.data()?['items'] ?? []);

    // Determine current consolidated status for this name (optionally filtered by month)
    bool anyUncompleted = items.any((item) {
      if (item['name'].toString().toLowerCase() != name.toLowerCase())
        return false;
      if (monthKey != null) {
        DateTime date = (item['date'] as Timestamp).toDate();
        String itemMonthKey =
            "${date.year}-${date.month.toString().padLeft(2, '0')}";
        if (itemMonthKey != monthKey) return false;
      }
      return !(item['isCompleted'] ?? false);
    });

    // Toggle: if any is uncompleted, mark all as completed. Otherwise, mark all as uncompleted.
    bool targetStatus = anyUncompleted;

    for (var item in items) {
      if (item['name'].toString().toLowerCase() == name.toLowerCase()) {
        if (monthKey != null) {
          DateTime date = (item['date'] as Timestamp).toDate();
          String itemMonthKey =
              "${date.year}-${date.month.toString().padLeft(2, '0')}";
          if (itemMonthKey != monthKey) continue;
        }
        item['isCompleted'] = targetStatus;
      }
    }
    await docRef.update({'items': items});
  }

  // Grouped Pending logic: Group by Category -> Month -> Name -> {Total Amount, IsCompleted}
  // Month key format: "yyyy-MM" for easy sorting
  Map<String, Map<String, Map<String, Map<String, dynamic>>>>
  get groupedPendingItems {
    Map<String, Map<String, Map<String, Map<String, dynamic>>>> groupedPending =
        {};

    for (var category in _categories) {
      Map<String, Map<String, Map<String, dynamic>>> monthData = {};

      for (var item in category.items) {
        String monthKey =
            "${item.date.year}-${item.date.month.toString().padLeft(2, '0')}";

        if (!monthData.containsKey(monthKey)) {
          monthData[monthKey] = {};
        }

        // Normalize name for grouping to handle existing mixed-case data
        String normalizedName = item.name
            .trim()
            .split(' ')
            .map((word) {
              if (word.isEmpty) return word;
              return word[0].toUpperCase() + word.substring(1).toLowerCase();
            })
            .join(' ');

        if (!monthData[monthKey]!.containsKey(normalizedName)) {
          monthData[monthKey]![normalizedName] = {
            'amount': 0.0,
            'isCompleted': true,
          };
        }

        var nameEntry = monthData[monthKey]![normalizedName]!;
        nameEntry['amount'] = (nameEntry['amount'] as double) + item.amount;
        if (!item.isCompleted) {
          nameEntry['isCompleted'] = false;
        }
      }

      if (monthData.isNotEmpty) {
        groupedPending[category.categoryName] = monthData;
      }
    }
    return groupedPending;
  }

  // Consolidated Summary: Group by Name -> {total, pending, paid}
  Map<String, Map<String, double>> get consolidatedSummary {
    Map<String, Map<String, double>> summary = {};

    for (var category in _categories) {
      for (var item in category.items) {
        // Normalize name for consistent aggregation
        String normalizedName = item.name
            .trim()
            .split(' ')
            .map((word) {
              if (word.isEmpty) return word;
              return word[0].toUpperCase() + word.substring(1).toLowerCase();
            })
            .join(' ');

        if (!summary.containsKey(normalizedName)) {
          summary[normalizedName] = {'total': 0.0, 'pending': 0.0, 'paid': 0.0};
        }

        summary[normalizedName]!['total'] =
            summary[normalizedName]!['total']! + item.amount;
        if (item.isCompleted) {
          summary[normalizedName]!['paid'] =
              summary[normalizedName]!['paid']! + item.amount;
        } else {
          summary[normalizedName]!['pending'] =
              summary[normalizedName]!['pending']! + item.amount;
        }
      }
    }
    return summary;
  }
}
