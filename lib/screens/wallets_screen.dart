import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/finance_provider.dart';
import '../models/wallet_model.dart';
import '../models/transaction_model.dart';
import '../utils/currency_helper.dart';
import '../utils/icon_helper.dart';

class WalletsScreen extends StatelessWidget {
  const WalletsScreen({super.key});

  void _showAddEditWalletDialog(BuildContext context, {Wallet? wallet}) {
    final nameCtrl = TextEditingController(text: wallet?.name ?? '');
    final balanceCtrl = TextEditingController(
      text: wallet != null ? wallet.balance.toStringAsFixed(0) : '',
    );
    final accountCtrl = TextEditingController(text: wallet?.accountNumber ?? '');
    String selectedType = wallet?.type ?? 'bank';
    int selectedColor = wallet?.colorValue ?? 0xFF7C5FC9;
    String selectedIcon = wallet?.iconName ?? 'account_balance';

    final colors = IconHelper.getPaletteColors();

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text(wallet != null ? 'Edit Dompet / Akun' : 'Tambah Dompet / Akun'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Nama Dompet / Akun', style: TextStyle(fontSize: 12, color: Colors.grey)),
                const SizedBox(height: 4),
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(hintText: 'Contoh: Rekening BCA, Dompet Tunai'),
                ),
                const SizedBox(height: 12),
                const Text('Jenis Akun', style: TextStyle(fontSize: 12, color: Colors.grey)),
                const SizedBox(height: 4),
                DropdownButtonFormField<String>(
                  initialValue: selectedType,
                  items: const [
                    DropdownMenuItem(value: 'cash', child: Text('Tunai / Cash')),
                    DropdownMenuItem(value: 'bank', child: Text('Rekening Bank')),
                    DropdownMenuItem(value: 'ewallet', child: Text('E-Wallet (GoPay, OVO, dll)')),
                  ],
                  onChanged: (v) {
                    if (v != null) {
                      setDialogState(() {
                        selectedType = v;
                        if (v == 'cash') {
                          selectedIcon = 'account_balance_wallet';
                        } else if (v == 'bank') {
                          selectedIcon = 'account_balance';
                        } else {
                          selectedIcon = 'phone_android';
                        }
                      });
                    }
                  },
                ),
                const SizedBox(height: 12),
                Text(
                  wallet != null ? 'Saldo Saat Ini (Rp)' : 'Saldo Awal (Rp)',
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
                const SizedBox(height: 4),
                TextField(
                  controller: balanceCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(hintText: '0', prefixText: 'Rp '),
                ),
                const SizedBox(height: 12),
                const Text('Nomor Rekening / HP (Opsional)', style: TextStyle(fontSize: 12, color: Colors.grey)),
                const SizedBox(height: 4),
                TextField(
                  controller: accountCtrl,
                  decoration: const InputDecoration(hintText: 'Contoh: 1234567890'),
                ),
                const SizedBox(height: 12),
                const Text('Pilih Warna Tema', style: TextStyle(fontSize: 12, color: Colors.grey)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: colors.map((c) {
                    final isSelected = selectedColor == c;
                    return GestureDetector(
                      onTap: () => setDialogState(() => selectedColor = c),
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: Color(c),
                          shape: BoxShape.circle,
                          border: isSelected ? Border.all(color: Colors.black87, width: 3) : null,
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
                if (nameCtrl.text.trim().isEmpty) return;
                final balance = double.tryParse(balanceCtrl.text.replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0.0;
                final provider = Provider.of<FinanceProvider>(context, listen: false);

                final newWallet = Wallet(
                  id: wallet?.id,
                  name: nameCtrl.text.trim(),
                  type: selectedType,
                  balance: balance,
                  colorValue: selectedColor,
                  iconName: selectedIcon,
                  accountNumber: accountCtrl.text.trim().isEmpty ? null : accountCtrl.text.trim(),
                );

                if (wallet != null) {
                  await provider.updateWallet(newWallet);
                } else {
                  await provider.addWallet(newWallet);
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

  void _showTransferDialog(BuildContext context) {
    final provider = Provider.of<FinanceProvider>(context, listen: false);
    if (provider.wallets.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Dibutuhkan minimal 2 dompet untuk transfer saldo')),
      );
      return;
    }

    Wallet fromWallet = provider.wallets[0];
    Wallet toWallet = provider.wallets[1];
    final amountCtrl = TextEditingController();
    final noteCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('Transfer Antar Dompet'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Dari Dompet:', style: TextStyle(fontSize: 12, color: Colors.grey)),
                const SizedBox(height: 4),
                DropdownButtonFormField<Wallet>(
                  initialValue: fromWallet,
                  items: provider.wallets.map((w) {
                    return DropdownMenuItem(value: w, child: Text('${w.name} (${CurrencyHelper.formatCompact(w.balance)})'));
                  }).toList(),
                  onChanged: (v) {
                    if (v != null) setDialogState(() => fromWallet = v);
                  },
                ),
                const SizedBox(height: 12),
                const Text('Ke Dompet Tujuan:', style: TextStyle(fontSize: 12, color: Colors.grey)),
                const SizedBox(height: 4),
                DropdownButtonFormField<Wallet>(
                  initialValue: toWallet,
                  items: provider.wallets.map((w) {
                    return DropdownMenuItem(value: w, child: Text('${w.name} (${CurrencyHelper.formatCompact(w.balance)})'));
                  }).toList(),
                  onChanged: (v) {
                    if (v != null) setDialogState(() => toWallet = v);
                  },
                ),
                const SizedBox(height: 12),
                const Text('Nominal Transfer (Rp)', style: TextStyle(fontSize: 12, color: Colors.grey)),
                const SizedBox(height: 4),
                TextField(
                  controller: amountCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(hintText: '0', prefixText: 'Rp '),
                ),
                const SizedBox(height: 12),
                const Text('Catatan (Opsional)', style: TextStyle(fontSize: 12, color: Colors.grey)),
                const SizedBox(height: 4),
                TextField(
                  controller: noteCtrl,
                  decoration: const InputDecoration(hintText: 'Contoh: Top-up e-wallet'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
            ElevatedButton(
              onPressed: () async {
                if (fromWallet.id == toWallet.id) {
                  ScaffoldMessenger.of(ctx).showSnackBar(
                    const SnackBar(content: Text('Dompet asal dan tujuan tidak boleh sama!')),
                  );
                  return;
                }
                final amount = double.tryParse(amountCtrl.text.replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0.0;
                if (amount <= 0) return;

                final tx = TransactionModel(
                  walletId: fromWallet.id!,
                  toWalletId: toWallet.id,
                  type: 'transfer',
                  amount: amount,
                  date: DateTime.now(),
                  note: noteCtrl.text.trim().isEmpty ? 'Transfer ke ${toWallet.name}' : noteCtrl.text.trim(),
                );

                await provider.addTransaction(tx);
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('Kirim Transfer'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<FinanceProvider>(context);
    final wallets = provider.wallets;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dompet & Rekening'),
        actions: [
          IconButton(
            icon: const Icon(Icons.swap_horiz),
            tooltip: 'Transfer Saldo',
            onPressed: () => _showTransferDialog(context),
          ),
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: 'Tambah Dompet',
            onPressed: () => _showAddEditWalletDialog(context),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Total Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF5D4FE8), Color(0xFF7C5FC9)],
                ),
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(color: Colors.black.withValues(alpha: 0.15), blurRadius: 10, offset: const Offset(0, 4)),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Total Saldo Tersedia', style: TextStyle(color: Colors.white70, fontSize: 13)),
                  const SizedBox(height: 6),
                  Text(
                    CurrencyHelper.format(provider.totalBalance),
                    style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      ElevatedButton.icon(
                        onPressed: () => _showTransferDialog(context),
                        icon: const Icon(Icons.swap_horiz, size: 16),
                        label: const Text('Transfer Antar Akun'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white24,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        ),
                      ),
                      const Spacer(),
                      Text('${wallets.length} Akun Aktif', style: const TextStyle(color: Colors.white70, fontSize: 12)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Daftar Dompet & Rekening', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                TextButton.icon(
                  onPressed: () => _showAddEditWalletDialog(context),
                  icon: const Icon(Icons.add, size: 16),
                  label: const Text('Tambah'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...wallets.map((w) => _buildWalletCard(context, w, provider)),
          ],
        ),
      ),
    );
  }

  Widget _buildWalletCard(BuildContext context, Wallet wallet, FinanceProvider provider) {
    final color = Color(wallet.colorValue);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 6, offset: const Offset(0, 2)),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(IconHelper.getIcon(wallet.iconName), color: color, size: 28),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(wallet.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                if (wallet.accountNumber != null) ...[
                  const SizedBox(height: 2),
                  Text('No: ${wallet.accountNumber}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                ],
                const SizedBox(height: 6),
                Text(
                  CurrencyHelper.format(wallet.balance),
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: color),
                ),
              ],
            ),
          ),
          PopupMenuButton(
            icon: const Icon(Icons.more_vert, color: Colors.grey),
            onSelected: (val) {
              if (val == 'edit') {
                _showAddEditWalletDialog(context, wallet: wallet);
              } else if (val == 'delete') {
                if (provider.wallets.length <= 1) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Tidak dapat menghapus satu-satunya dompet')),
                  );
                  return;
                }
                provider.deleteWallet(wallet.id!);
              }
            },
            itemBuilder: (_) => [
              const PopupMenuItem(value: 'edit', child: Text('Edit')),
              const PopupMenuItem(value: 'delete', child: Text('Hapus', style: TextStyle(color: Colors.red))),
            ],
          ),
        ],
      ),
    );
  }
}
