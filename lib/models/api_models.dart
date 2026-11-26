/// Sesi presensi yang sedang dibuka (GET /api/presensi/aktif).
class SesiAktif {
  final bool aktif;
  final bool sudahPresensi;
  final String pesan;
  final int? id;
  final String? mapel;
  final String? kelas;
  final String? waktuPresensi;
  final String? batasPresensi;

  const SesiAktif({
    required this.aktif,
    this.sudahPresensi = false,
    this.pesan = '',
    this.id,
    this.mapel,
    this.kelas,
    this.waktuPresensi,
    this.batasPresensi,
  });

  factory SesiAktif.fromJson(Map<String, dynamic> j) {
    final s = j['sesi'] as Map<String, dynamic>?;
    return SesiAktif(
      aktif: j['aktif'] == true,
      sudahPresensi: j['sudah_presensi'] == true,
      pesan: (j['pesan'] ?? '') as String,
      id: s?['id'] as int?,
      mapel: s?['mapel'] as String?,
      kelas: s?['kelas'] as String?,
      waktuPresensi: s?['waktu_presensi'] as String?,
      batasPresensi: s?['batas_presensi'] as String?,
    );
  }
}

/// Hasil POST /api/presensi.
class PresensiResult {
  final bool success;
  final String pesan;
  final List<String> penyebab;
  final String? waktu;
  final String? batas;
  final String? mapel;
  final String? kelas;

  const PresensiResult({
    required this.success,
    required this.pesan,
    this.penyebab = const [],
    this.waktu,
    this.batas,
    this.mapel,
    this.kelas,
  });

  factory PresensiResult.berhasil(Map<String, dynamic> j) => PresensiResult(
        success: true,
        pesan: (j['pesan'] ?? '') as String,
        waktu: j['waktu_tercatat'] as String?,
        batas: j['batas_presensi'] as String?,
        mapel: j['mapel'] as String?,
        kelas: j['kelas'] as String?,
      );

  factory PresensiResult.gagal(String pesan, {List<String> penyebab = const []}) =>
      PresensiResult(success: false, pesan: pesan, penyebab: penyebab);
}

int _menit(String hhmm) {
  final p = hhmm.split(':');
  return int.parse(p[0]) * 60 + int.parse(p[1]);
}

/// Satu baris jadwal (pelajaran atau kegiatan seperti istirahat).
class JadwalItem {
  final String jenis; // 'pelajaran' | 'break'
  final String nama;
  final String mulai;
  final String selesai;
  final String? ruang;

  const JadwalItem({
    required this.jenis,
    required this.nama,
    required this.mulai,
    required this.selesai,
    this.ruang,
  });

  bool get pelajaran => jenis == 'pelajaran';
  int get mulaiMenit => _menit(mulai);
  int get selesaiMenit => _menit(selesai);

  factory JadwalItem.fromJson(Map<String, dynamic> j) => JadwalItem(
        jenis: (j['jenis'] ?? 'pelajaran') as String,
        nama: (j['nama'] ?? '-') as String,
        mulai: (j['mulai'] ?? '00:00') as String,
        selesai: (j['selesai'] ?? '00:00') as String,
        ruang: j['ruang'] as String?,
      );
}

/// GET /api/jadwal?tanggal=...
class JadwalHari {
  final String semester;
  final DateTime tanggal;
  final bool hariIni;
  final int? pertemuanKe;
  final List<JadwalItem> jadwal;

  const JadwalHari({
    required this.semester,
    required this.tanggal,
    required this.hariIni,
    required this.pertemuanKe,
    required this.jadwal,
  });

