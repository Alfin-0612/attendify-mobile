import 'package:flutter/material.dart';

import '../models/api_models.dart';
import '../theme.dart';
import '../widgets/custom_buttons.dart';
import '../widgets/custom_cards.dart';

/// Menutup halaman ini dengan salah satu nilai: 'home', 'jadwal', 'ulang'.
class ResultPage extends StatelessWidget {
  final PresensiResult result;

  const ResultPage({super.key, required this.result});

  static const _penyebabBawaan = [
    'Wajah tertutup masker, topi, atau tidak berada di dalam oval.',
    'Cahaya kurang atau terlalu silau. Coba pindah ke tempat yang lebih terang.',
  ];

  @override
  Widget build(BuildContext context) {
    final ok = result.success;
    final warna = ok ? green : red;

    return Scaffold(
      appBar: AppBar(title: const Text('Hasil Presensi')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Hasil pemindaian',
            style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold, color: ink),
          ),
          const SizedBox(height: 6),
          Text(
            ok
                ? 'Presensi Anda sudah tercatat. Pastikan data di bawah ini sudah sesuai.'
                : 'Pemindaian belum berhasil. Ikuti saran di bawah lalu ulangi presensi.',
            style: const TextStyle(color: muted, fontSize: 13),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: ok ? const Color(0xFFE9FFF3) : const Color(0xFFFFECEE),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Row(
              children: [
                Icon(ok ? Icons.check_circle : Icons.cancel, color: warna, size: 34),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        ok ? 'Presensi berhasil' : 'Presensi gagal',
                        style: TextStyle(
                          color: warna,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        result.pesan,
                        style: const TextStyle(color: ink, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ok ? 'Detail presensi' : 'Penyebab yang mungkin',
                  style: const TextStyle(fontWeight: FontWeight.bold, color: ink),
                ),
                const SizedBox(height: 10),
                if (ok) ...[
                  tip('Waktu presensi: ${result.waktu} WIB (batas presensi ${result.batas} WIB)'),
                  tip('Mata pelajaran: ${result.mapel}, kelas ${result.kelas}'),
                ] else
                  ...(result.penyebab.isEmpty ? _penyebabBawaan : result.penyebab)
                      .map(tip),
              ],
            ),
          ),
          const SizedBox(height: 22),
          if (ok) ...[
            primaryButton('Selesai', () => Navigator.pop(context, 'home')),
            const SizedBox(height: 10),
            OutlinedButton(
              onPressed: () => Navigator.pop(context, 'jadwal'),
              style: OutlinedButton.styleFrom(
                foregroundColor: purple,
                minimumSize: const Size.fromHeight(46),
              ),
              child: const Text('Jadwal'),
            ),
          ] else ...[
            primaryButton('Coba lagi', () => Navigator.pop(context, 'ulang')),
            const SizedBox(height: 10),
            OutlinedButton(
              onPressed: () => Navigator.pop(context, 'home'),
              style: OutlinedButton.styleFrom(
                foregroundColor: purple,
                minimumSize: const Size.fromHeight(46),
              ),
              child: const Text('Ke Home'),
            ),
          ],
        ],
      ),
    );
  }
}
