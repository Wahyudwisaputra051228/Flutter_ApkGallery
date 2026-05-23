# 📸 Foto Gallery App — Flutter + Unsplash API

Aplikasi galeri foto yang mengambil gambar dari Unsplash API, dengan fitur lihat detail dan hapus foto.

---

## 🚀 Cara Setup

### 1. Dapatkan API Key Unsplash (Gratis)

1. Buka https://unsplash.com/developers
2. Klik **"Your Apps"** → **"New Application"**
3. Isi nama app & deskripsi, setujui Terms
4. Scroll ke bawah, salin **"Access Key"**

### 2. Masukkan API Key

Buka file:
```
lib/services/unsplash_service.dart
```

Ganti baris ini:
```dart
static const String _accessKey = 'YOUR_ACCESS_KEY';
```

Menjadi:
```dart
static const String _accessKey = 'abc123_api_key_kamu_disini';
```

### 3. Install Dependencies

```bash
flutter pub get
```

### 4. Jalankan App

```bash
flutter run
```

---

## 📱 Fitur Aplikasi

| Fitur | Keterangan |
|-------|-----------|
| 🖼️ Galeri Masonry | Grid foto 2 kolom dengan layout dinamis |
| 🔍 Lihat Detail | Tap foto → info lengkap + foto HD |
| 🔎 Full Screen | Pinch-to-zoom foto resolusi penuh |
| 🗑️ Hapus Foto | Tap ✕ di sudut atau hold foto lama |
| ♾️ Infinite Scroll | Load otomatis saat scroll ke bawah |
| 🔄 Refresh | Muat ulang foto terbaru |
| ↩️ Reset Galeri | Pulihkan semua foto yang dihapus |
| 💾 Persistent Storage | Data tersimpan meski app ditutup |

---

## 🏗️ Struktur Proyek

```
lib/
├── main.dart                  # Entry point
├── models/
│   └── photo.dart             # Model data foto
├── services/
│   ├── unsplash_service.dart  # API calls ke Unsplash
│   └── gallery_storage.dart   # Penyimpanan lokal (SharedPreferences)
├── screens/
│   ├── gallery_screen.dart    # Layar utama galeri
│   └── detail_screen.dart     # Layar detail foto
└── widgets/
    ├── photo_card.dart        # Card foto di grid
    └── shimmer_card.dart      # Loading skeleton
```

---

## 📦 Dependencies

```yaml
http: ^1.2.0                        # HTTP requests
cached_network_image: ^3.3.1        # Gambar dengan cache
shared_preferences: ^2.2.2          # Simpan data lokal
flutter_staggered_grid_view: ^0.7.0 # Masonry grid
photo_view: ^0.15.0                 # Zoom foto
shimmer: ^3.0.0                     # Loading effect
```

---

## 🎨 Design

- **Dark theme** — background `#0A0A14`
- **Accent color** — ungu `#6C63FF`
- **Masonry grid** — layout foto dinamis sesuai rasio asli
- **Hero animation** — transisi halus dari grid ke detail
- **Shimmer loading** — efek skeleton saat loading

---

## ⚠️ Catatan

- Unsplash gratis hingga **50 request/jam** untuk development
- Foto dihapus hanya **lokal** (disembunyikan), tidak benar-benar dihapus dari Unsplash
- Gunakan tombol **Reset Galeri** untuk memunculkan kembali foto yang dihapus
