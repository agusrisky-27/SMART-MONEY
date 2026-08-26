import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../providers/finance_provider.dart';
import '../models/transaction_model.dart';
import '../utils/currency_helper.dart';
import '../utils/date_helper.dart';
import '../utils/icon_helper.dart';

class SpendingMapScreen extends StatefulWidget {
  const SpendingMapScreen({super.key});

  @override
  State<SpendingMapScreen> createState() => _SpendingMapScreenState();
}

class _SpendingMapScreenState extends State<SpendingMapScreen> {
  final MapController _mapController = MapController();
  TransactionModel? _selectedTx;

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<FinanceProvider>(context);
    final geoTransactions = provider.allTransactions
        .where((t) => t.latitude != null && t.longitude != null)
        .toList();

    final LatLng defaultCenter = geoTransactions.isNotEmpty
        ? LatLng(geoTransactions.first.latitude!, geoTransactions.first.longitude!)
        : const LatLng(-8.5650, 115.0870); // Tabanan / Bali fallback

    return Scaffold(
      appBar: AppBar(
        title: const Text('Peta Pengeluaran (Geo-Tag)'),
      ),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: defaultCenter,
              initialZoom: 13.0,
              onTap: (_, __) => setState(() => _selectedTx = null),
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.smart_money',
              ),
              MarkerLayer(
                markers: geoTransactions.map((tx) {
                  final isExpense = tx.type == 'expense';
                  final color = isExpense ? Colors.red : Colors.green;

                  return Marker(
                    point: LatLng(tx.latitude!, tx.longitude!),
                    width: 50,
                    height: 50,
                    child: GestureDetector(
                      onTap: () {
                        setState(() => _selectedTx = tx);
                      },
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: color,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 2),
                              boxShadow: const [
                                BoxShadow(color: Colors.black26, blurRadius: 4),
                              ],
                            ),
                            child: Icon(
                              IconHelper.getIcon(tx.categoryIcon ?? 'shopping_bag'),
                              color: Colors.white,
                              size: 16,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(4),
                              boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 2)],
                            ),
                            child: Text(
                              CurrencyHelper.formatCompact(tx.amount),
                              style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: color),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
          if (geoTransactions.isEmpty)
            Positioned(
              top: 20,
              left: 20,
              right: 20,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 6)],
                ),
                child: const Row(
                  children: [
                    Icon(Icons.info_outline, color: Color(0xFF7C5FC9)),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Belum ada transaksi dengan koordinat lokasi. Tambahkan koordinat saat mencatat transaksi baru!',
                        style: TextStyle(fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          if (_selectedTx != null)
            Positioned(
              bottom: 20,
              left: 20,
              right: 20,
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 10, offset: Offset(0, 4))],
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Color(_selectedTx!.categoryColor ?? 0xFF7C5FC9).withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        IconHelper.getIcon(_selectedTx!.categoryIcon ?? 'category'),
                        color: Color(_selectedTx!.categoryColor ?? 0xFF7C5FC9),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            _selectedTx!.locationName ?? _selectedTx!.categoryName ?? 'Transaksi',
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                          ),
                          Text(
                            DateHelper.formatRelative(_selectedTx!.date),
                            style: const TextStyle(fontSize: 12, color: Colors.grey),
                          ),
                          if (_selectedTx!.note != null)
                            Text(
                              _selectedTx!.note!,
                              style: const TextStyle(fontSize: 12, fontStyle: FontStyle.italic),
                            ),
                        ],
                      ),
                    ),
                    Text(
                      CurrencyHelper.format(_selectedTx!.amount),
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: _selectedTx!.type == 'expense' ? Colors.red : Colors.green,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
