# Attendify Mobile

Aplikasi presensi wajah untuk siswa (Flutter). Backend: repo `attendify-backend`.

## Menjalankan aplikasi

Aplikasi perlu tahu alamat backend lewat `API_URL`:

| Perangkat        | Nilai API_URL                                   |
| ---------------- | ----------------------------------------------- |
| Emulator Android | `http://10.0.2.2:8000`                          |
| HP asli          | `http://IP-LAPTOP:8000` (cek dengan `ipconfig`) |

Syarat HP asli: satu Wi-Fi dengan laptop, dan backend dijalankan dengan
`php artisan serve --host=0.0.0.0 --port=8000`. Izinkan port 8000 di firewall Windows.
Uji dulu dari browser HP: `http://IP-LAPTOP:8000/panel/login`.

### Cara 1: Kabel USB

1. Aktifkan Opsi Pengembang dan USB debugging di HP.
2. Colok HP, cek dengan `flutter devices`.
3. Jalankan: `flutter run --dart-define=API_URL=http://IP-LAPTOP:8000`
   (di VS Code: pilih perangkat di status bar, lalu F5 dengan `launch.json` berisi `--dart-define`).

### Cara 2: Wireless debugging (Android 11+)

1. HP: Opsi Pengembang, aktifkan Wireless debugging, pilih Pair device with pairing code.
2. `adb pair IP:PORT-PAIRING` lalu masukkan kode 6 digit.
3. `adb connect IP:PORT` (port dari layar utama Wireless debugging).
4. `flutter devices`, lalu jalankan seperti Cara 1.

### Cara 3: APK (tanpa kabel)

```bash
flutter build apk --dart-define=API_URL=http://IP-LAPTOP:8000
```

Hasil: `build/app/outputs/flutter-apk/app-release.apk`. Kirim ke HP lalu pasang
(izinkan install dari sumber tidak dikenal). Bila IP laptop berubah, buat APK ulang.

## Akun uji (hanya data contoh)

Siswa: `ferris` / `password`. Staf panel web: `admin`, `wali`, `guru1` (password sama).

## Masalah umum

| Gejala                          | Solusi                                           |
| ------------------------------- | ------------------------------------------------ |
| Tidak dapat terhubung ke server | Cek backend hidup, satu Wi-Fi, IP belum berubah  |
| HP tidak terdeteksi             | Ganti kabel data, aktifkan USB debugging         |
| Login gagal                     | Jalankan `php artisan migrate --seed` di backend |
| Tidak ada sesi aktif            | Buka sesi lewat panel web dengan akun admin      |
