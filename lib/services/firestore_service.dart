import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/sale.dart';
import '../models/expense.dart';
import '../models/inventory_item.dart';
import '../models/profit_calculation.dart';
import '../models/regular_expense.dart';

/// Service class for handling Firestore database operations
/// This class manages all database read/write operations
class FirestoreService {
  // Firestore instance - handles all database operations
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  // Firebase Auth instance - to get current user ID
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Get the current user's ID
  /// Throws an error if no user is logged in
  String get _userId {
    final user = _auth.currentUser;
    if (user == null) {
      throw Exception('User not logged in');
    }
    return user.uid;
  }

  /// Get reference to the user's sales collection
  /// Firestore structure: users/{userId}/sales/{saleId}
  CollectionReference get _salesCollection =>
      _firestore.collection('users').doc(_userId).collection('sales');

  /// Get reference to the user's expenses collection
  /// Firestore structure: users/{userId}/expenses/{expenseId}
  CollectionReference get _expensesCollection =>
      _firestore.collection('users').doc(_userId).collection('expenses');

  /// Get reference to the user's inventory collection
  /// Firestore structure: users/{userId}/inventory/{itemId}
  CollectionReference get _inventoryCollection =>
      _firestore.collection('users').doc(_userId).collection('inventory');

  /// Get reference to the user's profit calculations collection
  /// Firestore structure: users/{userId}/profitCalculations/{calcId}
  CollectionReference get _profitCalculationsCollection =>
      _firestore.collection('users').doc(_userId).collection('profitCalculations');

  /// Get reference to the user's regular expenses collection
  /// Firestore structure: users/{userId}/regularExpenses/{expenseId}
  CollectionReference get _regularExpensesCollection =>
      _firestore.collection('users').doc(_userId).collection('regularExpenses');

  // ========== SALES OPERATIONS ==========

  /// Add a new sale to Firestore
  /// Returns the document ID of the created sale
  Future<String> addSale(Sale sale) async {
    try {
      // Add sale to Firestore and get the document reference
      DocumentReference docRef = await _salesCollection.add(sale.toMap());
      return docRef.id;
    } catch (e) {
      throw Exception('Failed to add sale: ${e.toString()}');
    }
  }

  /// Get a stream of all sales for the current user
  /// Stream automatically updates when data changes in Firestore
  /// Ordered by date (newest first)
  Stream<List<Sale>> getSalesStream() {
    return _salesCollection
        .orderBy('date', descending: true)
        .snapshots()
        .map((snapshot) {
      // Convert Firestore documents to Sale objects
      return snapshot.docs
          .map((doc) => Sale.fromMap(doc.id, doc.data() as Map<String, dynamic>))
          .toList();
    });
  }

  /// Get sales filtered by date range
  /// Used for reports (day, week, month views)
  /// Note: We filter in memory after fetching all sales for simplicity
  Stream<List<Sale>> getSalesByDateRange(DateTime startDate, DateTime endDate) {
    return _salesCollection
        .orderBy('date', descending: true)
        .snapshots()
        .map((snapshot) {
      // Convert Firestore documents to Sale objects
      final allSales = snapshot.docs
          .map((doc) => Sale.fromMap(doc.id, doc.data() as Map<String, dynamic>))
          .toList();
      
      // Filter sales by date range
      return allSales.where((sale) {
        // Compare dates (ignoring time)
        final saleDate = DateTime(sale.date.year, sale.date.month, sale.date.day);
        final start = DateTime(startDate.year, startDate.month, startDate.day);
        final end = DateTime(endDate.year, endDate.month, endDate.day);
        
        // Check if sale date is within range (inclusive on both ends)
        return saleDate.isAtSameMomentAs(start) || 
               saleDate.isAtSameMomentAs(end) ||
               (saleDate.isAfter(start) && saleDate.isBefore(end));
      }).toList();
    });
  }

  /// Update a sale in Firestore
  Future<void> updateSale(Sale sale) async {
    try {
      if (sale.id == null) {
        throw Exception('Sale ID is required for update');
      }
      await _salesCollection.doc(sale.id).update(sale.toMap());
    } catch (e) {
      throw Exception('Failed to update sale: ${e.toString()}');
    }
  }

  /// Delete a sale from Firestore
  Future<void> deleteSale(String saleId) async {
    try {
      await _salesCollection.doc(saleId).delete();
    } catch (e) {
      throw Exception('Failed to delete sale: ${e.toString()}');
    }
  }

  // ========== EXPENSES OPERATIONS ==========

  /// Add a new expense to Firestore
  /// Returns the document ID of the created expense
  Future<String> addExpense(Expense expense) async {
    try {
      // Add expense to Firestore and get the document reference
      DocumentReference docRef = await _expensesCollection.add(expense.toMap());
      return docRef.id;
    } catch (e) {
      throw Exception('Failed to add expense: ${e.toString()}');
    }
  }

