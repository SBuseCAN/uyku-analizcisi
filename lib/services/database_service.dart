import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/sleep_record.dart';

class DatabaseService {
  static final DatabaseService instance = DatabaseService._init();
  static Database? _database;

  DatabaseService._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('uyku_analizcisi.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE sleep_records (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        bed_time TEXT NOT NULL,
        wake_time TEXT NOT NULL,
        quality INTEGER NOT NULL,
        notes TEXT,
        created_at TEXT NOT NULL
      )
    ''');
  }

  // Uyku kaydı ekle
  Future<SleepRecord> insertSleepRecord(SleepRecord record) async {
    final db = await instance.database;
    final id = await db.insert('sleep_records', record.toMap());
    return record.copyWith(id: id);
  }

  // Tüm kayıtları getir
  Future<List<SleepRecord>> getAllSleepRecords() async {
    final db = await instance.database;
    final result = await db.query(
      'sleep_records',
      orderBy: 'bed_time DESC',
    );
    return result.map((map) => SleepRecord.fromMap(map)).toList();
  }

  // Son X günün kayıtlarını getir
  Future<List<SleepRecord>> getRecentSleepRecords(int days) async {
    final db = await instance.database;
    final startDate = DateTime.now().subtract(Duration(days: days));
    
    final result = await db.query(
      'sleep_records',
      where: 'bed_time >= ?',
      whereArgs: [startDate.toIso8601String()],
      orderBy: 'bed_time DESC',
    );
    return result.map((map) => SleepRecord.fromMap(map)).toList();
  }

  // Belirli tarih aralığındaki kayıtları getir
  Future<List<SleepRecord>> getSleepRecordsByDateRange(
    DateTime start,
    DateTime end,
  ) async {
    final db = await instance.database;
    
    final result = await db.query(
      'sleep_records',
      where: 'bed_time >= ? AND bed_time <= ?',
      whereArgs: [start.toIso8601String(), end.toIso8601String()],
      orderBy: 'bed_time ASC',
    );
    return result.map((map) => SleepRecord.fromMap(map)).toList();
  }

  // Kaydı güncelle
  Future<int> updateSleepRecord(SleepRecord record) async {
    final db = await instance.database;
    return await db.update(
      'sleep_records',
      record.toMap(),
      where: 'id = ?',
      whereArgs: [record.id],
    );
  }

  // Kaydı sil
  Future<int> deleteSleepRecord(int id) async {
    final db = await instance.database;
    return await db.delete(
      'sleep_records',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Ortalama uyku süresi
  Future<double> getAverageSleepDuration(int days) async {
    final records = await getRecentSleepRecords(days);
    if (records.isEmpty) return 0;
    
    final totalDuration = records.fold<double>(
      0,
      (sum, record) => sum + record.sleepDuration,
    );
    return totalDuration / records.length;
  }

  // Ortalama uyku kalitesi
  Future<double> getAverageSleepQuality(int days) async {
    final records = await getRecentSleepRecords(days);
    if (records.isEmpty) return 0;
    
    final totalQuality = records.fold<int>(
      0,
      (sum, record) => sum + record.quality,
    );
    return totalQuality / records.length;
  }

  // Sahte veri ekle (demo amaçlı)
  Future<void> insertSampleData() async {
    final db = await instance.database;
    
    // Mevcut kayıt var mı kontrol et
    final existing = await db.query('sleep_records', limit: 1);
    if (existing.isNotEmpty) return; // Zaten veri var
    
    final now = DateTime.now();
    final sampleData = [
      // Son 14 günlük örnek veriler
      SleepRecord(
        bedTime: DateTime(now.year, now.month, now.day - 1, 23, 15),
        wakeTime: DateTime(now.year, now.month, now.day, 7, 30),
        quality: 4,
        notes: 'Güzel bir uyku, rüya gördüm',
      ),
      SleepRecord(
        bedTime: DateTime(now.year, now.month, now.day - 2, 0, 30),
        wakeTime: DateTime(now.year, now.month, now.day - 1, 7, 45),
        quality: 3,
        notes: 'Biraz geç yattım',
      ),
      SleepRecord(
        bedTime: DateTime(now.year, now.month, now.day - 3, 22, 45),
        wakeTime: DateTime(now.year, now.month, now.day - 2, 6, 30),
        quality: 5,
        notes: 'Mükemmel uyku! Erken yattım.',
      ),
      SleepRecord(
        bedTime: DateTime(now.year, now.month, now.day - 4, 23, 30),
        wakeTime: DateTime(now.year, now.month, now.day - 3, 7, 0),
        quality: 4,
        notes: null,
      ),
      SleepRecord(
        bedTime: DateTime(now.year, now.month, now.day - 5, 1, 0),
        wakeTime: DateTime(now.year, now.month, now.day - 4, 8, 30),
        quality: 2,
        notes: 'Çok geç yattım, stresli gündü',
      ),
      SleepRecord(
        bedTime: DateTime(now.year, now.month, now.day - 6, 23, 0),
        wakeTime: DateTime(now.year, now.month, now.day - 5, 7, 15),
        quality: 4,
        notes: 'Hafta sonu dinlendim',
      ),
      SleepRecord(
        bedTime: DateTime(now.year, now.month, now.day - 7, 0, 15),
        wakeTime: DateTime(now.year, now.month, now.day - 6, 9, 0),
        quality: 3,
        notes: 'Cumartesi gecesi',
      ),
      SleepRecord(
        bedTime: DateTime(now.year, now.month, now.day - 8, 22, 30),
        wakeTime: DateTime(now.year, now.month, now.day - 7, 6, 45),
        quality: 5,
        notes: 'Çok iyi uyudum',
      ),
      SleepRecord(
        bedTime: DateTime(now.year, now.month, now.day - 9, 23, 45),
        wakeTime: DateTime(now.year, now.month, now.day - 8, 7, 30),
        quality: 3,
        notes: null,
      ),
      SleepRecord(
        bedTime: DateTime(now.year, now.month, now.day - 10, 0, 0),
        wakeTime: DateTime(now.year, now.month, now.day - 9, 6, 30),
        quality: 2,
        notes: 'Gece birkaç kez uyandım',
      ),
      SleepRecord(
        bedTime: DateTime(now.year, now.month, now.day - 11, 23, 15),
        wakeTime: DateTime(now.year, now.month, now.day - 10, 7, 0),
        quality: 4,
        notes: 'Normal bir gece',
      ),
      SleepRecord(
        bedTime: DateTime(now.year, now.month, now.day - 12, 22, 45),
        wakeTime: DateTime(now.year, now.month, now.day - 11, 6, 15),
        quality: 4,
        notes: null,
      ),
      SleepRecord(
        bedTime: DateTime(now.year, now.month, now.day - 13, 1, 30),
        wakeTime: DateTime(now.year, now.month, now.day - 12, 9, 0),
        quality: 1,
        notes: 'Çok kötü uyku, baş ağrısı',
      ),
      SleepRecord(
        bedTime: DateTime(now.year, now.month, now.day - 14, 23, 0),
        wakeTime: DateTime(now.year, now.month, now.day - 13, 7, 30),
        quality: 5,
        notes: 'Harika bir uyku',
      ),
    ];

    for (var record in sampleData) {
      await db.insert('sleep_records', record.toMap());
    }
  }

  Future close() async {
    final db = await instance.database;
    db.close();
  }
}
