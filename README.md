# Smart Money

Aplikasi Flutter untuk mengelola keuangan pribadi. Semua data disimpan di perangkat dengan SQLite, tanpa akun dan tanpa server.

## Fitur

- **Transaksi:** catat pengeluaran, pemasukan, dan transfer antar-dompet, lengkap dengan kategori, catatan, lokasi, dan foto struk. Riwayatnya bisa dicari dan disaring.
- **Dompet:** pisahkan saldo tunai, rekening bank, dan e-wallet.
- **Analisis:** grafik batang dan lingkaran, anggaran bulanan per kategori dengan tanda bila terlampaui, dan evaluasi aturan 50/30/20.
- **Utang dan piutang:** terhubung ke buku kontak di dalam aplikasi.
- **Target menabung:** target dengan nominal, dan tantangan menabung 52 minggu.
- **Kalkulator:** dana darurat, cicilan KPR, dan perkiraan pajak PPh 21.
- **Peta pengeluaran:** menampilkan transaksi yang memiliki titik lokasi di OpenStreetMap.
- **Profil:** ekspor transaksi ke CSV dan kunci aplikasi dengan PIN 4 angka.
- **Artikel:** bacaan singkat tentang keuangan, isinya sudah tertanam di aplikasi.

## Kebutuhan

- Flutter 3.38.4 atau lebih baru, dengan Dart 3.11 atau lebih baru
- Android Studio (Android SDK) untuk Android, atau Xcode untuk iOS
- Internet hanya untuk peta dan gambar artikel

## Instalasi dan menjalankan

```bash
git clone https://github.com/agusrisky-27/SMART-MONEY.git
cd SMART-MONEY
flutter pub get
flutter run
```

`flutter run` memerlukan emulator yang menyala atau HP yang tersambung. Lihat daftarnya dengan `flutter devices`.

Saat pertama dibuka, aplikasi mengisi contoh dompet, kategori, transaksi, anggaran, dan target tabungan.

## Pengujian

```bash
flutter analyze
flutter test
```

## Batasan

- Tombol lokasi di form transaksi memakai koordinat tetap di Tabanan, Bali, belum membaca GPS.
- PIN hanya mengunci layar. Data di perangkat tidak dienkripsi, dan PIN yang lupa tidak bisa dipulihkan.
- Di iOS, keterangan izin kamera dan galeri belum ada di `ios/Runner/Info.plist`, jadi fitur foto belum bisa dipakai.
- Folder web, Windows, dan Linux berasal dari kerangka Flutter. Penyimpanan `sqflite` di aplikasi ini belum mendukung ketiganya.
- Hasil kalkulator pajak dan KPR adalah perkiraan, bukan acuan resmi.

## Struktur folder

- `lib/screens/`: tampilan
- `lib/providers/`: state aplikasi
- `lib/database/`: tabel dan akses SQLite
- `lib/models/`: bentuk data
- `lib/utils/`: kalkulator, format mata uang dan tanggal, ekspor CSV
- `test/`: pengujian otomatis
