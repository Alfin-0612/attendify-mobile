import 'package:flutter/material.dart';

import '../models/api_models.dart';
import '../models/student.dart';
import '../services/api_service.dart';
import '../theme.dart';
import '../widgets/custom_buttons.dart';
import '../widgets/custom_cards.dart';

class HomePage extends StatefulWidget {
  /// Berubah setiap kali data perlu dimuat ulang (mis. setelah presensi).
  final int version;
  final VoidCallback onScan;
  final VoidCallback onSchedule;
  final VoidCallback onProfile;
  final VoidCallback onRecap;

  const HomePage({
    super.key,
    required this.version,
    required this.onScan,
    required this.onSchedule,
    required this.onProfile,
    required this.onRecap,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  Student? student;
  SesiAktif? sesi;
  Rekap? rekap;
  List<Pengumuman> pengumuman = [];
  bool loading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant HomePage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.version != widget.version) _load();
  }

  Future<void> _load() async {
    try {
      final r = await Future.wait<Object>([
        ApiService.me(),
        ApiService.sesiAktif(),
        ApiService.rekap(),
        ApiService.pengumuman(),
      ]);
      if (!mounted) return;
      setState(() {
        student = r[0] as Student;
        sesi = r[1] as SesiAktif;
        rekap = r[2] as Rekap;
        pengumuman = r[3] as List<Pengumuman>;
        loading = false;
        error = null;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      if (student != null) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.message)));
      }
      setState(() {
        loading = false;
        error = e.message;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loading && student == null) {
      return const Center(child: CircularProgressIndicator());
    }
    if (student == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(error ?? 'Gagal memuat data.', textAlign: TextAlign.center),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () {
                  setState(() => loading = true);
                  _load();
                },
                child: const Text('Coba lagi'),
              ),
            ],
          ),
        ),
      );
    }

    final s = student!;
    final ss = sesi;
    final aktif = ss?.aktif == true;
    final sudah = ss?.sudahPresensi == true;

    final status = !aktif ? 'Tidak ada sesi' : (sudah ? 'Sudah presensi' : 'Aktif');
    final tombol = !aktif
        ? 'Belum ada sesi presensi'
        : (sudah ? 'Presensi sudah tercatat' : 'Presensi sekarang');

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFF796AFF), purple]),
              borderRadius: BorderRadius.circular(22),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Hi, ${s.nama}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 7),
                      Text(
                        'NISN: ${s.nisn} | ${s.kelas}',
                        style: const TextStyle(color: Colors.white70, fontSize: 11),
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'Semangat belajar hari ini!',
                        style: TextStyle(color: Colors.white, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                InkWell(
                  onTap: widget.onProfile,
                  customBorder: const CircleBorder(),
                  child: const CircleAvatar(
                    radius: 27,
                    backgroundColor: Colors.white,
                    child: Icon(Icons.person, size: 34, color: Color(0xFFCBCAD6)),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          sectionTitle('Pengingat Presensi', status),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: smallInfo(
                  'Waktu presensi',
                  aktif ? '${ss!.waktuPresensi} WIB' : '-',
                  Icons.access_time,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: smallInfo(
                  'Batas presensi',
                  aktif ? '${ss!.batasPresensi} WIB' : '-',
                  Icons.alarm,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          smallInfo('Mata pelajaran', aktif ? (ss!.mapel ?? '-') : '-', Icons.menu_book),
          const SizedBox(height: 12),
          primaryButton(
            tombol,
            aktif && !sudah ? widget.onScan : null,
            icon: Icons.check_circle_outline,
          ),
          const SizedBox(height: 18),
          sectionTitle('Rekap Kehadiran', 'Lihat detail', onTap: widget.onRecap),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: statCard('${rekap?.hadir ?? 0}', 'Hadir', Icons.check_circle_outline),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: statCard('${rekap?.izin ?? 0}', 'Izin', Icons.description_outlined),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: statCard('${rekap?.alfa ?? 0}', 'Alfa', Icons.cancel_outlined),
              ),
            ],
          ),
          const SizedBox(height: 18),
          sectionTitle('Info & Pengumuman', 'Jadwal', onTap: widget.onSchedule),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(17),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.campaign_outlined, color: purple),
                const SizedBox(width: 12),
                Expanded(
                  child: pengumuman.isEmpty
                      ? const Text(
                          'Belum ada pengumuman.',
                          style: TextStyle(fontSize: 12, color: muted),
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              pengumuman.first.judul,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: ink,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              pengumuman.first.isi,
                              style: const TextStyle(fontSize: 12, color: ink),
                            ),
                          ],
                        ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
