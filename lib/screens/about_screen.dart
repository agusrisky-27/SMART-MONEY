import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  final MapController _mapController = MapController();

  static const LatLng _homeLocation = LatLng(-8.5650, 115.0870); // Tabanan, Bali

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tentang Smart Money')),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildAppHeader(),
            _buildAppInfo(),
            _buildFeatures(),
            _buildMapSection(),
            _buildDeveloperCard(),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildAppHeader() {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF5D4FE8), Color(0xFF1A1A1A)],
        ),
      ),
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(color: Colors.black.withValues(alpha: 0.15), blurRadius: 20, spreadRadius: 2),
              ],
            ),
            child: const Icon(Icons.account_balance_wallet, size: 60, color: Color(0xFF7C5FC9)),
          ),
          const SizedBox(height: 16),
          const Text(
            'Smart Money',
            style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold, letterSpacing: 1),
          ),
          const SizedBox(height: 6),
          const Text(
            'Aplikasi Pengelolaan Keuangan Pribadi Cerdas',
            style: TextStyle(color: Colors.white70, fontSize: 14),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white24,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text('Versi 2.0.0 (Smart Edition)', style: TextStyle(color: Colors.white, fontSize: 13)),
          ),
        ],
      ),
    );
  }

  Widget _buildAppInfo() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 8, offset: const Offset(0, 2)),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Tentang Smart Money', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            const Text(
              'Smart Money adalah platform all-in-one pengelolaan finansial pribadi. '
              'Mendukung pencatatan transaksi multi-dompet, analisis grafik keuangan dengan fl_chart, '
              'evaluasi pola hidup 50/30/20, pelacak utang-piutang terintegrasi buku kontak, '
              'target tabungan 52 minggu, dan simulasi kalkulator kredit/pajak.',
              style: TextStyle(fontSize: 14, color: Color(0xFF424242), height: 1.6),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _buildStatChip('Flutter 3.41', Icons.phone_android, Colors.blue),
                _buildStatChip('SQLite v2', Icons.storage, Colors.orange),
                _buildStatChip('Provider State', Icons.sync, Colors.purple),
                _buildStatChip('fl_chart', Icons.pie_chart, Colors.teal),
                _buildStatChip('OpenStreetMap', Icons.map, Colors.green),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatChip(String label, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(label, style: TextStyle(fontSize: 12, color: color, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  Widget _buildFeatures() {
    final features = [
      ('💵 Multi-Dompet', 'Kelola tunai, rekening bank, & e-wallet'),
      ('📊 Grafik & Analisis', 'Pie Chart & Bar Chart pengeluaran'),
      ('🎯 Smart Budgeting', 'Batas anggaran bulanan & alert over-budget'),
      ('🤝 Utang & Piutang', 'Debt tracker terhubung ke Buku Kontak SQLite'),
      ('🏆 Target Menabung', 'Financial goal & tantangan 52 minggu'),
      ('🧮 Kalkulator Finansial', 'Dana darurat, KPR properti, & PPh 21'),
      ('📍 Peta Pengeluaran', 'Geo-tagging lokasi transaksi belanja'),
      ('🔒 Keamanan & CSV', 'Kunci PIN & ekspor data transaksi'),
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 8, offset: const Offset(0, 2)),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Fitur Lengkap Smart Money', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            ...features.map((f) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: const Color(0xFFEDE7F6),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Center(child: Text(f.$1.substring(0, 2), style: const TextStyle(fontSize: 18))),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(f.$1.substring(3), style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                        Text(f.$2, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                      ],
                    ),
                  ),
                  const Icon(Icons.check_circle, color: Color(0xFF7C5FC9), size: 18),
                ],
              ),
            )),
          ],
        ),
      ),
    );
  }

  Widget _buildMapSection() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 8, offset: const Offset(0, 2)),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 16, 20, 12),
              child: Row(
                children: [
                  Icon(Icons.location_on, color: Color(0xFF7C5FC9)),
                  SizedBox(width: 8),
                  Text('Peta Lokasi Pengembang', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
            ClipRRect(
              borderRadius: const BorderRadius.vertical(bottom: Radius.circular(16)),
              child: SizedBox(
                height: 220,
                child: FlutterMap(
                  mapController: _mapController,
                  options: const MapOptions(
                    initialCenter: _homeLocation,
                    initialZoom: 14.0,
                  ),
                  children: [
                    TileLayer(
                      urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.example.smart_money',
                    ),
                    const MarkerLayer(
                      markers: [
                        Marker(
                          point: _homeLocation,
                          width: 60,
                          height: 60,
                          child: Column(
                            children: [
                              Icon(Icons.location_pin, color: Colors.red, size: 36),
                              Text(
                                'Bali',
                                style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF7C5FC9)),
                              ),
                            ],
                          ),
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
    );
  }

  Widget _buildDeveloperCard() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF5D4FE8), Color(0xFF1A1A1A)],
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Dikembangkan untuk', style: TextStyle(color: Colors.white70, fontSize: 13)),
            SizedBox(height: 4),
            Text('Smart Money App', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
            SizedBox(height: 8),
            Text('Tugas Akhir / Project Pemrograman Mobile', style: TextStyle(color: Colors.white70, fontSize: 13)),
            SizedBox(height: 4),
            Text('CPMK101 • CPMK102 • CPMK103 • CPMK104', style: TextStyle(color: Colors.white60, fontSize: 11)),
            SizedBox(height: 12),
            Text('© 2026 Smart Money. All rights reserved.', style: TextStyle(color: Colors.white38, fontSize: 11)),
          ],
        ),
      ),
    );
  }
}