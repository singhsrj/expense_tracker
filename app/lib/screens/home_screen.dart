import 'package:flutter/material.dart';
import 'calendar_tab.dart';
import 'all_expenses_tab.dart';
import 'stats_tab.dart';
import 'add_edit_expense_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  DateTime _selectedDay = DateTime.now();
  int _refreshKey = 0;

  void _refresh() {
    setState(() => _refreshKey++);
  }

  Future<void> _openAddExpense() async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => AddEditExpenseScreen(initialDate: _selectedDay),
      ),
    );
    if (result == true) {
      _refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    final tabs = [
      CalendarTab(
        key: ValueKey('calendar_$_refreshKey'),
        selectedDay: _selectedDay,
        onDaySelected: (day) => setState(() => _selectedDay = day),
        onChanged: _refresh,
      ),
      AllExpensesTab(key: ValueKey('all_$_refreshKey'), onChanged: _refresh),
      StatsTab(key: ValueKey('stats_$_refreshKey')),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Expense Tracker'),
        centerTitle: true,
      ),
      body: tabs[_currentIndex],
      floatingActionButton: FloatingActionButton(
        onPressed: _openAddExpense,
        tooltip: 'Add expense',
        child: const Icon(Icons.add),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (i) => setState(() => _currentIndex = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            selectedIcon: Icon(Icons.calendar_month),
            label: 'Calendar',
          ),
          NavigationDestination(
            icon: Icon(Icons.list_alt_outlined),
            selectedIcon: Icon(Icons.list_alt),
            label: 'All',
          ),
          NavigationDestination(
            icon: Icon(Icons.pie_chart_outline),
            selectedIcon: Icon(Icons.pie_chart),
            label: 'Stats',
          ),
        ],
      ),
    );
  }
}
