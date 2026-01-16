/// Model for an additional expense item in profit calculation
class AdditionalExpenseItem {
  String category;
  double amount;
  String? id; // For tracking in UI

  AdditionalExpenseItem({
    required this.category,
    required this.amount,
    this.id,
  });

  Map<String, dynamic> toMap() {
    return {
      'category': category,
      'amount': amount,
    };
  }

  factory AdditionalExpenseItem.fromMap(Map<String, dynamic> map) {
    return AdditionalExpenseItem(
      category: map['category'] ?? '',
      amount: (map['amount'] ?? 0).toDouble(),
    );
  }
}
