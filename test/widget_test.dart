import 'package:flutter_test/flutter_test.dart';

import 'package:fintrack/models/transaction_item.dart';

void main() {
  group('TransactionItem', () {
    test('toJson lalu fromJson menghasilkan data yang sama', () {
      final item = TransactionItem(
        id: '1',
        title: 'Makan siang',
        category: 'Makanan',
        amount: 25000,
        date: DateTime(2026, 12, 22),
        isIncome: false,
      );

      final hasil = TransactionItem.fromJson(item.toJson());

      expect(hasil.id, item.id);
      expect(hasil.title, item.title);
      expect(hasil.category, item.category);
      expect(hasil.amount, item.amount);
      expect(hasil.date, item.date);
      expect(hasil.isIncome, item.isIncome);
    });

    test('fromJson membaca jenis pemasukan dengan benar', () {
      final item = TransactionItem.fromJson({
        'id': '2',
        'title': 'Gaji',
        'category': 'Gaji',
        'amount': 1500000,
        'date': '2026-12-22T00:00:00.000',
        'isIncome': true,
      });

      expect(item.isIncome, true);
      expect(item.amount, 1500000);
    });
  });
}