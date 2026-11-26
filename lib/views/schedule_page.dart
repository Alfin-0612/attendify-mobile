import 'package:flutter/material.dart';

import '../models/api_models.dart';
import '../services/api_service.dart';
import '../theme.dart';
import '../utils/tanggal.dart';
import '../widgets/state_views.dart';

class SchedulePage extends StatefulWidget {
  final VoidCallback? onCalendar;

  /// Tanggal yang diminta dari luar (mis. dari Kalender). Berlaku bila
  /// [permintaan] berubah.
  final DateTime? tanggal;
  final int permintaan;

  const SchedulePage({
    super.key,
    this.onCalendar,
    this.tanggal,
    this.permintaan = 0,
  });

  @override
  State<SchedulePage> createState() => _SchedulePageState();
}

class _SchedulePageState extends State<SchedulePage> {
  late DateTime _tanggal;
  JadwalHari? _data;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _tanggal = hanyaTanggal(DateTime.now());
    _load();
  }

  @override
  void didUpdateWidget(covariant SchedulePage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.permintaan != oldWidget.permintaan && widget.tanggal != null) {
      _pilih(widget.tanggal!);
    }
  }

  void _pilih(DateTime d) {
    setState(() => _tanggal = hanyaTanggal(d));
    _load();
  }

  Future<void> _load() async {
    final diminta = _tanggal;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final d = await ApiService.jadwal(diminta);
      if (!mounted || diminta != _tanggal) return;
      setState(() {
        _data = d;
        _loading = false;
      });
    } on ApiException catch (e) {
      if (!mounted || diminta != _tanggal) return;
      setState(() {
        _error = e.message;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final hariIni = hanyaTanggal(DateTime.now());

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 24),
        children: [
          const Text(
            'Jadwal Pelajaran',
            style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold, color: ink),
          ),
          const SizedBox(height: 4),
          Text(
            _data?.semester ?? '',
            style: const TextStyle(color: muted, fontSize: 13),
          ),
          const SizedBox(height: 14),
          OutlinedButton.icon(
            onPressed: widget.onCalendar,
            icon: const Icon(Icons.calendar_month, size: 18),
            label: const Text('Kalender Pertemuan'),
            style: OutlinedButton.styleFrom(
              foregroundColor: purple,
              side: const BorderSide(color: palePurple),
              backgroundColor: Colors.white,
              minimumSize: const Size.fromHeight(46),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
            ),
          ),
          const SizedBox(height: 14),
          // kartu tanggal
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        formatTanggal(_tanggal),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                          color: ink,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        _data?.pertemuanKe != null
                            ? 'Pertemuan minggu ke ${_data!.pertemuanKe}'
                            : 'Di luar periode pertemuan',
                        style: const TextStyle(color: muted, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                if (_tanggal == hariIni)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: palePurple,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      'Hari ini',
                      style: TextStyle(
                        color: purple,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _stripPekan(hariIni),
          const SizedBox(height: 16),
          if (_loading && _data == null)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 40),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_error != null && _data == null)
            SizedBox(height: 220, child: errorView(_error!, _load))
          else
            _isi(),
        ],
      ),
    );
  }

  Widget _stripPekan(DateTime hariIni) {
    const singkat = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum'];
    final senin = DateTime(
      _tanggal.year,
      _tanggal.month,
      _tanggal.day - (_tanggal.weekday - 1),
    );

    return Row(
      children: List.generate(5, (i) {
        final d = DateTime(senin.year, senin.month, senin.day + i);
        final dipilih = d == _tanggal;
        final hari = d == hariIni;

        return Expanded(
          child: GestureDetector(
            onTap: () => _pilih(d),
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 3),
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: dipilih ? purple : Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: hari && !dipilih ? Border.all(color: purple) : null,
              ),
              child: Column(
                children: [
                  Text(
                    singkat[i],
                    style: TextStyle(
                      fontSize: 11,
                      color: dipilih ? Colors.white70 : muted,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${d.day}',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: dipilih ? Colors.white : ink,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _isi() {
    final items = _data?.jadwal ?? const <JadwalItem>[];
    if (items.isEmpty) {
      final akhirPekan = _tanggal.weekday > 5;
      return Container(
        padding: const EdgeInsets.all(28),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            const Icon(Icons.event_busy, size: 38, color: muted),
            const SizedBox(height: 10),
            Text(
              akhirPekan ? 'Akhir pekan, tidak ada jadwal.' : 'Tidak ada jadwal pada hari ini.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: muted),
            ),
          ],
        ),
      );
    }
    return _Timeline(items: items);
  }
}

/// Timeline vertikal: tinggi blok mengikuti durasi.
class _Timeline extends StatelessWidget {
  final List<JadwalItem> items;

  const _Timeline({required this.items});

  static const _tinggiJam = 64.0;
  static const _lebarLabel = 46.0;
  static const _pad = 8.0;

  @override
  Widget build(BuildContext context) {
    var awal = 7 * 60;
    var akhir = 15 * 60;
    for (final it in items) {
      final a = (it.mulaiMenit ~/ 60) * 60;
      final b = ((it.selesaiMenit + 59) ~/ 60) * 60;
      if (a < awal) awal = a;
      if (b > akhir) akhir = b;
    }

    double y(int menit) => _pad + (menit - awal) / 60 * _tinggiJam;
    final total = y(akhir) + _pad;

    return SizedBox(
      height: total,
      child: Stack(
        children: [
          for (var m = awal; m <= akhir; m += 60)
            Positioned(
              top: y(m) - 7,
              left: 0,
              right: 0,
              child: Row(
                children: [
                  SizedBox(
                    width: _lebarLabel,
                    child: Text(
                      '${(m ~/ 60).toString().padLeft(2, '0')}.00',
                      style: const TextStyle(fontSize: 11, color: muted),
                    ),
                  ),
                  const Expanded(
                    child: Divider(height: 1, color: Color(0xFFE6E4F2)),
                  ),
                ],
              ),
            ),
          for (final it in items)
            Positioned(
              top: y(it.mulaiMenit) + 2,
              left: _lebarLabel + 8,
              right: 0,
              height: (it.selesaiMenit - it.mulaiMenit) / 60 * _tinggiJam - 4,
              child: _blok(it),
            ),
        ],
      ),
    );
  }

  Widget _blok(JadwalItem it) {
    final tinggi = (it.selesaiMenit - it.mulaiMenit) / 60 * _tinggiJam - 4;
    final kecil = tinggi < 46;
    final waktu = '${it.mulai} – ${it.selesai}';

    if (!it.pelajaran) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        alignment: Alignment.centerLeft,
        decoration: BoxDecoration(
          color: const Color(0xFFF1F0F8),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          '${it.nama} · $waktu',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 12, color: muted),
        ),
      );
    }

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(width: 5, color: purple),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: kecil
                  ? Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        '${it.nama} · $waktu',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: ink,
                        ),
                      ),
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          it.nama,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: ink,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          it.ruang == null ? waktu : '$waktu · ${it.ruang}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 11, color: muted),
                        ),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
