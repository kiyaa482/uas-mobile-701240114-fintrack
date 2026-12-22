import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/transaction_item.dart';

class DatabaseService {
  DatabaseService._();
  static final DatabaseService instance = DatabaseService._();

  static const _tableName = 'transactions';
  Database? _db;

  Future<Database> get database async {
    _db ??= await _open();
    return _db!;
  }

  Future<Database> _open() async {
    final dbPath = await getDatabasesPath();

    return openDatabase(
      join(dbPath, 'fintrack.db'),
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $_tableName (
            id TEXT PRIMARY KEY,
            title TEXT NOT NULL,
            category TEXT NOT NULL,
            amount INTEGER NOT NULL,
            date TEXT NOT NULL,
            is_income INTEGER NOT NULL
          )
        ''');
      },
    );
  }

  Map<String, Object?> _toRow(TransactionItem item) => {
        'id': item.id,
        'title': item.title,
        'category': item.category,
        'amount': item.amount,
        'date': item.date.toIso8601String(),
        'is_income': item.isIncome ? 1 : 0,
      };

  TransactionItem _fromRow(Map<String, Object?> row) {
    return TransactionItem(
      id: row['id'] as String,
      title: row['title'] as String,
      category: row['category'] as String,
      amount: row['amount'] as int,
      date: DateTime.parse(row['date'] as String),
      isIncome: (row['is_income'] as int) == 1,
    );
  }

  Future<List<TransactionItem>> getAll() async {
    final db = await database;
    final rows = await db.query(_tableName, orderBy: 'date DESC');
    return rows.map(_fromRow).toList();
  }

  Future<void> insert(TransactionItem item) async {
    final db = await database;
    await db.insert(
      _tableName,
      _toRow(item),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> update(TransactionItem item) async {
    final db = await database;
    await db.update(
      _tableName,
      _toRow(item),
      where: 'id = ?',
      whereArgs: [item.id],
    );
  }

  Future<void> delete(String id) async {
    final db = await database;
    await db.delete(_tableName, where: 'id = ?', whereArgs: [id]);
  }
}