import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/finance_provider.dart';
import '../models/debt_model.dart';
import '../models/contact_model.dart';
import '../utils/currency_helper.dart';
import '../utils/date_helper.dart';
import 'contact_form_screen.dart';

class DebtsScreen extends StatefulWidget {
  const DebtsScreen({super.key});

  @override
  State<DebtsScreen> createState() => _DebtsScreenState();
}

class _DebtsScreenState extends State<DebtsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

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

  void _showAddDebtDialog(BuildContext context, {String initialType = 'receivable'}) {
    final provider = Provider.of<FinanceProvider>(context, listen: false);
    final contacts = provider.contacts;

    if (contacts.isEmpty) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('Buku Kontak Kosong'),
          content: const Text('Anda perlu menambahkan kontak terlebih dahulu untuk mencatat utang atau piutang.'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(ctx);
                Navigator.push(context, MaterialPageRoute(builder: (_) => const ContactFormScreen())).then((_) {
                  provider.refreshContacts();
                });
              },
              child: const Text('Tambah Kontak'),
            ),
          ],
        ),
      );
      return;
    }

    Contact selectedContact = contacts.first;
    String selectedType = initialType; // 'receivable' or 'payable'
    final amountCtrl = TextEditingController();
    final noteCtrl = TextEditingController();
    DateTime? dueDate = DateTime.now().add(const Duration(days: 14));

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text(selectedType == 'receivable' ? 'Catat Piutang (Orang Berutang)' : 'Catat Utang (Saya Berutang)'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Jenis Transaksi:', style: TextStyle(fontSize: 12, color: Colors.grey)),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: ChoiceChip(
                        label: const Text('Piutang (Saya Pinjamkan)'),
                        selected: selectedType == 'receivable',
                        selectedColor: const Color(0xFF43A047).withValues(alpha: 0.2),
                        onSelected: (val) {
                          if (val) setDialogState(() => selectedType = 'receivable');
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ChoiceChip(
                        label: const Text('Utang (Saya Meminjam)'),
                        selected: selectedType == 'payable',
                        selectedColor: const Color(0xFFE53935).withValues(alpha: 0.2),
                        onSelected: (val) {
                          if (val) setDialogState(() => selectedType = 'payable');
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                const Text('Pilih Kontak:', style: TextStyle(fontSize: 12, color: Colors.grey)),
                const SizedBox(height: 6),
                DropdownButtonFormField<Contact>(
                  initialValue: selectedContact,
                  items: contacts.map((c) {
                    return DropdownMenuItem(
                      value: c,
                      child: Text('${c.name} (${c.phone})'),
                    );
                  }).toList(),
                  onChanged: (v) {
                    if (v != null) setDialogState(() => selectedContact = v);
                  },
                ),
                const SizedBox(height: 14),
                const Text('Nominal (Rp):', style: TextStyle(fontSize: 12, color: Colors.grey)),
                const SizedBox(height: 6),
                TextField(
                  controller: amountCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(hintText: '0', prefixText: 'Rp '),
                ),
                const SizedBox(height: 14),
                const Text('Tanggal Jatuh Tempo:', style: TextStyle(fontSize: 12, color: Colors.grey)),
                const SizedBox(height: 6),
                InkWell(
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: dueDate ?? DateTime.now(),
                      firstDate: DateTime.now(),
                      lastDate: DateTime(2035),
                    );
                    if (picked != null) {
                      setDialogState(() => dueDate = picked);
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.calendar_today, size: 18, color: Color(0xFF7C5FC9)),
                        const SizedBox(width: 8),
                        Text(dueDate != null ? DateHelper.formatFull(dueDate!) : 'Pilih Tanggal'),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                const Text('Catatan Tambahan (Opsional):', style: TextStyle(fontSize: 12, color: Colors.grey)),
                const SizedBox(height: 6),
                TextField(
                  controller: noteCtrl,
                  decoration: const InputDecoration(hintText: 'Contoh: Pinjaman uang makan / patungan'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
            ElevatedButton(
              onPressed: () async {
                final amount = double.tryParse(amountCtrl.text.replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0.0;
                if (amount <= 0) return;

                final debt = DebtModel(
                  contactId: selectedContact.id!,
                  type: selectedType,
                  amount: amount,
                  dueDate: dueDate,
                  note: noteCtrl.text.trim().isEmpty ? null : noteCtrl.text.trim(),
                  createdAt: DateTime.now(),
                );

                await provider.addDebt(debt);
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
    final receivables = provider.debts.where((d) => d.type == 'receivable').toList();
    final payables = provider.debts.where((d) => d.type == 'payable').toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Utang & Piutang'),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: [
            Tab(text: 'Piutang (${receivables.where((d) => !d.isPaid).length})'),
            Tab(text: 'Utang (${payables.where((d) => !d.isPaid).length})'),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: 'Tambah Catatan',
            onPressed: () => _showAddDebtDialog(context, initialType: _tabController.index == 0 ? 'receivable' : 'payable'),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildSummaryHeader(provider),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildDebtList(receivables, provider, isReceivable: true),
                _buildDebtList(payables, provider, isReceivable: false),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddDebtDialog(context, initialType: _tabController.index == 0 ? 'receivable' : 'payable'),
        backgroundColor: const Color(0xFF7C5FC9),
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Tambah Catatan', style: TextStyle(color: Colors.white)),
      ),
    );
  }

  Widget _buildSummaryHeader(FinanceProvider provider) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFF43A047).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFF43A047).withValues(alpha: 0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Total Piutang (Akan Masuk)', style: TextStyle(fontSize: 11, color: Colors.grey)),
                  const SizedBox(height: 4),
                  Text(
                    CurrencyHelper.format(provider.totalReceivable),
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF43A047)),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFE53935).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE53935).withValues(alpha: 0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Total Utang (Harus Dibayar)', style: TextStyle(fontSize: 11, color: Colors.grey)),
                  const SizedBox(height: 4),
                  Text(
                    CurrencyHelper.format(provider.totalPayable),
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFFE53935)),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDebtList(List<DebtModel> list, FinanceProvider provider, {required bool isReceivable}) {
    if (list.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(isReceivable ? Icons.handshake_outlined : Icons.money_off, size: 64, color: Colors.grey),
              const SizedBox(height: 12),
              Text(
                isReceivable ? 'Belum ada catatan piutang' : 'Belum ada catatan utang',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 6),
              Text(
                isReceivable
                    ? 'Catat uang yang Anda pinjamkan ke teman atau keluarga'
                    : 'Catat uang yang Anda pinjam agar tidak lupa membayar tepat waktu',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.grey),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 80),
      itemCount: list.length,
      itemBuilder: (context, index) {
        final item = list[index];
        return _buildDebtCard(item, provider);
      },
    );
  }

  Widget _buildDebtCard(DebtModel debt, FinanceProvider provider) {
    final isPaid = debt.isPaid;
    final isReceivable = debt.type == 'receivable';
    final color = isPaid ? Colors.grey : (isReceivable ? const Color(0xFF43A047) : const Color(0xFFE53935));

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 6, offset: const Offset(0, 2)),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              children: [
                _buildContactAvatar(debt),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(debt.contactName ?? 'Kontak', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      if (debt.contactPhone != null)
                        Text(debt.contactPhone!, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      CurrencyHelper.format(debt.amount),
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: color,
                        decoration: isPaid ? TextDecoration.lineThrough : null,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        isPaid ? 'LUNAS' : (isReceivable ? 'BELUM DIBAYAR' : 'BELUM LUNAS'),
                        style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const Divider(height: 20),
            Row(
              children: [
                const Icon(Icons.event, size: 14, color: Colors.grey),
                const SizedBox(width: 4),
                Text(
                  debt.dueDate != null ? 'Jatuh Tempo: ${DateHelper.formatShort(debt.dueDate!)}' : 'Tanpa Jatuh Tempo',
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: () => provider.toggleDebtPaid(debt.id!, !isPaid),
                  icon: Icon(isPaid ? Icons.undo : Icons.check_circle, size: 16, color: isPaid ? Colors.grey : const Color(0xFF43A047)),
                  label: Text(isPaid ? 'Batalkan Lunas' : 'Tandai Lunas', style: TextStyle(color: isPaid ? Colors.grey : const Color(0xFF43A047), fontSize: 12)),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline, size: 18, color: Colors.red),
                  onPressed: () => provider.deleteDebt(debt.id!),
                ),
              ],
            ),
            if (debt.note != null && debt.note!.isNotEmpty) ...[
              const SizedBox(height: 4),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text('Catatan: ${debt.note}', style: const TextStyle(fontSize: 12, fontStyle: FontStyle.italic, color: Colors.black87)),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildContactAvatar(DebtModel debt) {
    if (debt.contactPhoto != null && File(debt.contactPhoto!).existsSync()) {
      return CircleAvatar(
        radius: 22,
        backgroundImage: FileImage(File(debt.contactPhoto!)),
      );
    }
    return CircleAvatar(
      radius: 22,
      backgroundColor: const Color(0xFFEDE7F6),
      child: Text(
        debt.contactName != null && debt.contactName!.isNotEmpty ? debt.contactName![0].toUpperCase() : '?',
        style: const TextStyle(color: Color(0xFF7C5FC9), fontWeight: FontWeight.bold, fontSize: 16),
      ),
    );
  }
}
