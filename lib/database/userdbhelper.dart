import 'dart:async';

import 'package:path/path.dart';
import 'package:safestep/models/usermodel.dart';
import 'package:sqflite/sqflite.dart';

class UserDatabaseHelper {
  UserDatabaseHelper._privateConstructor();
  static final UserDatabaseHelper instance =
  UserDatabaseHelper._privateConstructor();

  static Database? _database;
  static const String _dbName = 'safestep_users.db';
  static const int _dbVersion = 1;
  static const String tableUsers = 'users';

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final String dbPath = await getDatabasesPath();
    final String path = join(dbPath, _dbName);

    return openDatabase(
      path,
      version: _dbVersion,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $tableUsers (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        password TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');
  }

  Future<int> registerUser(UserModel user) async {
    final Database db = await database;
    final String cleanEmail = user.email.trim().toLowerCase();

    final existing = await db.query(
      tableUsers,
      where: 'email = ?',
      whereArgs: [cleanEmail],
      limit: 1,
    );

    if (existing.isNotEmpty) {
      return -1;
    }

    final userToInsert = user.copyWith(
      name: user.name.trim(),
      email: cleanEmail,
      createdAt: user.createdAt.isNotEmpty
          ? user.createdAt
          : DateTime.now().toIso8601String(),
    );

    final map = userToInsert.toMap()..remove('id');

    return db.insert(
      tableUsers,
      map,
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  Future<UserModel?> loginUser({
    required String email,
    required String password,
  }) async {
    final Database db = await database;
    final String cleanEmail = email.trim().toLowerCase();

    final maps = await db.query(
      tableUsers,
      where: 'email = ? AND password = ?',
      whereArgs: [cleanEmail, password],
      limit: 1,
    );

    if (maps.isNotEmpty) {
      return UserModel.fromMap(maps.first);
    }
    return null;
  }

  Future<UserModel?> getUserByEmail(String email) async {
    final Database db = await database;
    final String cleanEmail = email.trim().toLowerCase();

    final maps = await db.query(
      tableUsers,
      where: 'email = ?',
      whereArgs: [cleanEmail],
      limit: 1,
    );

    if (maps.isNotEmpty) {
      return UserModel.fromMap(maps.first);
    }
    return null;
  }

  Future<int> updateName({
    required String email,
    required String newName,
  }) async {
    final Database db = await database;
    final String cleanEmail = email.trim().toLowerCase();

    return db.update(
      tableUsers,
      {'name': newName.trim()},
      where: 'email = ?',
      whereArgs: [cleanEmail],
    );
  }

  Future<int> updatePassword({
    required String email,
    required String newPassword,
  }) async {
    final Database db = await database;
    final String cleanEmail = email.trim().toLowerCase();

    return db.update(
      tableUsers,
      {'password': newPassword},
      where: 'email = ?',
      whereArgs: [cleanEmail],
    );
  }

  Future<void> closeDatabase() async {
    final Database? db = _database;
    if (db != null && db.isOpen) {
      await db.close();
      _database = null;
    }
  }
}