import 'dart:io';

import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

import '../models/report.dart';

class DatabaseService {
  DatabaseService._privateConstructor();
  static final DatabaseService instance = DatabaseService._privateConstructor();

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<void> init() async {
    _database = await database;
  }

  Future<Database> _initDatabase() async {
    final Directory documentsDirectory = await getApplicationDocumentsDirectory();
    final path = join(documentsDirectory.path, 'smart_reports.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE reports(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        summary TEXT NOT NULL,
        source TEXT NOT NULL,
        synced INTEGER NOT NULL,
        createdAt TEXT NOT NULL
      )
    ''');
  }

  Future<int> insertReport(ReportItem item) async {
    final db = await database;
    return await db.insert('reports', item.toMap());
  }

  Future<List<ReportItem>> getReports() async {
    final db = await database;
    final rows = await db.query('reports', orderBy: 'createdAt DESC');
    return rows.map((row) => ReportItem.fromMap(row)).toList();
  }

  Future<List<ReportItem>> getPendingReports() async {
    final db = await database;
    final rows = await db.query('reports', where: 'synced = ?', whereArgs: [0]);
    return rows.map((row) => ReportItem.fromMap(row)).toList();
  }

  Future<int> updateReport(ReportItem item) async {
    final db = await database;
    return await db.update(
      'reports',
      item.toMap(),
      where: 'id = ?',
      whereArgs: [item.id],
    );
  }

  Future<int> deleteReport(int id) async {
    final db = await database;
    return await db.delete(
      'reports',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
