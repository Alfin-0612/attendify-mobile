import 'package:flutter/material.dart';

import '../models/api_models.dart';
import '../theme.dart';
import 'calendar_page.dart';
import 'home_page.dart';
import 'profile_page.dart';
import 'recap_page.dart';
import 'result_page.dart';
import 'scan_page.dart';
import 'schedule_page.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int selectedIndex = 0;

  /// Dinaikkan setelah presensi berhasil agar Home memuat ulang datanya.
  int homeVersion = 0;

  /// Tanggal yang dipilih dari Kalender untuk ditampilkan di tab Schedule.
  DateTime? jadwalTanggal;
  int jadwalPermintaan = 0;

  Future<void> _onScanResult(PresensiResult hasil) async {
    final aksi = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => ResultPage(result: hasil)),
    );
    if (!mounted) return;

    setState(() {
      if (hasil.success) {
        homeVersion++;
        selectedIndex = aksi == 'jadwal' ? 2 : 0;
      } else if (aksi == 'home') {
        selectedIndex = 0;
      }
      // gagal + 'ulang' / tombol kembali -> tetap di tab Scan
    });
  }

  Future<void> _bukaKalender() async {
    final tanggal = await Navigator.push<DateTime>(
      context,
      MaterialPageRoute(builder: (_) => const CalendarPage()),
    );
    if (!mounted || tanggal == null) return;
    setState(() {
      jadwalTanggal = tanggal;
      jadwalPermintaan++;
      selectedIndex = 2;
    });
  }

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      HomePage(
        version: homeVersion,
        onScan: () => setState(() => selectedIndex = 1),
        onSchedule: () => setState(() => selectedIndex = 2),
        onProfile: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const ProfilePage()),
        ),
        onRecap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const RecapPage()),
        ),
      ),
      // ScanPage hanya dibuat saat tab Scan aktif, sehingga kamera
      // tidak menyala di Home/Schedule dan tidak terbuka dua kali.
      selectedIndex == 1
          ? ScanPage(onResult: _onScanResult)
          : const SizedBox.shrink(),
      SchedulePage(
        onCalendar: _bukaKalender,
        tanggal: jadwalTanggal,
        permintaan: jadwalPermintaan,
      ),
    ];

    return Scaffold(
      body: SafeArea(
        child: IndexedStack(index: selectedIndex, children: pages),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) => setState(() => selectedIndex = index),
        backgroundColor: Colors.white,
        indicatorColor: palePurple,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home, color: purple),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.face_retouching_natural),
            selectedIcon: Icon(Icons.face, color: purple),
            label: 'Scan',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            selectedIcon: Icon(Icons.calendar_month, color: purple),
            label: 'Schedule',
          ),
        ],
      ),
    );
  }
}
