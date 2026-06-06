class NewsArticle {
  final String id;
  final String title;
  final String summary;
  final String category;
  final String imageUrl;
  final String source;
  final String publishedAt;
  final String content;
  final String tag;

  const NewsArticle({
    required this.id,
    required this.title,
    required this.summary,
    required this.category,
    required this.imageUrl,
    required this.source,
    required this.publishedAt,
    required this.content,
    required this.tag,
  });
}

class NewsData {
  static const List<NewsArticle> articles = [
    NewsArticle(
      id: '1',
      title: 'Tips Mengelola Keuangan Pribadi di Era Digital',
      summary: 'Pelajari cara terbaik mengatur pengeluaran dan tabungan dengan teknologi modern yang membantu Anda mencapai kebebasan finansial.',
      category: 'Tips Keuangan',
      imageUrl: 'https://images.unsplash.com/photo-1554224155-6726b3ff858f?w=800',
      source: 'Smart Money',
      publishedAt: '3 Mei 2026',
      tag: 'TIPS',
      content: '''Mengelola keuangan di era digital kini semakin mudah dengan hadirnya berbagai aplikasi dan tools. Berikut adalah beberapa tips yang bisa Anda terapkan:

1. **Buat Anggaran Bulanan**
Catat semua pemasukan dan pengeluaran Anda setiap bulan. Gunakan metode 50/30/20: 50% untuk kebutuhan, 30% keinginan, dan 20% tabungan.

2. **Gunakan Aplikasi Keuangan**
Manfaatkan aplikasi seperti Smart Money untuk mencatat transaksi secara otomatis dan mendapatkan laporan keuangan real-time.

3. **Investasi Sejak Dini**
Mulailah berinvestasi meskipun dengan nominal kecil. Reksa dana, saham, atau emas bisa menjadi pilihan yang tepat untuk pemula.

4. **Dana Darurat**
Selalu sisihkan dana darurat minimal 3-6 bulan pengeluaran sebagai jaring pengaman finansial.

5. **Hindari Utang Konsumtif**
Bedakan antara utang produktif dan konsumtif. Utang untuk modal usaha atau aset produktif lebih baik daripada utang untuk barang konsumsi.''',
    ),
    NewsArticle(
      id: '2',
      title: 'Investasi Cerdas: Mulai dari Reksa Dana untuk Pemula',
      summary: 'Reksa dana menjadi instrumen investasi terpopuler bagi milenial karena kemudahan akses dan risiko yang terukur untuk pertumbuhan aset.',
      category: 'Investasi',
      imageUrl: 'https://images.unsplash.com/photo-1611974789855-9c2a0a7236a3?w=800',
      source: 'Smart Money',
      publishedAt: '2 Mei 2026',
      tag: 'INVESTASI',
      content: '''Reksa dana adalah wadah yang dipergunakan untuk menghimpun dana dari masyarakat pemodal untuk selanjutnya diinvestasikan dalam Portofolio Efek oleh Manajer Investasi.

**Keuntungan Reksa Dana:**
- Modal awal yang terjangkau, bisa mulai dari Rp 10.000
- Dikelola oleh profesional (Manajer Investasi)
- Diversifikasi portofolio otomatis
- Likuiditas tinggi
- Transparansi pengelolaan

**Jenis Reksa Dana:**
1. Reksa Dana Pasar Uang - Risiko rendah, cocok untuk dana darurat
2. Reksa Dana Pendapatan Tetap - Risiko menengah, return lebih tinggi
3. Reksa Dana Campuran - Kombinasi saham dan obligasi
4. Reksa Dana Saham - Risiko tinggi, potensi return tertinggi

**Tips Memilih Reksa Dana:**
Perhatikan track record Manajer Investasi, biaya pengelolaan, dan sesuaikan dengan profil risiko Anda.''',
    ),
    NewsArticle(
      id: '3',
      title: 'BI Rate Turun: Dampak Positif bagi Kredit Rumah',
      summary: 'Bank Indonesia menurunkan suku bunga acuan yang berdampak langsung pada cicilan KPR dan kredit kendaraan bermotor di seluruh Indonesia.',
      category: 'Berita Ekonomi',
      imageUrl: 'https://images.unsplash.com/photo-1560518883-ce09059eeffa?w=800',
      source: 'Smart Money',
      publishedAt: '1 Mei 2026',
      tag: 'EKONOMI',
      content: '''Bank Indonesia (BI) kembali menurunkan suku bunga acuan (BI Rate) sebesar 25 basis poin. Keputusan ini memberikan angin segar bagi para debitur kredit properti dan kendaraan bermotor.

**Dampak Penurunan BI Rate:**

Bagi peminjam KPR:
- Cicilan bulanan berpotensi turun
- Daya beli masyarakat meningkat
- Aktivitas properti diperkirakan meningkat

Bagi ekonomi makro:
- Mendorong konsumsi masyarakat
- Meningkatkan investasi sektor riil
- Membantu pertumbuhan UMKM

**Apa yang Harus Dilakukan?**
Jika Anda memiliki KPR dengan bunga floating, segera hubungi bank untuk renegoisasi suku bunga. Ini adalah momentum yang tepat untuk refinancing KPR Anda ke bunga yang lebih rendah.''',
    ),
    NewsArticle(
      id: '4',
      title: 'Strategi Menabung 52 Minggu untuk Capai Target Finansial',
      summary: 'Tantangan menabung 52 minggu terbukti efektif membangun kebiasaan finansial yang sehat dan mengumpulkan jutaan rupiah dalam setahun.',
      category: 'Tips Keuangan',
      imageUrl: 'https://images.unsplash.com/photo-1579621970563-ebec7560ff3e?w=800',
      source: 'Smart Money',
      publishedAt: '30 Apr 2026',
      tag: 'TABUNGAN',
      content: '''Tantangan 52 Minggu adalah metode menabung yang populer untuk membangun kebiasaan menyisihkan uang secara konsisten sepanjang tahun.

**Cara Kerja Tantangan 52 Minggu:**
- Minggu 1: Tabung Rp 10.000
- Minggu 2: Tabung Rp 20.000
- Minggu 3: Tabung Rp 30.000
- ... dan seterusnya hingga minggu ke-52

**Total yang Terkumpul:**
Di akhir tahun, Anda akan memiliki total sekitar Rp 13.780.000!

**Variasi Tantangan:**
1. Metode Terbalik - Mulai dari minggu ke-52 (Rp 520.000) lalu turun
2. Metode Acak - Pilih jumlah secara acak setiap minggu
3. Metode Harian - Sisihkan nominal lebih kecil setiap hari

**Tips Sukses:**
- Otomatisasi transfer ke rekening tabungan
- Gunakan rekening terpisah untuk tabungan
- Rayakan pencapaian kecil sebagai motivasi''',
    ),
    NewsArticle(
      id: '5',
      title: 'UMKM Digital: Peluang Bisnis Sampingan yang Menguntungkan',
      summary: 'Perkembangan e-commerce membuka peluang luar biasa bagi pelaku UMKM digital untuk meraih penghasilan tambahan yang signifikan.',
      category: 'Bisnis',
      imageUrl: 'https://images.unsplash.com/photo-1556742049-0cfed4f6a45d?w=800',
      source: 'Smart Money',
      publishedAt: '29 Apr 2026',
      tag: 'BISNIS',
      content: '''Di era digital ini, memulai bisnis sampingan semakin mudah dan tidak memerlukan modal besar. Berikut peluang UMKM digital yang menjanjikan:

**Ide Bisnis Digital:**

1. **Dropshipping** - Jual produk tanpa stok, modal minim
2. **Konten Kreator** - YouTube, Instagram, TikTok
3. **Freelance Digital** - Desain, programming, penulisan
4. **Kursus Online** - Jual keahlian Anda
5. **Afiliasi Marketing** - Komisi dari setiap penjualan

**Tips Memulai:**
- Identifikasi keahlian atau passion Anda
- Riset pasar dan kompetitor
- Mulai dengan modal kecil, skalakan perlahan
- Manfaatkan media sosial untuk pemasaran gratis
- Bangun personal brand yang kuat

**Platform yang Bisa Dimanfaatkan:**
Tokopedia, Shopee, Lazada untuk jualan online. Instagram, TikTok untuk pemasaran. Fiverr, Upwork untuk freelance.''',
    ),
    NewsArticle(
      id: '6',
      title: 'Pajak Penghasilan 2026: Perubahan yang Perlu Anda Ketahui',
      summary: 'Pemerintah melakukan beberapa penyesuaian tarif pajak penghasilan yang berdampak pada kewajiban pajak karyawan dan wirausahawan.',
      category: 'Pajak',
      imageUrl: 'https://images.unsplash.com/photo-1554224154-26032ffc0d07?w=800',
      source: 'Smart Money',
      publishedAt: '28 Apr 2026',
      tag: 'PAJAK',
      content: '''Setiap awal tahun, penting untuk memahami perubahan regulasi pajak yang berlaku. Berikut update pajak penghasilan terbaru:

**Tarif PPh Orang Pribadi:**
- s.d. Rp 60 juta: 5%
- Rp 60 juta - Rp 250 juta: 15%
- Rp 250 juta - Rp 500 juta: 25%
- Rp 500 juta - Rp 5 miliar: 30%
- Di atas Rp 5 miliar: 35%

**PTKP (Penghasilan Tidak Kena Pajak):**
- Wajib pajak sendiri: Rp 54.000.000/tahun
- Tambahan kawin: Rp 4.500.000
- Tambahan anak (max 3): Rp 4.500.000/anak

**Tips Optimasi Pajak:**
- Manfaatkan pengurangan biaya jabatan
- Investasi di instrumen pajak efisien (sukuk, obligasi negara)
- Catat semua pengeluaran yang bisa dijadikan pengurang pajak
- Konsultasikan dengan konsultan pajak jika diperlukan''',
    ),
  ];
}