  /// Get a stream of all expenses for the current user
  /// Stream automatically updates when data changes in Firestore
  /// Ordered by date (newest first)
  Stream<List<Expense>> getExpensesStream() {
    return _expensesCollection
        .orderBy('date', descending: true)
        .snapshots()
        .map((snapshot) {
      // Convert Firestore documents to Expense objects
      return snapshot.docs
          .map((doc) => Expense.fromMap(doc.id, doc.data() as Map<String, dynamic>))
          .toList();
    });
  }

  /// Get expenses filtered by date range
  /// Used for reports (day, week, month views)
  /// Note: We filter in memory after fetching all expenses for simplicity
  Stream<List<Expense>> getExpensesByDateRange(DateTime startDate, DateTime endDate) {
    return _expensesCollection
        .orderBy('date', descending: true)
        .snapshots()
        .map((snapshot) {
      // Convert Firestore documents to Expense objects
      final allExpenses = snapshot.docs
          .map((doc) => Expense.fromMap(doc.id, doc.data() as Map<String, dynamic>))
          .toList();
      
      // Filter expenses by date range
      return allExpenses.where((expense) {
        // Compare dates (ignoring time)
        final expenseDate = DateTime(expense.date.year, expense.date.month, expense.date.day);
        final start = DateTime(startDate.year, startDate.month, startDate.day);
        final end = DateTime(endDate.year, endDate.month, endDate.day);
        
        // Check if expense date is within range (inclusive on both ends)
        return expenseDate.isAtSameMomentAs(start) || 
               expenseDate.isAtSameMomentAs(end) ||
               (expenseDate.isAfter(start) && expenseDate.isBefore(end));
      }).toList();
    });
  }

  /// Delete an expense from Firestore
  Future<void> deleteExpense(String expenseId) async {
    try {
      await _expensesCollection.doc(expenseId).delete();
    } catch (e) {
      throw Exception('Failed to delete expense: ${e.toString()}');
    }
  }

  /// Update an expense in Firestore
  Future<void> updateExpense(Expense expense) async {
    try {
      if (expense.id == null) {
        throw Exception('Expense ID is required for update');
      }
      await _expensesCollection.doc(expense.id).update(expense.toMap());
    } catch (e) {
      throw Exception('Failed to update expense: ${e.toString()}');
    }
  }

  // ========== INVENTORY OPERATIONS ==========

  /// Add a new inventory item to Firestore
  /// Returns the document ID of the created item
  Future<String> addInventoryItem(InventoryItem item) async {
    try {
      DocumentReference docRef = await _inventoryCollection.add(item.toMap());
      return docRef.id;
    } catch (e) {
      throw Exception('Failed to add inventory item: ${e.toString()}');
    }
  }

