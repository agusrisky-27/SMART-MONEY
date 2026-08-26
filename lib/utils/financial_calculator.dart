import 'dart:math';

class FinancialCalculator {
  // 1. Dana Darurat Calculator
  static Map<String, dynamic> calculateEmergencyFund({
    required double monthlyExpense,
    required String maritalStatus, // 'single', 'married', 'married_with_children'
  }) {
    int multiplier = 3;
    if (maritalStatus == 'single') {
      multiplier = 6;
    } else if (maritalStatus == 'married') {
      multiplier = 9;
    } else if (maritalStatus == 'married_with_children') {
      multiplier = 12;
    }

    final minTarget = monthlyExpense * (multiplier == 6 ? 3 : (multiplier == 9 ? 6 : 9));
    final idealTarget = monthlyExpense * multiplier;

    return {
      'multiplier': multiplier,
      'minTarget': minTarget,
      'idealTarget': idealTarget,
      'recommendation': 'Untuk status Anda, disarankan memiliki dana darurat minimal $multiplier bulan pengeluaran.',
    };
  }

  // 2. KPR / Loan Calculator
  static Map<String, dynamic> calculateKpr({
    required double propertyPrice,
    required double downPayment,
    required double annualInterestRate, // in percent e.g. 5.5
    required int tenorYears,
  }) {
    final loanAmount = propertyPrice - downPayment;
    final totalMonths = tenorYears * 12;
    final monthlyRate = (annualInterestRate / 100) / 12;

    double monthlyInstallment = 0;
    if (monthlyRate > 0) {
      monthlyInstallment = loanAmount *
          (monthlyRate * pow(1 + monthlyRate, totalMonths)) /
          (pow(1 + monthlyRate, totalMonths) - 1);
    } else {
      monthlyInstallment = loanAmount / totalMonths;
    }

    final totalPayment = monthlyInstallment * totalMonths;
    final totalInterest = totalPayment - loanAmount;

    return {
      'loanAmount': loanAmount,
      'monthlyInstallment': monthlyInstallment,
      'totalPayment': totalPayment,
      'totalInterest': totalInterest,
      'totalMonths': totalMonths,
    };
  }

  // 3. PPh 21 Tax Calculator
  static Map<String, dynamic> calculatePPh21({
    required double grossMonthlyIncome,
    required String statusPTKP, // 'TK0', 'K0', 'K1', 'K2', 'K3'
  }) {
    final annualGross = grossMonthlyIncome * 12;
    // Biaya Jabatan 5% (max 6.000.000 / thn)
    final biayaJabatan = min(annualGross * 0.05, 6000000.0);
    final annualNet = annualGross - biayaJabatan;

    double ptkp = 54000000.0;
    switch (statusPTKP) {
      case 'K0':
        ptkp += 4500000.0;
        break;
      case 'K1':
        ptkp += 9000000.0;
        break;
      case 'K2':
        ptkp += 13500000.0;
        break;
      case 'K3':
        ptkp += 18000000.0;
        break;
      default:
        break;
    }

    final pkp = max(0.0, annualNet - ptkp);
    double tax = 0.0;

    if (pkp <= 60000000) {
      tax = pkp * 0.05;
    } else if (pkp <= 250000000) {
      tax = (60000000 * 0.05) + ((pkp - 60000000) * 0.15);
    } else if (pkp <= 500000000) {
      tax = (60000000 * 0.05) + (190000000 * 0.15) + ((pkp - 250000000) * 0.25);
    } else if (pkp <= 5000000000) {
      tax = (60000000 * 0.05) + (190000000 * 0.15) + (250000000 * 0.25) + ((pkp - 500000000) * 0.30);
    } else {
      tax = (60000000 * 0.05) + (190000000 * 0.15) + (250000000 * 0.25) + (4500000000 * 0.30) + ((pkp - 5000000000) * 0.35);
    }

    return {
      'annualGross': annualGross,
      'ptkp': ptkp,
      'pkp': pkp,
      'annualTax': tax,
      'monthlyTax': tax / 12,
    };
  }

  // 4. 52-Week Savings Plan Generator
  static List<Map<String, dynamic>> generate52WeekPlan({double baseAmount = 10000.0}) {
    List<Map<String, dynamic>> plan = [];
    double cumulative = 0;
    for (int i = 1; i <= 52; i++) {
      double weekAmount = i * baseAmount;
      cumulative += weekAmount;
      plan.add({
        'week': i,
        'amount': weekAmount,
        'cumulative': cumulative,
      });
    }
    return plan;
  }
}
