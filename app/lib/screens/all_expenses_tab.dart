import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../db/database_helper.dart';
import '../models/expense.dart';
import '../utils/currency.dart';
import 'add_edit_expense_screen.dart';

class AllExpensesTab extends StatefulWidget {
  final VoidCallback onChanged;

  const AllExpensesTab({super.key, required this.onChanged});

  @override
  State<AllExpensesTab> createState() => _AllExpensesTabState();
}

class _AllExpensesTabState extends State<AllExpensesTab> {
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

  Future<void> _delete(Expense e) async {
    await DatabaseHelper.instance.deleteExpense(e.id!);
    widget.onChanged();
    _load();
  }

  Future<void> _edit(Expense e) async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => AddEditExpenseScreen(expense: e)),
    );
    if (result == true) {
      widget.onChanged();
      _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_expenses.isEmpty) {
      return Center(
        child: Text(
          'No expenses yet.\nTap + to add your first one.',
          textAlign: TextAlign.center,
          style: TextStyle(color: Theme.of(context).hintColor),
        ),
      );
    }

    final total = _expenses.fold<double>(0, (a, e) => a + e.amount);

    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          color: Theme.of(context).colorScheme.primaryContainer,
          child: Text(
            'Total: ${CurrencyUtil.format(total)}',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: _expenses.length,
            itemBuilder: (context, index) {
              final e = _expenses[index];
              return Dismissible(
                key: ValueKey(e.id),
                direction: DismissDirection.endToStart,
                background: Container(
                  color: Colors.red,
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 20),
                  child: const Icon(Icons.delete, color: Colors.white),
                ),
                onDismissed: (_) => _delete(e),
                child: ListTile(
                  title: Text(e.title),
                  subtitle: Text('${e.category} • ${DateFormat.yMMMd().format(e.date)}'),
                  trailing: Text(CurrencyUtil.format(e.amount)),
                  onTap: () => _edit(e),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
