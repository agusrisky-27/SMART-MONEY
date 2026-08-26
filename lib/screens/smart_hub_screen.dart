import 'package:flutter/material.dart';
import 'debts_screen.dart';
import 'savings_goals_screen.dart';
import 'calculators_screen.dart';
import 'mycontact_screen.dart';
import 'spending_map_screen.dart';

class SmartHubScreen extends StatelessWidget {
  const SmartHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Fitur Cerdas (Smart Hub)'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF5D4FE8), Color(0xFF7C5FC9)],
                ),
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.auto_awesome, color: Colors.amber, size: 24),
                      SizedBox(width: 8),
                      Text('Smart Money Toolkit', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Kumpulan fitur cerdas untuk membantu Anda merencanakan, memonitor utang-piutang, menghitung simulasi kredit, dan mencapai kebebasan finansial.',
                    style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.4),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const Text('Menu Alat Keuangan', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            _buildFeatureCard(
              context,
              title: 'Utang & Piutang (Debt Tracker)',
              description: 'Catat pinjaman uang yang terhubung dengan kontak buku telepon Anda',
              icon: Icons.handshake,
              color: const Color(0xFF43A047),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const DebtsScreen())),
            ),
            const SizedBox(height: 12),
            _buildFeatureCard(
              context,
              title: 'Target Menabung & 52-Week Challenge',
              description: 'Buat target impian (beli rumah, mobil, dana darurat) & tantangan 52 minggu',
              icon: Icons.savings,
              color: const Color(0xFF00897B),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SavingsGoalsScreen())),
            ),
            const SizedBox(height: 12),
            _buildFeatureCard(
              context,
              title: 'Kalkulator Finansial Interaktif',
              description: 'Kalkulator Dana Darurat, Simulasi Cicilan KPR, dan Estimasi Pajak PPh 21',
              icon: Icons.calculate,
              color: const Color(0xFF1976D2),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CalculatorsScreen())),
            ),
            const SizedBox(height: 12),
            _buildFeatureCard(
              context,
              title: 'Peta Pengeluaran (Geo-Tagging)',
              description: 'Lihat sebaran lokasi di mana Anda paling sering menghabiskan uang',
              icon: Icons.map,
              color: const Color(0xFFFB8C00),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SpendingMapScreen())),
            ),
            const SizedBox(height: 12),
            _buildFeatureCard(
              context,
              title: 'Buku Kontak (SQLite Contacts)',
              description: 'Kelola data relasi keuangan, no telepon, dan foto kontak',
              icon: Icons.contacts,
              color: const Color(0xFF8E24AA),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MyContactScreen())),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeatureCard(
    BuildContext context, {
    required String title,
    required String description,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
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
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  const SizedBox(height: 4),
                  Text(description, style: const TextStyle(fontSize: 12, color: Colors.grey, height: 1.3)),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
          ],
        ),
      ),
    );
  }
}