  factory JadwalHari.fromJson(Map<String, dynamic> j) => JadwalHari(
        semester: (j['semester'] ?? '') as String,
        tanggal: DateTime.parse(j['tanggal'] as String),
        hariIni: j['hari_ini'] == true,
        pertemuanKe: j['pertemuan_ke'] as int?,
        jadwal: ((j['jadwal'] ?? []) as List)
            .map((e) => JadwalItem.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

class KalenderHari {
  final DateTime tanggal;
  final int? pekanKe;
  final bool adaPertemuan;
  final bool akhirPekan;
  final bool hariIni;

  const KalenderHari({
    required this.tanggal,
    required this.pekanKe,
    required this.adaPertemuan,
    required this.akhirPekan,
    required this.hariIni,
  });

  factory KalenderHari.fromJson(Map<String, dynamic> j) => KalenderHari(
        tanggal: DateTime.parse(j['tanggal'] as String),
        pekanKe: j['pekan_ke'] as int?,
        adaPertemuan: j['ada_pertemuan'] == true,
        akhirPekan: j['akhir_pekan'] == true,
        hariIni: j['hari_ini'] == true,
      );
}

/// GET /api/kalender?bulan=2026-10
class KalenderBulan {
  final String semester;
  final List<KalenderHari> hari;

  const KalenderBulan({required this.semester, required this.hari});

  factory KalenderBulan.fromJson(Map<String, dynamic> j) => KalenderBulan(
        semester: (j['semester'] ?? '') as String,
        hari: ((j['hari'] ?? []) as List)
            .map((e) => KalenderHari.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

class RekapPekan {
  final String pekan;
  final int hadir;
  final int izin;
  final int alfa;

  const RekapPekan({
    required this.pekan,
    required this.hadir,
    required this.izin,
    required this.alfa,
  });

  int get total => hadir + izin + alfa;

  factory RekapPekan.fromJson(Map<String, dynamic> j) => RekapPekan(
        pekan: (j['pekan'] ?? '') as String,
        hadir: ((j['hadir'] ?? 0) as num).toInt(),
        izin: ((j['izin'] ?? 0) as num).toInt(),
        alfa: ((j['alfa'] ?? 0) as num).toInt(),
      );
}

class RekapMapel {
  final String mapel;
  final int hadir;
  final int total;
  final int persen;

  const RekapMapel({
    required this.mapel,
    required this.hadir,
    required this.total,
    required this.persen,
  });

  factory RekapMapel.fromJson(Map<String, dynamic> j) => RekapMapel(
        mapel: (j['mapel'] ?? '-') as String,
        hadir: ((j['hadir'] ?? 0) as num).toInt(),
        total: ((j['total'] ?? 0) as num).toInt(),
        persen: ((j['persen'] ?? 0) as num).toInt(),
      );
}

/// Rekap kehadiran (GET /api/rekap).
class Rekap {
  final int hadir;
  final int izin;
  final int alfa;
  final int total;
  final int persenHadir;
  final String semester;
  final List<RekapPekan> perPekan;
  final List<RekapMapel> perMapel;

  const Rekap({
    required this.hadir,
    required this.izin,
    required this.alfa,
    required this.total,
    required this.persenHadir,
    this.semester = '',
    this.perPekan = const [],
    this.perMapel = const [],
  });

  factory Rekap.fromJson(Map<String, dynamic> j) {
    final r = (j['ringkasan'] ?? {}) as Map<String, dynamic>;
    int n(String k) => ((r[k] ?? 0) as num).toInt();
    return Rekap(
      hadir: n('hadir'),
      izin: n('izin'),
      alfa: n('alfa'),
      total: n('total'),
      persenHadir: n('persen_hadir'),
      semester: (j['semester'] ?? '') as String,
      perPekan: ((j['per_pekan'] ?? []) as List)
          .map((e) => RekapPekan.fromJson(e as Map<String, dynamic>))
          .toList(),
      perMapel: ((j['per_mapel'] ?? []) as List)
          .map((e) => RekapMapel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class Pengumuman {
  final String judul;
  final String isi;

  const Pengumuman({required this.judul, required this.isi});

  factory Pengumuman.fromJson(Map<String, dynamic> j) => Pengumuman(
        judul: (j['judul'] ?? '') as String,
        isi: (j['isi'] ?? '') as String,
      );
}
