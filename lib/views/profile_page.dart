import 'package:flutter/material.dart';

import '../models/student.dart';
import '../services/api_service.dart';
import '../theme.dart';
import 'login_page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  Student? student;
  String? error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final s = await ApiService.me();
      if (!mounted) return;
      setState(() {
        student = s;
        error = null;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => error = e.message);
    }
  }

  void _segera(String nama) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$nama akan segera tersedia.')),
    );
  }

  Future<void> _keluar() async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Keluar'),
        content: const Text('Anda yakin ingin keluar dari akun ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
    if (yakin != true) return;

    await ApiService.logout();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = student;

    return Scaffold(
      appBar: AppBar(title: const Text('Profil Saya')),
      body: s == null
          ? Center(
              child: error == null
                  ? const CircularProgressIndicator()
                  : Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(error!, textAlign: TextAlign.center),
                          const SizedBox(height: 12),
                          FilledButton(onPressed: _load, child: const Text('Coba lagi')),
                        ],
                      ),
                    ),
            )
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                const Center(
                  child: CircleAvatar(
                    radius: 45,
                    backgroundColor: palePurple,
                    child: Icon(Icons.person, size: 55, color: purple),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  s.nama,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: ink,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Siswa | ${s.kelas}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: muted, fontSize: 13),
                ),
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Informasi Siswa',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                          color: ink,
                        ),
                      ),
                      const SizedBox(height: 14),
                      _baris('NISN', s.nisn),
                      const Divider(height: 24),
                      _baris('Kelas', s.kelas),
                      const Divider(height: 24),
                      _baris('Tahun ajaran', s.tahunAjaran),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      _menu(Icons.lock_outline, 'Ubah kata sandi', () => _segera('Ubah kata sandi')),
                      _menu(Icons.notifications_none, 'Notifikasi presensi', () => _segera('Pengaturan notifikasi')),
                      _menu(Icons.help_outline, 'Bantuan', () => _segera('Bantuan')),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                OutlinedButton.icon(
                  onPressed: _keluar,
                  icon: const Icon(Icons.logout, size: 18),
                  label: const Text('Keluar'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: purple,
                    side: const BorderSide(color: palePurple),
                    minimumSize: const Size.fromHeight(48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(13),
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _baris(String label, String value) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(label, style: const TextStyle(color: muted, fontSize: 13)),
      Text(
        value,
        style: const TextStyle(fontWeight: FontWeight.w600, color: ink, fontSize: 13),
      ),
    ],
  );

  Widget _menu(IconData icon, String label, VoidCallback onTap) => ListTile(
    onTap: onTap,
    leading: Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: palePurple,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(icon, size: 20, color: purple),
    ),
    title: Text(
      label,
      style: const TextStyle(fontWeight: FontWeight.w600, color: ink, fontSize: 14),
    ),
    trailing: const Icon(Icons.chevron_right, color: purple),
  );
}
