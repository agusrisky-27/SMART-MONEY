import 'package:flutter_test/flutter_test.dart';
import 'package:smart_money/utils/financial_calculator.dart';

void main() {
  const bulan = {
    'single': (3, 6),
    'married': (6, 9),
    'married_with_children': (9, 12),
  };

  bulan.forEach((status, harapan) {
    test('Teks dana darurat $status sama dengan hitungannya', () {
      final (minimal, ideal) = harapan;
      final hasil = FinancialCalculator.calculateEmergencyFund(monthlyExpense: 1000000, maritalStatus: status);

      expect(hasil['minTarget'], minimal * 1000000);
      expect(hasil['idealTarget'], ideal * 1000000);
      expect(hasil['recommendation'], contains('minimal $minimal bulan'));
      expect(hasil['recommendation'], contains('ideal $ideal bulan'));
    });
  });
}
