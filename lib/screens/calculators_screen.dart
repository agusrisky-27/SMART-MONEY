import 'package:flutter/material.dart';
import '../utils/currency_helper.dart';
import '../utils/financial_calculator.dart';

class CalculatorsScreen extends StatefulWidget {
  const CalculatorsScreen({super.key});

  @override
  State<CalculatorsScreen> createState() => _CalculatorsScreenState();
}

class _CalculatorsScreenState extends State<CalculatorsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // 1. Emergency Fund State
  final _emergencyExpenseCtrl = TextEditingController(text: '3500000');
  String _maritalStatus = 'single';
  Map<String, dynamic>? _emergencyResult;

  // 2. KPR State
  final _propertyPriceCtrl = TextEditingController(text: '500000000');
  final _downPaymentCtrl = TextEditingController(text: '50000000');
  final _interestRateCtrl = TextEditingController(text: '6.5');
  int _tenorYears = 15;
  Map<String, dynamic>? _kprResult;

  // 3. Tax State
  final _salaryCtrl = TextEditingController(text: '8500000');
  String _ptkpStatus = 'TK0';
  Map<String, dynamic>? _taxResult;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _calculateEmergency();
    _calculateKpr();
    _calculateTax();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _emergencyExpenseCtrl.dispose();
    _propertyPriceCtrl.dispose();
    _downPaymentCtrl.dispose();
    _interestRateCtrl.dispose();
    _salaryCtrl.dispose();
    super.dispose();
  }

  void _calculateEmergency() {
    final expense = double.tryParse(_emergencyExpenseCtrl.text.replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0.0;
    setState(() {
      _emergencyResult = FinancialCalculator.calculateEmergencyFund(
        monthlyExpense: expense,
        maritalStatus: _maritalStatus,
      );
    });
  }

  void _calculateKpr() {
    final price = double.tryParse(_propertyPriceCtrl.text.replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0.0;
    final dp = double.tryParse(_downPaymentCtrl.text.replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0.0;
    final rate = double.tryParse(_interestRateCtrl.text) ?? 0.0;

    setState(() {
      _kprResult = FinancialCalculator.calculateKpr(
        propertyPrice: price,
        downPayment: dp,
        annualInterestRate: rate,
        tenorYears: _tenorYears,
      );
    });
  }

  void _calculateTax() {
    final salary = double.tryParse(_salaryCtrl.text.replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0.0;
    setState(() {
      _taxResult = FinancialCalculator.calculatePPh21(
        grossMonthlyIncome: salary,
        statusPTKP: _ptkpStatus,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kalkulator Finansial'),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(text: 'Dana Darurat'),
            Tab(text: 'Simulasi KPR'),
            Tab(text: 'Pajak PPh 21'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildEmergencyFundCalculator(),
          _buildKprCalculator(),
          _buildTaxCalculator(),
        ],
      ),
    );
  }

  // ----------------------------------------------------
  // DANA DARURAT
  // ----------------------------------------------------
  Widget _buildEmergencyFundCalculator() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildCardContainer(
            children: [
              const Text('Pengeluaran Bulanan Rata-rata (Rp)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              const SizedBox(height: 6),
              TextField(
                controller: _emergencyExpenseCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(prefixText: 'Rp '),
                onChanged: (_) => _calculateEmergency(),
              ),
              const SizedBox(height: 16),
              const Text('Status Pernikahan / Tanggungan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              const SizedBox(height: 6),
              DropdownButtonFormField<String>(
                initialValue: _maritalStatus,
                items: const [
                  DropdownMenuItem(value: 'single', child: Text('Lajang / Belum Menikah (3-6x)')),
                  DropdownMenuItem(value: 'married', child: Text('Menikah Tanpa Anak (6-9x)')),
                  DropdownMenuItem(value: 'married_with_children', child: Text('Menikah dengan Anak (9-12x)')),
                ],
                onChanged: (v) {
                  if (v != null) {
                    setState(() => _maritalStatus = v);
                    _calculateEmergency();
                  }
                },
              ),
            ],
          ),
          const SizedBox(height: 20),
          if (_emergencyResult != null) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [Color(0xFF00897B), Color(0xFF004D40)]),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Rekomendasi Dana Darurat Ideal', style: TextStyle(color: Colors.white70, fontSize: 12)),
                  const SizedBox(height: 6),
                  Text(
                    CurrencyHelper.format(_emergencyResult!['idealTarget'] as double),
                    style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Batas Minimal Aman: ${CurrencyHelper.format(_emergencyResult!['minTarget'] as double)}',
                    style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _emergencyResult!['recommendation'] as String,
                    style: const TextStyle(color: Colors.white70, fontSize: 12, height: 1.4),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ----------------------------------------------------
  // KPR CALCULATOR
  // ----------------------------------------------------
  Widget _buildKprCalculator() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildCardContainer(
            children: [
              const Text('Harga Properti / Rumah (Rp)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              const SizedBox(height: 6),
              TextField(
                controller: _propertyPriceCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(prefixText: 'Rp '),
                onChanged: (_) => _calculateKpr(),
              ),
              const SizedBox(height: 14),
              const Text('Uang Muka / DP (Rp)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              const SizedBox(height: 6),
              TextField(
                controller: _downPaymentCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(prefixText: 'Rp '),
                onChanged: (_) => _calculateKpr(),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Suku Bunga (%/thn)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                        const SizedBox(height: 6),
                        TextField(
                          controller: _interestRateCtrl,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          decoration: const InputDecoration(suffixText: '%'),
                          onChanged: (_) => _calculateKpr(),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Tenor (Tahun)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                        const SizedBox(height: 6),
                        DropdownButtonFormField<int>(
                          initialValue: _tenorYears,
                          items: const [5, 10, 15, 20, 25, 30].map((y) {
                            return DropdownMenuItem(value: y, child: Text('$y Tahun'));
                          }).toList(),
                          onChanged: (v) {
                            if (v != null) {
                              setState(() => _tenorYears = v);
                              _calculateKpr();
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),
          if (_kprResult != null) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [Color(0xFF1976D2), Color(0xFF0D47A1)]),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Estimasi Cicilan Bulanan', style: TextStyle(color: Colors.white70, fontSize: 12)),
                  const SizedBox(height: 6),
                  Text(
                    '${CurrencyHelper.format(_kprResult!['monthlyInstallment'] as double)} / bln',
                    style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const Divider(color: Colors.white24, height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Pokok Pinjaman:', style: TextStyle(color: Colors.white70, fontSize: 12)),
                      Text(CurrencyHelper.format(_kprResult!['loanAmount'] as double), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Total Bunga:', style: TextStyle(color: Colors.white70, fontSize: 12)),
                      Text(CurrencyHelper.format(_kprResult!['totalInterest'] as double), style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.bold, fontSize: 13)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Total Pembayaran:', style: TextStyle(color: Colors.white70, fontSize: 12)),
                      Text(CurrencyHelper.format(_kprResult!['totalPayment'] as double), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ----------------------------------------------------
  // TAX PPH 21 CALCULATOR
  // ----------------------------------------------------
  Widget _buildTaxCalculator() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildCardContainer(
            children: [
              const Text('Gaji Pokok / Penghasilan Bruto Bulanan (Rp)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              const SizedBox(height: 6),
              TextField(
                controller: _salaryCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(prefixText: 'Rp '),
                onChanged: (_) => _calculateTax(),
              ),
              const SizedBox(height: 14),
              const Text('Status PTKP (Penghasilan Tidak Kena Pajak)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              const SizedBox(height: 6),
              DropdownButtonFormField<String>(
                initialValue: _ptkpStatus,
                items: const [
                  DropdownMenuItem(value: 'TK0', child: Text('TK/0 - Tidak Kawin (Rp 54 Jt)')),
                  DropdownMenuItem(value: 'K0', child: Text('K/0 - Kawin Tanpa Anak (Rp 58.5 Jt)')),
                  DropdownMenuItem(value: 'K1', child: Text('K/1 - Kawin 1 Anak (Rp 63 Jt)')),
                  DropdownMenuItem(value: 'K2', child: Text('K/2 - Kawin 2 Anak (Rp 67.5 Jt)')),
                  DropdownMenuItem(value: 'K3', child: Text('K/3 - Kawin 3 Anak (Rp 72 Jt)')),
                ],
                onChanged: (v) {
                  if (v != null) {
                    setState(() => _ptkpStatus = v);
                    _calculateTax();
                  }
                },
              ),
            ],
          ),
          const SizedBox(height: 20),
          if (_taxResult != null) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [Color(0xFF5D4FE8), Color(0xFF7C5FC9)]),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Estimasi Potongan PPh 21 Bulanan', style: TextStyle(color: Colors.white70, fontSize: 12)),
                  const SizedBox(height: 6),
                  Text(
                    '${CurrencyHelper.format(_taxResult!['monthlyTax'] as double)} / bln',
                    style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const Divider(color: Colors.white24, height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Total Pajak Tahunan:', style: TextStyle(color: Colors.white70, fontSize: 12)),
                      Text(CurrencyHelper.format(_taxResult!['annualTax'] as double), style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.bold, fontSize: 13)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Penghasilan Kena Pajak (PKP):', style: TextStyle(color: Colors.white70, fontSize: 12)),
                      Text(CurrencyHelper.format(_taxResult!['pkp'] as double), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildCardContainer({required List<Widget> children}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 6, offset: const Offset(0, 2)),
        ],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
    );
  }
}
