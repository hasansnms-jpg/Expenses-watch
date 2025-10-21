import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/transaction_model.dart';
import '../widgets/transaction_tile.dart';

enum FilterOption { all, daily, weekly, monthly }

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<TransactionModel> transactions = [];
  FilterOption selectedFilter = FilterOption.all;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    final prefs = await SharedPreferences.getInstance();
    final String? data = prefs.getString('transactions');
    if (data != null) {
      final List decoded = jsonDecode(data);
      setState(() {
        transactions =
            decoded.map((e) => TransactionModel.fromJson(e)).toList();
      });
    }
  }

  Future<void> saveData() async {
    final prefs = await SharedPreferences.getInstance();
    final String encoded =
        jsonEncode(transactions.map((e) => e.toJson()).toList());
    prefs.setString('transactions', encoded);
  }

  void addTransaction(bool isExpense) {
    final titleController = TextEditingController();
    final amountController = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(isExpense ? 'Add Expense' : 'Add Income'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
                controller: titleController,
                decoration: const InputDecoration(labelText: 'Title')),
            TextField(
                controller: amountController,
                decoration: const InputDecoration(labelText: 'Amount'),
                keyboardType: TextInputType.number),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              final newTx = TransactionModel(
                title: titleController.text,
                amount: double.tryParse(amountController.text) ?? 0,
                date: DateTime.now(),
                isExpense: isExpense,
              );
              setState(() => transactions.add(newTx));
              saveData();
              Navigator.pop(context);
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  List<TransactionModel> get filteredTransactions {
    final now = DateTime.now();
    switch (selectedFilter) {
      case FilterOption.daily:
        return transactions
            .where((t) =>
                t.date.year == now.year &&
                t.date.month == now.month &&
                t.date.day == now.day)
            .toList();
      case FilterOption.weekly:
        final weekAgo = now.subtract(const Duration(days: 7));
        return transactions.where((t) => t.date.isAfter(weekAgo)).toList();
      case FilterOption.monthly:
        return transactions
            .where((t) => t.date.year == now.year && t.date.month == now.month)
            .toList();
      case FilterOption.all:
      default:
        return transactions;
    }
  }

  double get totalExpense =>
      filteredTransactions.where((t) => t.isExpense).fold(0, (sum, t) => sum + t.amount);

  double get totalIncome =>
      filteredTransactions.where((t) => !t.isExpense).fold(0, (sum, t) => sum + t.amount);

  @override
  Widget build(BuildContext context) {
    final balance = totalIncome - totalExpense;

    return Scaffold(
      appBar: AppBar(
        title: const Text('💼 Expenses Watch'),
        actions: [
          PopupMenuButton<FilterOption>(
            onSelected: (value) => setState(() => selectedFilter = value),
            itemBuilder: (_) => [
              const PopupMenuItem(
                  value: FilterOption.all, child: Text('All')),
              const PopupMenuItem(
                  value: FilterOption.daily, child: Text('Today')),
              const PopupMenuItem(
                  value: FilterOption.weekly, child: Text('Last 7 Days')),
              const PopupMenuItem(
                  value: FilterOption.monthly, child: Text('This Month')),
            ],
            icon: const Icon(Icons.filter_alt),
          ),
        ],
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // PIE CHART
                buildPieChart(),
                const SizedBox(height: 20),
                // TRANSACTION LIST
                SizedBox(
                  height: MediaQuery.of(context).size.height * 0.45,
                  child: filteredTransactions.isEmpty
                      ? const Center(
                          child: Text('No transactions yet',
                              style: TextStyle(fontSize: 18)),
                        )
                      : ListView.builder(
                          itemCount: filteredTransactions.length,
                          itemBuilder: (context, index) {
                            final tx = filteredTransactions[index];
                            return TransactionTile(
                              tx: tx,
                              onDelete: () {
                                setState(() => transactions.remove(tx));
                                saveData();
                              },
                            );
                          },
                        ),
                ),
                const SizedBox(height: 20),
                // SUMMARY CARD
                Card(
                  elevation: 3,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        Column(
                          children: [
                            const Text('Income',
                                style: TextStyle(fontWeight: FontWeight.bold)),
                            Text('\$${totalIncome.toStringAsFixed(2)}',
                                style: const TextStyle(color: Colors.green)),
                          ],
                        ),
                        Column(
                          children: [
                            const Text('Expenses',
                                style: TextStyle(fontWeight: FontWeight.bold)),
                            Text('\$${totalExpense.toStringAsFixed(2)}',
                                style: const TextStyle(color: Colors.red)),
                          ],
                        ),
                        Column(
                          children: [
                            const Text('Balance',
                                style: TextStyle(fontWeight: FontWeight.bold)),
                            Text('\$${balance.toStringAsFixed(2)}',
                                style: TextStyle(
                                    color: balance >= 0
                                        ? Colors.blue
                                        : Colors.red)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FloatingActionButton(
            heroTag: 'income',
            backgroundColor: Colors.green,
            onPressed: () => addTransaction(false),
            child: const Icon(Icons.add),
          ),
          const SizedBox(height: 10),
          FloatingActionButton(
            heroTag: 'expense',
            backgroundColor: Colors.red,
            onPressed: () => addTransaction(true),
            child: const Icon(Icons.remove),
          ),
        ],
      ),
    );
  }

  Widget buildPieChart() {
    return SizedBox(
      height: 200,
      child: PieChart(
        PieChartData(
          sections: [
            PieChartSectionData(
              value: totalExpense,
              color: Colors.red,
              title: 'Expenses',
              radius: 60,
            ),
            PieChartSectionData(
              value: totalIncome,
              color: Colors.green,
              title: 'Income',
              radius: 60,
            ),
          ],
          sectionsSpace: 0,
          centerSpaceRadius: 40,
        ),
      ),
    );
  }
}
