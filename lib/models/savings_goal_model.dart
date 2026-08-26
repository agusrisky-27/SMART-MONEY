class SavingsGoal {
  final int? id;
  final String title;
  final double targetAmount;
  final double currentAmount;
  final DateTime? deadline;
  final String iconName;
  final int colorValue;
  final bool isCompleted;

  SavingsGoal({
    this.id,
    required this.title,
    required this.targetAmount,
    this.currentAmount = 0.0,
    this.deadline,
    this.iconName = 'savings',
    this.colorValue = 0xFF7C5FC9,
    this.isCompleted = false,
  });

  double get remainingAmount => (targetAmount - currentAmount).clamp(0.0, double.infinity);
  double get percentage => targetAmount > 0 ? (currentAmount / targetAmount).clamp(0.0, 1.0) : 0.0;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'target_amount': targetAmount,
      'current_amount': currentAmount,
      'deadline': deadline?.toIso8601String(),
      'icon_name': iconName,
      'color_value': colorValue,
      'is_completed': (isCompleted || currentAmount >= targetAmount) ? 1 : 0,
    };
  }

  factory SavingsGoal.fromMap(Map<String, dynamic> map) {
    return SavingsGoal(
      id: map['id'],
      title: map['title'],
      targetAmount: (map['target_amount'] as num).toDouble(),
      currentAmount: (map['current_amount'] as num?)?.toDouble() ?? 0.0,
      deadline: map['deadline'] != null ? DateTime.parse(map['deadline']) : null,
      iconName: map['icon_name'] ?? 'savings',
      colorValue: map['color_value'] ?? 0xFF7C5FC9,
      isCompleted: (map['is_completed'] ?? 0) == 1,
    );
  }

  SavingsGoal copyWith({
    int? id,
    String? title,
    double? targetAmount,
    double? currentAmount,
    DateTime? deadline,
    String? iconName,
    int? colorValue,
    bool? isCompleted,
  }) {
    return SavingsGoal(
      id: id ?? this.id,
      title: title ?? this.title,
      targetAmount: targetAmount ?? this.targetAmount,
      currentAmount: currentAmount ?? this.currentAmount,
      deadline: deadline ?? this.deadline,
      iconName: iconName ?? this.iconName,
      colorValue: colorValue ?? this.colorValue,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}
