import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';
import '../providers/finance_provider.dart';
import '../models/budget_model.dart';
import '../models/category_model.dart';
import '../utils/currency_helper.dart';
import '../utils/date_helper.dart';
import '../utils/icon_helper.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int _touchedIndex = -1;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _changeMonth(int delta) {
    final provider = Provider.of<FinanceProvider>(context, listen: false);
    var newMonth = provider.selectedMonth + delta;
    var newYear = provider.selectedYear;

    if (newMonth > 12) {
      newMonth = 1;
      newYear += 1;
    } else if (newMonth < 1) {
      newMonth = 12;
      newYear -= 1;
    }

    provider.setSelectedMonthYear(newMonth, newYear);
  }

  void _showSetBudgetDialog(BuildContext context, {Budget? budget}) {
    final provider = Provider.of<FinanceProvider>(context, listen: false);
    final expenseCategories = provider.expenseCategories;
    if (expenseCategories.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Belum ada kategori pengeluaran')),
      );
      return;
    }

    Category selectedCat = budget != null
        ? expenseCategories.firstWhere((c) => c.id == budget.categoryId, orElse: () => expenseCategories.first)
        : expenseCategories.first;

    final amountCtrl = TextEditingController(
      text: budget != null ? budget.amountLimit.toStringAsFixed(0) : '',
    );

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text(budget != null ? 'Edit Anggaran' : 'Atur Anggaran Baru'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Pilih Kategori:', style: TextStyle(fontSize: 12, color: Colors.grey)),
              const SizedBox(height: 6),
              DropdownButtonFormField<Category>(
                initialValue: selectedCat,
                items: expenseCategories.map((c) {
                  return DropdownMenuItem(
                    value: c,
                    child: Row(
                      children: [
                        Icon(IconHelper.getIcon(c.iconName), color: Color(c.colorValue), size: 18),
                        const SizedBox(width: 8),
                        Text(c.name),
                      ],
                    ),
                  );
                }).toList(),
                onChanged: (v) {
                  if (v != null) setDialogState(() => selectedCat = v);
                },
              ),
              const SizedBox(height: 16),
              const Text('Batas Maksimal Pengeluaran (Rp):', style: TextStyle(fontSize: 12, color: Colors.grey)),
              const SizedBox(height: 6),
              TextField(
                controller: amountCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  hintText: 'Contoh: 1500000',
                  prefixText: 'Rp ',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () async {
                final amount = double.tryParse(amountCtrl.text.replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0.0;
                if (amount <= 0) return;

                final newBudget = Budget(
                  id: budget?.id,
                  categoryId: selectedCat.id!,
                  amountLimit: amount,
                  month: provider.selectedMonth,
                  year: provider.selectedYear,
                );

                await provider.setBudget(newBudget);
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<FinanceProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Laporan & Analisis'),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(text: 'Grafik & Kategori'),
            Tab(text: 'Smart Budget'),
            Tab(text: 'Evaluasi 50/30/20'),
          ],
        ),
      ),
      body: Column(
        children: [
          _buildMonthNavigator(provider),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildChartsTab(provider),
                _buildBudgetTab(provider),
                _buildRule503020Tab(provider),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMonthNavigator(FinanceProvider provider) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.chevron_left, color: Color(0xFF7C5FC9)),
            onPressed: () => _changeMonth(-1),
          ),
          Row(
            children: [
              const Icon(Icons.calendar_month, size: 18, color: Color(0xFF7C5FC9)),
              const SizedBox(width: 8),
              Text(
                DateHelper.formatMonthYear(provider.selectedMonth, provider.selectedYear),
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF7C5FC9)),
              ),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.chevron_right, color: Color(0xFF7C5FC9)),
            onPressed: () => _changeMonth(1),
          ),
        ],
      ),
    );
  }

  Widget _buildChartsTab(FinanceProvider provider) {
    final income = provider.monthlyIncome;
    final expense = provider.monthlyExpense;
    final net = provider.netCashFlow;
    final savingsRate = income > 0 ? ((net / income) * 100).clamp(-100.0, 100.0) : 0.0;
    final spendingList = provider.categorySpending;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Summary Grid
          Row(
            children: [
              Expanded(
                child: _buildSummaryMetric(
                  'Pemasukan',
                  CurrencyHelper.format(income),
                  Icons.arrow_downward,
                  const Color(0xFF43A047),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildSummaryMetric(
                  'Pengeluaran',
                  CurrencyHelper.format(expense),
                  Icons.arrow_upward,
                  const Color(0xFFE53935),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildSummaryMetric(
                  'Arus Kas Bersih',
                  CurrencyHelper.format(net),
                  Icons.account_balance_wallet,
                  net >= 0 ? const Color(0xFF1976D2) : Colors.red,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildSummaryMetric(
                  'Savings Rate',
                  '${savingsRate.toStringAsFixed(1)}%',
                  Icons.savings,
                  const Color(0xFF7C5FC9),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Cashflow Bar Chart
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8, offset: const Offset(0, 2)),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Perbandingan Arus Kas',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 180,
                  child: BarChart(
                    BarChartData(
                      alignment: BarChartAlignment.spaceAround,
                      maxY: (income > expense ? income : expense) * 1.2 == 0 ? 1000000 : (income > expense ? income : expense) * 1.2,
                      barTouchData: BarTouchData(enabled: true),
                      titlesData: FlTitlesData(
                        show: true,
                        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (val, meta) {
                              switch (val.toInt()) {
                                case 0:
                                  return const Padding(
                                    padding: EdgeInsets.only(top: 6),
                                    child: Text('Masuk', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                                  );
                                case 1:
                                  return const Padding(
                                    padding: EdgeInsets.only(top: 6),
                                    child: Text('Keluar', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                                  );
                                default:
                                  return const Text('');
                              }
                            },
                          ),
                        ),
                      ),
                      borderData: FlBorderData(show: false),
                      gridData: const FlGridData(show: true, drawVerticalLine: false),
                      barGroups: [
                        BarChartGroupData(
                          x: 0,
                          barRods: [
                            BarChartRodData(
                              toY: income,
                              color: const Color(0xFF43A047),
                              width: 32,
                              borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
                            ),
                          ],
                        ),
                        BarChartGroupData(
                          x: 1,
                          barRods: [
                            BarChartRodData(
                              toY: expense,
                              color: const Color(0xFFE53935),
                              width: 32,
                              borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Pie Chart Section
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8, offset: const Offset(0, 2)),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Distribusi Pengeluaran per Kategori',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                if (spendingList.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 32),
                    child: Center(child: Text('Belum ada data pengeluaran di bulan ini', style: TextStyle(color: Colors.grey))),
                  )
                else ...[
                  SizedBox(
                    height: 200,
                    child: PieChart(
                      PieChartData(
                        pieTouchData: PieTouchData(
                          touchCallback: (FlTouchEvent event, pieTouchResponse) {
                            setState(() {
                              if (!event.isInterestedForInteractions ||
                                  pieTouchResponse == null ||
                                  pieTouchResponse.touchedSection == null) {
                                _touchedIndex = -1;
                                return;
                              }
                              _touchedIndex = pieTouchResponse.touchedSection!.touchedSectionIndex;
                            });
                          },
                        ),
                        borderData: FlBorderData(show: false),
                        sectionsSpace: 2,
                        centerSpaceRadius: 40,
                        sections: _generatePieSections(spendingList, expense),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Divider(),
                  ...spendingList.map((item) {
                    final name = item['name'] as String;
                    final amount = (item['total_amount'] as num).toDouble();
                    final color = Color(item['color_value'] ?? 0xFF7C5FC9);
                    final iconName = item['icon_name'] as String? ?? 'category';
                    final percent = expense > 0 ? (amount / expense * 100) : 0.0;

                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: color.withValues(alpha: 0.15),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(IconHelper.getIcon(iconName), color: color, size: 16),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                                Text('${percent.toStringAsFixed(1)}% dari total', style: const TextStyle(fontSize: 11, color: Colors.grey)),
                              ],
                            ),
                          ),
                          Text(
                            CurrencyHelper.format(amount),
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ],
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  List<PieChartSectionData> _generatePieSections(List<Map<String, dynamic>> spendingList, double totalExpense) {
    return List.generate(spendingList.length, (i) {
      final isTouched = i == _touchedIndex;
      final fontSize = isTouched ? 16.0 : 12.0;
      final radius = isTouched ? 70.0 : 60.0;
      final item = spendingList[i];
      final amount = (item['total_amount'] as num).toDouble();
      final color = Color(item['color_value'] ?? 0xFF7C5FC9);
      final percent = totalExpense > 0 ? (amount / totalExpense * 100) : 0.0;

      return PieChartSectionData(
        color: color,
        value: amount,
        title: '${percent.toStringAsFixed(0)}%',
        radius: radius,
        titleStyle: TextStyle(
          fontSize: fontSize,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      );
    });
  }

  Widget _buildSummaryMetric(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 6, offset: const Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 6),
              Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: color),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  // ----------------------------------------------------
  // SMART BUDGET TAB
  // ----------------------------------------------------
  Widget _buildBudgetTab(FinanceProvider provider) {
    final budgets = provider.budgets;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Daftar Anggaran Bulanan', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ElevatedButton.icon(
                onPressed: () => _showSetBudgetDialog(context),
                icon: const Icon(Icons.add, size: 16),
                label: const Text('Tambah Budget'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF7C5FC9),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (budgets.isEmpty)
            Container(
              padding: const EdgeInsets.all(32),
              alignment: Alignment.center,
              child: Column(
                children: [
                  const Icon(Icons.track_changes, size: 64, color: Colors.grey),
                  const SizedBox(height: 12),
                  const Text('Belum ada anggaran yang disetel', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 6),
                  const Text('Buat batas anggaran per kategori agar keuangan tetap terkontrol!', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => _showSetBudgetDialog(context),
                    child: const Text('Buat Anggaran Sekarang'),
                  ),
                ],
              ),
            )
          else
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: budgets.length,
              itemBuilder: (context, index) {
                final budget = budgets[index];
                return _buildBudgetCard(budget, provider);
              },
            ),
        ],
      ),
    );
  }

  Widget _buildBudgetCard(Budget budget, FinanceProvider provider) {
    final isOver = budget.isOverBudget;
    final percent = budget.percentage;
    final color = isOver
        ? Colors.red
        : (percent > 0.75 ? Colors.orange : const Color(0xFF43A047));

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.3)),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 6, offset: const Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Color(budget.categoryColor ?? 0xFF7C5FC9).withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  IconHelper.getIcon(budget.categoryIcon ?? 'category'),
                  color: Color(budget.categoryColor ?? 0xFF7C5FC9),
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  budget.categoryName ?? 'Kategori',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  isOver ? 'OVER BUDGET' : '${(percent * 100).toStringAsFixed(0)}%',
                  style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.bold),
                ),
              ),
              PopupMenuButton(
                icon: const Icon(Icons.more_vert, size: 20, color: Colors.grey),
                onSelected: (val) {
                  if (val == 'edit') {
                    _showSetBudgetDialog(context, budget: budget);
                  } else if (val == 'delete') {
                    provider.deleteBudget(budget.id!);
                  }
                },
                itemBuilder: (_) => [
                  const PopupMenuItem(value: 'edit', child: Text('Edit')),
                  const PopupMenuItem(value: 'delete', child: Text('Hapus', style: TextStyle(color: Colors.red))),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: percent,
              backgroundColor: Colors.grey[200],
              valueColor: AlwaysStoppedAnimation<Color>(color),
              minHeight: 8,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Terpakai: ${CurrencyHelper.format(budget.spentAmount)}',
                style: TextStyle(fontSize: 12, color: isOver ? Colors.red : Colors.grey[700]),
              ),
              Text(
                'Batas: ${CurrencyHelper.format(budget.amountLimit)}',
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          if (isOver) ...[
            const SizedBox(height: 6),
            Text(
              'Melebihi budget sebesar ${CurrencyHelper.format(budget.spentAmount - budget.amountLimit)}',
              style: const TextStyle(fontSize: 11, color: Colors.red, fontStyle: FontStyle.italic),
            ),
          ] else ...[
            const SizedBox(height: 6),
            Text(
              'Sisa aman: ${CurrencyHelper.format(budget.remainingAmount)}',
              style: const TextStyle(fontSize: 11, color: Color(0xFF43A047)),
            ),
          ],
        ],
      ),
    );
  }

  // ----------------------------------------------------
  // 50/30/20 RULE EVALUATION TAB
  // ----------------------------------------------------
  Widget _buildRule503020Tab(FinanceProvider provider) {
    final income = provider.monthlyIncome;
    final expense = provider.monthlyExpense;

    // Ideal amounts based on income
    final idealNeeds = income * 0.50;
    final idealWants = income * 0.30;
    final idealSavings = income * 0.20;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF5D4FE8), Color(0xFF7C5FC9)],
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.psychology, color: Colors.white, size: 24),
                    SizedBox(width: 8),
                    Text(
                      'Smart Financial Health (50/30/20)',
                      style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                SizedBox(height: 8),
                Text(
                  'Metode pengelolaan keuangan ideal membagi pendapatan menjadi 3 pos:\n'
                  '• 50% Kebutuhan Pokok (Makan, Tempat tinggal, Tagihan)\n'
                  '• 30% Keinginan (Hiburan, Hobi, Gaya hidup)\n'
                  '• 20% Tabungan, Investasi & Dana Darurat',
                  style: TextStyle(color: Colors.white70, fontSize: 12, height: 1.4),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          _buildRatioCard(
            '50% Kebutuhan Pokok (Needs)',
            CurrencyHelper.format(idealNeeds),
            'Ideal untuk pengeluaran primer harian',
            const Color(0xFF1976D2),
            Icons.home,
          ),
          const SizedBox(height: 12),
          _buildRatioCard(
            '30% Keinginan (Wants)',
            CurrencyHelper.format(idealWants),
            'Batas maksimal untuk hiburan & self-reward',
            const Color(0xFFFB8C00),
            Icons.shopping_bag,
          ),
          const SizedBox(height: 12),
          _buildRatioCard(
            '20% Tabungan & Investasi (Savings)',
            CurrencyHelper.format(idealSavings),
            'Target minimal dana darurat & aset masa depan',
            const Color(0xFF43A047),
            Icons.savings,
          ),
          const SizedBox(height: 20),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 6, offset: const Offset(0, 2)),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Analisis Keuangan Anda Bulan Ini:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                const SizedBox(height: 8),
                if (income <= 0)
                  const Text('Belum ada data pemasukan untuk dianalisis.', style: TextStyle(color: Colors.grey))
                else if (expense > income)
                  const Text(
                    '⚠️ Peringatan: Pengeluaran melebihi pemasukan bulan ini! Segera tinjau pos pengeluaran non-primer.',
                    style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold, height: 1.4),
                  )
                else if (expense > (income * 0.8))
                  const Text(
                    '⚡ Pengeluaran Anda berada di atas 80% pemasukan. Cobalah menekan pengeluaran keinginan agar rasio tabungan 20% tercapai.',
                    style: TextStyle(color: Colors.orange, height: 1.4),
                  )
                else
                  const Text(
                    '🎉 Luar biasa! Pengeluaran Anda berada di bawah batas aman. Anda berhasil menyisihkan lebih dari 20% untuk tabungan dan investasi.',
                    style: TextStyle(color: Color(0xFF43A047), fontWeight: FontWeight.bold, height: 1.4),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRatioCard(String title, String targetAmount, String description, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border(left: BorderSide(color: color, width: 4)),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 6, offset: const Offset(0, 2)),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: color.withValues(alpha: 0.1), shape: BoxShape.circle),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                const SizedBox(height: 2),
                Text(description, style: const TextStyle(fontSize: 11, color: Colors.grey)),
                const SizedBox(height: 6),
                Text('Porsi Ideal: $targetAmount', style: TextStyle(fontWeight: FontWeight.bold, color: color, fontSize: 13)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
