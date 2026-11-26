import 'package:flutter/material.dart';

import '../models/api_models.dart';
import '../services/api_service.dart';
import '../theme.dart';
import '../utils/tanggal.dart';
import '../widgets/custom_buttons.dart';
import '../widgets/state_views.dart';

/// Menutup halaman dengan DateTime tanggal yang dipilih bila
/// pengguna menekan "Lihat jadwal".
class CalendarPage extends StatefulWidget {
  const CalendarPage({super.key});

  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  late DateTime _bulan;
  DateTime? _dipilih;
  KalenderBulan? _data;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _bulan = DateTime(now.year, now.month);
    _dipilih = hanyaTanggal(now);
    _load();
  }

  Future<void> _load() async {
    final diminta = _bulan;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final d = await ApiService.kalender(diminta);
      if (!mounted || diminta != _bulan) return;
      setState(() {
        _data = d;
        _loading = false;
        final p = _dipilih;
        if (p == null || p.year != _bulan.year || p.month != _bulan.month) {
          _dipilih = _bulan;
        }
      });
    } on ApiException catch (e) {
      if (!mounted || diminta != _bulan) return;
      setState(() {
        _error = e.message;
        _loading = false;
      });
    }
  }

  void _gantiBulan(int delta) {
    setState(() {
      _bulan = DateTime(_bulan.year, _bulan.month + delta);
      _data = null;
    });
    _load();
  }

  KalenderHari? get _hariDipilih {
    final p = _dipilih;
    if (p == null || _data == null) return null;
    for (final h in _data!.hari) {
      if (h.tanggal == p) return h;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kalender Pertemuan')),
      body: _loading && _data == null
          ? const Center(child: CircularProgressIndicator())
          : _error != null && _data == null
              ? errorView(_error!, _load)
              : ListView(
                  padding: const EdgeInsets.all(18),
                  children: [
                    Text(
                      _data?.semester ?? '',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: muted, fontSize: 13),
                    ),
                    const SizedBox(height: 12),
                    _kartuKalender(),
                    const SizedBox(height: 12),
                    _legenda(),
                    const SizedBox(height: 14),
                    _kartuTanggal(),
                  ],
                ),
    );
  }

  Widget _kartuKalender() {
    final d = _data;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                onPressed: () => _gantiBulan(-1),
                icon: const Icon(Icons.chevron_left, color: purple),
              ),
              Expanded(
                child: Text(
                  '${namaBulan(_bulan.month)} ${_bulan.year}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: ink,
                  ),
                ),
              ),
              IconButton(
                onPressed: () => _gantiBulan(1),
                icon: const Icon(Icons.chevron_right, color: purple),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              const SizedBox(width: 34),
              for (final h in ['SEN', 'SEL', 'RAB', 'KAM', 'JUM', 'SAB', 'MIN'])
                Expanded(
                  child: Text(
                    h,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: muted,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          if (d == null)
            const Padding(
              padding: EdgeInsets.all(30),
              child: CircularProgressIndicator(),
            )
          else
            ..._baris(d),
        ],
      ),
    );
  }

  List<Widget> _baris(KalenderBulan d) {
    final offset = _bulan.weekday - 1; // Senin = 0
    final sel = <KalenderHari?>[
      for (var i = 0; i < offset; i++) null,
      ...d.hari,
    ];
    while (sel.length % 7 != 0) {
      sel.add(null);
    }

    final rows = <Widget>[];
    for (var i = 0; i < sel.length; i += 7) {
      final baris = sel.sublist(i, i + 7);
      int? pekan;
      var adaHariIni = false;
      for (final h in baris) {
        if (h == null) continue;
        pekan ??= h.pekanKe;
        if (h.hariIni) adaHariIni = true;
      }

      rows.add(
        Container(
          margin: const EdgeInsets.symmetric(vertical: 2),
          decoration: BoxDecoration(
            color: adaHariIni ? palePurple : null,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              SizedBox(
                width: 34,
                child: Text(
                  pekan == null ? '' : 'M$pekan',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: purple,
                  ),
                ),
              ),
              for (final h in baris) Expanded(child: _sel(h)),
            ],
          ),
        ),
      );
    }
    return rows;
  }

  Widget _sel(KalenderHari? h) {
    if (h == null) return const SizedBox(height: 48);

    final dipilih = _dipilih != null && h.tanggal == _dipilih;

    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => setState(() => _dipilih = h.tanggal),
      child: SizedBox(
        height: 48,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 32,
              height: 32,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: dipilih ? purple : null,
                border: h.hariIni && !dipilih ? Border.all(color: purple) : null,
              ),
              child: Text(
                '${h.tanggal.day}',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: h.hariIni || dipilih ? FontWeight.bold : FontWeight.w500,
                  color: dipilih
                      ? Colors.white
                      : (h.akhirPekan ? muted : ink),
                ),
              ),
            ),
            const SizedBox(height: 3),
            Container(
              width: 5,
              height: 5,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: h.adaPertemuan ? purple : Colors.transparent,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _legenda() {
    Widget item(Widget penanda, String teks) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        penanda,
        const SizedBox(width: 6),
        Text(teks, style: const TextStyle(fontSize: 11, color: muted)),
      ],
    );

    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 16,
      runSpacing: 8,
      children: [
        item(
          Container(
            width: 14,
            height: 14,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: purple),
            ),
          ),
          'Hari ini',
        ),
        item(
          Container(
            width: 7,
            height: 7,
            decoration: const BoxDecoration(shape: BoxShape.circle, color: purple),
          ),
          'Pertemuan',
        ),
        item(
          Container(
            width: 14,
            height: 14,
            decoration: BoxDecoration(
              color: palePurple,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          'Pekan ini',
        ),
        item(
          const Text('7', style: TextStyle(fontSize: 12, color: muted)),
          'Akhir pekan',
        ),
      ],
    );
  }

  Widget _kartuTanggal() {
    final p = _dipilih;
    if (p == null) return const SizedBox.shrink();
    final h = _hariDipilih;

    String ringkasan;
    if (h == null) {
      ringkasan = '';
    } else if (h.adaPertemuan) {
      ringkasan = 'Ada pertemuan · minggu ke ${h.pekanKe}';
    } else if (h.akhirPekan) {
      ringkasan = 'Akhir pekan, tidak ada pertemuan';
    } else {
      ringkasan = 'Tidak ada pertemuan';
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            formatTanggal(p),
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 15,
              color: ink,
            ),
          ),
          const SizedBox(height: 4),
          Text(ringkasan, style: const TextStyle(color: muted, fontSize: 12)),
          const SizedBox(height: 14),
          primaryButton(
            'Lihat jadwal',
            () => Navigator.pop(context, p),
            icon: Icons.event_note,
          ),
        ],
      ),
    );
  }
}
