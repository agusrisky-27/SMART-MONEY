import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../models/transaction_model.dart';
import 'date_helper.dart';

class CsvHelper {
  static String generateTransactionsCsv(List<TransactionModel> transactions) {
    final StringBuffer buffer = StringBuffer();
    // CSV Header
    buffer.writeln('ID,Tanggal,Jenis,Kategori,Dompet,Tujuan Transfer,Nominal,Catatan,Lokasi');

    for (final tx in transactions) {
      final id = tx.id ?? '';
      final date = DateHelper.formatFull(tx.date);
      final type = tx.type == 'expense' ? 'Pengeluaran' : (tx.type == 'income' ? 'Pemasukan' : 'Transfer');
      final category = _escapeCsv(tx.categoryName ?? '-');
      final wallet = _escapeCsv(tx.walletName ?? '-');
      final toWallet = _escapeCsv(tx.toWalletName ?? '-');
      final amount = tx.amount.toStringAsFixed(0);
      final note = _escapeCsv(tx.note ?? '-');
      final location = _escapeCsv(tx.locationName ?? '-');

      buffer.writeln('$id,"$date","$type","$category","$wallet","$toWallet",$amount,"$note","$location"');
    }

    return buffer.toString();
  }

  static String _escapeCsv(String value) {
    return value.replaceAll('"', '""');
  }

  static Future<File> saveCsvFile(String csvContent) async {
    final directory = await getApplicationDocumentsDirectory();
    final fileName = 'SmartMoney_Laporan_${DateTime.now().millisecondsSinceEpoch}.csv';
    final file = File('${directory.path}/$fileName');
    return await file.writeAsString(csvContent);
  }
}
