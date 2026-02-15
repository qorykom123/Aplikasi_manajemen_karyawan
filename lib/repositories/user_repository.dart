import '../database/database_helper.dart';
import '../models/user.dart';

class UserRepository {
  final dbHelper = DatabaseHelper.instance;

  Future<int> register(User user) async {
    final db = await dbHelper.database;

    return await db.insert('users', {
      'username': user.username,
      'password': user.password,
      'role': 'user', // WAJIB TAMBAH INI
    });
  }

  Future<User?> login(String username, String password) async {
    final db = await dbHelper.database;

    final result = await db.query(
      'users',
      where: 'username = ? AND password = ?',
      whereArgs: [username, password],
    );

    if (result.isNotEmpty) {
      return User.fromMap(result.first);
    }

    return null;
  }
}
