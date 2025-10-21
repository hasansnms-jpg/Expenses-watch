class TransactionModel {
  final String title;
  final double amount;
  final DateTime date;
  final bool isExpense;

  TransactionModel({
    required this.title,
    required this.amount,
    required this.date,
    required this.isExpense,
  });

  Map<String, dynamic> toJson() => {
        'title': title,
        'amount': amount,
        'date': date.toIso8601String(),
        'isExpense': isExpense,
      };

  static TransactionModel fromJson(Map<String, dynamic> json) {
    return TransactionModel(
      title: json['title'],
      amount: json['amount'],
      date: DateTime.parse(json['date']),
      isExpense: json['isExpense'],
    );
  }
}
