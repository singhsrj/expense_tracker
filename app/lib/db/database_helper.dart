import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/expense.dart';

/// Everything here is 100% local. All data lives in a SQLite file on the
/// device (via sqflite) — nothing is ever sent over the network.
class DatabaseHelper {
  DatabaseHelper._privateConstructor();
  static final DatabaseHelper instance = DatabaseHelper._privateConstructor();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'expense_tracker.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE expenses (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        amount REAL NOT NULL,
        category TEXT NOT NULL,
        date TEXT NOT NULL
      )
    ''');
  }

  Future<int> insertExpense(Expense expense) async {
    final db = await database;
    final map = expense.toMap()..remove('id');
    return db.insert('expenses', map);
  }

  Future<int> updateExpense(Expense expense) async {
    final db = await database;
    return db.update(
      'expenses',
      expense.toMap(),
      where: 'id = ?',
      whereArgs: [expense.id],
    );
  }

  Future<int> deleteExpense(int id) async {
    final db = await database;
    return db.delete('expenses', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Expense>> getAllExpenses() async {
    final db = await database;
    final result = await db.query('expenses', orderBy: 'date DESC');
    return result.map(Expense.fromMap).toList();
  }

  Future<List<Expense>> getExpensesForDay(DateTime day) async {
    final db = await database;
    final start = DateTime(day.year, day.month, day.day).toIso8601String();
    final end =
        DateTime(day.year, day.month, day.day, 23, 59, 59, 999).toIso8601String();
    final result = await db.query(
      'expenses',
      where: 'date >= ? AND date <= ?',
      whereArgs: [start, end],
      orderBy: 'date DESC',
    );
    return result.map(Expense.fromMap).toList();
  }

  /// Returns a map of {dateOnly: totalAmount} for every day in the given
  /// month that has at least one expense. Used to draw the amounts on the
  /// calendar grid.
  Future<Map<DateTime, double>> getDailyTotalsForMonth(DateTime month) async {
    final db = await database;
    final start = DateTime(month.year, month.month, 1).toIso8601String();
    final end = DateTime(month.year, month.month + 1, 1).toIso8601String();
    final result = await db.query(
      'expenses',
      where: 'date >= ? AND date < ?',
      whereArgs: [start, end],
    );
    final Map<DateTime, double> totals = {};
    for (final row in result) {
      final date = DateTime.parse(row['date'] as String);
      final key = DateTime(date.year, date.month, date.day);
      final amount = (row['amount'] as num).toDouble();
      totals[key] = (totals[key] ?? 0) + amount;
    }
    return totals;
  }
}
