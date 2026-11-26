import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../models/api_models.dart';
import '../services/api_service.dart';
import '../theme.dart';
import '../widgets/custom_cards.dart';

class ScanPage extends StatefulWidget {
  final Future<void> Function(PresensiResult hasil) onResult;

  const ScanPage({super.key, required this.onResult});

  @override
  State<ScanPage> createState() => _ScanPageState();
}

class _ScanPageState extends State<ScanPage> {
  List<CameraDescription> _cameras = [];
  int _camIndex = 0;
  CameraController? _controller;
  bool _loadingCam = true;
  String? _camError;

  SesiAktif? _sesi;
  String? _sesiError;
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    _loadSesi();
    _initCamera();
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  // ---------- sesi ----------
  Future<void> _loadSesi() async {
    try {
      final s = await ApiService.sesiAktif();
      if (!mounted) return;
      setState(() {
        _sesi = s;
        _sesiError = null;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _sesiError = e.message);
    }
  }

  // ---------- kamera ----------
  Future<void> _initCamera() async {
    try {
      if (_cameras.isEmpty) {
        _cameras = await availableCameras();
        if (_cameras.isEmpty) throw Exception('Kamera tidak ditemukan.');
        final front = _cameras.indexWhere(
          (c) => c.lensDirection == CameraLensDirection.front,
        );
        _camIndex = front >= 0 ? front : 0;
      }

      final controller = CameraController(
        _cameras[_camIndex],
        ResolutionPreset.medium,
        enableAudio: false,
      );
      await controller.initialize();

      if (!mounted) {
        await controller.dispose();
        return;
      }
      setState(() {
        _controller = controller;
        _loadingCam = false;
        _camError = null;
      });
    } on CameraException catch (e) {
      if (!mounted) return;
      final ditolak = e.code.toLowerCase().contains('denied');
      setState(() {
        _loadingCam = false;
        _camError = ditolak
            ? 'Izin kamera ditolak. Aktifkan izin kamera di pengaturan perangkat.'
            : 'Kamera gagal dibuka: ${e.description ?? e.code}';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loadingCam = false;
        _camError = 'Kamera gagal dibuka: $e';
      });
    }
  }

  void _retryCamera() {
    setState(() {
      _loadingCam = true;
      _camError = null;
    });
    _initCamera();
  }

  Future<void> _switchCamera() async {
    if (_sending) return;
    if (_cameras.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Perangkat hanya punya satu kamera.')),
      );
      return;
    }
    final lama = _controller;
    setState(() {
      _controller = null;
      _loadingCam = true;
    });
    await lama?.dispose();
    _camIndex = (_camIndex + 1) % _cameras.length;
    await _initCamera();
  }

  // ---------- presensi ----------
  bool get _bisaScan {
    final c = _controller;
    final s = _sesi;
    return !_sending &&
        c != null &&
        c.value.isInitialized &&
        s != null &&
        s.aktif &&
        !s.sudahPresensi &&
        s.id != null;
  }

