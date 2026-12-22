import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/finance_provider.dart';
import '../models/transaction_model.dart';
import '../utils/currency_helper.dart';
import '../utils/date_helper.dart';
import '../utils/icon_helper.dart';
import 'transaction_form_screen.dart';

class TransactionsListScreen extends StatefulWidget {
  const TransactionsListScreen({super.key});

  @override
  State<TransactionsListScreen> createState() => _TransactionsListScreenState();
}

class _TransactionsListScreenState extends State<TransactionsListScreen> {
  String _selectedFilter = 'all'; // 'all', 'expense', 'income', 'transfer'
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _showTransactionDetail(TransactionModel tx) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Color(tx.categoryColor ?? 0xFF7C5FC9).withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      IconHelper.getIcon(tx.categoryIcon ?? (tx.type == 'transfer' ? 'swap_horiz' : 'category')),
                      color: Color(tx.categoryColor ?? 0xFF7C5FC9),
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tx.type == 'transfer' ? 'Transfer Saldo' : (tx.categoryName ?? 'Kategori'),
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        Text(
                          DateHelper.formatFull(tx.date),
                          style: const TextStyle(color: Colors.grey, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '${tx.type == 'expense' ? '-' : (tx.type == 'income' ? '+' : '')}${CurrencyHelper.format(tx.amount)}',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: tx.type == 'expense' ? Colors.red : (tx.type == 'income' ? Colors.green : Colors.blue),
                    ),
                  ),
                ],
              ),
              const Divider(height: 24),
              _buildDetailRow('Dompet Asal', tx.walletName ?? '-'),
              if (tx.type == 'transfer')
                _buildDetailRow('Dompet Tujuan', tx.toWalletName ?? '-'),
              if (tx.note != null && tx.note!.isNotEmpty)
                _buildDetailRow('Catatan', tx.note!),
              if (tx.locationName != null && tx.locationName!.isNotEmpty)
                _buildDetailRow('Lokasi', tx.locationName!),
              if (tx.photoPath != null && File(tx.photoPath!).existsSync()) ...[
                const SizedBox(height: 12),
                const Text('Foto Bukti / Struk:', style: TextStyle(color: Colors.grey, fontSize: 12)),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.file(File(tx.photoPath!), height: 160, width: double.infinity, fit: BoxFit.cover),
                ),
              ],
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => TransactionFormScreen(transaction: tx)),
                        );
                      },
                      icon: const Icon(Icons.edit, size: 16),
                      label: const Text('Edit'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        final confirm = await showDialog<bool>(
                          context: context,
                          builder: (c) => AlertDialog(
                            title: const Text('Hapus Transaksi'),
                            content: const Text('Apakah Anda yakin ingin menghapus transaksi ini?'),
                            actions: [
                              TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Batal')),
                              ElevatedButton(
                                onPressed: () => Navigator.pop(c, true),
                                style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                                child: const Text('Hapus'),
                              ),
                            ],
                          ),
                        );
                        if (confirm == true) {
                          if (mounted) {
                            Provider.of<FinanceProvider>(context, listen: false).deleteTransaction(tx);
                            Navigator.pop(context);
                          }
                        }
                      },
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                      icon: const Icon(Icons.delete, size: 16),
                      label: const Text('Hapus'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey, fontSize: 13)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<FinanceProvider>(context);
    final search = _searchCtrl.text.toLowerCase();

    final filtered = provider.allTransactions.where((t) {
      if (_selectedFilter != 'all' && t.type != _selectedFilter) return false;
      if (search.isNotEmpty) {
        final noteMatch = t.note?.toLowerCase().contains(search) ?? false;
        final catMatch = t.categoryName?.toLowerCase().contains(search) ?? false;
        final walletMatch = t.walletName?.toLowerCase().contains(search) ?? false;
        final locMatch = t.locationName?.toLowerCase().contains(search) ?? false;
        return noteMatch || catMatch || walletMatch || locMatch;
      }
      return true;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Transaksi'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: 'Tambah Transaksi',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const TransactionFormScreen()),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            color: const Color(0xFF7C5FC9),
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: TextField(
              controller: _searchCtrl,
              onChanged: (_) => setState(() {}),
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Cari catatan, kategori, dompet...',
                hintStyle: const TextStyle(color: Colors.white60),
                prefixIcon: const Icon(Icons.search, color: Colors.white70),
                filled: true,
                fillColor: Colors.white24,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              ),
            ),
          ),
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildFilterChip('all', 'Semua (${provider.allTransactions.length})'),
                  const SizedBox(width: 8),
                  _buildFilterChip('expense', 'Pengeluaran'),
                  const SizedBox(width: 8),
                  _buildFilterChip('income', 'Pemasukan'),
                  const SizedBox(width: 8),
                  _buildFilterChip('transfer', 'Transfer'),
                ],
              ),
            ),
          ),
          Expanded(
            child: filtered.isEmpty
                ? const Center(
                    child: Text('Tidak ada transaksi ditemukan', style: TextStyle(color: Colors.grey)),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 80),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final tx = filtered[index];
                      return _buildTransactionCard(tx);
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'tambah_transaksi', // beda dari tombol di MainScreen, keduanya hidup bersamaan
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const TransactionFormScreen()),
        ),
        backgroundColor: const Color(0xFF7C5FC9),
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Catat Transaksi', style: TextStyle(color: Colors.white)),
      ),
    );
  }

  Widget _buildFilterChip(String filterKey, String label) {
    final isSelected = _selectedFilter == filterKey;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (val) {
        if (val) setState(() => _selectedFilter = filterKey);
      },
      selectedColor: const Color(0xFF7C5FC9),
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : const Color(0xFF7C5FC9),
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        fontSize: 12,
      ),
      backgroundColor: const Color(0xFFEDE7F6),
      side: BorderSide.none,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    );
  }

  Widget _buildTransactionCard(TransactionModel tx) {
    final isExpense = tx.type == 'expense';
    final isIncome = tx.type == 'income';
    final color = isExpense ? Colors.red : (isIncome ? Colors.green : Colors.blue);

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: Colors.grey.withValues(alpha: 0.15)),
      ),
      child: ListTile(
        onTap: () => _showTransactionDetail(tx),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Color(tx.categoryColor ?? 0xFF7C5FC9).withValues(alpha: 0.15),
            shape: BoxShape.circle,
          ),
          child: Icon(
            IconHelper.getIcon(tx.categoryIcon ?? (tx.type == 'transfer' ? 'swap_horiz' : 'category')),
            color: Color(tx.categoryColor ?? 0xFF7C5FC9),
            size: 22,
          ),
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(
                tx.type == 'transfer'
                    ? '${tx.walletName} ➔ ${tx.toWalletName}'
                    : (tx.categoryName ?? 'Transaksi'),
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
              ),
            ),
            Text(
              '${isExpense ? '-' : (isIncome ? '+' : '')}${CurrencyHelper.format(tx.amount)}',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: color),
            ),
          ],
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Row(
            children: [
              Text(
                DateHelper.formatRelative(tx.date),
                style: const TextStyle(fontSize: 11, color: Colors.grey),
              ),
              if (tx.note != null && tx.note!.isNotEmpty) ...[
                const Text(' • ', style: TextStyle(color: Colors.grey)),
                Expanded(
                  child: Text(
                    tx.note!,
                    style: const TextStyle(fontSize: 11, color: Colors.grey),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
