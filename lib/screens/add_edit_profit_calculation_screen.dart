import 'package:flutter/material.dart';
import '../models/profit_calculation.dart';
import '../models/additional_expense_item.dart';
import '../services/firestore_service.dart';

/// Add/Edit Profit Calculation Screen - Bulk-based profit calculator with multiple expenses
class AddEditProfitCalculationScreen extends StatefulWidget {
  final ProfitCalculation? calculation;

  const AddEditProfitCalculationScreen({super.key, this.calculation});

  @override
  State<AddEditProfitCalculationScreen> createState() => _AddEditProfitCalculationScreenState();
}

class _AddEditProfitCalculationScreenState extends State<AddEditProfitCalculationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _itemNameController = TextEditingController();
  final _bulkQuantityController = TextEditingController();
  final _purchaseCostController = TextEditingController();
  final _profitPercentageController = TextEditingController();
  final FirestoreService _firestoreService = FirestoreService();
  
  List<AdditionalExpenseItem> _additionalExpenses = [];
  final List<TextEditingController> _expenseAmountControllers = [];
  final List<String> _expenseCategories = [];
  
  DateTime _selectedDate = DateTime.now();
  bool _isLoading = false;
  int _expenseIdCounter = 0;

  final List<String> _categories = [
    'Transport',
    'Labor',
    'Utilities',
    'Supplies',
    'Rent',
    'Other',
  ];

  @override
  void initState() {
    super.initState();
    if (widget.calculation != null) {
      _itemNameController.text = widget.calculation!.itemName;
      _bulkQuantityController.text = widget.calculation!.bulkQuantity.toString();
      _purchaseCostController.text = widget.calculation!.purchaseCost.toString();
      _profitPercentageController.text = widget.calculation!.profitPercentage.toString();
      _selectedDate = widget.calculation!.date;
      
      // Load additional expenses from calculation
      if (widget.calculation!.additionalExpenseItems != null &&
          widget.calculation!.additionalExpenseItems!.isNotEmpty) {
        for (var item in widget.calculation!.additionalExpenseItems!) {
          final expense = AdditionalExpenseItem.fromMap(item);
          _additionalExpenses.add(AdditionalExpenseItem(
            id: 'expense_${_expenseIdCounter++}',
            category: expense.category,
            amount: expense.amount,
          ));
          _expenseAmountControllers.add(TextEditingController(text: expense.amount.toString()));
          _expenseCategories.add(expense.category);
        }
      }
    }
  }

  @override
  void dispose() {
    _itemNameController.dispose();
    _bulkQuantityController.dispose();
    _purchaseCostController.dispose();
    _profitPercentageController.dispose();
    for (var controller in _expenseAmountControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  void _addExpenseRow() {
    setState(() {
      _additionalExpenses.add(AdditionalExpenseItem(
        id: 'expense_${_expenseIdCounter++}',
        category: 'Transport',
        amount: 0,
      ));
      _expenseAmountControllers.add(TextEditingController());
      _expenseCategories.add('Transport');
    });
  }

  void _removeExpenseRow(int index) {
    setState(() {
      _expenseAmountControllers[index].dispose();
      _expenseAmountControllers.removeAt(index);
      _expenseCategories.removeAt(index);
      _additionalExpenses.removeAt(index);
    });
  }

  double get _totalAdditionalExpenses {
    double total = 0;
    for (int i = 0; i < _expenseAmountControllers.length; i++) {
      final amount = double.tryParse(_expenseAmountControllers[i].text) ?? 0;
      total += amount;
    }
    return total;
  }

  ProfitCalculation? get _calculatedResult {
    try {
      final bulkQuantity = double.tryParse(_bulkQuantityController.text);
      final purchaseCost = double.tryParse(_purchaseCostController.text);
      final profitPercentage = double.tryParse(_profitPercentageController.text);

      if (bulkQuantity == null || purchaseCost == null || profitPercentage == null ||
          bulkQuantity <= 0 || purchaseCost <= 0 || profitPercentage < 0) {
        return null;
      }

      // Build additional expense items list
      final expenseItems = <Map<String, dynamic>>[];
      for (int i = 0; i < _expenseAmountControllers.length; i++) {
        final amount = double.tryParse(_expenseAmountControllers[i].text) ?? 0;
        if (amount > 0) {
          expenseItems.add({
            'category': _expenseCategories[i],
            'amount': amount,
          });
        }
      }

      return ProfitCalculation(
        id: widget.calculation?.id,
        itemName: _itemNameController.text.trim(),
        bulkQuantity: bulkQuantity,
        purchaseCost: purchaseCost,
        additionalExpenseItems: expenseItems.isNotEmpty ? expenseItems : null,
        profitPercentage: profitPercentage,
        date: _selectedDate,
      );
    } catch (e) {
      return null;
    }
  }

  Future<void> _saveCalculation() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final calc = _calculatedResult;
    if (calc == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter valid values'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      if (widget.calculation == null) {
        await _firestoreService.addProfitCalculation(calc);
      } else {
        await _firestoreService.updateProfitCalculation(calc);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(widget.calculation == null
                ? 'Calculation saved successfully!'
                : 'Calculation updated successfully!'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final calc = _calculatedResult;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.calculation == null ? 'Profit Calculator' : 'Edit Calculation'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Item Name field
              TextFormField(
                controller: _itemNameController,
                decoration: const InputDecoration(
                  labelText: 'Item Name *',
                  hintText: 'e.g., Coffee',
                  prefixIcon: Icon(Icons.inventory_2),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter item name';
                  }
                  return null;
                },
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 16),

              // Bulk Quantity field
              TextFormField(
                controller: _bulkQuantityController,
                keyboardType: TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Bulk Quantity *',
                  hintText: 'e.g., 100 (for 100 kg)',
                  prefixIcon: Icon(Icons.scale),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter bulk quantity';
                  }
                  final quantity = double.tryParse(value);
                  if (quantity == null || quantity <= 0) {
                    return 'Please enter a valid quantity';
                  }
                  return null;
                },
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 16),

              // Purchase Cost field
              TextFormField(
                controller: _purchaseCostController,
                keyboardType: TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Total Purchase Cost *',
                  hintText: 'e.g., 20000',
                  prefixIcon: Icon(Icons.attach_money),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter purchase cost';
                  }
                  final cost = double.tryParse(value);
                  if (cost == null || cost <= 0) {
                    return 'Please enter a valid cost';
                  }
                  return null;
                },
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 24),

              // Additional Expenses Section
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Additional Expenses',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  TextButton.icon(
                    onPressed: _addExpenseRow,
                    icon: const Icon(Icons.add),
                    label: const Text('Add Expense'),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Additional Expenses List
              if (_additionalExpenses.isEmpty)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey[300]!),
                  ),
                  child: Center(
                    child: Text(
                      'No additional expenses added. Tap "Add Expense" to add one.',
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                  ),
                )
              else
                ...List.generate(_additionalExpenses.length, (index) {
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          Expanded(
                            flex: 2,
                            child: DropdownButtonFormField<String>(
                              value: _expenseCategories[index],
                              decoration: const InputDecoration(
                                labelText: 'Category',
                                border: OutlineInputBorder(),
                                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              ),
                              items: _categories.map((category) {
                                return DropdownMenuItem(
                                  value: category,
                                  child: Text(category),
                                );
                              }).toList(),
                              onChanged: (value) {
                                if (value != null) {
                                  setState(() {
                                    _expenseCategories[index] = value;
                                  });
                                }
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            flex: 2,
                            child: TextFormField(
                              controller: _expenseAmountControllers[index],
                              keyboardType: TextInputType.numberWithOptions(decimal: true),
                              decoration: const InputDecoration(
                                labelText: 'Amount',
                                prefixIcon: Icon(Icons.attach_money, size: 20),
                                border: OutlineInputBorder(),
                                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              ),
                              validator: (value) {
                                if (value != null && value.isNotEmpty) {
                                  final amount = double.tryParse(value);
                                  if (amount == null || amount < 0) {
                                    return 'Invalid';
                                  }
                                }
                                return null;
                              },
                              onChanged: (_) => setState(() {}),
                            ),
                          ),
                          const SizedBox(width: 8),
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () => _removeExpenseRow(index),
                            tooltip: 'Remove',
                          ),
                        ],
                      ),
                    ),
                  );
                }),

              // Total Additional Expenses Display
              if (_additionalExpenses.isNotEmpty) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.blue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Total Additional Expenses:',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerRight,
                          child: Text(
                            '\$${_totalAdditionalExpenses.toStringAsFixed(2)}',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.blue[700],
                                ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],

              // Profit Percentage field
              TextFormField(
                controller: _profitPercentageController,
                keyboardType: TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Desired Profit Percentage *',
                  hintText: 'e.g., 25',
                  prefixIcon: Icon(Icons.percent),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter profit percentage';
                  }
                  final percentage = double.tryParse(value);
                  if (percentage == null || percentage < 0) {
                    return 'Please enter a valid percentage';
                  }
                  return null;
                },
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 24),

              // Calculation Result Display
              if (calc != null) ...[
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.green.withOpacity(0.3)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Calculation Result',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 16),
                      _buildResultRow('Total Cost', '\$${calc.totalCost.toStringAsFixed(2)}'),
                      const SizedBox(height: 8),
                      _buildResultRow('Cost per Unit', '\$${calc.costPerUnit.toStringAsFixed(2)}'),
                      const SizedBox(height: 8),
                      _buildResultRow('Profit per Unit', '\$${calc.profitPerUnit.toStringAsFixed(2)}'),
                      const Divider(height: 24),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.green.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Flexible(
                              child: Text(
                                'Recommended Selling Price per Unit:',
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            Flexible(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerRight,
                                child: Text(
                                  '\$${calc.recommendedSellingPrice.toStringAsFixed(2)}',
                                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                        fontWeight: FontWeight.bold,
                                        color: Colors.green[700],
                                      ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
              ],

              // Save button
              ElevatedButton(
                onPressed: _isLoading ? null : _saveCalculation,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: Colors.green,
                ),
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : Text(
                        widget.calculation == null ? 'Save Calculation' : 'Update Calculation',
                        style: const TextStyle(fontSize: 16),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResultRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Text(
            label,
            style: TextStyle(color: Colors.grey[700]),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerRight,
            child: Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
