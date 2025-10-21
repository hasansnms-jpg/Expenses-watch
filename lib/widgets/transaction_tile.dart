import 'package:flutter/material.dart';
import '../models/transaction_model.dart';

class TransactionTile extends StatelessWidget {
  final TransactionModel tx;
  final VoidCallback onDelete;

  const TransactionTile({super.key, required this.tx, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: ListTile(
        leading: Icon(
          tx.isExpense ? Icons.arrow_downward : Icons.arrow_upward,
          color: tx.isExpense ? Colors.red : Colors.green,
        ),
        title: Text(tx.title),
        subtitle: Text('${tx.date.toLocal()}'.split(' ')[0]),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${tx.isExpense ? '-' : '+'}\$${tx.amount.toStringAsFixed(2)}',
              style: TextStyle(
                color: tx.isExpense ? Colors.red : Colors.green,
                fontWeight: FontWeight.bold,
              ),
            ),
            IconButton(onPressed: onDelete, icon: const Icon(Icons.delete)),
          ],
        ),
      ),
    );
  }
}
