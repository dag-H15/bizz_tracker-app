import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/sale.dart';
import '../models/expense.dart';
import '../services/firestore_service.dart';
import '../models/regular_expense.dart';

/// Reports Screen - Shows sales and expenses filtered by time period
/// Supports Day, Week, and Month views
class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  // Firestore service instance
  final FirestoreService _firestoreService = FirestoreService();
  
  // Selected time period: 'day', 'week', or 'month'
  String _selectedPeriod = 'day';
  
  // Selected date for filtering
  DateTime _selectedDate = DateTime.now();

  /// Get start and end dates based on selected period
  Map<String, DateTime> _getDateRange() {
    DateTime startDate;
    DateTime endDate = DateTime(_selectedDate.year, _selectedDate.month, _selectedDate.day, 23, 59, 59);

    switch (_selectedPeriod) {
      case 'day':
        // Start of the selected day
        startDate = DateTime(_selectedDate.year, _selectedDate.month, _selectedDate.day);
        break;
      case 'week':
        // Start of the week (Monday)
        int weekday = _selectedDate.weekday;
        startDate = _selectedDate.subtract(Duration(days: weekday - 1));
        startDate = DateTime(startDate.year, startDate.month, startDate.day);
        // End of the week (Sunday)
        endDate = startDate.add(const Duration(days: 6));
        endDate = DateTime(endDate.year, endDate.month, endDate.day, 23, 59, 59);
        break;
      case 'month':
        // Start of the selected month
        startDate = DateTime(_selectedDate.year, _selectedDate.month, 1);
        // End of the selected month
        endDate = DateTime(_selectedDate.year, _selectedDate.month + 1, 0, 23, 59, 59);
        break;
      default:
        startDate = DateTime(_selectedDate.year, _selectedDate.month, _selectedDate.day);
    }

    return {'start': startDate, 'end': endDate};
  }

  /// Select date for filtering
  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
      helpText: 'Select date',
    );
    
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  /// Format date range for display
  String _getDateRangeText() {
    final range = _getDateRange();
    final start = range['start']!;
    final end = range['end']!;

    switch (_selectedPeriod) {
      case 'day':
        return DateFormat('MMM dd, yyyy').format(start);
      case 'week':
        return '${DateFormat('MMM dd').format(start)} - ${DateFormat('MMM dd, yyyy').format(end)}';
      case 'month':
        return DateFormat('MMMM yyyy').format(start);
      default:
        return DateFormat('MMM dd, yyyy').format(start);
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateRange = _getDateRange();
    final startDate = dateRange['start']!;
    final endDate = dateRange['end']!;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Reports'),
      ),
      body: Column(
        children: [
          // Period selector and date picker
          Container(
            padding: const EdgeInsets.all(16),
            color: Theme.of(context).colorScheme.surface,
            child: Column(
              children: [
                // Period selector (Day, Week, Month)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildPeriodButton('day', 'Day'),
                    _buildPeriodButton('week', 'Week'),
                    _buildPeriodButton('month', 'Month'),
                  ],
                ),
                const SizedBox(height: 16),
                // Date picker
                InkWell(
                  onTap: () => _selectDate(context),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Theme.of(context).dividerColor),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.calendar_today),
                        const SizedBox(width: 8),
                        Text(
                          _getDateRangeText(),
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(width: 8),
                        const Icon(Icons.arrow_drop_down),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Reports content
          Expanded(
            child: StreamBuilder<List<Sale>>(
              stream: _firestoreService.getSalesByDateRange(startDate, endDate),
              builder: (context, salesSnapshot) {
                return StreamBuilder<List<Expense>>(
                  stream: _firestoreService.getExpensesByDateRange(startDate, endDate),
                  builder: (context, expensesSnapshot) {
                    return StreamBuilder<List<RegularExpense>>(
                      stream: _firestoreService.getRegularExpensesStream(),
                      builder: (context, regularExpensesSnapshot) {
                        // Calculate totals
                        double totalSales = 0;
                        if (salesSnapshot.hasData) {
                          totalSales = salesSnapshot.data!
                              .fold(0, (sum, sale) => sum + sale.totalAmount);
                        }

                        double totalExpenses = 0;
                        if (expensesSnapshot.hasData) {
                          totalExpenses = expensesSnapshot.data!
                              .fold(0, (sum, expense) => sum + expense.amount);
                        }

                        // Add regular expenses to total
                        if (regularExpensesSnapshot.hasData) {
                          final regularExpensesList = _firestoreService.getRegularExpensesForDateRange(
                            regularExpensesSnapshot.data!,
                            startDate,
                            endDate,
                          );
                          totalExpenses += regularExpensesList.fold(0.0, (sum, expense) => sum + expense.amount);
                        }

                        double netProfit = totalSales - totalExpenses;
                        final salesData = salesSnapshot.hasData ? salesSnapshot.data! : <Sale>[];
                        final expensesData = expensesSnapshot.hasData ? expensesSnapshot.data! : <Expense>[];

                    return SingleChildScrollView(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Summary cards
                          _buildSummaryCard(
                            context,
                            title: 'Total Sales',
                            amount: totalSales,
                            icon: Icons.shopping_cart,
                            color: Colors.green,
                          ),
                          const SizedBox(height: 16),
                          _buildSummaryCard(
                            context,
                            title: 'Total Expenses',
                            amount: totalExpenses,
                            icon: Icons.payments,
                            color: Colors.red,
                          ),
                          const SizedBox(height: 16),
                          _buildSummaryCard(
                            context,
                            title: 'Net Profit',
                            amount: netProfit,
                            icon: Icons.trending_up,
                            color: netProfit >= 0 ? Colors.blue : Colors.orange,
                          ),
                          const SizedBox(height: 32),

                          // Charts Section
                          if (totalSales > 0 || totalExpenses > 0) ...[
                            Text(
                              'Visualizations',
                              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                            const SizedBox(height: 16),
                            
                            // Pie Chart - Sales vs Expenses
                            _buildPieChart(context, totalSales, totalExpenses),
                            const SizedBox(height: 24),
                            
                            // Bar Chart - Daily breakdown
                            if (salesData.isNotEmpty || expensesData.isNotEmpty)
                              _buildBarChart(
                                context,
                                salesData,
                                expensesData,
                                startDate,
                                endDate,
                              ),
                            const SizedBox(height: 32),
                          ],

                          // Sales list
                          Text(
                            'Sales',
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                          const SizedBox(height: 16),
                          if (salesSnapshot.hasData && salesSnapshot.data!.isNotEmpty)
                            _buildSalesList(context, salesSnapshot.data!)
                          else
                            _buildEmptyState(context, 'No sales in this period'),

                          const SizedBox(height: 32),

                          // Expenses list
                          Text(
                            'Expenses',
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                          const SizedBox(height: 16),
                          if (expensesSnapshot.hasData && expensesSnapshot.data!.isNotEmpty)
                            _buildExpensesList(context, expensesSnapshot.data!)
                          else
                            _buildEmptyState(context, 'No expenses in this period'),
                        ],
                      ),
                    );
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  /// Build period selector button
  Widget _buildPeriodButton(String period, String label) {
    final isSelected = _selectedPeriod == period;
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: ElevatedButton(
          onPressed: () {
            setState(() {
              _selectedPeriod = period;
            });
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: isSelected 
                ? Theme.of(context).colorScheme.primary 
                : Theme.of(context).colorScheme.surfaceContainerHighest,
            foregroundColor: isSelected 
                ? Theme.of(context).colorScheme.onPrimary 
                : Theme.of(context).colorScheme.onSurface,
            padding: const EdgeInsets.symmetric(vertical: 12),
          ),
          child: Text(label),
        ),
      ),
    );
  }

  /// Build summary card
  Widget _buildSummaryCard(
    BuildContext context, {
    required String title,
    required double amount,
    required IconData icon,
    required Color color,
  }) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 32),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.grey[600],
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '\$${amount.toStringAsFixed(2)}',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: color,
                        ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Build sales list
  Widget _buildSalesList(BuildContext context, List<Sale> sales) {
    return Card(
      child: ListView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: sales.length,
        itemBuilder: (context, index) {
          final sale = sales[index];
          return ListTile(
            leading: const Icon(Icons.shopping_cart, color: Colors.green),
            title: Text(sale.itemName),
            subtitle: Text(
              '${sale.quantity} × \$${sale.price.toStringAsFixed(2)} • ${DateFormat('MMM dd, yyyy').format(sale.date)}',
            ),
            trailing: Text(
              '\$${sale.totalAmount.toStringAsFixed(2)}',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
            ),
          );
        },
      ),
    );
  }

  /// Build expenses list
  Widget _buildExpensesList(BuildContext context, List<Expense> expenses) {
    return Card(
      child: ListView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: expenses.length,
        itemBuilder: (context, index) {
          final expense = expenses[index];
          return ListTile(
            leading: const Icon(Icons.payments, color: Colors.red),
            title: Text(expense.expenseName),
            subtitle: Text(
              DateFormat('MMM dd, yyyy').format(expense.date),
            ),
            trailing: Text(
              '\$${expense.amount.toStringAsFixed(2)}',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.red,
              ),
            ),
          );
        },
      ),
    );
  }

  /// Build empty state
  Widget _buildEmptyState(BuildContext context, String message) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Center(
          child: Text(
            message,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Colors.grey[600],
                ),
          ),
        ),
      ),
    );
  }

  /// Build pie chart showing sales vs expenses distribution
  Widget _buildPieChart(BuildContext context, double totalSales, double totalExpenses) {
    if (totalSales == 0 && totalExpenses == 0) {
      return const SizedBox.shrink();
    }

    final total = totalSales + totalExpenses;
    final salesPercentage = totalSales / total * 100;
    final expensesPercentage = totalExpenses / total * 100;

    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text(
              'Sales vs Expenses',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: PieChart(
                PieChartData(
                  sectionsSpace: 2,
                  centerSpaceRadius: 40,
                  sections: [
                    if (totalSales > 0)
                      PieChartSectionData(
                        value: totalSales,
                        title: '${salesPercentage.toStringAsFixed(1)}%',
                        color: Colors.green,
                        radius: 60,
                        titleStyle: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    if (totalExpenses > 0)
                      PieChartSectionData(
                        value: totalExpenses,
                        title: '${expensesPercentage.toStringAsFixed(1)}%',
                        color: Colors.red,
                        radius: 60,
                        titleStyle: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Legend
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildLegendItem('Sales', Colors.green, totalSales),
                _buildLegendItem('Expenses', Colors.red, totalExpenses),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Build legend item for charts
  Widget _buildLegendItem(String label, Color color, double value) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
            Text(
              '\$${value.toStringAsFixed(2)}',
              style: TextStyle(
                fontSize: 11,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// Build bar chart showing breakdown by time period
  Widget _buildBarChart(
    BuildContext context,
    List<Sale> sales,
    List<Expense> expenses,
    DateTime startDate,
    DateTime endDate,
  ) {
    Map<String, double> salesByPeriod = {};
    Map<String, double> expensesByPeriod = {};
    List<String> displayPeriods = [];

    if (_selectedPeriod == 'day') {
      // Daily report - group by days
      for (var sale in sales) {
        final dateKey = DateFormat('MMM dd').format(sale.date);
        salesByPeriod[dateKey] = (salesByPeriod[dateKey] ?? 0) + sale.totalAmount;
      }

      for (var expense in expenses) {
        final dateKey = DateFormat('MMM dd').format(expense.date);
        expensesByPeriod[dateKey] = (expensesByPeriod[dateKey] ?? 0) + expense.amount;
      }

      displayPeriods = {...salesByPeriod.keys, ...expensesByPeriod.keys}.toList()..sort();
    } else if (_selectedPeriod == 'week') {
      // Weekly report - group by weeks
      final Map<DateTime, String> weekMap = {};
      
      for (var sale in sales) {
        final weekStart = _getWeekStart(sale.date);
        final weekKey = DateFormat('MMM dd').format(weekStart);
        if (!weekMap.containsKey(weekStart)) {
          weekMap[weekStart] = weekKey;
        }
        salesByPeriod[weekKey] = (salesByPeriod[weekKey] ?? 0) + sale.totalAmount;
      }

      for (var expense in expenses) {
        final weekStart = _getWeekStart(expense.date);
        final weekKey = DateFormat('MMM dd').format(weekStart);
        if (!weekMap.containsKey(weekStart)) {
          weekMap[weekStart] = weekKey;
        }
        expensesByPeriod[weekKey] = (expensesByPeriod[weekKey] ?? 0) + expense.amount;
      }

      // Get unique weeks and sort by date
      final sortedWeeks = weekMap.keys.toList()..sort();
      displayPeriods = sortedWeeks.map((date) => weekMap[date]!).toList();
    } else if (_selectedPeriod == 'month') {
      // Monthly report - group by months
      for (var sale in sales) {
        final monthKey = DateFormat('MMM yyyy').format(sale.date);
        salesByPeriod[monthKey] = (salesByPeriod[monthKey] ?? 0) + sale.totalAmount;
      }

      for (var expense in expenses) {
        final monthKey = DateFormat('MMM yyyy').format(expense.date);
        expensesByPeriod[monthKey] = (expensesByPeriod[monthKey] ?? 0) + expense.amount;
      }

      // Get unique months and sort
      final allMonths = {...salesByPeriod.keys, ...expensesByPeriod.keys}.toList();
      allMonths.sort((a, b) {
        final dateA = DateFormat('MMM yyyy').parse(a);
        final dateB = DateFormat('MMM yyyy').parse(b);
        return dateA.compareTo(dateB);
      });
      displayPeriods = allMonths;
    }

    if (displayPeriods.isEmpty) {
      return const SizedBox.shrink();
    }

    // Limit display periods for better readability
    final displayDates = displayPeriods.length > 7 
        ? displayPeriods.sublist(displayPeriods.length - 7)
        : displayPeriods;

    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text(
              _selectedPeriod == 'day' 
                  ? 'Daily Breakdown'
                  : _selectedPeriod == 'week'
                      ? 'Weekly Breakdown'
                      : 'Monthly Breakdown',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 250,
              child: Builder(
                builder: (context) {
                  final allValues = [
                    ...displayDates.map((d) => salesByPeriod[d] ?? 0),
                    ...displayDates.map((d) => expensesByPeriod[d] ?? 0),
                  ];
                  final maxValue = allValues.isEmpty 
                      ? 100.0 
                      : allValues.reduce((a, b) => a > b ? a : b);
                  final maxY = maxValue > 0 ? maxValue * 1.2 : 100.0;
                  final gridInterval = maxValue > 0 ? maxValue / 5 : 20.0;

                  return BarChart(
                    BarChartData(
                      alignment: BarChartAlignment.spaceAround,
                      maxY: maxY,
                      barTouchData: BarTouchData(
                        enabled: true,
                        touchTooltipData: BarTouchTooltipData(
                          getTooltipColor: (group) => Colors.grey[800]!,
                          tooltipRoundedRadius: 8,
                        ),
                      ),
                      titlesData: FlTitlesData(
                        show: true,
                        rightTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        topTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (value, meta) {
                              if (value.toInt() >= 0 && 
                                  value.toInt() < displayDates.length) {
                                final periodLabel = displayDates[value.toInt()];
                                // Truncate long labels for better display
                                final displayLabel = periodLabel.length > 10
                                    ? periodLabel.substring(0, 10)
                                    : periodLabel;
                                return Padding(
                                  padding: const EdgeInsets.only(top: 8.0),
                                  child: Text(
                                    displayLabel,
                                    style: const TextStyle(
                                      color: Colors.grey,
                                      fontSize: 10,
                                    ),
                                  ),
                                );
                              }
                              return const Text('');
                            },
                            reservedSize: 40,
                          ),
                        ),
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 40,
                            getTitlesWidget: (value, meta) {
                              return Text(
                                '\$${value.toInt()}',
                                style: const TextStyle(
                                  color: Colors.grey,
                                  fontSize: 10,
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      borderData: FlBorderData(
                        show: true,
                        border: Border(
                          bottom: BorderSide(color: Colors.grey[300]!),
                          left: BorderSide(color: Colors.grey[300]!),
                        ),
                      ),
                      gridData: FlGridData(
                        show: true,
                        drawVerticalLine: false,
                        horizontalInterval: gridInterval,
                        getDrawingHorizontalLine: (value) {
                          return FlLine(
                            color: Colors.grey[200]!,
                            strokeWidth: 1,
                          );
                        },
                      ),
                      barGroups: List.generate(
                        displayDates.length,
                        (index) {
                          final periodKey = displayDates[index];
                          final salesValue = salesByPeriod[periodKey] ?? 0;
                          final expensesValue = expensesByPeriod[periodKey] ?? 0;

                          return BarChartGroupData(
                            x: index,
                            groupVertically: false,
                            barRods: [
                              BarChartRodData(
                                toY: salesValue,
                                color: Colors.green,
                                width: 14,
                                borderRadius: const BorderRadius.only(
                                  topLeft: Radius.circular(4),
                                  topRight: Radius.circular(4),
                                ),
                              ),
                              BarChartRodData(
                                toY: expensesValue,
                                color: Colors.red,
                                width: 14,
                                borderRadius: const BorderRadius.only(
                                  topLeft: Radius.circular(4),
                                  topRight: Radius.circular(4),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
            // Legend
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildLegendItem('Sales', Colors.green, 0),
                const SizedBox(width: 24),
                _buildLegendItem('Expenses', Colors.red, 0),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Get the start of the week (Monday) for a given date
  DateTime _getWeekStart(DateTime date) {
    int weekday = date.weekday;
    return date.subtract(Duration(days: weekday - 1));
  }
}

