import 'expense_category.dart';

class Expense {
  final int? id;
  final ExpenseCategory category;
  final String name;
  final DateTime date;
  final double amount;

  Expense({
    this.id,
    required this.category,
    required this.name,
    required this.date,
    required this.amount,
  });

  Map<String, dynamic> toMap(int categoryId) {
    return {
      'id': id,
      'categoryId': categoryId,
      'name': name,
      'date': date.toIso8601String(),
      'amount': amount,
    };
  }

  factory Expense.fromMap(Map<String, dynamic> map, ExpenseCategory category) {
    return Expense(
      id: map['id'] as int?,
      category: category,
      name: map['name'] as String,
      date: DateTime.parse(map['date'] as String),
      amount: map['amount'] as double,
    );
  }
}