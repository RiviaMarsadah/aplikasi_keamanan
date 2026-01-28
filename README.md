# Sistem Keamanan

Aplikasi sistem keamanan untuk test CAT yang mengimplementasikan berbagai mekanisme keamanan untuk mencegah kecurangan selama ujian berlangsung.

## Fitur Utama

### 🔒 Keamanan
- **Mencegah Screenshot**: Aplikasi tidak dapat di-screenshot saat mode aktif
- **Mencegah Screen Record**: Aplikasi tidak dapat di-screen record saat mode aktif
- **Mencegah Split Screen**: Aplikasi tidak dapat dibagi layar (split screen)
- **Mencegah Floating Window**: Aplikasi tidak dapat dijadikan jendela mengambang
- **Screen Pinning**: Mengunci aplikasi dalam mode kiosk agar tidak bisa keluar
- **Disable Back Button**: Menonaktifkan tombol back saat mode aktif

### 🎛️ Kontrol Mode
- **Tombol Aktifkan Mode**: Mengaktifkan semua fitur keamanan
- **Tombol Nonaktifkan Mode**: Menonaktifkan semua fitur keamanan
- **Persistent State**: State aplikasi tersimpan dan akan dipulihkan saat aplikasi dibuka kembali

## Cara Menjalankan Proyek

### Prasyarat
Pastikan Anda sudah menginstall:
- Flutter SDK (versi 3.10.4 atau lebih tinggi)
- Dart SDK (sudah termasuk dengan Flutter)
- Android Studio / VS Code dengan extension Flutter
- Android SDK (untuk Android) atau Xcode (untuk iOS)

### Langkah-langkah Menjalankan

1. **Install Dependencies**
   ```bash
   flutter pub get
   ```

2. **Cek Perangkat yang Tersedia**
   ```bash
   flutter devices
   ```
   Pastikan ada emulator/device yang terhubung atau jalankan emulator terlebih dahulu.

3. **Jalankan Aplikasi**

   **Untuk Android:**
   ```bash
   flutter run
   ```
   atau
   ```bash
   flutter run -d android
   ```

   **Untuk iOS (hanya di macOS):**
   ```bash
   flutter run -d ios
   ```

   **Untuk Web:**
   ```bash
   flutter run -d chrome
   ```

   **Untuk Windows:**
   ```bash
   flutter run -d windows
   ```

4. **Hot Reload**
   - Tekan `r` di terminal untuk hot reload
   - Tekan `R` untuk hot restart
   - Tekan `q` untuk quit

### Troubleshooting

- Jika ada masalah dengan dependencies, jalankan:
  ```bash
  flutter clean
  flutter pub get
  ```

- Untuk melihat log lebih detail:
  ```bash
  flutter run -v
  ```

- Cek versi Flutter:
  ```bash
  flutter --version
  ```

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
