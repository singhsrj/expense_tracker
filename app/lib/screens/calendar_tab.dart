import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import '../db/database_helper.dart';
import '../models/expense.dart';
import '../utils/currency.dart';
import 'add_edit_expense_screen.dart';

class CalendarTab extends StatefulWidget {
  final DateTime selectedDay;
  final ValueChanged<DateTime> onDaySelected;
  final VoidCallback onChanged;

  const CalendarTab({
    super.key,
    required this.selectedDay,
    required this.onDaySelected,
    required this.onChanged,
  });

  @override
  State<CalendarTab> createState() => _CalendarTabState();
}

class _CalendarTabState extends State<CalendarTab> {
  late DateTime _focusedDay;
  late DateTime _selectedDay;
  Map<DateTime, double> _dailyTotals = {};
  List<Expense> _dayExpenses = [];

  @override
  void initState() {
    super.initState();
    _focusedDay = widget.selectedDay;
    _selectedDay = widget.selectedDay;
    _loadMonth(_focusedDay);
    _loadDay(_selectedDay);
  }

  Future<void> _loadMonth(DateTime month) async {
    final totals = await DatabaseHelper.instance.getDailyTotalsForMonth(month);
    if (!mounted) return;
    setState(() => _dailyTotals = totals);
  }

  Future<void> _loadDay(DateTime day) async {
    final expenses = await DatabaseHelper.instance.getExpensesForDay(day);
    if (!mounted) return;
    setState(() => _dayExpenses = expenses);
  }

  double _totalFor(DateTime day) {
    final key = DateTime(day.year, day.month, day.day);
    return _dailyTotals[key] ?? 0;
  }

  Future<void> _deleteExpense(Expense expense) async {
    await DatabaseHelper.instance.deleteExpense(expense.id!);
    widget.onChanged();
    await _loadMonth(_focusedDay);
    await _loadDay(_selectedDay);
  }

  Future<void> _editExpense(Expense expense) async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => AddEditExpenseScreen(expense: expense)),
    );
    if (result == true) {
      widget.onChanged();
      await _loadMonth(_focusedDay);
      await _loadDay(_selectedDay);
    }
  }

  @override
  Widget build(BuildContext context) {
    final monthTotal = _dailyTotals.values.fold<double>(0, (a, b) => a + b);

    return Column(
      children: [
        TableCalendar(
          firstDay: DateTime(2020, 1, 1),
          lastDay: DateTime(2100, 12, 31),
          focusedDay: _focusedDay,
          selectedDayPredicate: (day) => isSameDay(day, _selectedDay),
          headerStyle: const HeaderStyle(formatButtonVisible: false),
          calendarFormat: CalendarFormat.month,
          onDaySelected: (selected, focused) {
            setState(() {
              _selectedDay = selected;
              _focusedDay = focused;
            });
            widget.onDaySelected(selected);
            _loadDay(selected);
          },
          onPageChanged: (focused) {
            _focusedDay = focused;
            _loadMonth(focused);
          },
          calendarBuilders: CalendarBuilders(
            defaultBuilder: (context, day, focusedDay) => _dayCell(day),
            outsideBuilder: (context, day, focusedDay) =>
                _dayCell(day, isOutside: true),
            todayBuilder: (context, day, focusedDay) =>
                _dayCell(day, isToday: true),
            selectedBuilder: (context, day, focusedDay) =>
                _dayCell(day, isSelected: true),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Month total: ${CurrencyUtil.format(monthTotal)}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: _dayExpenses.isEmpty
              ? Center(
                  child: Text(
                    'No expenses on this day',
                    style: TextStyle(color: Theme.of(context).hintColor),
                  ),
                )
              : ListView.builder(
                  itemCount: _dayExpenses.length,
                  itemBuilder: (context, index) {
                    final e = _dayExpenses[index];
                    return Dismissible(
                      key: ValueKey(e.id),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        color: Colors.red,
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 20),
                        child: const Icon(Icons.delete, color: Colors.white),
                      ),
                      onDismissed: (_) => _deleteExpense(e),
                      child: ListTile(
                        title: Text(e.title),
                        subtitle: Text(e.category),
                        trailing: Text(CurrencyUtil.format(e.amount)),
                        onTap: () => _editExpense(e),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _dayCell(DateTime day, {
    bool isToday = false,
    bool isSelected = false,
    bool isOutside = false,
  }) {
    final total = _totalFor(day);
    final scheme = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: isSelected
            ? scheme.primary
            : isToday
                ? scheme.primaryContainer
                : null,
        borderRadius: BorderRadius.circular(8),
      ),
      alignment: Alignment.center,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            '${day.day}',
            style: TextStyle(
              color: isSelected
                  ? scheme.onPrimary
                  : isOutside
                      ? Theme.of(context).hintColor
                      : null,
              fontWeight: (isToday || isSelected) ? FontWeight.bold : null,
            ),
          ),
          if (total > 0)
            Text(
              total >= 1000
                  ? '${(total / 1000).toStringAsFixed(1)}k'
                  : total.toStringAsFixed(0),
              style: TextStyle(
                fontSize: 9,
                color: isSelected ? scheme.onPrimary : scheme.primary,
              ),
            ),
        ],
      ),
    );
  }
}
