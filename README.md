# 🍲 Malay Heritage Recipes (Resep Warisan Melayu)

[![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white)](https://dart.dev)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg?style=for-the-badge)](https://opensource.org/licenses/MIT)

**Malay Heritage Recipes** adalah sebuah aplikasi Flutter premium yang dirancang untuk melestarikan dan memperkenalkan kekayaan kuliner warisan Nusantara, khususnya hidangan tradisional Melayu. Aplikasi ini memadukan estetika desain modern dengan sentuhan budaya klasik melalui palet warna tradisional (*Burgundy*, *Royal Gold*, *Forest Green*, dan *Coconut Cream*) serta tipografi yang elegan.

Aplikasi ini tidak hanya menyajikan daftar resep masakan, tetapi juga mengajak pengguna untuk menelusuri latar belakang sejarah, budaya, dan asal-usul wilayah dari setiap hidangan.

---

## ✨ Fitur Utama

- 📖 **Ensiklopedia Kuliner Tradisional**: Telusuri hidangan berdasarkan kategori makanan dan provinsi/negeri asal di Malaysia/Nusantara.
- 📜 **Latar Belakang Sejarah & Budaya**: Setiap resep dilengkapi cerita sejarah dan konteks budaya untuk menambah wawasan kuliner Anda.
- ⚡ **Panduan Masak Interaktif**: Dilengkapi dengan estimasi waktu persiapan, waktu memasak, tingkat kesulitan, porsi hidangan, bahan-bahan terperinci, dan instruksi memasak langkah-demi-langkah.
- 💡 **Tips Koki**: Kumpulan saran praktis untuk mendapatkan rasa masakan tradisional yang autentik.
- 🥗 **Informasi Nutrisi**: Rincian kandungan gizi (kalori, karbohidrat, protein, lemak) di setiap porsi hidangan.
- 🎥 **Galeri & Panduan Video**: Visualisasi premium lewat galeri foto masakan dan video tutorial memasak secara langsung.
- 💾 **Sistem Favorit & Caching Offline**: Simpan resep favorit Anda untuk diakses kapan saja, bahkan saat tidak ada koneksi internet.
- 🎨 **Estetika Heritage (Dual Mode)**: Desain UI memukau dengan dukungan **Light Mode** (hangat bernuansa krim kelapa) dan **Dark Mode** (elegan bernuansa arang kayu).

---

## 🎨 Palet Desain & Tipografi

Aplikasi ini menggunakan sistem desain bertema **Malay Heritage**:
- **Burgundy (Deep Red)** (`#8B1D2F`): Warna primer yang melambangkan kehangatan dan gairah memasak.
- **Royal Gold** (`#D4AF37`): Sentuhan warna emas mewah untuk menyoroti elemen penting.
- **Forest Green** (`#0F5A47`): Nuansa hijau alami yang merepresentasikan bahan masakan segar.
- **Coconut Cream** (`#FAF6EE`): Warna latar belakang terang yang nyaman untuk membaca resep.
- **Charcoal** (`#1E1E1E`): Warna dasar untuk mode gelap yang premium.

**Tipografi:**
- Judul: **Playfair Display** (Klasik, Anggun, & Tradisional)
- Teks Isi: **Plus Jakarta Sans** (Modern, Bersih, & Mudah dibaca)

---

## 🛠️ Spesifikasi Teknologi

- **Framework**: Flutter (Dart)
- **State Management**: Provider (ChangeNotifier)
- **Local Database/Cache**: Shared Preferences (melalui `StorageService`)
- **Font**: Google Fonts (`playfair_display`, `plus_jakarta_sans`)
- **Kunci Dependensi**:
  - `provider`
  - `google_fonts`
  - `shared_preferences`

---

## 🚀 Memulai Proyek (Getting Started)

Untuk menjalankan proyek ini secara lokal di perangkat Anda:

### Prasyarat
- Pastikan Flutter SDK sudah terinstal (Versi >= 3.0.0 direkomendasikan).
- IDE seperti VS Code atau Android Studio dengan plugin Flutter/Dart terinstal.

### Langkah-Langkah Menjalankan Aplikasi
1. **Clone Repositori ini:**
   ```bash
   git clone https://github.com/username/nama-repo.git
   cd nama-repo
   ```

2. **Dapatkan Dependensi Paket:**
   ```bash
   flutter pub get
   ```

3. **Jalankan Aplikasi:**
   - Sambungkan emulator atau perangkat fisik Anda.
   - Jalankan perintah:
     ```bash
     flutter run
     ```

---

## 📂 Struktur Direktori Proyek

```text
lib/
├── core/
│   └── themes/         # Desain tema Heritage (Light/Dark Mode)
├── data/
│   ├── models/         # Model data resep (RecipeModel)
│   ├── repositories/   # Pengelolaan sumber data resep
│   └── services/       # Layanan caching lokal (StorageService)
├── screens/            # Halaman aplikasi (Home, Detail, Search, Favorites, Settings)
├── viewmodels/         # Logika bisnis menggunakan Provider (RecipeViewModel, SettingsViewModel)
├── widgets/            # Komponen UI reusable (RecipeCard, InfoTag, dll.)
└── main.dart           # Titik masuk utama aplikasi (Entrypoint)
```

---

## 📝 Lisensi

Proyek ini dilisensikan di bawah **MIT License** - lihat file [LICENSE](LICENSE) untuk detail lebih lanjut.
