# Smart Water Tank — Flutter App

Prototipe aplikasi mobile monitoring tandon air pintar berbasis IoT.
Dibangun dengan Flutter, berjalan di Android & iOS.

---

## Fitur Aplikasi

| Layar                | Deskripsi                                                 |
| -------------------- | --------------------------------------------------------- |
| **Splash Screen**    | Animasi loading, cek sesi login                           |
| **Login / Register** | Multi-user, simpan ke SharedPreferences                   |
| **Dashboard**        | Level air real-time, grafik tren, statistik, log terakhir |
| **Kontrol Pompa**    | Toggle mode Otomatis/Manual, simulator kondisi air        |
| **Riwayat Log**      | Semua aktivitas sistem secara kronologis                  |
| **Notifikasi**       | Push simulasi saat air habis/penuh, badge counter         |
| **Pengaturan**       | Ambang batas otomatisasi, ganti password, logout          |

---

## Cara Menjalankan

### Prasyarat

- Flutter SDK >= 3.0.0 sudah terinstall
- Android Studio / VS Code
- Emulator Android / iOS atau perangkat fisik

### Langkah

```bash
# 1. Masuk ke folder project Flutter
cd smartwater-iot

# 2. Install semua dependency
flutter pub get

# 3. Jalankan di emulator/device
flutter run
```

### Build APK (Android)

```bash
flutter build apk --release
# Output: build/app/outputs/flutter-apk/app-release.apk
```

### Build IPA (iOS — butuh macOS + Xcode)

```bash
flutter build ios --release
```

---

## Struktur Folder

```
lib/
├── main.dart
├── core/
│   ├── theme/          # AppTheme, warna, font
│   ├── models/         # UserModel, LogModel, dll
│   └── providers/      # State management (Provider)
└── features/
    ├── auth/           # Login, Register, Splash
    ├── dashboard/      # Dashboard utama + widgets
    ├── control/        # Kontrol pompa
    ├── history/        # Riwayat log
    ├── notifications/  # Notifikasi
    └── settings/       # Pengaturan & profil
```

---

## Catatan

> Aplikasi ini adalah **prototipe UI** — semua data bersifat simulasi lokal.
> Koneksi ke server IoT nyata (MQTT/HTTP) dapat diintegrasikan di tahap berikutnya.

© 2026 Smart Water Tank System
