import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import '../models/transaction_model.dart';
import '../models/category_model.dart';
import '../models/wallet_model.dart';
import '../providers/finance_provider.dart';
import '../utils/icon_helper.dart';
import '../utils/date_helper.dart';

class TransactionFormScreen extends StatefulWidget {
  final TransactionModel? transaction;
  final String? initialType; // 'expense', 'income', 'transfer'

  const TransactionFormScreen({
    super.key,
    this.transaction,
    this.initialType,
  });

  @override
  State<TransactionFormScreen> createState() => _TransactionFormScreenState();
}

class _TransactionFormScreenState extends State<TransactionFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late String _type; // 'expense', 'income', 'transfer'
  late TextEditingController _amountCtrl;
  late TextEditingController _noteCtrl;
  late TextEditingController _locationCtrl;
  
  Wallet? _selectedWallet;
  Wallet? _selectedToWallet;
  Category? _selectedCategory;
  DateTime _selectedDate = DateTime.now();
  TimeOfDay _selectedTime = TimeOfDay.now();
  String? _photoPath;
  double? _latitude;
  double? _longitude;
  bool _isSaving = false;

  bool get isEditing => widget.transaction != null;

  @override
  void initState() {
    super.initState();
    _type = widget.transaction?.type ?? widget.initialType ?? 'expense';
    _amountCtrl = TextEditingController(
      text: widget.transaction != null ? widget.transaction!.amount.toStringAsFixed(0) : '',
    );
    _noteCtrl = TextEditingController(text: widget.transaction?.note ?? '');
    _locationCtrl = TextEditingController(text: widget.transaction?.locationName ?? '');
    _photoPath = widget.transaction?.photoPath;
    _latitude = widget.transaction?.latitude;
    _longitude = widget.transaction?.longitude;

    if (widget.transaction != null) {
      _selectedDate = widget.transaction!.date;
      _selectedTime = TimeOfDay.fromDateTime(widget.transaction!.date);
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initDropdowns();
    });
  }

  void _initDropdowns() {
    final provider = Provider.of<FinanceProvider>(context, listen: false);
    if (provider.wallets.isNotEmpty) {
      setState(() {
        if (widget.transaction != null) {
          _selectedWallet = provider.wallets.firstWhere(
            (w) => w.id == widget.transaction!.walletId,
            orElse: () => provider.wallets.first,
          );
          if (widget.transaction!.toWalletId != null) {
            _selectedToWallet = provider.wallets.firstWhere(
              (w) => w.id == widget.transaction!.toWalletId,
              orElse: () => provider.wallets.length > 1 ? provider.wallets[1] : provider.wallets.first,
            );
          }
        } else {
          _selectedWallet = provider.wallets.first;
          if (provider.wallets.length > 1) {
            _selectedToWallet = provider.wallets[1];
          }
        }

        final categories = _type == 'income' ? provider.incomeCategories : provider.expenseCategories;
        if (categories.isNotEmpty) {
          if (widget.transaction?.categoryId != null) {
            _selectedCategory = categories.firstWhere(
              (c) => c.id == widget.transaction!.categoryId,
              orElse: () => categories.first,
            );
          } else {
            _selectedCategory = categories.first;
          }
        }
      });
    }
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _noteCtrl.dispose();
    _locationCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    if (source == ImageSource.camera) {
      final status = await Permission.camera.request();
      if (!status.isGranted) return;
    }
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: source, imageQuality: 70);
    if (picked != null) {
      setState(() => _photoPath = picked.path);
    }
  }

  void _showImageOptions() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Foto Struk / Bukti Transaksi', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 16),
              ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFFEDE7F6),
                  child: Icon(Icons.camera_alt, color: Color(0xFF7C5FC9)),
                ),
                title: const Text('Ambil Foto Kamera'),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.camera);
                },
              ),
              ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFFEDE7F6),
                  child: Icon(Icons.photo_library, color: Color(0xFF7C5FC9)),
                ),
                title: const Text('Pilih dari Galeri'),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.gallery);
                },
              ),
              if (_photoPath != null)
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFFFFEBEE),
                    child: Icon(Icons.delete, color: Colors.red),
                  ),
                  title: const Text('Hapus Foto', style: TextStyle(color: Colors.red)),
                  onTap: () {
                    Navigator.pop(context);
                    setState(() => _photoPath = null);
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _pickDateTime() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (pickedDate == null) return;

    if (!mounted) return;
    final pickedTime = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );

    setState(() {
      _selectedDate = pickedDate;
      if (pickedTime != null) {
        _selectedTime = pickedTime;
      }
    });
  }

  Future<void> _saveTransaction() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedWallet == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih dompet terlebih dahulu!')),
      );
      return;
    }

    if (_type == 'transfer' && _selectedToWallet == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih dompet tujuan transfer!')),
      );
      return;
    }

    if (_type == 'transfer' && _selectedWallet!.id == _selectedToWallet!.id) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Dompet asal dan tujuan tidak boleh sama!')),
      );
      return;
    }

    setState(() => _isSaving = true);

    final amount = double.tryParse(_amountCtrl.text.replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0.0;
    final dateTime = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      _selectedTime.hour,
      _selectedTime.minute,
    );

    final tx = TransactionModel(
      id: widget.transaction?.id,
      walletId: _selectedWallet!.id!,
      toWalletId: _type == 'transfer' ? _selectedToWallet?.id : null,
      categoryId: _type != 'transfer' ? _selectedCategory?.id : null,
      type: _type,
      amount: amount,
      date: dateTime,
      note: _noteCtrl.text.trim().isEmpty ? null : _noteCtrl.text.trim(),
      photoPath: _photoPath,
      latitude: _latitude,
      longitude: _longitude,
      locationName: _locationCtrl.text.trim().isEmpty ? null : _locationCtrl.text.trim(),
    );

    final provider = Provider.of<FinanceProvider>(context, listen: false);
    if (isEditing) {
      await provider.deleteTransaction(widget.transaction!);
      await provider.addTransaction(tx);
    } else {
      await provider.addTransaction(tx);
    }

    setState(() => _isSaving = false);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(isEditing ? 'Transaksi diperbarui' : 'Transaksi berhasil dicatat'),
          backgroundColor: const Color(0xFF7C5FC9),
          behavior: SnackBarBehavior.floating,
        ),
      );
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<FinanceProvider>(context);
    final categories = _type == 'income' ? provider.incomeCategories : provider.expenseCategories;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Transaksi' : 'Catat Transaksi'),
        actions: [
          TextButton(
            onPressed: _isSaving ? null : _saveTransaction,
            child: const Text('SIMPAN', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildTypeSelector(),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildAmountInput(),
                    const SizedBox(height: 16),
                    _buildWalletSelector(provider.wallets),
                    if (_type == 'transfer') ...[
                      const SizedBox(height: 16),
                      _buildToWalletSelector(provider.wallets),
                    ],
                    if (_type != 'transfer') ...[
                      const SizedBox(height: 16),
                      _buildCategorySelector(categories),
                    ],
                    const SizedBox(height: 16),
                    _buildDateTimeCard(),
                    const SizedBox(height: 16),
                    _buildNoteInput(),
                    const SizedBox(height: 16),
                    _buildLocationInput(),
                    const SizedBox(height: 16),
                    _buildReceiptPhotoCard(),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _isSaving ? null : _saveTransaction,
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          backgroundColor: _getTypeColor(),
                        ),
                        child: _isSaving
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                              )
                            : Text(
                                isEditing ? 'Update Transaksi' : 'Simpan Transaksi',
                                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getTypeColor() {
    switch (_type) {
      case 'expense':
        return const Color(0xFFE53935);
      case 'income':
        return const Color(0xFF43A047);
      case 'transfer':
        return const Color(0xFF1976D2);
      default:
        return const Color(0xFF7C5FC9);
    }
  }

  Widget _buildTypeSelector() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Expanded(child: _buildTypeButton('expense', 'Pengeluaran', Icons.arrow_upward, const Color(0xFFE53935))),
          const SizedBox(width: 8),
          Expanded(child: _buildTypeButton('income', 'Pemasukan', Icons.arrow_downward, const Color(0xFF43A047))),
          const SizedBox(width: 8),
          Expanded(child: _buildTypeButton('transfer', 'Transfer', Icons.swap_horiz, const Color(0xFF1976D2))),
        ],
      ),
    );
  }

  Widget _buildTypeButton(String typeKey, String label, IconData icon, Color color) {
    final isSelected = _type == typeKey;
    return GestureDetector(
      onTap: () {
        setState(() {
          _type = typeKey;
          final provider = Provider.of<FinanceProvider>(context, listen: false);
          final categories = _type == 'income' ? provider.incomeCategories : provider.expenseCategories;
          if (categories.isNotEmpty) {
            _selectedCategory = categories.first;
          }
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? color : color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color, width: isSelected ? 2 : 1),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 16, color: isSelected ? Colors.white : color),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : color,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAmountInput() {
    return Container(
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
          const Text('Nominal', style: TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.w500)),
          const SizedBox(height: 8),
          Row(
            children: [
              Text('Rp', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: _getTypeColor())),
              const SizedBox(width: 8),
              Expanded(
                child: TextFormField(
                  controller: _amountCtrl,
                  keyboardType: TextInputType.number,
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: _getTypeColor()),
                  decoration: const InputDecoration(
                    hintText: '0',
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                  ),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return 'Nominal tidak boleh kosong';
                    final num = double.tryParse(v.replaceAll(RegExp(r'[^0-9.]'), ''));
                    if (num == null || num <= 0) return 'Nominal harus lebih dari 0';
                    return null;
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildWalletSelector(List<Wallet> wallets) {
    return Container(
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
          Text(
            _type == 'transfer' ? 'Dari Dompet (Asal)' : 'Pilih Dompet / Akun',
            style: const TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<Wallet>(
            initialValue: _selectedWallet,
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.account_balance_wallet, color: Color(0xFF7C5FC9)),
            ),
            items: wallets.map((w) {
              return DropdownMenuItem<Wallet>(
                value: w,
                child: Text('${w.name} (Rp ${w.balance.toStringAsFixed(0)})'),
              );
            }).toList(),
            onChanged: (val) => setState(() => _selectedWallet = val),
          ),
        ],
      ),
    );
  }

  Widget _buildToWalletSelector(List<Wallet> wallets) {
    return Container(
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
          const Text('Ke Dompet (Tujuan Transfer)', style: TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.w500)),
          const SizedBox(height: 8),
          DropdownButtonFormField<Wallet>(
            initialValue: _selectedToWallet,
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.move_to_inbox, color: Color(0xFF1976D2)),
            ),
            items: wallets.map((w) {
              return DropdownMenuItem<Wallet>(
                value: w,
                child: Text('${w.name} (Rp ${w.balance.toStringAsFixed(0)})'),
              );
            }).toList(),
            onChanged: (val) => setState(() => _selectedToWallet = val),
          ),
        ],
      ),
    );
  }

  Widget _buildCategorySelector(List<Category> categories) {
    return Container(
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
          const Text('Kategori', style: TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.w500)),
          const SizedBox(height: 8),
          DropdownButtonFormField<Category>(
            initialValue: _selectedCategory,
            decoration: InputDecoration(
              prefixIcon: _selectedCategory != null
                  ? Icon(IconHelper.getIcon(_selectedCategory!.iconName), color: Color(_selectedCategory!.colorValue))
                  : const Icon(Icons.category, color: Color(0xFF7C5FC9)),
            ),
            items: categories.map((c) {
              return DropdownMenuItem<Category>(
                value: c,
                child: Row(
                  children: [
                    Icon(IconHelper.getIcon(c.iconName), color: Color(c.colorValue), size: 20),
                    const SizedBox(width: 8),
                    Text(c.name),
                  ],
                ),
              );
            }).toList(),
            onChanged: (val) => setState(() => _selectedCategory = val),
          ),
        ],
      ),
    );
  }

  Widget _buildDateTimeCard() {
    final dateTime = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      _selectedTime.hour,
      _selectedTime.minute,
    );

    return InkWell(
      onTap: _pickDateTime,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8, offset: const Offset(0, 2)),
          ],
        ),
        child: Row(
          children: [
            const Icon(Icons.calendar_today, color: Color(0xFF7C5FC9)),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Tanggal & Waktu', style: TextStyle(color: Colors.grey, fontSize: 12)),
                const SizedBox(height: 2),
                Text(
                  DateHelper.formatRelative(dateTime),
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                ),
              ],
            ),
            const Spacer(),
            const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  Widget _buildNoteInput() {
    return Container(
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
          const Text('Catatan (Opsional)', style: TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.w500)),
          const SizedBox(height: 8),
          TextFormField(
            controller: _noteCtrl,
            maxLines: 2,
            decoration: const InputDecoration(
              hintText: 'Contoh: Belanja mingguan di supermarket',
              prefixIcon: Icon(Icons.notes, color: Color(0xFF7C5FC9)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLocationInput() {
    return Container(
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
          const Text('Nama Lokasi / Tempat (Opsional)', style: TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.w500)),
          const SizedBox(height: 8),
          TextFormField(
            controller: _locationCtrl,
            decoration: InputDecoration(
              hintText: 'Contoh: Grand Lucky Mall, Restoran A',
              prefixIcon: const Icon(Icons.location_on, color: Color(0xFF7C5FC9)),
              suffixIcon: IconButton(
                icon: const Icon(Icons.my_location, color: Color(0xFF7C5FC9)),
                tooltip: 'Set default geo koordinat',
                onPressed: () {
                  setState(() {
                    _latitude = -8.5650;
                    _longitude = 115.0870;
                    if (_locationCtrl.text.isEmpty) {
                      _locationCtrl.text = 'Tabanan, Bali';
                    }
                  });
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Koordinat lokasi disematkan')),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReceiptPhotoCard() {
    return Container(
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
          const Text('Bukti Transaksi / Nota', style: TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.w500)),
          const SizedBox(height: 12),
          if (_photoPath != null && File(_photoPath!).existsSync())
            Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.file(
                    File(_photoPath!),
                    height: 150,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: GestureDetector(
                    onTap: () => setState(() => _photoPath = null),
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: const BoxDecoration(
                        color: Colors.black54,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.close, color: Colors.white, size: 18),
                    ),
                  ),
                ),
              ],
            )
          else
            OutlinedButton.icon(
              onPressed: _showImageOptions,
              icon: const Icon(Icons.camera_alt, color: Color(0xFF7C5FC9)),
              label: const Text('Lampirkan Foto Struk / Bukti', style: TextStyle(color: Color(0xFF7C5FC9))),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Color(0xFF7C5FC9)),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                minimumSize: const Size(double.infinity, 48),
              ),
            ),
        ],
      ),
    );
  }
}
