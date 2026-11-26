import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/api_models.dart';
import '../services/api_service.dart';
import '../theme.dart';
import '../widgets/state_views.dart';

const _warnaIzin = Color(0xFFF5A524);

class RecapPage extends StatefulWidget {
  const RecapPage({super.key});

  @override
  State<RecapPage> createState() => _RecapPageState();
}

class _RecapPageState extends State<RecapPage> {
  Rekap? _rekap;
  String? _error;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final r = await ApiService.rekap();
      if (!mounted) return;
      setState(() {
        _rekap = r;
        _loading = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = _rekap;

    return Scaffold(
      appBar: AppBar(title: const Text('Rekap Kehadiran')),
      body: _loading && r == null
          ? const Center(child: CircularProgressIndicator())
          : r == null
              ? errorView(_error ?? 'Gagal memuat rekap.', _load)
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(18),
                    children: [
                      Text(
                        r.semester,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: muted, fontSize: 13),
                      ),
                      const SizedBox(height: 14),
                      _kartuRingkasan(r),
                      const SizedBox(height: 14),
                      _kartuPekan(r),
                      const SizedBox(height: 14),
                      _kartuMapel(r),
                    ],
                  ),
                ),
    );
  }

  BoxDecoration get _kartu => BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(18),
  );

  Widget _judul(String teks) => Text(
    teks,
    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: ink),
  );

  Widget _kartuRingkasan(Rekap r) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: _kartu,
      child: Row(
        children: [
          SizedBox(
            width: 130,
            height: 130,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CustomPaint(
                  size: const Size.square(130),
                  painter: _DonutPainter(r.hadir, r.izin, r.alfa),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${r.persenHadir}%',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: ink,
                      ),
                    ),
                    const Text('kehadiran', style: TextStyle(fontSize: 11, color: muted)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _legenda(green, 'Hadir', r.hadir),
                const SizedBox(height: 10),
                _legenda(_warnaIzin, 'Izin', r.izin),
                const SizedBox(height: 10),
                _legenda(red, 'Alfa', r.alfa),
                const Divider(height: 22),
                Text(
                  'Total pertemuan: ${r.total}',
                  style: const TextStyle(fontSize: 12, color: muted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _legenda(Color warna, String label, int jumlah) => Row(
    children: [
      Container(
        width: 10,
        height: 10,
        decoration: BoxDecoration(color: warna, shape: BoxShape.circle),
      ),
      const SizedBox(width: 8),
      Expanded(child: Text(label, style: const TextStyle(fontSize: 13, color: ink))),
      Text(
        '$jumlah',
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: ink),
      ),
    ],
  );

  Widget _kartuPekan(Rekap r) {
    const tinggiMaks = 110.0;
    var maks = 1;
    for (final p in r.perPekan) {
      if (p.total > maks) maks = p.total;
    }

    Widget segmen(int n, Color c) => n == 0
        ? const SizedBox.shrink()
        : Container(width: 26, height: n / maks * tinggiMaks, color: c);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: _kartu,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _judul('Kehadiran per pekan'),
          const SizedBox(height: 4),
          const Text(
            'Jumlah pertemuan berdasarkan status tiap pekan',
            style: TextStyle(fontSize: 12, color: muted),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: tinggiMaks + 36,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                for (final p in r.perPekan)
                  Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        '${p.total}',
                        style: const TextStyle(fontSize: 11, color: muted),
                      ),
                      const SizedBox(height: 4),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            segmen(p.alfa, red),
                            segmen(p.izin, _warnaIzin),
                            segmen(p.hadir, green),
                          ],
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        p.pekan,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: ink,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _kartuMapel(Rekap r) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: _kartu,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _judul('Kehadiran per mata pelajaran'),
          const SizedBox(height: 14),
          if (r.perMapel.isEmpty)
            const Text(
              'Belum ada data presensi.',
              style: TextStyle(fontSize: 12, color: muted),
            ),
          for (final m in r.perMapel) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  m.mapel,
                  style: const TextStyle(fontWeight: FontWeight.w600, color: ink, fontSize: 13),
                ),
                Text(
                  '${m.hadir}/${m.total} hadir',
                  style: const TextStyle(fontSize: 12, color: muted),
                ),
              ],
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: m.persen / 100,
                minHeight: 8,
                backgroundColor: palePurple,
                color: m.persen >= 75 ? green : _warnaIzin,
              ),
            ),
            const SizedBox(height: 14),
          ],
        ],
      ),
    );
  }
}

class _DonutPainter extends CustomPainter {
  final int hadir;
  final int izin;
  final int alfa;

  _DonutPainter(this.hadir, this.izin, this.alfa);

  @override
  void paint(Canvas canvas, Size size) {
    const tebal = 16.0;
    final rect = Rect.fromLTWH(
      tebal / 2,
      tebal / 2,
      size.width - tebal,
      size.height - tebal,
    );

    Paint cat(Color c) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = tebal
      ..color = c;

    canvas.drawArc(rect, 0, 2 * math.pi, false, cat(const Color(0xFFEDEBF7)));

    final total = hadir + izin + alfa;
    if (total == 0) return;

    var mulai = -math.pi / 2;
    void busur(int n, Color c) {
      if (n == 0) return;
      final sudut = 2 * math.pi * n / total;
      canvas.drawArc(rect, mulai, sudut, false, cat(c));
      mulai += sudut;
    }

    busur(hadir, green);
    busur(izin, _warnaIzin);
    busur(alfa, red);
  }

  @override
  bool shouldRepaint(covariant _DonutPainter old) =>
      old.hadir != hadir || old.izin != izin || old.alfa != alfa;
}
