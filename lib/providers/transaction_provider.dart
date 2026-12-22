import 'package:flutter/foundation.dart';

import '../models/transaction_item.dart';
import '../services/database_services.dart';

class TransactionProvider extends ChangeNotifier {
  final DatabaseService _db = DatabaseService.instance;

  List<TransactionItem> _items = [];
  bool _loading = true;
  String? _error;

  List<TransactionItem> get items => _items;
  bool get loading => _loading;
  String? get error => _error;

  int get income =>
      _items.where((e) => e.isIncome).fold(0, (sum, e) => sum + e.amount);

  int get expense =>
      _items.where((e) => !e.isIncome).fold(0, (sum, e) => sum + e.amount);

  int get balance => income - expense;

  List<TransactionItem> get _thisMonth {
    final now = DateTime.now();
    return _items
        .where((e) => e.date.month == now.month && e.date.year == now.year)
        .toList();
  }

  int get monthlyIncome =>
      _thisMonth.where((e) => e.isIncome).fold(0, (s, e) => s + e.amount);

  int get monthlyExpense =>
      _thisMonth.where((e) => !e.isIncome).fold(0, (s, e) => s + e.amount);

  Future<void> load() async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      _items = await _db.getAll();
    } catch (_) {
      _error = 'Gagal memuat data transaksi.';
    }

    _loading = false;
    notifyListeners();
  }

  // Mengembalikan true jika berhasil, false jika gagal.
  Future<bool> add(TransactionItem item) async {
    try {
      await _db.insert(item);
      await load();
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> edit(TransactionItem item) async {
    try {
      await _db.update(item);
      await load();
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> remove(String id) async {
    try {
      await _db.delete(id);
      await load();
      return true;
    } catch (_) {
      return false;
    }
  }
}