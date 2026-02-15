import '../database/database_helper.dart';
import '../models/karyawan.dart';
import '../models/divisi.dart';

class KaryawanRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  // =========================
  // KARYAWAN CRUD
  // =========================

  Future<List<Karyawan>> getKaryawan() async {
    final db = await _dbHelper.database;
    final result = await db.query('karyawan');
    return result.map((e) => Karyawan.fromMap(e)).toList();
  }

  Future<List<Map<String, dynamic>>> getKaryawanWithDivisi() async {
    final db = await _dbHelper.database;

    return await db.rawQuery('''
      SELECT 
        k.*,
        IFNULL(d.nama_divisi, 'Tanpa Divisi') as nama_divisi
      FROM karyawan k
      LEFT JOIN divisi d ON k.divisi_id = d.id
    ''');
  }

  Future<Map<String, dynamic>?> getKaryawanDetail(int id) async {
    final db = await _dbHelper.database;

    final result = await db.rawQuery(
      '''
      SELECT 
        k.*,
        IFNULL(d.nama_divisi, 'Tanpa Divisi') as nama_divisi
      FROM karyawan k
      LEFT JOIN divisi d ON k.divisi_id = d.id
      WHERE k.id = ?
      ''',
      [id],
    );

    return result.isNotEmpty ? result.first : null;
  }

  Future<int> tambahKaryawan(Karyawan karyawan) async {
    final db = await _dbHelper.database;
    return await db.insert('karyawan', karyawan.toMap());
  }

  Future<int> updateKaryawan(Karyawan karyawan) async {
    final db = await _dbHelper.database;
    return await db.update(
      'karyawan',
      karyawan.toMap(),
      where: 'id = ?',
      whereArgs: [karyawan.id],
    );
  }

  Future<int> hapusKaryawan(int id) async {
    final db = await _dbHelper.database;
    return await db.delete('karyawan', where: 'id = ?', whereArgs: [id]);
  }

  // =========================
  // DIVISI
  // =========================

  Future<List<Divisi>> getDivisi() async {
    final db = await _dbHelper.database;
    final result = await db.query('divisi');
    return result.map((e) => Divisi.fromMap(e)).toList();
  }

  // =========================
  // VALIDATION (FIXED)
  // =========================

  String? validateKaryawan(Karyawan karyawan) {
    if (karyawan.nama.trim().isEmpty) {
      return "Nama tidak boleh kosong";
    }

    if (karyawan.nik.trim().isEmpty) {
      return "NIK tidak boleh kosong";
    }

    // karena divisiId NON-NULLABLE
    // cukup validasi ID > 0
    if (karyawan.divisiId <= 0) {
      return "Divisi wajib dipilih";
    }

    return null;
  }
}
