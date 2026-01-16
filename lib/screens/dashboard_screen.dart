import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import '../services/firestore_service.dart';
import '../models/sale.dart';
import '../models/expense.dart';
import 'add_sale_screen.dart';
import 'add_expense_screen.dart';

/// Dashboard Screen - Main screen after login
/// Shows total sales, expenses, and net profit
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final FirestoreService firestoreService = FirestoreService();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
      ),
      body: StreamBuilder<List<Sale>>(
        // Listen to sales stream - automatically updates when data changes
        stream: firestoreService.getSalesStream(),
        builder: (context, salesSnapshot) {
          return StreamBuilder<List<Expense>>(
            // Listen to expenses stream - automatically updates when data changes
            stream: firestoreService.getExpensesStream(),
            builder: (context, expensesSnapshot) {
              // Calculate totals from sales
              double totalSales = 0;
              if (salesSnapshot.hasData) {
                totalSales = salesSnapshot.data!
                    .fold(0, (sum, sale) => sum + sale.totalAmount);
              }

              // Calculate totals from expenses
              double totalExpenses = 0;
              if (expensesSnapshot.hasData) {
                totalExpenses = expensesSnapshot.data!
                    .fold(0, (sum, expense) => sum + expense.amount);
              }

              // Calculate net profit
              // Profit = Total Sales - Total Expenses
              double netProfit = totalSales - totalExpenses;

              return SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Summary Cards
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

                    // Trend Chart
                    if (salesSnapshot.hasData && salesSnapshot.data!.isNotEmpty)
                      _buildTrendChart(context, salesSnapshot.data!, expensesSnapshot.data ?? []),
                    const SizedBox(height: 32),

                    // Quick Actions
                    Text(
                      'Quick Actions',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: _buildActionButton(
                            context,
                            title: 'Add Sale',
                            icon: Icons.add_shopping_cart,
                            color: Colors.green,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const AddSaleScreen(),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _buildActionButton(
                            context,
                            title: 'Add Expense',
                            icon: Icons.add_card,
                            color: Colors.red,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const AddExpenseScreen(),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),

                    // Recent Activity Section
                    Text(
                      'Recent Activity',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 16),

                    // Recent Sales
                    if (salesSnapshot.hasData && salesSnapshot.data!.isNotEmpty)
                      _buildRecentSales(context, salesSnapshot.data!),
                    if (salesSnapshot.hasData && salesSnapshot.data!.isEmpty)
                      _buildEmptyState(context, 'No sales recorded yet'),

                    const SizedBox(height: 16),

                    // Recent Expenses
                    if (expensesSnapshot.hasData &&
                        expensesSnapshot.data!.isNotEmpty)
                      _buildRecentExpenses(context, expensesSnapshot.data!),
                    if (expensesSnapshot.hasData &&
                        expensesSnapshot.data!.isEmpty)
                      _buildEmptyState(context, 'No expenses recorded yet'),
                  ],
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          // Show dialog to choose between Add Sale or Add Expense
          showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('Add New'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ListTile(
                    leading: const Icon(Icons.add_shopping_cart, color: Colors.green),
                    title: const Text('Add Sale'),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const AddSaleScreen(),
                        ),
                      );
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.add_card, color: Colors.red),
                    title: const Text('Add Expense'),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const AddExpenseScreen(),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('Add'),
      ),
    );
  }

  /// Build a summary card showing title, amount, and icon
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
            // Icon
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 32),
            ),
            const SizedBox(width: 16),
            // Title and Amount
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

  /// Build an action button for quick actions
  Widget _buildActionButton(
    BuildContext context, {
    required String title,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(
              title,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Build recent sales list
  Widget _buildRecentSales(BuildContext context, List<Sale> sales) {
    // Show only the first 5 sales
    final recentSales = sales.take(5).toList();
    
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              'Recent Sales',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
          ),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: recentSales.length,
            itemBuilder: (context, index) {
              final sale = recentSales[index];
              return ListTile(
                leading: const Icon(Icons.shopping_cart, color: Colors.green),
                title: Text(sale.itemName),
                subtitle: Text(
                  '${sale.quantity} × \$${sale.price.toStringAsFixed(2)}',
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
        ],
      ),
    );
  }

  /// Build recent expenses list
  Widget _buildRecentExpenses(BuildContext context, List<Expense> expenses) {
    // Show only the first 5 expenses
    final recentExpenses = expenses.take(5).toList();
    
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              'Recent Expenses',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
          ),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: recentExpenses.length,
            itemBuilder: (context, index) {
              final expense = recentExpenses[index];
              return ListTile(
                leading: const Icon(Icons.payments, color: Colors.red),
                title: Text(expense.expenseName),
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
        ],
      ),
    );
  }

  /// Build empty state message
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

  /// Build trend line chart showing sales and expenses over time
  Widget _buildTrendChart(BuildContext context, List<Sale> sales, List<Expense> expenses) {
    // Group data by date (last 7 days)
    final now = DateTime.now();
    final Map<String, double> salesByDate = {};
    final Map<String, double> expensesByDate = {};

    for (var sale in sales) {
      final daysDiff = now.difference(sale.date).inDays;
      if (daysDiff <= 7) {
        final dateKey = DateFormat('MMM dd').format(sale.date);
        salesByDate[dateKey] = (salesByDate[dateKey] ?? 0) + sale.totalAmount;
      }
    }

    for (var expense in expenses) {
      final daysDiff = now.difference(expense.date).inDays;
      if (daysDiff <= 7) {
        final dateKey = DateFormat('MMM dd').format(expense.date);
        expensesByDate[dateKey] = (expensesByDate[dateKey] ?? 0) + expense.amount;
      }
    }

    // Get all dates from last 7 days
    final List<String> dates = [];
    for (int i = 6; i >= 0; i--) {
      final date = now.subtract(Duration(days: i));
      dates.add(DateFormat('MMM dd').format(date));
    }

    // Prepare data points
    final salesSpots = dates.map((date) {
      return FlSpot(dates.indexOf(date).toDouble(), salesByDate[date] ?? 0);
    }).toList();

    final expensesSpots = dates.map((date) {
      return FlSpot(dates.indexOf(date).toDouble(), expensesByDate[date] ?? 0);
    }).toList();

    final allValues = [
      ...salesSpots.map((s) => s.y),
      ...expensesSpots.map((s) => s.y),
    ];
    final maxValue = allValues.isEmpty ? 100.0 : allValues.reduce((a, b) => a > b ? a : b);
    final maxY = maxValue > 0 ? maxValue * 1.2 : 100.0;

    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '7-Day Trend',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: LineChart(
                LineChartData(
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    horizontalInterval: maxY / 5,
                    getDrawingHorizontalLine: (value) {
                      return FlLine(
                        color: Colors.grey[200]!,
                        strokeWidth: 1,
                      );
                    },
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
                          if (value.toInt() >= 0 && value.toInt() < dates.length) {
                            return Padding(
                              padding: const EdgeInsets.only(top: 8.0),
                              child: Text(
                                dates[value.toInt()],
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
                  minX: 0,
                  maxX: 6,
                  minY: 0,
                  maxY: maxY,
                  lineBarsData: [
                    LineChartBarData(
                      spots: salesSpots,
                      isCurved: true,
                      color: Colors.green,
                      barWidth: 3,
                      dotData: const FlDotData(show: true),
                      belowBarData: BarAreaData(show: false),
                    ),
                    LineChartBarData(
                      spots: expensesSpots,
                      isCurved: true,
                      color: Colors.red,
                      barWidth: 3,
                      dotData: const FlDotData(show: true),
                      belowBarData: BarAreaData(show: false),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Legend
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildLegendItem('Sales', Colors.green),
                const SizedBox(width: 24),
                _buildLegendItem('Expenses', Colors.red),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLegendItem(String label, Color color) {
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
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

