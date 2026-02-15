import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._internal();
  DatabaseHelper._internal();
  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'karyawan_app.db');

    return await openDatabase(path, version: 3, onCreate: _onCreate);
  }

  Future<void> _onCreate(Database db, int version) async {
    // ================= USERS =================
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT UNIQUE NOT NULL,
        password TEXT NOT NULL,
        role TEXT NOT NULL
      )
    ''');

    // Default Admin
    await db.insert('users', {
      'username': 'admin',
      'password': 'admin123',
      'role': 'admin',
    });

    // ================= AKTIVITAS =================
    await db.execute('''
      CREATE TABLE aktivitas (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER,
        deskripsi TEXT,
        tanggal TEXT
      )
    ''');

    // ================= DIVISI =================
    await db.execute('''
      CREATE TABLE divisi (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nama_divisi TEXT NOT NULL
      )
    ''');

    // ================= KARYAWAN =================
    await db.execute('''
      CREATE TABLE karyawan (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nama TEXT NOT NULL,
        nik TEXT NOT NULL,
        gender TEXT,
        hobi TEXT,
        status_aktif INTEGER,
        divisi_id INTEGER,
        foto_profil TEXT
      )
    ''');

    await db.insert('divisi', {'nama_divisi': 'HRD'});
    await db.insert('divisi', {'nama_divisi': 'Keuangan'});
    await db.insert('divisi', {'nama_divisi': 'IT'});
    await db.insert('divisi', {'nama_divisi': 'Marketing'});
  }

  // ================= AUTH =================

  Future<Map<String, dynamic>?> loginUser(
    String username,
    String password,
  ) async {
    final db = await database;

    final result = await db.query(
      'users',
      where: 'username = ? AND password = ?',
      whereArgs: [username, password],
    );

    if (result.isNotEmpty) return result.first;
    return null;
  }

  Future<int> registerUser(String username, String password) async {
    final db = await database;

    return await db.insert('users', {
      'username': username,
      'password': password,
      'role': 'user', // default user biasa
    });
  }

  // ================= AKTIVITAS =================

  Future<void> insertAktivitas(int userId, String deskripsi) async {
    final db = await database;

    await db.insert('aktivitas', {
      'user_id': userId,
      'deskripsi': deskripsi,
      'tanggal': DateTime.now().toString(),
    });
  }

  Future<List<Map<String, dynamic>>> getAktivitasByUser(int userId) async {
    final db = await database;

    return await db.query(
      'aktivitas',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'id DESC',
    );
  }
}
