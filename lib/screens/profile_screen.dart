import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:provider/provider.dart';
import '../providers/finance_provider.dart';
import '../utils/csv_helper.dart';
import 'about_screen.dart';
import 'pin_lock_screen.dart';
import 'spending_map_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameCtrl;
  late TextEditingController _addressCtrl;
  late TextEditingController _emailCtrl;
  late TextEditingController _phoneCtrl;
  String? _photoPath;
  bool _isEditing = false;
  bool _isLoading = true;
  bool _isSaving = false;
  bool _isPinEnabled = false;

  static const String _keyName = 'profile_name';
  static const String _keyAddress = 'profile_address';
  static const String _keyEmail = 'profile_email';
  static const String _keyPhone = 'profile_phone';
  static const String _keyPhoto = 'profile_photo';

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController();
    _addressCtrl = TextEditingController();
    _emailCtrl = TextEditingController();
    _phoneCtrl = TextEditingController();
    _loadProfile();
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _addressCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _nameCtrl.text = prefs.getString(_keyName) ?? 'Agus Risky';
      _addressCtrl.text = prefs.getString(_keyAddress) ?? 'Tabanan, Bali';
      _emailCtrl.text = prefs.getString(_keyEmail) ?? 'agusrisky@smartmoney.id';
      _phoneCtrl.text = prefs.getString(_keyPhone) ?? '081234567890';
      _photoPath = prefs.getString(_keyPhoto);
      _isPinEnabled = prefs.getString(PinLockScreen.prefKey) != null;
      _isLoading = false;
    });
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyName, _nameCtrl.text.trim());
    await prefs.setString(_keyAddress, _addressCtrl.text.trim());
    await prefs.setString(_keyEmail, _emailCtrl.text.trim());
    await prefs.setString(_keyPhone, _phoneCtrl.text.trim());
    if (_photoPath != null) await prefs.setString(_keyPhoto, _photoPath!);

    setState(() {
      _isSaving = false;
      _isEditing = false;
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profil berhasil disimpan!'),
          backgroundColor: Color(0xFF7C5FC9),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _togglePinLock(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    if (value) {
      final pin = await _askNewPin();
      if (pin == null) return;
      await prefs.setString(PinLockScreen.prefKey, pin);
    } else {
      await prefs.remove(PinLockScreen.prefKey);
    }
    if (!mounted) return;
    setState(() => _isPinEnabled = value);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(value ? 'Kunci PIN aplikasi diaktifkan' : 'Kunci PIN dinonaktifkan'),
          backgroundColor: const Color(0xFF7C5FC9),
        ),
      );
    }
  }

  Future<String?> _askNewPin() {
    final formKey = GlobalKey<FormState>();
    String pin = '';

    Widget pinField(String label, {required FormFieldValidator<String> validator, ValueChanged<String>? onChanged}) {
      return TextFormField(
        decoration: InputDecoration(labelText: label),
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        maxLength: 4,
        obscureText: true,
        onChanged: onChanged,
        validator: validator,
      );
    }

    return showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Buat PIN'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              pinField(
                'PIN baru',
                onChanged: (v) => pin = v,
                validator: (v) => v?.length == 4 ? null : 'PIN harus 4 angka',
              ),
              pinField('Ulangi PIN', validator: (v) => v == pin ? null : 'PIN tidak sama'),
              const Text('PIN yang lupa tidak bisa dipulihkan.', style: TextStyle(fontSize: 12)),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () {
              if (formKey.currentState!.validate()) Navigator.pop(ctx, pin);
            },
            child: const Text('Simpan PIN'),
          ),
        ],
      ),
    );
  }

  Future<void> _exportDataCsv() async {
    final provider = Provider.of<FinanceProvider>(context, listen: false);
    final transactions = provider.allTransactions;

    if (transactions.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Belum ada transaksi untuk diekspor')),
      );
      return;
    }

    try {
      final csvString = CsvHelper.generateTransactionsCsv(transactions);
      final file = await CsvHelper.saveCsvFile(csvString);

      if (mounted) {
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            title: const Row(
              children: [
                Icon(Icons.check_circle, color: Colors.green),
                SizedBox(width: 8),
                Text('Ekspor Berhasil'),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Laporan ${transactions.length} transaksi berhasil disimpan ke file CSV:'),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(8)),
                  child: Text(file.path, style: const TextStyle(fontSize: 11, fontFamily: 'monospace')),
                ),
              ],
            ),
            actions: [
              ElevatedButton(onPressed: () => Navigator.pop(ctx), child: const Text('OK')),
            ],
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal mengekspor data: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    if (source == ImageSource.camera) {
      final status = await Permission.camera.request();
      if (!status.isGranted) return;
    }

    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(source: source, imageQuality: 80);
      if (picked != null) {
        setState(() => _photoPath = picked.path);
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_keyPhoto, picked.path);
      }
    } catch (e) {
      debugPrint('Error picking image: $e');
    }
  }

  void _showImageOptions() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Ubah Foto Profil', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            ListTile(
              leading: const CircleAvatar(backgroundColor: Color(0xFFEDE7F6), child: Icon(Icons.camera_alt, color: Color(0xFF7C5FC9))),
              title: const Text('Ambil Foto Kamera'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const CircleAvatar(backgroundColor: Color(0xFFEDE7F6), child: Icon(Icons.photo_library, color: Color(0xFF7C5FC9))),
              title: const Text('Pilih dari Galeri'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator(color: Color(0xFF7C5FC9))));
    }

    final provider = Provider.of<FinanceProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil & Pengaturan'),
        actions: [
          if (!_isEditing)
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => setState(() => _isEditing = true),
              tooltip: 'Edit Profil',
            )
          else ...[
            TextButton(
              onPressed: () {
                setState(() => _isEditing = false);
                _loadProfile();
              },
              child: const Text('Batal', style: TextStyle(color: Colors.white70)),
            ),
            TextButton(
              onPressed: _isSaving ? null : _saveProfile,
              child: const Text('Simpan', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ],
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildProfileHeader(),
            const SizedBox(height: 16),
            if (_isEditing)
              _buildEditForm()
            else ...[
              _buildStatsOverview(provider),
              const SizedBox(height: 16),
              _buildSettingsList(context),
            ],
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileHeader() {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF5D4FE8), Color(0xFF1A1A1A)],
        ),
      ),
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
      child: Column(
        children: [
          GestureDetector(
            onTap: _showImageOptions,
            child: Stack(
              children: [
                Container(
                  width: 96,
                  height: 96,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white24,
                    border: Border.all(color: Colors.white, width: 3),
                    image: _photoPath != null && File(_photoPath!).existsSync()
                        ? DecorationImage(image: FileImage(File(_photoPath!)), fit: BoxFit.cover)
                        : null,
                  ),
                  child: _photoPath == null || !File(_photoPath!).existsSync()
                      ? const Icon(Icons.person, size: 54, color: Colors.white70)
                      : null,
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      border: Border.all(color: const Color(0xFF7C5FC9), width: 2),
                    ),
                    child: const Icon(Icons.camera_alt, color: Color(0xFF7C5FC9), size: 16),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            _nameCtrl.text.isEmpty ? 'Nama Belum Diisi' : _nameCtrl.text,
            style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            _emailCtrl.text.isEmpty ? 'email@example.com' : _emailCtrl.text,
            style: const TextStyle(color: Colors.white70, fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsOverview(FinanceProvider provider) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(child: _buildMiniStat('${provider.wallets.length}', 'Dompet Aktif', Icons.wallet, const Color(0xFF7C5FC9))),
          const SizedBox(width: 10),
          Expanded(child: _buildMiniStat('${provider.allTransactions.length}', 'Transaksi', Icons.receipt, const Color(0xFF00897B))),
          const SizedBox(width: 10),
          Expanded(child: _buildMiniStat('${provider.savingsGoals.length}', 'Target Nabung', Icons.savings, const Color(0xFFFB8C00))),
        ],
      ),
    );
  }

  Widget _buildMiniStat(String value, String label, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 6, offset: const Offset(0, 2)),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 4),
          Text(value, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: color)),
          Text(label, style: const TextStyle(fontSize: 10, color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _buildSettingsList(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Pengaturan & Ekspor Data', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 6, offset: const Offset(0, 2)),
              ],
            ),
            child: Column(
              children: [
                ListTile(
                  leading: const CircleAvatar(backgroundColor: Color(0xFFE8F5E9), child: Icon(Icons.file_download, color: Colors.green)),
                  title: const Text('Ekspor Laporan Transaksi (CSV)'),
                  subtitle: const Text('Simpan seluruh riwayat keuangan ke file CSV / Excel', style: TextStyle(fontSize: 11)),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 14),
                  onTap: _exportDataCsv,
                ),
                const Divider(height: 1),
                SwitchListTile(
                  secondary: const CircleAvatar(backgroundColor: Color(0xFFEDE7F6), child: Icon(Icons.lock, color: Color(0xFF7C5FC9))),
                  title: const Text('Kunci Keamanan PIN'),
                  subtitle: const Text('Proteksi data keuangan saat membuka aplikasi', style: TextStyle(fontSize: 11)),
                  value: _isPinEnabled,
                  onChanged: _togglePinLock,
                  activeThumbColor: const Color(0xFF7C5FC9),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const CircleAvatar(backgroundColor: Color(0xFFE3F2FD), child: Icon(Icons.map, color: Colors.blue)),
                  title: const Text('Peta Pengeluaran & Merchant'),
                  subtitle: const Text('Buka peta persebaran transaksi belanja', style: TextStyle(fontSize: 11)),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 14),
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SpendingMapScreen())),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const CircleAvatar(backgroundColor: Color(0xFFFFF3E0), child: Icon(Icons.info, color: Colors.orange)),
                  title: const Text('Tentang Aplikasi & Developer'),
                  subtitle: const Text('Informasi versi 1.0.0 & CPMK pemrograman mobile', style: TextStyle(fontSize: 11)),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 14),
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AboutScreen())),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEditForm() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 6, offset: const Offset(0, 2)),
                ],
              ),
              child: Column(
                children: [
                  TextFormField(
                    controller: _nameCtrl,
                    decoration: const InputDecoration(labelText: 'Nama Lengkap', prefixIcon: Icon(Icons.person, color: Color(0xFF7C5FC9))),
                    validator: (v) => (v?.isEmpty ?? true) ? 'Nama tidak boleh kosong' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _phoneCtrl,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(labelText: 'Nomor Telepon', prefixIcon: Icon(Icons.phone, color: Color(0xFF7C5FC9))),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(labelText: 'Email', prefixIcon: Icon(Icons.email, color: Color(0xFF7C5FC9))),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _addressCtrl,
                    maxLines: 2,
                    decoration: const InputDecoration(labelText: 'Alamat', prefixIcon: Icon(Icons.location_on, color: Color(0xFF7C5FC9))),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _isSaving ? null : _saveProfile,
                icon: const Icon(Icons.save),
                label: const Text('Simpan Profil'),
                style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}