  Future<void> _mulai({bool simulasiGagal = false}) async {
    if (!_bisaScan) return;
    final controller = _controller!;
    final sesiId = _sesi!.id!;

    setState(() => _sending = true);
    try {
      final foto = await controller.takePicture();
      final hasil = await ApiService.kirimPresensi(
        sesiId: sesiId,
        foto: foto,
        simulasiGagal: simulasiGagal,
      );
      if (!mounted) return;
      await widget.onResult(hasil);
      if (!mounted) return;
      await _loadSesi();
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Gagal mengambil foto: $e')));
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  // ---------- tampilan ----------
  Widget _statusCard() {
    IconData icon = Icons.face_retouching_natural;
    Color warna = purple;
    String judul = 'Siap memindai';
    String isi = 'Pastikan wajah terlihat jelas dan cahaya cukup';

    if (_sending) {
      icon = Icons.hourglass_top;
      judul = 'Memproses...';
      isi = 'Mohon tunggu, wajah sedang diverifikasi.';
    } else if (_camError != null) {
      icon = Icons.error_outline;
      warna = red;
      judul = 'Kamera bermasalah';
      isi = _camError!;
    } else if (_sesiError != null) {
      icon = Icons.cloud_off;
      warna = red;
      judul = 'Tidak dapat memeriksa sesi';
      isi = _sesiError!;
    } else if (_sesi == null) {
      icon = Icons.hourglass_empty;
      judul = 'Memeriksa sesi presensi...';
      isi = 'Sebentar ya.';
    } else if (!_sesi!.aktif) {
      icon = Icons.lock_clock;
      warna = muted;
      judul = 'Presensi belum dibuka';
      isi = _sesi!.pesan.isEmpty ? 'Belum ada sesi presensi saat ini.' : _sesi!.pesan;
    } else if (_sesi!.sudahPresensi) {
      icon = Icons.check_circle;
      warna = green;
      judul = 'Sudah presensi';
      isi = 'Presensi Anda untuk ${_sesi!.mapel ?? 'sesi ini'} sudah tercatat.';
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: palePurple,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: warna, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  judul,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: ink,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 2),
                Text(isi, style: const TextStyle(color: muted, fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _chip(String text, {IconData? icon}) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    decoration: BoxDecoration(
      color: const Color(0x99000000),
      borderRadius: BorderRadius.circular(10),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 14, color: Colors.white),
          const SizedBox(width: 6),
        ],
        Text(text, style: const TextStyle(color: Colors.white, fontSize: 12)),
      ],
    ),
  );

  Widget _preview() {
    final c = _controller;

    if (_loadingCam) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_camError != null || c == null || !c.value.isInitialized) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _camError ?? 'Kamera belum siap.',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white),
              ),
              const SizedBox(height: 12),
              ElevatedButton(onPressed: _retryCamera, child: const Text('Coba lagi')),
            ],
          ),
        ),
      );
    }

    final size = c.value.previewSize!;
    return Stack(
      fit: StackFit.expand,
      children: [
        ClipRect(
          child: FittedBox(
            fit: BoxFit.cover,
            child: SizedBox(
              width: size.height,
              height: size.width,
              child: CameraPreview(c),
            ),
          ),
        ),
        Center(
          child: Container(
            width: 205,
            height: 260,
            decoration: const ShapeDecoration(
              shape: CircleBorder(
                eccentricity: 1,
                side: BorderSide(color: Color(0xFF8B7CFF), width: 3),
              ),
            ),
          ),
        ),
        Positioned(top: 12, left: 12, child: _chip('CAM', icon: Icons.photo_camera)),
        Positioned(top: 12, right: 12, child: _chip('HD')),
        const Positioned(
          bottom: 15,
          left: 10,
          right: 10,
          child: Text(
            'Geser wajah ke dalam oval untuk memulai presensi',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: 12,
              shadows: [Shadow(color: Colors.black, blurRadius: 5)],
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final bisa = _bisaScan;

    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const SizedBox(height: 8),
        const Text(
          'Pindai wajah anda',
          style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold, color: ink),
        ),
        const SizedBox(height: 6),
        const Text(
          'Arahkan kamera ke wajah anda untuk melakukan presensi secara langsung',
          style: TextStyle(color: muted, fontSize: 13),
        ),
        const SizedBox(height: 16),
        _statusCard(),
        const SizedBox(height: 14),
        Container(
          height: 340,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: Colors.black,
            borderRadius: BorderRadius.circular(22),
          ),
          child: _preview(),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              flex: 5,
              child: SizedBox(
                height: 48,
                child: FilledButton.icon(
                  onPressed: bisa ? _mulai : null,
                  // Debug saja: tekan lama untuk menguji layar "Presensi gagal"
                  // (hanya bekerja bila backend memakai mode 'stub').
                  onLongPress: bisa && kDebugMode
                      ? () => _mulai(simulasiGagal: true)
                      : null,
                  icon: const Icon(Icons.camera_alt, size: 18),
                  label: Text(_sending ? 'Memproses...' : 'Mulai presensi'),
                  style: FilledButton.styleFrom(
                    backgroundColor: purple,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: const Color(0x806254F5),
                    disabledForegroundColor: Colors.white70,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(13),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 3,
              child: SizedBox(
                height: 48,
                child: OutlinedButton(
                  onPressed: _sending ? null : _switchCamera,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: purple,
                    side: const BorderSide(color: palePurple),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(13),
                    ),
                  ),
                  child: const Text('Ganti kamera', textAlign: TextAlign.center),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Tips presensi',
                style: TextStyle(fontWeight: FontWeight.bold, color: ink),
              ),
              const SizedBox(height: 10),
              tip('Pastikan wajah terlihat jelas dan tidak tertutup masker atau topi'),
              tip('Jaga cahaya sekitar cukup agar pengenalan wajah lebih akurat'),
            ],
          ),
        ),
      ],
    );
  }
}
