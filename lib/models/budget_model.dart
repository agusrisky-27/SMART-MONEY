class Budget {
  final int? id;
  final int categoryId;
  final double amountLimit;
  final int month;
  final int year;

  // Joined display helpers
  final String? categoryName;
  final String? categoryIcon;
  final int? categoryColor;
  final double spentAmount;

  Budget({
    this.id,
    required this.categoryId,
    required this.amountLimit,
    required this.month,
    required this.year,
    this.categoryName,
    this.categoryIcon,
    this.categoryColor,
    this.spentAmount = 0.0,
  });

  double get remainingAmount => amountLimit - spentAmount;
  double get percentage => amountLimit > 0 ? (spentAmount / amountLimit).clamp(0.0, 1.0) : 0.0;
  bool get isOverBudget => spentAmount > amountLimit;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'category_id': categoryId,
      'amount_limit': amountLimit,
      'month': month,
      'year': year,
    };
  }

  factory Budget.fromMap(Map<String, dynamic> map, {double spentAmount = 0.0}) {
    return Budget(
      id: map['id'],
      categoryId: map['category_id'],
      amountLimit: (map['amount_limit'] as num).toDouble(),
      month: map['month'],
      year: map['year'],
      categoryName: map['category_name'],
      categoryIcon: map['category_icon'],
      categoryColor: map['category_color'],
      spentAmount: spentAmount,
    );
  }

  Budget copyWith({
    int? id,
    int? categoryId,
    double? amountLimit,
    int? month,
    int? year,
    String? categoryName,
    String? categoryIcon,
    int? categoryColor,
    double? spentAmount,
  }) {
    return Budget(
      id: id ?? this.id,
      categoryId: categoryId ?? this.categoryId,
      amountLimit: amountLimit ?? this.amountLimit,
      month: month ?? this.month,
      year: year ?? this.year,
      categoryName: categoryName ?? this.categoryName,
      categoryIcon: categoryIcon ?? this.categoryIcon,
      categoryColor: categoryColor ?? this.categoryColor,
      spentAmount: spentAmount ?? this.spentAmount,
    );
  }
}
