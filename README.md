# Saffron — tema OJS

Tema jurnal untuk Open Journal Systems (OJS) 3.3, 3.4, dan 3.5 dengan gaya cerah: gradasi oranye-merah, top bar, header putih yang menempel di atas, hero di tengah, kotak *Call for Papers*, ubin tautan cepat, langkah prosedur publikasi, logo pengindeks yang bergulir, dan footer abu-abu gelap.

Saffron adalah *child theme* dari tema bawaan OJS (Default Theme). Halaman artikel, terbitan, formulir login, dan halaman lain tetap memakai markup bawaan OJS, lalu diberi gaya baru oleh Saffron.

## Instalasi

1. Masuk sebagai Administrator atau Journal Manager.
2. Pasang plugin dengan salah satu cara berikut:
   - **Lewat dasbor OJS:** buat paket `saffron.tar.gz` (lihat di bawah), lalu buka **Settings > Website > Plugins > Upload A New Plugin** dan unggah paket itu.
   - **Lewat server:** clone repositori ini ke folder `plugins/themes/saffron` di instalasi OJS:

     ```bash
     git clone https://github.com/mofauziddin-collab/Saffron-Theme.git plugins/themes/saffron
     ```
3. Aktifkan plugin **Saffron** di daftar plugin (kategori *Theme Plugins*).
4. Buka **Settings > Website > Appearance > Theme**, pilih **Saffron**, lalu simpan.

Pastikan plugin **Default Theme** tetap aktif, karena Saffron memakainya sebagai tema induk.

### Membuat paket `saffron.tar.gz`

OJS hanya menerima unggahan `.tar.gz` yang berisi folder `saffron`. File ZIP dari tombol *Download ZIP* GitHub tidak bisa langsung diunggah. Dari dalam folder repositori ini, jalankan:

```bash
git archive --format=tar.gz --prefix=saffron/ -o saffron.tar.gz HEAD
```

## Pengaturan tema

Semua pengaturan ada di **Settings > Website > Appearance > Theme** setelah Saffron dipilih:

| Pengaturan | Keterangan |
|---|---|
| Warna utama / warna akhir gradasi / warna footer | Default: `#EA580C`, `#DC2626`, `#485664` |
| Teks top bar | Baris kecil di atas menu. Kosong = tampilkan ISSN |
| Tagline & baris informasi beranda | Tampil di bawah judul jurnal di hero. Baris info kosong = ISSN otomatis |
| Call for papers: judul, teks, tautan | Isi kotak abu-abu di beranda. Teks boleh HTML sederhana |
| Daftar informasi jurnal | Satu baris per butir, format `Label: Isi`. Kosong = diambil dari pengaturan jurnal |
| Logo pengindeks | Satu baris per logo, format `URL gambar \| URL tautan \| nama` |
| Akreditasi SINTA: URL profil, peringkat (S1–S6), URL sertifikat, SK | Menampilkan menu **Akreditasi SINTA** di header, dengan lencana peringkat dan dropdown berisi info SK, tautan profil SINTA, dan sertifikat. Menu muncul jika URL profil atau URL sertifikat diisi |
| URL gambar logo atau lencana SINTA | Opsional. Gambar yang Anda unggah sendiri, tampil di hero beranda bersama status akreditasi dan SK. Kosong = lencana bawaan berisi peringkat. Lencana hero muncul jika menu SINTA aktif dan peringkat atau logo diisi |
| Nomor WhatsApp | Contoh `6281234567890`. Menampilkan tombol WhatsApp melayang |
| Facebook / Instagram / X / LinkedIn / YouTube | Ikon media sosial di footer |
| Bagian beranda | Centang bagian yang ingin ditampilkan |

Contoh isi **Logo pengindeks**:

```
https://jurnal.example.ac.id/public/site/logo-scholar.png | https://scholar.google.com/citations?user=XXXX | Google Scholar
https://jurnal.example.ac.id/public/site/logo-garuda.png | https://garuda.kemdikbud.go.id/journal/view/XXXX | GARUDA
```

## Yang diambil dari pengaturan OJS

- **Logo** di header: *Website > Appearance > Logo*. Jika tidak ada logo, nama jurnal tampil sebagai teks.
- **Menu utama** dan submenu (dropdown): *Website > Setup > Navigation* (menu *Primary Navigation Menu*).
- **Deskripsi jurnal** di bagian "Tentang Jurnal": *Journal > Masthead > Description* (OJS 3.4+: *Journal > Masthead*).
- **Gambar** di bagian "Tentang Jurnal": *Homepage Image*; jika kosong, *Journal Thumbnail*.
- **ISSN, penerbit, email**: pengaturan jurnal (Masthead / Contact).
- **Footer tambahan** (lisensi, statistik, dll.): *Website > Appearance > Page Footer*.
- **Blok sidebar** (templat, bahasa, dll.): tampil di samping konten; di beranda tampil sebagai kartu di bawah konten.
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
├── styles/saffron.css
├── js/saffron.js
└── locale/{en,en_US,id,id_ID}/locale.po
```

Ikon memakai Bootstrap Icons dan font Inter/Poppins dari CDN (jsdelivr dan Google Fonts).
