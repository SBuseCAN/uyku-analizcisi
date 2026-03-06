import 'package:flutter/foundation.dart';
import '../models/sleep_record.dart';
import '../services/database_service.dart';
import '../services/analysis_service.dart';

class SleepProvider with ChangeNotifier {
  final DatabaseService _dbService = DatabaseService.instance;
  final AnalysisService _analysisService = AnalysisService.instance;

  List<SleepRecord> _records = [];
  List<SleepRecord> _weeklyRecords = [];
  SleepAnalysis? _weeklyAnalysis;
  bool _isLoading = false;
  String? _error;

  // Getters
  List<SleepRecord> get records => _records;
  List<SleepRecord> get weeklyRecords => _weeklyRecords;
  SleepAnalysis? get weeklyAnalysis => _weeklyAnalysis;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Son kaydı al
  SleepRecord? get lastRecord => _records.isNotEmpty ? _records.first : null;

  // Bugünün kaydı
  SleepRecord? get todayRecord {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    
    try {
      return _records.firstWhere((r) {
        final recordDate = DateTime(r.wakeTime.year, r.wakeTime.month, r.wakeTime.day);
        return recordDate == today;
      });
    } catch (e) {
      return null;
    }
  }

  // Verileri yükle
  Future<void> loadRecords() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _records = await _dbService.getAllSleepRecords();
      _weeklyRecords = await _dbService.getRecentSleepRecords(7);
      _weeklyAnalysis = _analysisService.analyzeRecords(_weeklyRecords);
    } catch (e) {
      _error = 'Veriler yüklenirken hata oluştu: $e';
    }

    _isLoading = false;
    notifyListeners();
  }

  // Yeni kayıt ekle
  Future<bool> addRecord(SleepRecord record) async {
    try {
      final newRecord = await _dbService.insertSleepRecord(record);
      _records.insert(0, newRecord);
      
      // Haftalık verileri güncelle
      await _refreshWeeklyData();
      
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Kayıt eklenirken hata oluştu: $e';
      notifyListeners();
      return false;
    }
  }

  // Kayıt güncelle
  Future<bool> updateRecord(SleepRecord record) async {
    try {
      await _dbService.updateSleepRecord(record);
      
      final index = _records.indexWhere((r) => r.id == record.id);
      if (index != -1) {
        _records[index] = record;
      }
      
      // Haftalık verileri güncelle
      await _refreshWeeklyData();
      
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Kayıt güncellenirken hata oluştu: $e';
      notifyListeners();
      return false;
    }
  }

  // Kayıt sil
  Future<bool> deleteRecord(int id) async {
    try {
      await _dbService.deleteSleepRecord(id);
      _records.removeWhere((r) => r.id == id);
      
      // Haftalık verileri güncelle
      await _refreshWeeklyData();
      
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Kayıt silinirken hata oluştu: $e';
      notifyListeners();
      return false;
    }
  }

  // Haftalık verileri yenile
  Future<void> _refreshWeeklyData() async {
    _weeklyRecords = await _dbService.getRecentSleepRecords(7);
    _weeklyAnalysis = _analysisService.analyzeRecords(_weeklyRecords);
  }

  // Belirli tarih aralığı için analiz al
  Future<SleepAnalysis> getAnalysisForDateRange(DateTime start, DateTime end) async {
    final records = await _dbService.getSleepRecordsByDateRange(start, end);
    return _analysisService.analyzeRecords(records);
  }

  // Son X günün analizini al
  Future<SleepAnalysis> getAnalysisForDays(int days) async {
    final records = await _dbService.getRecentSleepRecords(days);
    return _analysisService.analyzeRecords(records);
  }

  // Ay bazında kayıtları grupla
  Map<String, List<SleepRecord>> getRecordsGroupedByMonth() {
    final Map<String, List<SleepRecord>> grouped = {};
    
    for (var record in _records) {
      final key = '${record.bedTime.year}-${record.bedTime.month.toString().padLeft(2, '0')}';
      grouped.putIfAbsent(key, () => []);
      grouped[key]!.add(record);
    }
    
    return grouped;
  }

  // Hata mesajını temizle
  void clearError() {
    _error = null;
    notifyListeners();
  }
}
