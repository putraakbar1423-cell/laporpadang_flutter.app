# LaporPadang

Aplikasi pelaporan dan pengaduan masyarakat Kota Padang dengan konsep modern, profesional, clean, dan futuristik dengan sentuhan khas Minangkabau.

## 🎨 Desain UI/UX

### Tema Warna
- **Hijau Alam** (#2E7D32 / Forest Green) - Warna utama
- **Hijau Emerald** (#00A86B) - Warna sekunder
- **Putih Bersih** (#FFFFFF) - Background
- **Abu Modern** (#424242, #9E9E9E) - Teks dan elemen
- **Aksen Emas** (#D4AF37) - Aksen Minangkabau
- **Merah Maroon** (#800020) - Aksen Minangkabau

### Konsep Visual
- ✅ Modern mobile app design
- ✅ Clean UI dengan glassmorphism
- ✅ Elegant dan profesional
- ✅ Smart city style
- ✅ Ornamen Minangkabau yang elegan
- ✅ Soft shadow dan rounded corners
- ✅ Gradient hijau yang smooth

### Fitur Ornamen Minangkabau
- Pattern ukiran Minang (motif kaluak paku)
- Bentuk gonjong Rumah Gadang pada header
- Ornamen tradisional yang minimalis
- Tidak berlebihan, tetap modern dan clean

## 📱 Tampilan Aplikasi

### 1. Splash Screen
- Logo aplikasi dengan animasi
- Gradient hijau background
- Pattern Minang subtle
- Loading indicator

### 2. Login Screen
- Form login modern
- Glassmorphism card
- Pattern background
- Link ke register
- **Checkbox "Ingat Saya"** untuk remember me (future feature)

### 3. Register Screen
- Form pendaftaran lengkap
- Validasi input
- Design konsisten dengan login

### 4. Home Dashboard
- Greeting user
- Statistik laporan (Total, Diproses, Selesai)
- Kategori laporan dengan icon
- Laporan terbaru
- Bottom navigation modern
- Floating action button

### 5. Form Buat Laporan
- Dropdown kategori
- Input judul, lokasi, deskripsi
- Upload foto
- Button GPS untuk lokasi
- Info card dengan gradient

### 6. Detail Laporan
- Gambar laporan (expandable)
- Status badge
- Info lengkap (kategori, lokasi, waktu, pelapor)
- Deskripsi detail
- Timeline proses
- Action buttons (Bagikan, Hubungi)

### 7. Riwayat Laporan
- Tab filter (Semua, Diproses, Selesai, Ditolak)
- List laporan dengan status
- Card modern dengan shadow
- Navigasi ke detail

### 8. Profile Screen
- Avatar user
- Statistik personal
- Menu settings
- **Menu "Admin Dashboard"** untuk akses admin
- Logout button
- Header dengan gradient dan pattern

### 9. Admin Dashboard
- Statistik total laporan
- Grafik per kategori
- Progress bar visual
- List laporan terbaru
- Filter dan sorting

## 🔐 Akses Admin Dashboard

Ada 2 cara untuk mengakses Admin Dashboard:

**Cara 1: Melalui Login (Recommended)**
1. Di Login Screen, centang **"Login sebagai Admin"**
2. Masukkan email & password
3. Klik "Masuk" → Langsung ke Admin Dashboard

**Cara 2: Melalui Profile**
1. Login sebagai user biasa
2. Tab "Profil" → Menu **"Admin Dashboard"**

📖 **Detail lengkap:** Lihat [ADMIN_ACCESS.md](ADMIN_ACCESS.md)

## 🚀 Teknologi

- **Flutter** - Framework utama
- **Google Fonts** - Typography (Inter)
- **Material Design 3** - Design system
- **Custom Widgets** - Glassmorphism, Pattern Minang

## 📦 Dependencies

```yaml
dependencies:
  flutter:
    sdk: flutter
  cupertino_icons: ^1.0.8
  google_fonts: ^6.1.0
  flutter_svg: ^2.0.9
  intl: ^0.19.0
  shimmer: ^3.0.0
```

## 🎯 Struktur Project

```
lib/
├── core/
│   ├── theme/
│   │   ├── app_colors.dart      # Definisi warna
│   │   └── app_theme.dart       # Theme configuration
│   └── widgets/
│       ├── minang_pattern.dart  # Widget pattern Minang
│       └── glassmorphism_card.dart
├── screens/
│   ├── splash_screen.dart
│   ├── login_screen.dart
│   ├── register_screen.dart
│   ├── home_screen.dart
│   ├── create_report_screen.dart
│   ├── report_detail_screen.dart
│   ├── history_screen.dart
│   ├── profile_screen.dart
│   └── admin_dashboard_screen.dart
└── main.dart
```

## 🎨 Design Features

### Glassmorphism
- Blur effect dengan backdrop filter
- Opacity gradient
- Border subtle
- Modern dan elegant

### Pattern Minangkabau
- Motif ukiran kaluak paku
- Opacity rendah (5-10%)
- Tidak mengganggu konten
- Memberikan identitas lokal

### Typography
- Font: Inter (Google Fonts)
- Clean dan modern
- Hierarchy yang jelas
- Spacing yang nyaman

### Components
- Rounded corners (12-16px)
- Soft shadows
- Gradient buttons
- Icon minimalis
- Card modern

## 🌟 Highlights

✨ **Modern & Professional** - Design seperti aplikasi startup teknologi
✨ **Smart City Style** - Nuansa teknologi dan pelayanan publik
✨ **Khas Minangkabau** - Ornamen tradisional yang elegan
✨ **User Friendly** - Interface yang mudah digunakan
✨ **Responsive** - Layout yang rapi dan adaptif
✨ **Clean Code** - Struktur code yang terorganisir

## 📝 Cara Menjalankan

1. Install dependencies:
```bash
flutter pub get
```

2. Jalankan aplikasi:
```bash
flutter run
```

## 🎨 Customization

Untuk mengubah warna tema, edit file `lib/core/theme/app_colors.dart`
Untuk mengubah pattern, edit file `lib/core/widgets/minang_pattern.dart`

## 📄 License

Copyright © 2026 LaporPadang - Kota Padang

---

**LaporPadang** - Smart City Padang 🌿
Layanan Pengaduan Masyarakat Kota Padang
