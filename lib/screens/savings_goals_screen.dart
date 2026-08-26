import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/finance_provider.dart';
import '../database/database_helper.dart';
import '../models/savings_goal_model.dart';
import '../models/wallet_model.dart';
import '../utils/currency_helper.dart';
import '../utils/date_helper.dart';
import '../utils/icon_helper.dart';
import '../utils/financial_calculator.dart';

class SavingsGoalsScreen extends StatefulWidget {
  const SavingsGoalsScreen({super.key});

  @override
  State<SavingsGoalsScreen> createState() => _SavingsGoalsScreenState();
}

class _SavingsGoalsScreenState extends State<SavingsGoalsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  double _baseChallengeAmount = 10000.0;
  final Set<int> _completedWeeks = {1, 2, 3}; // Sample checked weeks

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _showAddGoalDialog(BuildContext context, {SavingsGoal? goal}) {
    final titleCtrl = TextEditingController(text: goal?.title ?? '');
    final targetCtrl = TextEditingController(
      text: goal != null ? goal.targetAmount.toStringAsFixed(0) : '',
    );
    final currentCtrl = TextEditingController(
      text: goal != null ? goal.currentAmount.toStringAsFixed(0) : '',
    );
    DateTime? deadline = goal?.deadline ?? DateTime.now().add(const Duration(days: 180));
    String iconName = goal?.iconName ?? 'savings';
    int colorValue = goal?.colorValue ?? 0xFF7C5FC9;

    final icons = ['savings', 'home', 'directions_car', 'flight', 'laptop', 'shopping_bag', 'school', 'star'];
    final colors = IconHelper.getPaletteColors();

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text(goal != null ? 'Edit Target Tabungan' : 'Buat Target Tabungan Baru'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Nama Target', style: TextStyle(fontSize: 12, color: Colors.grey)),
                const SizedBox(height: 4),
                TextField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(hintText: 'Contoh: Beli Laptop Baru, Liburan Jepang'),
                ),
                const SizedBox(height: 12),
                const Text('Target Nominal (Rp)', style: TextStyle(fontSize: 12, color: Colors.grey)),
                const SizedBox(height: 4),
                TextField(
                  controller: targetCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(hintText: '0', prefixText: 'Rp '),
                ),
                const SizedBox(height: 12),
                const Text('Saldo Terkumpul Awal (Opsional)', style: TextStyle(fontSize: 12, color: Colors.grey)),
                const SizedBox(height: 4),
                TextField(
                  controller: currentCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(hintText: '0', prefixText: 'Rp '),
                ),
                const SizedBox(height: 12),
                const Text('Target Tanggal Selesai', style: TextStyle(fontSize: 12, color: Colors.grey)),
                const SizedBox(height: 4),
                InkWell(
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: deadline ?? DateTime.now(),
                      firstDate: DateTime.now(),
                      lastDate: DateTime(2040),
                    );
                    if (picked != null) setDialogState(() => deadline = picked);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                    decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(12)),
                    child: Row(
                      children: [
                        const Icon(Icons.calendar_today, size: 16, color: Color(0xFF7C5FC9)),
                        const SizedBox(width: 8),
                        Text(deadline != null ? DateHelper.formatFull(deadline!) : 'Pilih Tanggal'),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                const Text('Ikon', style: TextStyle(fontSize: 12, color: Colors.grey)),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  children: icons.map((ic) {
                    final isSel = iconName == ic;
                    return GestureDetector(
                      onTap: () => setDialogState(() => iconName = ic),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: isSel ? const Color(0xFF7C5FC9).withValues(alpha: 0.2) : Colors.grey[100],
                          shape: BoxShape.circle,
                          border: isSel ? Border.all(color: const Color(0xFF7C5FC9), width: 2) : null,
                        ),
                        child: Icon(IconHelper.getIcon(ic), size: 20, color: const Color(0xFF7C5FC9)),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),
                const Text('Warna', style: TextStyle(fontSize: 12, color: Colors.grey)),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  children: colors.map((c) {
                    final isSel = colorValue == c;
                    return GestureDetector(
                      onTap: () => setDialogState(() => colorValue = c),
                      child: Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: Color(c),
                          shape: BoxShape.circle,
                          border: isSel ? Border.all(color: Colors.black87, width: 3) : null,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
            ElevatedButton(
              onPressed: () async {
                if (titleCtrl.text.trim().isEmpty) return;
                final target = double.tryParse(targetCtrl.text.replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0.0;
                final current = double.tryParse(currentCtrl.text.replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0.0;
                if (target <= 0) return;

                final provider = Provider.of<FinanceProvider>(context, listen: false);
                final newGoal = SavingsGoal(
                  id: goal?.id,
                  title: titleCtrl.text.trim(),
                  targetAmount: target,
                  currentAmount: current,
                  deadline: deadline,
                  iconName: iconName,
                  colorValue: colorValue,
                );

                if (goal != null) {
                  await DatabaseHelper.instance.updateSavingsGoal(newGoal);
                  await provider.loadAllData();
                } else {
                  await provider.addSavingsGoal(newGoal);
                }

                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }

  void _showContributeDialog(BuildContext context, SavingsGoal goal) {
    final provider = Provider.of<FinanceProvider>(context, listen: false);
    if (provider.wallets.isEmpty) return;

    Wallet selectedWallet = provider.wallets.first;
    final amountCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text('Nabung untuk "${goal.title}"'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Ambil dari Dompet:', style: TextStyle(fontSize: 12, color: Colors.grey)),
              const SizedBox(height: 6),
              DropdownButtonFormField<Wallet>(
                initialValue: selectedWallet,
                items: provider.wallets.map((w) {
                  return DropdownMenuItem(value: w, child: Text('${w.name} (${CurrencyHelper.formatCompact(w.balance)})'));
                }).toList(),
                onChanged: (v) {
                  if (v != null) setDialogState(() => selectedWallet = v);
                },
              ),
              const SizedBox(height: 12),
              const Text('Nominal Tabungan (Rp):', style: TextStyle(fontSize: 12, color: Colors.grey)),
              const SizedBox(height: 6),
              TextField(
                controller: amountCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(hintText: '0', prefixText: 'Rp '),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
            ElevatedButton(
              onPressed: () async {
                final amount = double.tryParse(amountCtrl.text.replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0.0;
                if (amount <= 0) return;

                if (amount > selectedWallet.balance) {
                  ScaffoldMessenger.of(ctx).showSnackBar(
                    const SnackBar(content: Text('Saldo dompet tidak mencukupi!')),
                  );
                  return;
                }

                await provider.contributeToGoal(goal.id!, amount, selectedWallet.id!);
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('Setor Tabungan'),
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
        title: const Text('Target Menabung'),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(text: 'Target Impian'),
            Tab(text: 'Tantangan 52 Minggu'),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: 'Tambah Target',
            onPressed: () => _showAddGoalDialog(context),
          ),
        ],
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildGoalsTab(provider),
          _build52WeekChallengeTab(),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddGoalDialog(context),
        backgroundColor: const Color(0xFF7C5FC9),
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Buat Target', style: TextStyle(color: Colors.white)),
      ),
    );
  }

  Widget _buildGoalsTab(FinanceProvider provider) {
    final goals = provider.savingsGoals;

    if (goals.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.savings_outlined, size: 64, color: Colors.grey),
              const SizedBox(height: 12),
              const Text('Belum ada target menabung', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 6),
              const Text('Tentukan tujuan finansial Anda sekarang (beli rumah, dana darurat, liburan)', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)),
              const SizedBox(height: 16),
              ElevatedButton(onPressed: () => _showAddGoalDialog(context), child: const Text('Tambah Target Sekarang')),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
      itemCount: goals.length,
      itemBuilder: (context, index) {
        final goal = goals[index];
        return _buildGoalCard(goal, provider);
      },
    );
  }

  Widget _buildGoalCard(SavingsGoal goal, FinanceProvider provider) {
    final color = Color(goal.colorValue);
    final percent = goal.percentage;
    final isDone = goal.isCompleted || goal.currentAmount >= goal.targetAmount;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8, offset: const Offset(0, 2)),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(IconHelper.getIcon(goal.iconName), color: color, size: 24),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(goal.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      if (goal.deadline != null)
                        Text('Target: ${DateHelper.formatShort(goal.deadline!)}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: (isDone ? const Color(0xFF43A047) : color).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    isDone ? 'TERCAPAI 🎉' : '${(percent * 100).toStringAsFixed(0)}%',
                    style: TextStyle(
                      color: isDone ? const Color(0xFF43A047) : color,
                      fontWeight: FontWeight.bold,
                      fontSize: 11,
                    ),
                  ),
                ),
                PopupMenuButton(
                  icon: const Icon(Icons.more_vert, size: 20, color: Colors.grey),
                  onSelected: (val) {
                    if (val == 'edit') {
                      _showAddGoalDialog(context, goal: goal);
                    } else if (val == 'delete') {
                      provider.deleteSavingsGoal(goal.id!);
                    }
                  },
                  itemBuilder: (_) => [
                    const PopupMenuItem(value: 'edit', child: Text('Edit')),
                    const PopupMenuItem(value: 'delete', child: Text('Hapus', style: TextStyle(color: Colors.red))),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: percent,
                backgroundColor: Colors.grey[200],
                valueColor: AlwaysStoppedAnimation<Color>(isDone ? const Color(0xFF43A047) : color),
                minHeight: 10,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Terkumpul', style: TextStyle(fontSize: 11, color: Colors.grey)),
                    Text(CurrencyHelper.format(goal.currentAmount), style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: color)),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Text('Target', style: TextStyle(fontSize: 11, color: Colors.grey)),
                    Text(CurrencyHelper.format(goal.targetAmount), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  ],
                ),
              ],
            ),
            if (!isDone) ...[
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => _showContributeDialog(context, goal),
                  icon: const Icon(Icons.add_circle_outline, size: 16),
                  label: const Text('Setor Tabungan (+ Saldo)'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: color,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // ----------------------------------------------------
  // 52-WEEK SAVINGS CHALLENGE TAB
  // ----------------------------------------------------
  Widget _build52WeekChallengeTab() {
    final plan = FinancialCalculator.generate52WeekPlan(baseAmount: _baseChallengeAmount);
    final totalTarget = plan.last['cumulative'] as double;
    final totalDone = plan
        .where((p) => _completedWeeks.contains(p['week']))
        .fold(0.0, (sum, p) => sum + (p['amount'] as double));

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFF00897B), Color(0xFF004D40)]),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.emoji_events, color: Colors.amber, size: 24),
                    SizedBox(width: 8),
                    Text('Tantangan 52 Minggu', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 8),
                const Text(
                  'Mulai dari nominal kecil setiap minggu dan bangun disiplin menabung sepanjang tahun!',
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Terkumpul', style: TextStyle(color: Colors.white70, fontSize: 11)),
                        Text(CurrencyHelper.format(totalDone), style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        const Text('Target Akhir Tahun', style: TextStyle(color: Colors.white70, fontSize: 11)),
                        Text(CurrencyHelper.format(totalTarget), style: const TextStyle(color: Colors.amber, fontSize: 16, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              const Text('Nominal Kelipatan Dasar:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              const SizedBox(width: 8),
              DropdownButton<double>(
                value: _baseChallengeAmount,
                items: const [
                  DropdownMenuItem(value: 5000.0, child: Text('Rp 5.000 / minggu')),
                  DropdownMenuItem(value: 10000.0, child: Text('Rp 10.000 / minggu')),
                  DropdownMenuItem(value: 20000.0, child: Text('Rp 20.000 / minggu')),
                  DropdownMenuItem(value: 50000.0, child: Text('Rp 50.000 / minggu')),
                ],
                onChanged: (v) {
                  if (v != null) setState(() => _baseChallengeAmount = v);
                },
              ),
            ],
          ),
          const SizedBox(height: 12),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: plan.length,
            itemBuilder: (context, index) {
              final item = plan[index];
              final week = item['week'] as int;
              final amount = item['amount'] as double;
              final cumulative = item['cumulative'] as double;
              final isChecked = _completedWeeks.contains(week);

              return Card(
                margin: const EdgeInsets.only(bottom: 6),
                elevation: 0,
                color: isChecked ? const Color(0xFFE8F5E9) : Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                  side: BorderSide(color: isChecked ? Colors.green : Colors.grey[200]!),
                ),
                child: CheckboxListTile(
                  value: isChecked,
                  onChanged: (val) {
                    setState(() {
                      if (val == true) {
                        _completedWeeks.add(week);
                      } else {
                        _completedWeeks.remove(week);
                      }
                    });
                  },
                  title: Text('Minggu ke-$week: ${CurrencyHelper.format(amount)}', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, decoration: isChecked ? TextDecoration.lineThrough : null)),
                  subtitle: Text('Akumulasi: ${CurrencyHelper.format(cumulative)}', style: const TextStyle(fontSize: 11, color: Colors.grey)),
                  activeColor: Colors.green,
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
