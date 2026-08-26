class TransactionModel {
  final int? id;
  final int walletId;
  final int? toWalletId;
  final int? categoryId;
  final String type; // 'expense', 'income', 'transfer'
  final double amount;
  final DateTime date;
  final String? note;
  final String? photoPath;
  final double? latitude;
  final double? longitude;
  final String? locationName;

  // Joined/Display helpers
  final String? walletName;
  final String? toWalletName;
  final String? categoryName;
  final String? categoryIcon;
  final int? categoryColor;

  TransactionModel({
    this.id,
    required this.walletId,
    this.toWalletId,
    this.categoryId,
    required this.type,
    required this.amount,
    required this.date,
    this.note,
    this.photoPath,
    this.latitude,
    this.longitude,
    this.locationName,
    this.walletName,
    this.toWalletName,
    this.categoryName,
    this.categoryIcon,
    this.categoryColor,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'wallet_id': walletId,
      'to_wallet_id': toWalletId,
      'category_id': categoryId,
      'type': type,
      'amount': amount,
      'date': date.toIso8601String(),
      'note': note,
      'photo_path': photoPath,
      'latitude': latitude,
      'longitude': longitude,
      'location_name': locationName,
    };
  }

  factory TransactionModel.fromMap(Map<String, dynamic> map) {
    return TransactionModel(
      id: map['id'],
      walletId: map['wallet_id'],
      toWalletId: map['to_wallet_id'],
      categoryId: map['category_id'],
      type: map['type'],
      amount: (map['amount'] as num).toDouble(),
      date: DateTime.parse(map['date']),
      note: map['note'],
      photoPath: map['photo_path'],
      latitude: map['latitude'] != null ? (map['latitude'] as num).toDouble() : null,
      longitude: map['longitude'] != null ? (map['longitude'] as num).toDouble() : null,
      locationName: map['location_name'],
      walletName: map['wallet_name'],
      toWalletName: map['to_wallet_name'],
      categoryName: map['category_name'],
      categoryIcon: map['category_icon'],
      categoryColor: map['category_color'],
    );
  }

  TransactionModel copyWith({
    int? id,
    int? walletId,
    int? toWalletId,
    int? categoryId,
    String? type,
    double? amount,
    DateTime? date,
    String? note,
    String? photoPath,
    double? latitude,
    double? longitude,
    String? locationName,
    String? walletName,
    String? toWalletName,
    String? categoryName,
    String? categoryIcon,
    int? categoryColor,
  }) {
    return TransactionModel(
      id: id ?? this.id,
      walletId: walletId ?? this.walletId,
      toWalletId: toWalletId ?? this.toWalletId,
      categoryId: categoryId ?? this.categoryId,
      type: type ?? this.type,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      note: note ?? this.note,
      photoPath: photoPath ?? this.photoPath,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      locationName: locationName ?? this.locationName,
      walletName: walletName ?? this.walletName,
      toWalletName: toWalletName ?? this.toWalletName,
      categoryName: categoryName ?? this.categoryName,
      categoryIcon: categoryIcon ?? this.categoryIcon,
      categoryColor: categoryColor ?? this.categoryColor,
    );
  }
}
