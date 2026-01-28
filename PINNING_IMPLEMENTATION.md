# Dokumentasi Implementasi Fitur Pinning (Kiosk Mode)

## 📋 Daftar Isi
1. [Overview](#overview)
2. [Teknologi yang Digunakan](#teknologi-yang-digunakan)
3. [Cara Kerja Teknis](#cara-kerja-teknis)
4. [Implementasi Android Native](#implementasi-android-native)
5. [Implementasi Flutter](#implementasi-flutter)
6. [Flow Diagram](#flow-diagram)
7. [Troubleshooting](#troubleshooting)
8. [Batasan dan Alternatif](#batasan-dan-alternatif)
9. [Best Practices](#best-practices)

---

## Overview

Fitur **Screen Pinning** atau **Kiosk Mode** adalah mekanisme untuk mengunci aplikasi agar tidak bisa keluar atau di-switch ke aplikasi lain. Dalam konteks aplikasi test CAT, fitur ini digunakan untuk mencegah peserta keluar dari aplikasi selama ujian.

### Fitur yang Diimplementasikan:
- ✅ Mencegah screenshot dan screen recording
- ✅ Mencegah split screen dan floating window
- ✅ Disable tombol back (via Flutter PopScope)
- ✅ Screen pinning (via Android Lock Task API)
- ✅ Tracking aktivitas keluar aplikasi (HOME/recent apps)
- ✅ Deteksi pelanggaran jika keluar > 10 detik

---

## Teknologi yang Digunakan

### 1. **Android Lock Task API**
- **API Level**: Android 5.0 (API 21) ke atas
- **Method**: `startLockTask()` dan `stopLockTask()`
- **Lokasi**: `Activity` class di Android
- **Fungsi**: Mengunci aplikasi dalam mode kiosk

### 2. **Flutter Method Channel**
- **Package**: Built-in Flutter
- **Fungsi**: Komunikasi antara Flutter dan native Android code
- **Channel Name**: `security_channel`

### 3. **Flutter PopScope Widget**
- **Flutter Version**: 3.12+
- **Fungsi**: Mengontrol behavior tombol back
- **Property**: `canPop` untuk disable/enable back button

### 4. **Android Window Flags**
- **FLAG_SECURE**: Mencegah screenshot dan screen recording
- **FLAG_KEEP_SCREEN_ON**: Mencegah screen mati
- **Lokasi**: `WindowManager.LayoutParams`

---

## Cara Kerja Teknis

### 1. **Arsitektur Sistem**

```
┌─────────────────────────────────────────┐
│         Flutter UI Layer                │
│  (HomeScreen, AppStateProvider)         │
└──────────────┬──────────────────────────┘
               │
               │ Method Channel
               │
┌──────────────▼──────────────────────────┐
│      SecurityService (Flutter)          │
│  - enableSecurity()                      │
│  - disableSecurity()                     │
└──────────────┬──────────────────────────┘
               │
               │ Native Method Call
               │
┌──────────────▼──────────────────────────┐
│    MainActivity.kt (Android Native)     │
│  - enableScreenPinning()                │
│  - disableScreenPinning()               │
│  - enableSecureFlag()                   │
│  - disableMultiWindow()                 │
└─────────────────────────────────────────┘
```

### 2. **Flow Enable Mode**

```
User klik "Aktifkan Mode"
    ↓
AppStateProvider.enableMode()
    ↓
SecurityService.enableSecurity()
    ↓
Method Channel: "enableSecureFlag"
    ↓
MainActivity.enableSecureFlag()
    → Set FLAG_SECURE (prevent screenshot)
    ↓
Method Channel: "disableMultiWindow"
    ↓
MainActivity.disableMultiWindow()
    → Disable split screen
    ↓
Method Channel: "enableScreenPinning"
    ↓
MainActivity.enableScreenPinning()
    → startLockTask() (Android API)
    ↓
PopScope.canPop = false
    → Disable back button di Flutter
    ↓
Mode Aktif ✅
```

### 3. **Flow Disable Mode**

```
User klik "Nonaktifkan Mode"
    ↓
AppStateProvider.disableMode()
    ↓
SecurityService.disableSecurity()
    ↓
Method Channel: "disableSecureFlag"
    ↓
MainActivity.disableSecureFlag()
    → Clear FLAG_SECURE
    ↓
Method Channel: "enableMultiWindow"
    ↓
MainActivity.enableMultiWindow()
    → Enable split screen
    ↓
Method Channel: "disableScreenPinning"
    ↓
MainActivity.disableScreenPinning()
    → stopLockTask() (Android API)
    ↓
PopScope.canPop = true
    → Enable back button di Flutter
    ↓
Mode Nonaktif ✅
```

---

## Implementasi Android Native

### File: `MainActivity.kt`

#### 1. **Setup Method Channel**

```kotlin
override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
    super.configureFlutterEngine(flutterEngine)
    
    MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
        .setMethodCallHandler { call, result ->
            when (call.method) {
                "enableScreenPinning" -> {
                    enableScreenPinning()
                    result.success(true)
                }
                "disableScreenPinning" -> {
                    disableScreenPinning()
                    result.success(true)
                }
                // ... methods lainnya
            }
        }
}
```

#### 2. **Enable Screen Pinning**

```kotlin
private fun enableScreenPinning() {
    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.LOLLIPOP) {
        try {
            startLockTask()
        } catch (e: Exception) {
            // Screen pinning mungkin tidak tersedia
            // atau memerlukan device admin
        }
    }
}
```

**Penjelasan:**
- `startLockTask()` adalah method dari `Activity` class
- Membutuhkan Android 5.0 (API 21) atau lebih tinggi
- Akan throw exception jika:
  - Device tidak support screen pinning
  - Aplikasi tidak memiliki permission
  - Device dalam mode yang tidak mendukung

#### 3. **Disable Screen Pinning**

```kotlin
private fun disableScreenPinning() {
    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.LOLLIPOP) {
        try {
            stopLockTask()
        } catch (e: Exception) {
            // Ignore
        }
    }
}
```

### **Catatan Penting tentang Lock Task API:**

1. **Device Owner Mode** (Recommended):
   - Untuk full control, aplikasi harus menjadi Device Owner
   - Memerlukan setup khusus via ADB
   - Command: `adb shell dpm set-device-owner <package>/<component>`

2. **Standard Mode** (Current Implementation):
   - Bekerja tanpa Device Owner
   - User masih bisa keluar dengan kombinasi tombol tertentu
   - Beberapa device mungkin tidak support

3. **Kombinasi Tombol untuk Exit**:
   - **Samsung**: Back + Recent Apps (long press)
   - **Xiaomi**: Back + Home (long press)
   - **Stock Android**: Back + Recent Apps (long press)
   - **Beberapa device**: Tidak bisa exit sama sekali

---

## Implementasi Flutter

### 1. **SecurityService (lib/services/security_service.dart)**

```dart
class SecurityService {
  static const MethodChannel _channel = MethodChannel('security_channel');

  static Future<void> enableSecurity() async {
    try {
      // Prevent screenshot and screen recording
      await _channel.invokeMethod('enableSecureFlag');
      
      // Disable split screen
      await _channel.invokeMethod('disableMultiWindow');
      
      // Enable screen pinning
      await _channel.invokeMethod('enableScreenPinning');
    } catch (e) {
      debugPrint('Error enabling security: $e');
    }
  }
}
```

**Penjelasan:**
- Menggunakan `MethodChannel` untuk komunikasi dengan native code
- Channel name harus sama dengan yang didefinisikan di MainActivity
- Error handling untuk device yang tidak support

### 2. **PopScope untuk Disable Back Button**

```dart
PopScope(
  canPop: !provider.isModeActive,
  onPopInvokedWithResult: (bool didPop, dynamic result) {
    if (!didPop && provider.isModeActive) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Mode pinning aktif. Tombol back dinonaktifkan.'),
        ),
      );
    }
    // TIDAK trigger tracking untuk back button
  },
  child: Scaffold(...),
)
```

**Penjelasan:**
- `canPop: false` → Mencegah back button bekerja
- `onPopInvokedWithResult` → Callback ketika user mencoba tekan back
- Hanya menampilkan snackbar, tidak tracking aktivitas

### 3. **AppBar Configuration**

```dart
AppBar(
  automaticallyImplyLeading: !provider.isModeActive,
  // ...
)
```

**Penjelasan:**
- `automaticallyImplyLeading: false` → Menghilangkan back button di AppBar
- Hanya berlaku ketika mode aktif

---

## Flow Diagram

### Complete System Flow

```
┌─────────────────────────────────────────────────────────┐
│                    USER ACTION                          │
└─────────────────────────────────────────────────────────┘
                        │
        ┌───────────────┴───────────────┐
        │                               │
   [Enable Mode]                  [Disable Mode]
        │                               │
        ▼                               ▼
┌──────────────────┐          ┌──────────────────┐
│ AppStateProvider  │          │ AppStateProvider  │
│  enableMode()     │          │  disableMode()    │
└────────┬──────────┘          └────────┬──────────┘
         │                               │
         ▼                               ▼
┌──────────────────┐          ┌──────────────────┐
│ SecurityService  │          │ SecurityService  │
│ enableSecurity() │          │disableSecurity() │
└────────┬──────────┘          └────────┬──────────┘
         │                               │
    ┌────┴────┬──────────┬──────────┐   │
    │         │          │          │   │
    ▼         ▼          ▼          ▼   ▼
┌──────┐ ┌──────┐ ┌──────────┐ ┌──────┐
│FLAG_ │ │Multi │ │Screen    │ │Clear │
│SECURE│ │Window│ │Pinning   │ │All   │
└──────┘ └──────┘ └──────────┘ └──────┘
    │         │          │          │
    └─────────┴──────────┴──────────┘
                    │
                    ▼
         ┌──────────────────────┐
         │   MODE ACTIVE        │
         │  - No Screenshot     │
         │  - No Back Button    │
         │  - No Multi Window   │
         │  - Screen Pinned     │
         └──────────────────────┘
```

---

## Troubleshooting

### 1. **Screen Pinning Tidak Bekerja**

**Gejala:**
- `startLockTask()` tidak mengunci aplikasi
- User masih bisa keluar aplikasi

**Penyebab:**
1. Device tidak support screen pinning
2. Aplikasi tidak memiliki permission
3. Device dalam mode yang tidak mendukung

**Solusi:**
```kotlin
// Cek apakah device support
private fun isScreenPinningSupported(): Boolean {
    return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.LOLLIPOP) {
        try {
            // Try to start lock task
            startLockTask()
            stopLockTask()
            true
        } catch (e: Exception) {
            false
        }
    } else {
        false
    }
}
```

**Alternatif:**
- Gunakan Device Owner mode (memerlukan setup ADB)
- Fallback ke PopScope saja (disable back button)

### 2. **Method Channel Error**

**Gejala:**
- Error: `MissingPluginException`
- Method tidak terpanggil

**Penyebab:**
- Channel name tidak sama
- Method tidak terdaftar di handler

**Solusi:**
1. Pastikan channel name sama:
   ```dart
   // Flutter
   static const MethodChannel _channel = MethodChannel('security_channel');
   
   // Android
   private val CHANNEL = "security_channel"
   ```

2. Pastikan method terdaftar:
   ```kotlin
   when (call.method) {
       "enableScreenPinning" -> { ... }
       // Pastikan semua method terdaftar
   }
   ```

### 3. **Back Button Masih Bisa Ditekan**

**Gejala:**
- PopScope tidak bekerja
- Back button masih berfungsi

**Penyebab:**
- Flutter version < 3.12 (menggunakan WillPopScope)
- PopScope tidak wrap Scaffold dengan benar

**Solusi:**
```dart
// Untuk Flutter < 3.12, gunakan WillPopScope
WillPopScope(
  onWillPop: () async {
    if (provider.isModeActive) {
      return false; // Block back button
    }
    return true;
  },
  child: Scaffold(...),
)
```

### 4. **Screen Pinning Exit dengan Kombinasi Tombol**

**Gejala:**
- User masih bisa keluar dengan kombinasi tombol
- Screen pinning tidak 100% efektif

**Penyebab:**
- Standard mode (bukan Device Owner mode)
- Beberapa device memiliki kombinasi tombol khusus

**Solusi:**
1. **Device Owner Mode** (Recommended untuk production):
   ```bash
   # Setup via ADB
   adb shell dpm set-device-owner \
     com.example.activity_monitor_and_pinalty/.MainActivity
   ```

2. **Monitoring Kombinasi Tombol**:
   - Override `onKeyDown()` di MainActivity
   - Block kombinasi tombol tertentu

### 5. **FLAG_SECURE Tidak Bekerja**

**Gejala:**
- Masih bisa screenshot
- Screen recording masih berfungsi

**Penyebab:**
- FLAG_SECURE tidak di-set dengan benar
- Window belum di-initialize

**Solusi:**
```kotlin
// Pastikan dipanggil setelah onCreate
override fun onWindowFocusChanged(hasFocus: Boolean) {
    super.onWindowFocusChanged(hasFocus)
    if (hasFocus && isModeActive) {
        enableSecureFlag()
    }
}
```

---

## Batasan dan Alternatif

### Batasan Screen Pinning (Standard Mode)

1. **User masih bisa exit dengan kombinasi tombol**:
   - Back + Recent Apps (long press)
   - Beberapa device memiliki kombinasi khusus

2. **Tidak semua device support**:
   - Beberapa custom ROM tidak support
   - Beberapa device manufacturer disable fitur ini

3. **Memerlukan user interaction**:
   - User harus mengaktifkan mode secara manual
   - Tidak bisa diaktifkan secara otomatis

### Alternatif Implementasi

#### 1. **Device Owner Mode** (Most Secure)

**Keuntungan:**
- Full control aplikasi
- Tidak bisa exit dengan kombinasi tombol
- Bisa disable semua tombol sistem

**Kekurangan:**
- Memerlukan setup ADB (tidak user-friendly)
- Hanya bisa di-set sekali per device
- Memerlukan factory reset untuk reset

**Setup:**
```bash
# 1. Enable Developer Options
# 2. Enable USB Debugging
# 3. Connect device via ADB
adb shell dpm set-device-owner \
  com.example.activity_monitor_and_pinalty/.DeviceAdminReceiver
```

#### 2. **Accessibility Service** (Alternative)

**Keuntungan:**
- Bisa monitor semua aktivitas
- Bisa block kombinasi tombol
- Tidak memerlukan Device Owner

**Kekurangan:**
- User harus enable Accessibility Service
- Lebih kompleks implementasinya
- Beberapa device block fitur ini

#### 3. **Full Screen Immersive Mode** (Simple)

**Keuntungan:**
- Simple implementasi
- Hide navigation bar
- Bekerja di semua device

**Kekurangan:**
- Tidak benar-benar lock aplikasi
- User masih bisa keluar

**Implementasi:**
```kotlin
private fun enableImmersiveMode() {
    window.decorView.systemUiVisibility = (
        View.SYSTEM_UI_FLAG_IMMERSIVE_STICKY
        or View.SYSTEM_UI_FLAG_LAYOUT_STABLE
        or View.SYSTEM_UI_FLAG_LAYOUT_HIDE_NAVIGATION
        or View.SYSTEM_UI_FLAG_LAYOUT_FULLSCREEN
        or View.SYSTEM_UI_FLAG_HIDE_NAVIGATION
        or View.SYSTEM_UI_FLAG_FULLSCREEN
    )
}
```

---

## Best Practices

### 1. **Error Handling**

Selalu wrap native calls dengan try-catch:

```dart
static Future<void> enableSecurity() async {
  try {
    await _channel.invokeMethod('enableScreenPinning');
  } catch (e) {
    debugPrint('Screen pinning not available: $e');
    // Fallback: hanya disable back button
  }
}
```

### 2. **State Persistence**

Simpan state mode ke SharedPreferences:

```dart
Future<void> _saveState() async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setBool('isModeActive', _isModeActive);
}

// Restore saat app start
Future<void> loadState() async {
  final prefs = await SharedPreferences.getInstance();
  _isModeActive = prefs.getBool('isModeActive') ?? false;
  
  if (_isModeActive) {
    await SecurityService.enableSecurity();
  }
}
```

### 3. **User Feedback**

Berikan feedback jelas ke user:

```dart
if (!didPop && provider.isModeActive) {
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(
      content: Text('Mode pinning aktif. Tombol back dinonaktifkan.'),
      duration: Duration(seconds: 2),
    ),
  );
}
```

### 4. **Testing di Berbagai Device**

Test di berbagai device dan Android version:
- Stock Android (Pixel, Nexus)
- Samsung (One UI)
- Xiaomi (MIUI)
- Custom ROM

### 5. **Graceful Degradation**

Jika screen pinning tidak support, fallback ke fitur lain:

```kotlin
private fun enableScreenPinning() {
    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.LOLLIPOP) {
        try {
            startLockTask()
        } catch (e: Exception) {
            // Fallback: hanya disable back button via Flutter
            // atau enable immersive mode
        }
    }
}
```

---

## Testing Checklist

- [ ] Screen pinning aktif saat enable mode
- [ ] Screen pinning nonaktif saat disable mode
- [ ] Back button tidak bisa ditekan saat mode aktif
- [ ] Screenshot tidak bisa diambil saat mode aktif
- [ ] Screen recording tidak bisa saat mode aktif
- [ ] Split screen tidak bisa saat mode aktif
- [ ] State tersimpan setelah app restart
- [ ] Mode restore otomatis setelah app restart
- [ ] Kombinasi tombol exit (jika ada) terdeteksi
- [ ] Error handling bekerja dengan baik

---

## Referensi

1. **Android Lock Task API**:
   - https://developer.android.com/work/dpc/work-profile#lock_task_mode

2. **Flutter Method Channel**:
   - https://docs.flutter.dev/platform-integration/platform-channels

3. **PopScope Widget**:
   - https://api.flutter.dev/flutter/widgets/PopScope-class.html

4. **FLAG_SECURE**:
   - https://developer.android.com/reference/android/view/WindowManager.LayoutParams#FLAG_SECURE

---

## Kesimpulan

Implementasi screen pinning dalam aplikasi ini menggunakan kombinasi:
1. **Android Lock Task API** untuk screen pinning
2. **Flutter PopScope** untuk disable back button
3. **FLAG_SECURE** untuk prevent screenshot
4. **Window flags** untuk disable multi-window

**Catatan Penting:**
- Standard mode tidak 100% secure (user masih bisa exit dengan kombinasi tombol)
- Untuk production, pertimbangkan Device Owner mode
- Selalu test di berbagai device dan Android version
- Implementasikan graceful degradation untuk device yang tidak support

---

**Dokumen ini dibuat untuk membantu memahami implementasi fitur pinning secara detail dan troubleshooting jika terjadi masalah.**



