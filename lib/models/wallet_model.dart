class Wallet {
  final int? id;
  final String name;
  final String type; // 'cash', 'bank', 'ewallet'
  final double balance;
  final int colorValue;
  final String iconName;
  final String? accountNumber;

  Wallet({
    this.id,
    required this.name,
    required this.type,
    required this.balance,
    required this.colorValue,
    required this.iconName,
    this.accountNumber,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'type': type,
      'balance': balance,
      'color_value': colorValue,
      'icon_name': iconName,
      'account_number': accountNumber,
    };
  }

  factory Wallet.fromMap(Map<String, dynamic> map) {
    return Wallet(
      id: map['id'],
      name: map['name'],
      type: map['type'],
      balance: (map['balance'] as num).toDouble(),
      colorValue: map['color_value'] ?? 0xFF7C5FC9,
      iconName: map['icon_name'] ?? 'account_balance_wallet',
      accountNumber: map['account_number'],
    );
  }

  Wallet copyWith({
    int? id,
    String? name,
    String? type,
    double? balance,
    int? colorValue,
    String? iconName,
    String? accountNumber,
  }) {
    return Wallet(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      balance: balance ?? this.balance,
      colorValue: colorValue ?? this.colorValue,
      iconName: iconName ?? this.iconName,
      accountNumber: accountNumber ?? this.accountNumber,
    );
  }
}
