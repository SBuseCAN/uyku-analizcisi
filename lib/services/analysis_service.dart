import '../models/sleep_record.dart';

class SleepAnalysis {
  final double averageDuration;
  final double averageQuality;
  final double averageBedTimeHour;
  final double averageWakeTimeHour;
  final int totalRecords;
  final double consistencyScore; // 0-100
  final List<String> recommendations;
  final Map<int, double> dailyDurations; // weekday -> average hours
  final Map<int, double> dailyQualities; // weekday -> average quality

  SleepAnalysis({
    required this.averageDuration,
    required this.averageQuality,
    required this.averageBedTimeHour,
    required this.averageWakeTimeHour,
    required this.totalRecords,
    required this.consistencyScore,
    required this.recommendations,
    required this.dailyDurations,
    required this.dailyQualities,
  });
}

class AnalysisService {
  static final AnalysisService instance = AnalysisService._init();
  AnalysisService._init();

  // Uyku kayıtlarını analiz et
  SleepAnalysis analyzeRecords(List<SleepRecord> records) {
    if (records.isEmpty) {
      return SleepAnalysis(
        averageDuration: 0,
        averageQuality: 0,
        averageBedTimeHour: 0,
        averageWakeTimeHour: 0,
        totalRecords: 0,
        consistencyScore: 0,
        recommendations: ['Henüz yeterli uyku kaydı yok. Uyku verisi kaydetmeye başlayın!'],
        dailyDurations: {},
        dailyQualities: {},
      );
    }

    // Ortalama uyku süresi
    final avgDuration = records.fold<double>(
      0,
      (sum, r) => sum + r.sleepDuration,
    ) / records.length;

    // Ortalama kalite
    final avgQuality = records.fold<double>(
      0,
      (sum, r) => sum + r.quality,
    ) / records.length;

    // Ortalama yatış saati
    final avgBedTimeHour = records.fold<double>(
      0,
      (sum, r) => sum + _normalizeHour(r.bedTime.hour + r.bedTime.minute / 60.0),
    ) / records.length;

    // Ortalama kalkış saati
    final avgWakeTimeHour = records.fold<double>(
      0,
      (sum, r) => sum + r.wakeTime.hour + r.wakeTime.minute / 60.0,
    ) / records.length;

    // Günlük ortalamalar
    final dailyDurations = _calculateDailyAverages(records, (r) => r.sleepDuration);
    final dailyQualities = _calculateDailyAverages(records, (r) => r.quality.toDouble());

    // Tutarlılık skoru
    final consistencyScore = _calculateConsistency(records);

    // Öneriler
    final recommendations = _generateRecommendations(
      avgDuration: avgDuration,
      avgQuality: avgQuality,
      avgBedTimeHour: avgBedTimeHour,
      avgWakeTimeHour: avgWakeTimeHour,
      consistencyScore: consistencyScore,
      records: records,
    );

    return SleepAnalysis(
      averageDuration: avgDuration,
      averageQuality: avgQuality,
      averageBedTimeHour: avgBedTimeHour,
      averageWakeTimeHour: avgWakeTimeHour,
      totalRecords: records.length,
      consistencyScore: consistencyScore,
      recommendations: recommendations,
      dailyDurations: dailyDurations,
      dailyQualities: dailyQualities,
    );
  }

  // Gece yarısından sonraki saatleri normalize et (ör: 01:00 -> 25:00)
  double _normalizeHour(double hour) {
    if (hour < 12) {
      return hour + 24; // Gece yarısından sonra
    }
    return hour;
  }

  // Hafta günü bazında ortalama hesapla
  Map<int, double> _calculateDailyAverages(
    List<SleepRecord> records,
    double Function(SleepRecord) getValue,
  ) {
    final Map<int, List<double>> dailyValues = {};
    
    for (var record in records) {
      final weekday = record.bedTime.weekday;
      dailyValues.putIfAbsent(weekday, () => []);
      dailyValues[weekday]!.add(getValue(record));
    }

    return dailyValues.map((key, values) {
      final avg = values.fold<double>(0, (sum, v) => sum + v) / values.length;
      return MapEntry(key, avg);
    });
  }

  // Uyku düzeni tutarlılığını hesapla
  double _calculateConsistency(List<SleepRecord> records) {
    if (records.length < 2) return 100;

    // Yatış saati varyansı
    final bedTimes = records.map((r) => _normalizeHour(r.bedTime.hour + r.bedTime.minute / 60.0)).toList();
    final bedTimeVariance = _calculateVariance(bedTimes);

    // Kalkış saati varyansı
    final wakeTimes = records.map((r) => r.wakeTime.hour + r.wakeTime.minute / 60.0).toList();
    final wakeTimeVariance = _calculateVariance(wakeTimes);

    // Uyku süresi varyansı
    final durations = records.map((r) => r.sleepDuration).toList();
    final durationVariance = _calculateVariance(durations);

    // Toplam varyans (normalize edilmiş)
    final totalVariance = (bedTimeVariance + wakeTimeVariance + durationVariance) / 3;
    
    // Skoru 0-100 arasına normalize et
    // Düşük varyans = yüksek tutarlılık
    final score = 100 - (totalVariance * 10).clamp(0, 100);
    return score.toDouble();
  }

  double _calculateVariance(List<double> values) {
    if (values.isEmpty) return 0;
    final mean = values.fold<double>(0, (sum, v) => sum + v) / values.length;
    final squaredDiffs = values.map((v) => (v - mean) * (v - mean)).toList();
    return squaredDiffs.fold<double>(0, (sum, v) => sum + v) / values.length;
  }

