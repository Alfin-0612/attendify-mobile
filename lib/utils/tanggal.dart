const _hari = ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'];
const _bulan = [
  'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
  'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
];

/// [weekday] mengikuti DateTime.weekday (1 = Senin ... 7 = Minggu).
String namaHari(int weekday) => _hari[weekday - 1];

String namaBulan(int month) => _bulan[month - 1];

/// Contoh: "Senin, 26 Oktober 2026"
String formatTanggal(DateTime d) =>
    '${namaHari(d.weekday)}, ${d.day} ${namaBulan(d.month)} ${d.year}';

DateTime hanyaTanggal(DateTime d) => DateTime(d.year, d.month, d.day);
