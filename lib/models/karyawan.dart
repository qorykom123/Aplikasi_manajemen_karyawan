class Karyawan {
  final int? id;
  final String nama;
  final String nik;
  final String? gender;

  /// hobi dipakai untuk menyimpan SKILL
  /// format: "Flutter,Laravel,UI/UX"
  final String? hobi;

  /// statusAktif:
  /// 1 = Aktif
  /// 0 = Nonaktif
  final int statusAktif;

  /// relasi ke tabel divisi (divisi.id)
  final int divisiId;

  /// path foto (local file)
  final String? fotoProfil;

  Karyawan({
    this.id,
    required this.nama,
    required this.nik,
    this.gender,
    this.hobi,
    required this.statusAktif,
    required this.divisiId,
    this.fotoProfil,
  });

  // =========================
  // OBJECT -> MAP (INSERT / UPDATE)
  // =========================
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nama': nama,
      'nik': nik,
      'gender': gender,
      'hobi': hobi,
      'status_aktif': statusAktif,
      'divisi_id': divisiId,
      'foto_profil': fotoProfil,
    };
  }

  // =========================
  // MAP -> OBJECT (SELECT)
  // =========================
  factory Karyawan.fromMap(Map<String, dynamic> map) {
    return Karyawan(
      id: map['id'] as int?,
      nama: map['nama'] ?? '',
      nik: map['nik'] ?? '',
      gender: map['gender'],
      hobi: map['hobi'],
      statusAktif: map['status_aktif'] ?? 0,
      divisiId: map['divisi_id'] ?? 0,
      fotoProfil: map['foto_profil'],
    );
  }

  // =========================
  // HELPER (OPTIONAL, TAPI BERGUNA)
  // =========================

  /// ambil list skill dari field hobi
  List<String> get skillList {
    if (hobi == null || hobi!.isEmpty) return [];
    return hobi!.split(',');
  }

  /// ubah status ke teks
  String get statusText => statusAktif == 1 ? "Aktif" : "Nonaktif";
}
