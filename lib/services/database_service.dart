// lib/services/database_service.dart

import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/settings_model.dart';
import '../models/locked_app_model.dart';

/// Service SQLite — 2 tables : settings + locked_apps
class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  static Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDatabase();
    return _db!;
  }

  Future<Database> _initDatabase() async {
    final path = join(await getDatabasesPath(), 'parentguard.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    // Table settings : une seule ligne (configuration unique)
    await db.execute('''
      CREATE TABLE settings (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        email TEXT NOT NULL,
        loginPasswordHash TEXT NOT NULL,
        parentalPinHash TEXT NOT NULL
      )
    ''');

    // Table locked_apps : applications verrouillées
    await db.execute('''
      CREATE TABLE locked_apps (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        appName TEXT NOT NULL,
        packageName TEXT NOT NULL UNIQUE,
        isLocked INTEGER NOT NULL DEFAULT 0
      )
    ''');
  }

  // ── SETTINGS ─────────────────────────────────────────────

  /// Sauvegarde la configuration (insert ou update)
  Future<void> saveSettings(SettingsModel settings) async {
    final db = await database;
    final existing = await getSettings();
    if (existing == null) {
      await db.insert('settings', settings.toMap());
    } else {
      await db.update('settings', settings.toMap(),
          where: 'id = ?', whereArgs: [existing.id]);
    }
  }

  /// Récupère la configuration unique
  Future<SettingsModel?> getSettings() async {
    final maps = await (await database).query('settings', limit: 1);
    return maps.isEmpty ? null : SettingsModel.fromMap(maps.first);
  }

  /// Vérifie si l'app a déjà été configurée
  Future<bool> isConfigured() async => (await getSettings()) != null;

  // ── LOCKED APPS ───────────────────────────────────────────

  /// Insère ou met à jour une application
  Future<void> upsertApp(LockedAppModel app) async {
    await (await database).insert(
      'locked_apps',
      app.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Récupère toutes les applications connues
  Future<List<LockedAppModel>> getAllApps() async {
    final maps = await (await database).query('locked_apps',
        orderBy: 'appName ASC');
    return maps.map(LockedAppModel.fromMap).toList();
  }

  /// Récupère uniquement les packageNames verrouillés (accès rapide)
  Future<Set<String>> getLockedPackages() async {
    final maps = await (await database).query(
      'locked_apps',
      columns: ['packageName'],
      where: 'isLocked = 1',
    );
    return maps.map((m) => m['packageName'] as String).toSet();
  }

  /// Bascule le statut verrouillé d'une app
  Future<void> toggleLock(String packageName, bool isLocked) async {
    await (await database).update(
      'locked_apps',
      {'isLocked': isLocked ? 1 : 0},
      where: 'packageName = ?',
      whereArgs: [packageName],
    );
  }

  /// Supprime une application de la liste
  Future<void> deleteApp(String packageName) async {
    await (await database).delete(
      'locked_apps',
      where: 'packageName = ?',
      whereArgs: [packageName],
    );
  }
}
