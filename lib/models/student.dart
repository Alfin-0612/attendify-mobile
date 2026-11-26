class Student {
  final String nama;
  final String username;
  final String nisn;
  final String kelas;
  final String tahunAjaran;

  const Student({
    required this.nama,
    required this.username,
    required this.nisn,
    required this.kelas,
    required this.tahunAjaran,
  });

  factory Student.fromJson(Map<String, dynamic> j) => Student(
        nama: (j['nama'] ?? '') as String,
        username: (j['username'] ?? '') as String,
        nisn: (j['nisn'] ?? '') as String,
        kelas: (j['kelas'] ?? '') as String,
        tahunAjaran: (j['tahun_ajaran'] ?? '') as String,
      );
}
