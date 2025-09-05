import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../../models/expense.dart';
import '../../models/expense_category.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'spending_management.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE expense_categories(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT,
        assetIcon TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE expenses(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        categoryId INTEGER,
        name TEXT,
        date TEXT,
        amount REAL,
        FOREIGN KEY (categoryId) REFERENCES expense_categories(id)
      )
    ''');

    final categories = [
      {"name": "Makanan", "assetIcon": "assets/icons/makanan.png"},
      {"name": "Internet", "assetIcon": "assets/icons/internet.png"},
      {"name": "Edukasi", "assetIcon": "assets/icons/edukasi.png"},
      {"name": "Hadiah", "assetIcon": "assets/icons/hadiah.png"},
      {"name": "Transport", "assetIcon": "assets/icons/transport.png"},
      {"name": "Belanja", "assetIcon": "assets/icons/belanja.png"},
      {"name": "Alat Rumah", "assetIcon": "assets/icons/alat_rumah.png"},
      {"name": "Olahraga", "assetIcon": "assets/icons/olahraga.png"},
      {"name": "Hiburan", "assetIcon": "assets/icons/hiburan.png"},
    ];

    for (var cat in categories) {
      await db.insert("expense_categories", cat);
    }
  }

  // ---------- Expense Category ----------
  Future<List<ExpenseCategory>> getExpenseCategories() async {
    final db = await database;
    final result = await db.query('expense_categories');
    return result.map((e) => ExpenseCategory.fromMap(e)).toList();
  }

  // ---------- Expense ----------
  Future<int> insertExpense(Expense expense) async {
    final db = await database;

    if (expense.category.id == null) {
      throw Exception("Expense category must have an ID before inserting expense");
    }

    return await db.insert('expenses', expense.toMap(expense.category.id!));
  }

  Future<double> getTodayTotalExpense() async {
    final db = await database;

    final today = DateTime.now();
    final todayStr = "${today.year.toString().padLeft(4, '0')}-"
        "${today.month.toString().padLeft(2, '0')}-"
        "${today.day.toString().padLeft(2, '0')}";

    final result = await db.rawQuery('''
      SELECT SUM(amount) as total
      FROM expenses
      WHERE date(date) = ?
    ''', [todayStr]);

    final total = result.first['total'] as num?;
    return total?.toDouble() ?? 0.0;
  }

  Future<double> getThisMonthTotal() async {
    final db = await database;

    final now = DateTime.now();
    final monthStart = DateTime(now.year, now.month, 1);
    final monthEnd = DateTime(now.year, now.month + 1, 0);

    final startStr = "${monthStart.year.toString().padLeft(4, '0')}-"
        "${monthStart.month.toString().padLeft(2, '0')}-"
        "${monthStart.day.toString().padLeft(2, '0')}";

    final endStr = "${monthEnd.year.toString().padLeft(4, '0')}-"
        "${monthEnd.month.toString().padLeft(2, '0')}-"
        "${monthEnd.day.toString().padLeft(2, '0')}";

    final result = await db.rawQuery('''
      SELECT SUM(amount) as total
      FROM expenses
      WHERE date(date) BETWEEN ? AND ?
    ''', [startStr, endStr]);

    final total = result.first['total'] as num?;
    return total?.toDouble() ?? 0.0;
  }

  Future<List<Map<String, dynamic>>> getMonthlyTotalPerCategory() async {
    final db = await database;

    final now = DateTime.now();
    final startOfMonth = DateTime(now.year, now.month, 1);
    final endOfMonth = DateTime(now.year, now.month + 1, 0);

    final startStr = "${startOfMonth.year.toString().padLeft(4, '0')}-"
        "${startOfMonth.month.toString().padLeft(2, '0')}-"
        "${startOfMonth.day.toString().padLeft(2, '0')}";

    final endStr = "${endOfMonth.year.toString().padLeft(4, '0')}-"
        "${endOfMonth.month.toString().padLeft(2, '0')}-"
        "${endOfMonth.day.toString().padLeft(2, '0')}";

    final result = await db.rawQuery('''
      SELECT ec.name AS categoryName, ec.assetIcon AS categoryIcon, 
            IFNULL(SUM(e.amount), 0) AS total
      FROM expense_categories ec
      LEFT JOIN expenses e 
        ON e.categoryId = ec.id 
      AND date(e.date) BETWEEN ? AND ?
      GROUP BY ec.id
    ''', [startStr, endStr]);

    return result.map((row) {
      return {
        "name": row["categoryName"] as String,
        "icon": row["categoryIcon"] as String,
        "total": (row["total"] as num?)?.toDouble() ?? 0.0,
      };
    }).toList();
  }

  Future<List<Expense>> getExpensesByDate(DateTime date) async {
    final db = await database;

    final dateStr = "${date.year.toString().padLeft(4, '0')}-"
        "${date.month.toString().padLeft(2, '0')}-"
        "${date.day.toString().padLeft(2, '0')}";

    final result = await db.rawQuery('''
      SELECT e.id, e.name, e.date, e.amount, 
            c.id as categoryId, c.name as categoryName, c.assetIcon as categoryIcon
      FROM expenses e
      JOIN expense_categories c ON e.categoryId = c.id
      WHERE date(e.date) = ?
      ORDER BY e.date DESC
    ''', [dateStr]);

    return result.map((e) {
      final category = ExpenseCategory(
        id: e['categoryId'] as int,
        name: e['categoryName'] as String,
        assetIcon: e['categoryIcon'] as String,
      );

      return Expense(
        id: e['id'] as int,
        category: category,
        name: e['name'] as String,
        date: DateTime.parse(e['date'] as String),
        amount: e['amount'] as double,
      );
    }).toList();
  }
}
