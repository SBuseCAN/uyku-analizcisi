class SleepRecord {
  final int? id;
  final DateTime bedTime;
  final DateTime wakeTime;
  final int quality; // 1-5 arası
  final String? notes;
  final DateTime createdAt;

  SleepRecord({
    this.id,
    required this.bedTime,
    required this.wakeTime,
    required this.quality,
    this.notes,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  // Uyku süresi (saat olarak)
  double get sleepDuration {
    return wakeTime.difference(bedTime).inMinutes / 60.0;
  }

  // Uyku süresi formatlanmış
  String get formattedDuration {
    final duration = wakeTime.difference(bedTime);
    final hours = duration.inHours;
    final minutes = duration.inMinutes % 60;
    return '${hours}s ${minutes}dk';
  }

  // Kalite emoji'si
  String get qualityEmoji {
    switch (quality) {
      case 1:
        return '😫';
      case 2:
        return '😕';
      case 3:
        return '😐';
      case 4:
        return '😊';
      case 5:
        return '😴';
      default:
        return '😐';
    }
  }

  // Kalite açıklaması
  String get qualityText {
    switch (quality) {
      case 1:
        return 'Çok Kötü';
      case 2:
        return 'Kötü';
      case 3:
        return 'Normal';
      case 4:
        return 'İyi';
      case 5:
        return 'Mükemmel';
      default:
        return 'Normal';
    }
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'bed_time': bedTime.toIso8601String(),
      'wake_time': wakeTime.toIso8601String(),
      'quality': quality,
      'notes': notes,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory SleepRecord.fromMap(Map<String, dynamic> map) {
    return SleepRecord(
      id: map['id'] as int?,
      bedTime: DateTime.parse(map['bed_time'] as String),
      wakeTime: DateTime.parse(map['wake_time'] as String),
      quality: map['quality'] as int,
      notes: map['notes'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  SleepRecord copyWith({
    int? id,
    DateTime? bedTime,
    DateTime? wakeTime,
    int? quality,
    String? notes,
    DateTime? createdAt,
  }) {
    return SleepRecord(
      id: id ?? this.id,
      bedTime: bedTime ?? this.bedTime,
      wakeTime: wakeTime ?? this.wakeTime,
      quality: quality ?? this.quality,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
