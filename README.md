# Saffron — tema OJS

Tema jurnal untuk Open Journal Systems (OJS) 3.3, 3.4, dan 3.5 dengan tata letak khas penerbit ilmiah: bar atas putih, banner judul jurnal, bar menu gelap dengan kotak pencarian, sampul terbitan di samping informasi jurnal, daftar artikel dengan abstrak yang bisa dibuka, dan kolom samping berisi artikel terbaru.

Saffron adalah *child theme* dari tema bawaan OJS (Default Theme). Halaman artikel, terbitan, formulir login, dan halaman lain tetap memakai markup bawaan OJS, lalu diberi gaya baru oleh Saffron. Di halaman artikel, `saffron.js` memindahkan berkas PDF, tanggal terbit, dan sampul ke posisi baru.

## Instalasi

1. Masuk sebagai Administrator atau Journal Manager.
2. Pasang plugin dengan salah satu cara berikut:
   - **Lewat dasbor OJS:** unduh `saffron.tar.gz` dari halaman [Releases](https://github.com/mofa-techno/Saffron-Theme/releases/latest), lalu buka **Settings > Website > Plugins > Upload A New Plugin** dan unggah paket itu.
   - **Lewat server:** clone repositori ini ke folder `plugins/themes/saffron` di instalasi OJS:

     ```bash
     git clone https://github.com/mofa-techno/Saffron-Theme.git plugins/themes/saffron
     ```
3. Aktifkan plugin **Saffron** di daftar plugin (kategori *Theme Plugins*).
4. Buka **Settings > Website > Appearance > Theme**, pilih **Saffron**, lalu simpan.

Pastikan plugin **Default Theme** tetap aktif, karena Saffron memakainya sebagai tema induk.

### Membuat paket `saffron.tar.gz` sendiri

OJS hanya menerima unggahan `.tar.gz` yang berisi folder `saffron`. File ZIP dari tombol *Download ZIP* GitHub tidak bisa langsung diunggah. Dari dalam folder repositori ini, jalankan:

```bash
git archive --format=tar.gz --prefix=saffron/ -o saffron.tar.gz HEAD
```

## Pengaturan tema

Semua pengaturan ada di **Settings > Website > Appearance > Theme** setelah Saffron dipilih:

| Pengaturan | Keterangan |
|---|---|
| Warna utama | Banner judul jurnal dan footer. Default `#2C3E62` |
| Warna tautan dan tombol | Default `#0B6FAE` |
| Warna bar menu | Default `#22304A` |
| Latar banner jurnal | Otomatis (putih jika ada logo), warna utama, atau putih |
| Daftar artikel terbaru dan paling dibaca | Lima artikel terakhir dan lima artikel yang paling banyak dibaca setahun terakhir, di kolom samping. Data "Paling Dibaca" diperbarui sekali sehari. Bisa diurutkan menurut tanggal atau menurut terbitan, atau disembunyikan |
| Urutan artikel dalam terbitan | Menurut nomor halaman (default) atau urutan manual di menu Issues |
| Tombol Crossmark | Di atas judul artikel yang punya DOI. *Otomatis* (default) = tampil hanya jika DOI artikel sudah terdaftar dengan data Crossmark di Crossref; bisa juga selalu tampil atau disembunyikan |
| Sitasi Dimensions | Jumlah sitasi di halaman artikel yang punya DOI: selalu tampil (default), hanya jika sudah disitasi, atau disembunyikan |
| Teks top bar | Baris kecil di bar putih paling atas. Kosong = nama penerbit |
| Tagline & baris informasi banner | Tampil di sisi kanan banner. Pisahkan beberapa informasi dengan tanda `\|`. Kosong = ISSN otomatis |
| Call for papers: judul, teks, tautan | Isi kotak call for papers di beranda. Teks boleh HTML sederhana |
| Daftar informasi jurnal | Satu baris per butir, format `Label: Isi`. Kosong = diambil dari tabel dua kolom di deskripsi jurnal; jika tidak ada, dari pengaturan jurnal |
| Logo pengindeks | Satu baris per logo, format `URL gambar \| URL tautan \| nama` |
| Akreditasi SINTA: URL profil, peringkat (S1–S6), URL sertifikat, SK | Menampilkan menu **Akreditasi SINTA** di header, dengan lencana peringkat dan dropdown berisi info SK, tautan profil SINTA, dan sertifikat. Menu muncul jika URL profil atau URL sertifikat diisi |
| URL gambar logo atau lencana SINTA | Opsional. Gambar yang Anda unggah sendiri, tampil di kolom samping beranda bersama status akreditasi dan SK. Kosong = lencana bawaan berisi peringkat. Lencana ini muncul jika menu SINTA aktif dan peringkat atau logo diisi |
| Nomor WhatsApp | Contoh `6281234567890`. Menampilkan tombol WhatsApp melayang |
| Facebook / Instagram / X / LinkedIn / YouTube | Tautan media sosial di footer |
| Bagian beranda | Centang bagian yang ingin ditampilkan |

Contoh isi **Logo pengindeks**:

```
https://jurnal.example.ac.id/public/site/logo-scholar.png | https://scholar.google.com/citations?user=XXXX | Google Scholar
https://jurnal.example.ac.id/public/site/logo-garuda.png | https://garuda.kemdikbud.go.id/journal/view/XXXX | GARUDA
```

### Memperbarui dari versi 1.x

Warna lama yang pernah disimpan tetap dipakai. Untuk memakai palet baru, isi ketiga warna di atas secara manual. Setelah memperbarui berkas, kosongkan cache di **Administration > Clear Template Cache** dan **Clear Data Caches**.

## Yang diambil dari pengaturan OJS

- **Logo** di banner: *Website > Appearance > Logo*. Gambar lebar (minimal 700px dan sedikitnya 3,5 kali tingginya) otomatis tampil penuh sebagai banner. Jika tidak ada logo, singkatan dan nama jurnal tampil sebagai teks.
- **Sampul** di beranda: sampul terbitan terkini; jika kosong, *Journal Thumbnail*; jika kosong juga, sampul polos berisi nama jurnal.
- **Menu utama** dan submenu (dropdown): *Website > Setup > Navigation* (menu *Primary Navigation Menu*).
- **Deskripsi jurnal** di bagian "Tentang Jurnal": *Journal > Masthead > Description* (OJS 3.4+: *Journal > Masthead*).
- **Gambar** di bagian "Tentang Jurnal": *Homepage Image*.
- **Gambar abstrak** di daftar artikel: *Cover Image* pada publikasi artikel.
- **Gambar pratinjau** saat tautan dibagikan: *Cover Image* artikel; jika kosong, sampul terbitan, lalu *Journal Thumbnail*.
- **Artikel Terkait** di halaman artikel: artikel lain dengan kata kunci yang sama.
- **ISSN, penerbit, email**: pengaturan jurnal (Masthead / Contact).
- **Footer tambahan** (lisensi, statistik, dll.): *Website > Appearance > Page Footer*.
- **Blok sidebar** (templat, bahasa, dll.): tampil di kolom samping semua halaman.
- **Jumlah pengumuman** di beranda: *Website > Setup > Announcements*.

## Struktur file

```
saffron/
├── index.php                  memuat kelas plugin sesuai versi OJS
├── SaffronThemePlugin.php     kelas untuk OJS 3.4+
├── legacy/SaffronThemePlugin.php  kelas untuk OJS 3.3
├── SaffronThemeTrait.php      logika tema (opsi, warna, data template)
├── templates/frontend/components/header.tpl
├── templates/frontend/components/footer.tpl
├── templates/frontend/pages/indexJournal.tpl
├── templates/frontend/pages/issueArchive.tpl
├── templates/frontend/objects/article_summary.tpl
├── styles/saffron.css
├── js/saffron.js
└── locale/{en,en_US,id,id_ID}/locale.po
```

Ikon memakai Bootstrap Icons dan font Inter/Poppins dari CDN (jsdelivr dan Google Fonts).
