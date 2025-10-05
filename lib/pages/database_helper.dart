import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/user.dart'; 

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('hydroritmo.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT UNIQUE,
        password TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE water_logs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER,
        date TEXT,
        amount INTEGER,
        FOREIGN KEY (user_id) REFERENCES users (id)
      )
    ''');
  }

  Future<int> insertUser(String name, String password) async {
    final db = await instance.database;
    return await db.insert('users', {'name': name, 'password': password});
  }

  Future<Map<String, dynamic>?> getUser(String name) async {
    final db = await instance.database;
    final result = await db.query(
      'users',
      where: 'name = ?',
      whereArgs: [name],
    );
    return result.isNotEmpty ? result.first : null;
  }

  Future<int> insertWaterLog(int userId, String date, int amount) async {
    final db = await instance.database;
    return await db.insert('water_logs', {
      'user_id': userId,
      'date': date,
      'amount': amount,
    });
  }

  Future<int> updateWaterLog(int id, int amount) async {
    final db = await instance.database;
    return await db.update(
      'water_logs',
      {'amount': amount},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<Map<String, dynamic>>> getWaterLogs(int userId) async {
    final db = await instance.database;
    return await db.query(
      'water_logs',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'date DESC',
    );
  }

  Future<int> getTotalTomadoHoy(int userId, String fechaInicio, String fechaFin) async {
    final db = await instance.database;
    final result = await db.rawQuery(
      '''
      SELECT SUM(amount) as total 
      FROM water_logs 
      WHERE user_id = ? AND date >= ? AND date < ?
      ''',
      [userId, fechaInicio, fechaFin],
    );

    if (result.isNotEmpty && result.first['total'] != null) {
      return result.first['total'] as int;
    }
    return 0;
  }

  Future<void> close() async {
    final db = await instance.database;
    db.close();
  }

  Future<List<User>> getAllUsers() async {
    final db = await instance.database;
    final result = await db.query('users');
    return result.map((map) => User.fromMap(map)).toList();
  }

  Future<int> updateUser(User user) async {
    final db = await instance.database;
    return await db.update(
      'users',
      user.toMap(),
      where: 'id = ?',
      whereArgs: [user.id],
    );
  }

  Future<int> deleteUser(int id) async {
    final db = await instance.database;
    return await db.delete(
      'users',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
