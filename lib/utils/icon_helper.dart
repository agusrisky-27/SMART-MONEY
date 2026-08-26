import 'package:flutter/material.dart';

class IconHelper {
  static final Map<String, IconData> _icons = {
    // Categories - Expense
    'restaurant': Icons.restaurant,
    'fastfood': Icons.fastfood,
    'local_cafe': Icons.local_cafe,
    'directions_car': Icons.directions_car,
    'two_wheeler': Icons.two_wheeler,
    'local_gas_station': Icons.local_gas_station,
    'shopping_bag': Icons.shopping_bag,
    'shopping_cart': Icons.shopping_cart,
    'receipt_long': Icons.receipt_long,
    'bolt': Icons.bolt,
    'water_drop': Icons.water_drop,
    'wifi': Icons.wifi,
    'movie': Icons.movie,
    'sports_esports': Icons.sports_esports,
    'medical_services': Icons.medical_services,
    'local_hospital': Icons.local_hospital,
    'school': Icons.school,
    'fitness_center': Icons.fitness_center,
    'card_giftcard': Icons.card_giftcard,
    'home': Icons.home,
    'flight': Icons.flight,
    'pets': Icons.pets,
    'build': Icons.build,
    
    // Categories - Income
    'payments': Icons.payments,
    'work': Icons.work,
    'trending_up': Icons.trending_up,
    'account_balance': Icons.account_balance,
    'redeem': Icons.redeem,
    'monetization_on': Icons.monetization_on,
    'savings': Icons.savings,
    'card_travel': Icons.card_travel,

    // Wallets
    'account_balance_wallet': Icons.account_balance_wallet,
    'wallet': Icons.wallet,
    'credit_card': Icons.credit_card,
    'phone_android': Icons.phone_android,
    'attach_money': Icons.attach_money,
    'currency_exchange': Icons.currency_exchange,
    'category': Icons.category,
    'star': Icons.star,
    'laptop': Icons.laptop,
  };

  static IconData getIcon(String iconName) {
    return _icons[iconName] ?? Icons.category;
  }

  static List<String> getAllIconNames() {
    return _icons.keys.toList();
  }

  static List<int> getPaletteColors() {
    return const [
      0xFF7C5FC9, // Primary Purple
      0xFF5D4FE8, // Deep Indigo
      0xFF00897B, // Teal
      0xFF1976D2, // Blue
      0xFFE53935, // Red
      0xFFFB8C00, // Orange
      0xFF43A047, // Green
      0xFF8E24AA, // Magenta
      0xFF00ACC1, // Cyan
      0xFFD81B60, // Pink
      0xFF546E7A, // Blue Grey
      0xFF6D4C41, // Brown
    ];
  }
}
