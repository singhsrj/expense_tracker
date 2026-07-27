import 'package:flutter/material.dart';
import '../db/database_helper.dart';
import '../models/expense.dart';
import '../utils/currency.dart';

class StatsTab extends StatefulWidget {
  const StatsTab({super.key});

  @override
  State<StatsTab> createState() => _StatsTabState();
}

class _StatsTabState extends State<StatsTab> {
  List<Expense> _expenses = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final expenses = await DatabaseHelper.instance.getAllExpenses();
    if (!mounted) return;
    setState(() {
      _expenses = expenses;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_expenses.isEmpty) {
      return Center(
        child: Text('No data yet', style: TextStyle(color: Theme.of(context).hintColor)),
      );
    }

    final now = DateTime.now();
    final thisMonth = _expenses
        .where((e) => e.date.year == now.year && e.date.month == now.month)
        .toList();
    final monthTotal = thisMonth.fold<double>(0, (a, e) => a + e.amount);
    final today = _expenses.where((e) =>
        e.date.year == now.year && e.date.month == now.month && e.date.day == now.day);
    final todayTotal = today.fold<double>(0, (a, e) => a + e.amount);

    final Map<String, double> categoryTotals = {};
    for (final e in thisMonth) {
      categoryTotals[e.category] = (categoryTotals[e.category] ?? 0) + e.amount;
    }
    final sortedCategories = categoryTotals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            Expanded(child: _summaryCard(context, 'Today', todayTotal)),
            const SizedBox(width: 12),
            Expanded(child: _summaryCard(context, 'This Month', monthTotal)),
          ],
        ),
        const SizedBox(height: 24),
        Text('By category (this month)', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 12),
        ...sortedCategories.map((entry) {
          final fraction = monthTotal == 0 ? 0.0 : entry.value / monthTotal;
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(entry.key),
                    Text(CurrencyUtil.format(entry.value)),
                  ],
                ),
                const SizedBox(height: 4),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: fraction,
                    minHeight: 8,
                    backgroundColor: Colors.grey.shade300,
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _summaryCard(BuildContext context, String label, double amount) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: TextStyle(color: Theme.of(context).hintColor)),
            const SizedBox(height: 8),
            Text(
              CurrencyUtil.format(amount),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}
