class TransactionItem {
  final String id;
  final String title;
  final String category;
  final int amount;
  final DateTime date;
  final bool isIncome;

  TransactionItem({
    required this.id,
    required this.title,
    required this.category,
    required this.amount,
    required this.date,
    required this.isIncome,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'category': category,
        'amount': amount,
        'date': date.toIso8601String(),
        'isIncome': isIncome,
      };

  factory TransactionItem.fromJson(Map<String, dynamic> json) {
    return TransactionItem(
      id: json['id'].toString(),
      title: json['title'].toString(),
      category: json['category'].toString(),
      amount: (json['amount'] as num).toInt(),
      date: DateTime.parse(json['date'].toString()),
      isIncome: json['isIncome'] as bool,
    );
  }
}