  List<String> _generateRecommendations({
    required double avgDuration,
    required double avgQuality,
    required double avgBedTimeHour,
    required double avgWakeTimeHour,
    required double consistencyScore,
    required List<SleepRecord> records,
  }) {
    final List<String> recommendations = [];

    // Uyku süresi önerileri
    if (avgDuration < 6) {
      recommendations.add('⚠️ Ortalama uyku süreniz ${avgDuration.toStringAsFixed(1)} saat. Yetişkinler için önerilen 7-9 saat uyku hedefleyin.');
    } else if (avgDuration < 7) {
      recommendations.add('💡 Uyku sürenizi biraz artırabilirsiniz. Günde 7-8 saat uyumayı deneyin.');
    } else if (avgDuration > 9) {
      recommendations.add('💤 Çok fazla uyuyorsunuz. Fazla uyku da yorgunluğa neden olabilir.');
    } else {
      recommendations.add('✅ Uyku süreniz ideal aralıkta!');
    }

    // Yatış saati önerileri
    final normalizedBedTime = avgBedTimeHour > 24 ? avgBedTimeHour - 24 : avgBedTimeHour;
    if (normalizedBedTime > 1 || (avgBedTimeHour > 24 && avgBedTimeHour < 36)) {
      recommendations.add('🌙 Çok geç yatıyorsunuz. Saat 23:00 civarında yatmayı deneyin.');
    } else if (avgBedTimeHour < 21) {
      recommendations.add('🌙 Çok erken yatıyorsunuz. Doğal uyku döngünüzü desteklemek için biraz daha geç yatabilirsiniz.');
    }

    // Kalite önerileri
    if (avgQuality < 2.5) {
      recommendations.add('😟 Uyku kaliteniz düşük. Uyku hijyeninizi gözden geçirin:');
      recommendations.add('   • Yatmadan 2 saat önce ekran kullanımını azaltın');
      recommendations.add('   • Yatak odanızı karanlık ve sessiz tutun');
      recommendations.add('   • Kafein ve alkol tüketimini sınırlayın');
    } else if (avgQuality < 3.5) {
      recommendations.add('💡 Uyku kalitenizi artırmak için yatmadan önce gevşeme teknikleri deneyebilirsiniz.');
    } else if (avgQuality >= 4) {
      recommendations.add('✨ Uyku kaliteniz harika! Bu düzeni koruyun.');
    }

    // Tutarlılık önerileri
    if (consistencyScore < 50) {
      recommendations.add('📅 Uyku düzeniniz tutarsız. Her gün aynı saatte yatıp kalkmaya çalışın.');
    } else if (consistencyScore < 75) {
      recommendations.add('📅 Uyku düzeniniz orta düzeyde tutarlı. Hafta sonları bile düzenli saatlere dikkat edin.');
    } else {
      recommendations.add('🎯 Uyku düzeniniz oldukça tutarlı. Harika iş!');
    }

    // Son kayıtlara göre trend analizi
    if (records.length >= 5) {
      final recentRecords = records.take(5).toList();
      final olderRecords = records.skip(5).take(5).toList();
      
      if (olderRecords.isNotEmpty) {
        final recentAvgQuality = recentRecords.fold<double>(0, (sum, r) => sum + r.quality) / recentRecords.length;
        final olderAvgQuality = olderRecords.fold<double>(0, (sum, r) => sum + r.quality) / olderRecords.length;
        
        if (recentAvgQuality > olderAvgQuality + 0.5) {
          recommendations.add('📈 Uyku kaliteniz iyileşme gösteriyor! Böyle devam edin.');
        } else if (recentAvgQuality < olderAvgQuality - 0.5) {
          recommendations.add('📉 Son günlerde uyku kaliteniz düşmüş. Stres veya yaşam tarzı değişikliklerini gözden geçirin.');
        }
      }
    }

    return recommendations;
  }

  // Haftalık özet oluştur
  String generateWeeklySummary(SleepAnalysis analysis) {
    final buffer = StringBuffer();
    
    buffer.writeln('📊 HAFTALIK UYKU RAPORU');
    buffer.writeln('═══════════════════════════');
    buffer.writeln();
    buffer.writeln('📝 Toplam Kayıt: ${analysis.totalRecords}');
    buffer.writeln('⏱️ Ortalama Uyku: ${analysis.averageDuration.toStringAsFixed(1)} saat');
    buffer.writeln('⭐ Ortalama Kalite: ${analysis.averageQuality.toStringAsFixed(1)}/5');
    buffer.writeln('🎯 Tutarlılık Skoru: ${analysis.consistencyScore.toStringAsFixed(0)}%');
    buffer.writeln();
    buffer.writeln('💡 ÖNERİLER:');
    for (var rec in analysis.recommendations) {
      buffer.writeln(rec);
    }
    
    return buffer.toString();
  }

  // Hafta gününü Türkçe olarak al
  String getWeekdayName(int weekday) {
    switch (weekday) {
      case 1:
        return 'Pzt';
      case 2:
        return 'Sal';
      case 3:
        return 'Çar';
      case 4:
        return 'Per';
      case 5:
        return 'Cum';
      case 6:
        return 'Cmt';
      case 7:
        return 'Paz';
      default:
        return '';
    }
  }
}
