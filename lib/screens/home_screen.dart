import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/news_model.dart';
import '../models/transaction_model.dart';
import '../providers/finance_provider.dart';
import '../utils/currency_helper.dart';
import '../utils/date_helper.dart';
import '../utils/icon_helper.dart';
import 'news_detail_screen.dart';
import 'transaction_form_screen.dart';
import 'wallets_screen.dart';
import 'analytics_screen.dart';
import 'debts_screen.dart';
import 'savings_goals_screen.dart';
import 'calculators_screen.dart';
import 'spending_map_screen.dart';
import 'transactions_list_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _selectedCategory = 'Semua';
  final List<String> _categories = ['Semua', 'Tips Keuangan', 'Investasi', 'Berita Ekonomi', 'Bisnis', 'Pajak'];

  List<NewsArticle> get _filteredArticles {
    if (_selectedCategory == 'Semua') return NewsData.articles;
    return NewsData.articles.where((a) => a.category == _selectedCategory).toList();
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<FinanceProvider>(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F7FC),
      body: CustomScrollView(
        slivers: [
          _buildSliverHeader(provider),
          SliverToBoxAdapter(child: _buildQuickActions(context)),
          SliverToBoxAdapter(child: _buildFinancialHealthBanner(provider)),
          SliverToBoxAdapter(child: _buildRecentTransactionsSection(context, provider)),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Berita & Tips Finansial',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.grey[800]),
                  ),
                  Text('${_filteredArticles.length} Artikel', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(child: _buildCategoryChips()),
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) => _buildNewsCard(_filteredArticles[index]),
              childCount: _filteredArticles.length,
            ),
          ),
          const SliverPadding(padding: EdgeInsets.only(bottom: 24)),
        ],
      ),
    );
  }

  Widget _buildSliverHeader(FinanceProvider provider) {
    return SliverToBoxAdapter(
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF5D4FE8), Color(0xFF1A1A1A)],
          ),
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 48, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Selamat Datang,', style: TextStyle(color: Colors.white70, fontSize: 13)),
                    SizedBox(height: 2),
                    Text(
                      'Smart Money User',
                      style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                GestureDetector(
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const WalletsScreen())),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.account_balance_wallet, color: Colors.white, size: 16),
                        const SizedBox(width: 6),
                        Text('${provider.wallets.length} Akun', style: const TextStyle(color: Colors.white, fontSize: 12)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            // Total Balance Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Total Saldo Keuangan', style: TextStyle(color: Colors.white70, fontSize: 13)),
                  const SizedBox(height: 6),
                  Text(
                    CurrencyHelper.format(provider.totalBalance),
                    style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold),
                  ),
                  const Divider(color: Colors.white24, height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Row(
                              children: [
                                Icon(Icons.arrow_downward, color: Color(0xFF81C784), size: 14),
                                SizedBox(width: 4),
                                Text('Pemasukan', style: TextStyle(color: Colors.white70, fontSize: 11)),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              CurrencyHelper.formatCompact(provider.monthlyIncome),
                              style: const TextStyle(color: Color(0xFF81C784), fontWeight: FontWeight.bold, fontSize: 14),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Row(
                              children: [
                                Icon(Icons.arrow_upward, color: Color(0xFFE57373), size: 14),
                                SizedBox(width: 4),
                                Text('Pengeluaran', style: TextStyle(color: Colors.white70, fontSize: 11)),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              CurrencyHelper.formatCompact(provider.monthlyExpense),
                              style: const TextStyle(color: Color(0xFFE57373), fontWeight: FontWeight.bold, fontSize: 14),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    final actions = [
      ('Catat Transaksi', Icons.add_circle, const Color(0xFF7C5FC9), () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TransactionFormScreen()))),
      ('Dompet & Bank', Icons.account_balance_wallet, const Color(0xFF1976D2), () => Navigator.push(context, MaterialPageRoute(builder: (_) => const WalletsScreen()))),
      ('Analisis Grafik', Icons.pie_chart, const Color(0xFF00897B), () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AnalyticsScreen()))),
      ('Target Nabung', Icons.savings, const Color(0xFFFB8C00), () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SavingsGoalsScreen()))),
      ('Utang-Piutang', Icons.handshake, const Color(0xFFE53935), () => Navigator.push(context, MaterialPageRoute(builder: (_) => const DebtsScreen()))),
      ('Kalkulator', Icons.calculate, const Color(0xFF8E24AA), () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CalculatorsScreen()))),
      ('Peta Belanja', Icons.map, const Color(0xFF00ACC1), () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SpendingMapScreen()))),
      ('Semua Transaksi', Icons.receipt_long, const Color(0xFF5D4FE8), () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TransactionsListScreen()))),
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Aksi Cepat', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: actions.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              childAspectRatio: 0.82,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
            ),
            itemBuilder: (context, index) {
              final action = actions[index];
              return InkWell(
                onTap: action.$4,
                borderRadius: BorderRadius.circular(14),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: action.$3.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(action.$2, color: action.$3, size: 24),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      action.$1,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildFinancialHealthBanner(FinanceProvider provider) {
    final income = provider.monthlyIncome;
    final expense = provider.monthlyExpense;

    if (income == 0 && expense == 0) return const SizedBox.shrink();

    final isOver = expense > income;

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isOver ? const Color(0xFFFFEBEE) : const Color(0xFFE8F5E9),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: isOver ? Colors.red.withValues(alpha: 0.3) : Colors.green.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(isOver ? Icons.warning_amber : Icons.verified, color: isOver ? Colors.red : Colors.green),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isOver ? 'Pengeluaran Melebihi Pemasukan!' : 'Keuangan Bulan Ini Sehat ✨',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: isOver ? Colors.red[800] : Colors.green[800],
                  ),
                ),
                Text(
                  isOver
                    ? 'Total keluar ${CurrencyHelper.format(expense)} vs masuk ${CurrencyHelper.format(income)}'
                    : 'Sisa arus kas bersih surplus ${CurrencyHelper.format(income - expense)}',
                  style: TextStyle(fontSize: 11, color: isOver ? Colors.red[700] : Colors.green[700]),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentTransactionsSection(BuildContext context, FinanceProvider provider) {
    final recent = provider.recentTransactions;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Transaksi Terkini', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              TextButton(
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TransactionsListScreen())),
                child: const Text('Lihat Semua'),
              ),
            ],
          ),
          if (recent.isEmpty)
            Container(
              padding: const EdgeInsets.all(20),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Text('Belum ada transaksi dicatat', style: TextStyle(color: Colors.grey)),
            )
          else
            ...recent.take(4).map((tx) => _buildRecentItem(tx)),
        ],
      ),
    );
  }

  Widget _buildRecentItem(TransactionModel tx) {
    final isExpense = tx.type == 'expense';
    final isIncome = tx.type == 'income';
    final color = isExpense ? Colors.red : (isIncome ? Colors.green : Colors.blue);

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 4, offset: const Offset(0, 1)),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Color(tx.categoryColor ?? 0xFF7C5FC9).withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(
              IconHelper.getIcon(tx.categoryIcon ?? (tx.type == 'transfer' ? 'swap_horiz' : 'category')),
              color: Color(tx.categoryColor ?? 0xFF7C5FC9),
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tx.type == 'transfer' ? 'Transfer Saldo' : (tx.categoryName ?? 'Transaksi'),
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                ),
                Text(
                  '${DateHelper.formatRelative(tx.date)}${tx.walletName != null ? " • ${tx.walletName}" : ""}',
                  style: const TextStyle(fontSize: 11, color: Colors.grey),
                ),
              ],
            ),
          ),
          Text(
            '${isExpense ? '-' : (isIncome ? '+' : '')}${CurrencyHelper.format(tx.amount)}',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: color),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryChips() {
    return SizedBox(
      height: 48,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        itemCount: _categories.length,
        itemBuilder: (context, index) {
          final cat = _categories[index];
          final isSelected = _selectedCategory == cat;
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: FilterChip(
              label: Text(cat, style: TextStyle(
                color: isSelected ? Colors.white : const Color(0xFF7C5FC9),
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              )),
              selected: isSelected,
              onSelected: (_) => setState(() => _selectedCategory = cat),
              selectedColor: const Color(0xFF7C5FC9),
              backgroundColor: Colors.white,
              side: const BorderSide(color: Color(0xFF7C5FC9)),
              showCheckmark: false,
            ),
          );
        },
      ),
    );
  }

  Widget _buildNewsCard(NewsArticle article) {
    final tagColors = {
      'TIPS': Colors.green,
      'INVESTASI': Colors.blue,
      'EKONOMI': Colors.orange,
      'TABUNGAN': Colors.purple,
      'BISNIS': Colors.teal,
      'PAJAK': Colors.red,
    };

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => NewsDetailScreen(article: article)),
      ),
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 6, 16, 6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
              child: Stack(
                children: [
                  Image.network(
                    article.imageUrl,
                    height: 160,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      height: 160,
                      color: const Color(0xFFEDE7F6),
                      child: const Icon(Icons.image_not_supported, size: 50, color: Colors.grey),
                    ),
                  ),
                  Positioned(
                    top: 12,
                    left: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: tagColors[article.tag] ?? Colors.green,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        article.tag,
                        style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    article.title,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, height: 1.3),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    article.summary,
                    style: TextStyle(color: Colors.grey[600], fontSize: 12, height: 1.4),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Icon(Icons.calendar_today, size: 12, color: Colors.grey),
                      const SizedBox(width: 4),
                      Text(article.publishedAt, style: const TextStyle(fontSize: 11, color: Colors.grey)),
                      const Spacer(),
                      Text(
                        article.category,
                        style: const TextStyle(fontSize: 12, color: Color(0xFF7C5FC9), fontWeight: FontWeight.w500),
                      ),
                      const SizedBox(width: 4),
                      const Icon(Icons.arrow_forward_ios, size: 11, color: Color(0xFF7C5FC9)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}