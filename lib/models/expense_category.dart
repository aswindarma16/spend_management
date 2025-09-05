class ExpenseCategory {
  final int? id;
  final String name;
  final String assetIcon;

  ExpenseCategory({
    this.id,
    required this.name,
    required this.assetIcon,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'assetIcon': assetIcon,
    };
  }

  factory ExpenseCategory.fromMap(Map<String, dynamic> map) {
    return ExpenseCategory(
      id: map['id'] as int?,
      name: map['name'] as String,
      assetIcon: map['assetIcon'] as String,
    );
  }
}