  /// Get a stream of all inventory items for the current user
  /// Stream automatically updates when data changes in Firestore
  /// Ordered by item name
  Stream<List<InventoryItem>> getInventoryStream() {
    return _inventoryCollection
        .orderBy('itemName')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => InventoryItem.fromMap(doc.id, doc.data() as Map<String, dynamic>))
          .toList();
    });
  }

  /// Update an inventory item in Firestore
  Future<void> updateInventoryItem(InventoryItem item) async {
    try {
      if (item.id == null) {
        throw Exception('Inventory item ID is required for update');
      }
      await _inventoryCollection.doc(item.id).update(item.toMap());
    } catch (e) {
      throw Exception('Failed to update inventory item: ${e.toString()}');
    }
  }

  /// Delete an inventory item from Firestore
  Future<void> deleteInventoryItem(String itemId) async {
    try {
      await _inventoryCollection.doc(itemId).delete();
    } catch (e) {
      throw Exception('Failed to delete inventory item: ${e.toString()}');
    }
  }

  /// Reduce inventory quantity when a sale is recorded
  /// Returns true if successful, false if insufficient stock
  Future<bool> reduceInventoryQuantity(String itemName, double quantity) async {
    try {
      // Find inventory item by name (case-insensitive)
      final snapshot = await _inventoryCollection
          .where('itemName', isEqualTo: itemName)
          .limit(1)
          .get();
      
      if (snapshot.docs.isEmpty) {
        // Item not found in inventory, allow sale anyway
        return true;
      }

      final doc = snapshot.docs.first;
      final currentItem = InventoryItem.fromMap(doc.id, doc.data() as Map<String, dynamic>);
      
      if (currentItem.quantity < quantity) {
        // Insufficient stock
        return false;
      }

      // Update quantity
      final newQuantity = currentItem.quantity - quantity;
      await _inventoryCollection.doc(doc.id).update({'quantity': newQuantity});
      
      return true;
    } catch (e) {
      throw Exception('Failed to reduce inventory: ${e.toString()}');
    }
  }

  // ========== PROFIT CALCULATION OPERATIONS ==========

  /// Add a new profit calculation to Firestore
  /// Returns the document ID of the created calculation
  Future<String> addProfitCalculation(ProfitCalculation calculation) async {
    try {
      DocumentReference docRef = await _profitCalculationsCollection.add(calculation.toMap());
      return docRef.id;
    } catch (e) {
      throw Exception('Failed to add profit calculation: ${e.toString()}');
    }
  }

  /// Get a stream of all profit calculations for the current user
  /// Stream automatically updates when data changes in Firestore
  /// Ordered by date (newest first)
  Stream<List<ProfitCalculation>> getProfitCalculationsStream() {
    return _profitCalculationsCollection
        .orderBy('date', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => ProfitCalculation.fromMap(doc.id, doc.data() as Map<String, dynamic>))
          .toList();
    });
  }

  /// Update a profit calculation in Firestore
  Future<void> updateProfitCalculation(ProfitCalculation calculation) async {
    try {
      if (calculation.id == null) {
        throw Exception('Profit calculation ID is required for update');
      }
      await _profitCalculationsCollection.doc(calculation.id).update(calculation.toMap());
    } catch (e) {
      throw Exception('Failed to update profit calculation: ${e.toString()}');
    }
  }

  /// Delete a profit calculation from Firestore
  Future<void> deleteProfitCalculation(String calculationId) async {
    try {
      await _profitCalculationsCollection.doc(calculationId).delete();
    } catch (e) {
      throw Exception('Failed to delete profit calculation: ${e.toString()}');
    }
  }

  // ========== REGULAR EXPENSES OPERATIONS ==========

  /// Add a new regular expense to Firestore
  /// Returns the document ID of the created expense
  Future<String> addRegularExpense(RegularExpense expense) async {
    try {
      DocumentReference docRef = await _regularExpensesCollection.add(expense.toMap());
      return docRef.id;
    } catch (e) {
      throw Exception('Failed to add regular expense: ${e.toString()}');
    }
  }

  /// Get a stream of all regular expenses for the current user
  /// Stream automatically updates when data changes in Firestore
  /// Ordered by start date (newest first)
  Stream<List<RegularExpense>> getRegularExpensesStream() {
    return _regularExpensesCollection
        .orderBy('startDate', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => RegularExpense.fromMap(doc.id, doc.data() as Map<String, dynamic>))
          .toList();
    });
  }

  /// Update a regular expense in Firestore
  Future<void> updateRegularExpense(RegularExpense expense) async {
    try {
      if (expense.id == null) {
        throw Exception('Regular expense ID is required for update');
      }
      await _regularExpensesCollection.doc(expense.id).update(expense.toMap());
    } catch (e) {
      throw Exception('Failed to update regular expense: ${e.toString()}');
    }
  }

  /// Delete a regular expense from Firestore
  Future<void> deleteRegularExpense(String expenseId) async {
    try {
      await _regularExpensesCollection.doc(expenseId).delete();
    } catch (e) {
      throw Exception('Failed to delete regular expense: ${e.toString()}');
    }
  }

  /// Get regular expenses that should be included in reports for a date range
  /// This calculates how many times each regular expense occurred in the range
  List<Expense> getRegularExpensesForDateRange(
    List<RegularExpense> regularExpenses,
    DateTime startDate,
    DateTime endDate,
  ) {
    final List<Expense> expenses = [];
    
    for (var regularExpense in regularExpenses) {
      if (regularExpense.startDate.isAfter(endDate)) {
        continue; // Expense hasn't started yet
      }

      final effectiveStartDate = regularExpense.startDate.isAfter(startDate)
          ? regularExpense.startDate
          : startDate;

      if (regularExpense.frequency == 'weekly') {
        // Calculate number of weeks in range
        int weeks = ((endDate.difference(effectiveStartDate).inDays) / 7).floor() + 1;
        for (int i = 0; i < weeks; i++) {
          final expenseDate = effectiveStartDate.add(Duration(days: i * 7));
          if (expenseDate.isBefore(endDate) || expenseDate.isAtSameMomentAs(endDate)) {
            expenses.add(Expense(
              expenseName: regularExpense.expenseName,
              amount: regularExpense.amount,
              category: 'Regular',
              date: expenseDate,
            ));
          }
        }
      } else if (regularExpense.frequency == 'monthly') {
        // Calculate number of months in range
        DateTime currentDate = DateTime(effectiveStartDate.year, effectiveStartDate.month, 1);
        while (currentDate.isBefore(endDate) || currentDate.isAtSameMomentAs(endDate)) {
          if (currentDate.isAfter(effectiveStartDate) || currentDate.isAtSameMomentAs(effectiveStartDate)) {
            expenses.add(Expense(
              expenseName: regularExpense.expenseName,
              amount: regularExpense.amount,
              category: 'Regular',
              date: currentDate,
            ));
          }
          // Move to next month
          currentDate = DateTime(currentDate.year, currentDate.month + 1, 1);
        }
      }
    }
    
    return expenses;
  }
}

