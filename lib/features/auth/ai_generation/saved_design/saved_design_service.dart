import 'dart:io';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'Saveddesignscreen.dart';

class SavedDesignService {
  static Database? _database;
  static const String tableName = 'saved_designs';

  // ================================
  // DATABASE INITIALIZATION
  // ================================
  static Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  static Future<Database> _initDatabase() async {
    Directory documentsDirectory = await getApplicationDocumentsDirectory();
    String path = join(documentsDirectory.path, 'saved_designs.db');

    return await openDatabase(path, version: 1, onCreate: _onCreate);
  }

  static Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $tableName (
        id TEXT PRIMARY KEY,
        originalImagePath TEXT NOT NULL,
        generatedImageUrl TEXT NOT NULL,
        roomType TEXT NOT NULL,
        roomStyle TEXT NOT NULL,
        colorStyle TEXT NOT NULL,
        savedAt TEXT NOT NULL
      )
    ''');
  }

  // ================================
  // SAVE DESIGN
  // ================================
  static Future<void> saveDesign(SavedDesign design) async {
    final db = await database;
    await db.insert(
      tableName,
      design.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // ================================
  // GET ALL DESIGNS
  // ================================
  static Future<List<SavedDesign>> getAllDesigns() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      tableName,
      orderBy: 'savedAt DESC', // Latest first
    );

    return List.generate(maps.length, (i) {
      return SavedDesign.fromMap(maps[i]);
    });
  }

  // ================================
  // GET SINGLE DESIGN BY ID
  // ================================
  static Future<SavedDesign?> getDesignById(String id) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      tableName,
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isEmpty) return null;
    return SavedDesign.fromMap(maps.first);
  }

  // ================================
  // DELETE DESIGN
  // ================================
  static Future<void> deleteDesign(String id) async {
    final db = await database;
    await db.delete(tableName, where: 'id = ?', whereArgs: [id]);
  }

  // ================================
  // DELETE ALL DESIGNS
  // ================================
  static Future<void> deleteAllDesigns() async {
    final db = await database;
    await db.delete(tableName);
  }

  // ================================
  // COUNT DESIGNS
  // ================================
  static Future<int> getDesignCount() async {
    final db = await database;
    final count = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM $tableName'),
    );
    return count ?? 0;
  }
}
