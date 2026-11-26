/// Alamat backend Laravel.
///
/// Emulator Android : 10.0.2.2 adalah "localhost" milik laptop (nilai bawaan di bawah).
/// HP asli          : ganti dengan IP laptop di Wi-Fi yang sama, mis. http://192.168.1.5:8000
///                    dan jalankan server dengan: php artisan serve --host=0.0.0.0
const apiBaseUrl = String.fromEnvironment(
  'API_URL',
  defaultValue: 'http://127.0.0.1:8000',
);
