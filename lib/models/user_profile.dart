class UserProfile {
  final String? id;
  final String name;
  final String email;
  final int? targetSleepHours;
  final int? targetBedtimeHour;
  final int? targetBedtimeMinute;
  final int? targetWakeHour;
  final int? targetWakeMinute;
  final DateTime? birthDate;
  final String? gender;
  final DateTime createdAt;

  UserProfile({
    this.id,
    required this.name,
    required this.email,
    this.targetSleepHours,
    this.targetBedtimeHour,
    this.targetBedtimeMinute,
    this.targetWakeHour,
    this.targetWakeMinute,
    this.birthDate,
    this.gender,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  // Hedef uyku saatini formatla
  String get formattedTargetBedtime {
    if (targetBedtimeHour == null || targetBedtimeMinute == null) {
      return 'Belirlenmedi';
    }
    return '${targetBedtimeHour.toString().padLeft(2, '0')}:${targetBedtimeMinute.toString().padLeft(2, '0')}';
  }

  // Hedef kalkış saatini formatla
  String get formattedTargetWakeTime {
    if (targetWakeHour == null || targetWakeMinute == null) {
      return 'Belirlenmedi';
    }
    return '${targetWakeHour.toString().padLeft(2, '0')}:${targetWakeMinute.toString().padLeft(2, '0')}';
  }

  // Yaşı hesapla
  int? get age {
    if (birthDate == null) return null;
    final now = DateTime.now();
    int age = now.year - birthDate!.year;
    if (now.month < birthDate!.month ||
        (now.month == birthDate!.month && now.day < birthDate!.day)) {
      age--;
    }
    return age;
  }

  // Önerilen uyku süresi (yaşa göre)
  String get recommendedSleepHours {
    final userAge = age;
    if (userAge == null) return '7-9 saat';
    
    if (userAge < 18) return '8-10 saat';
    if (userAge < 65) return '7-9 saat';
    return '7-8 saat';
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'target_sleep_hours': targetSleepHours,
      'target_bedtime_hour': targetBedtimeHour,
      'target_bedtime_minute': targetBedtimeMinute,
      'target_wake_hour': targetWakeHour,
      'target_wake_minute': targetWakeMinute,
      'birth_date': birthDate?.toIso8601String(),
      'gender': gender,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory UserProfile.fromMap(Map<String, dynamic> map) {
    return UserProfile(
      id: map['id'] as String?,
      name: map['name'] as String,
      email: map['email'] as String,
      targetSleepHours: map['target_sleep_hours'] as int?,
      targetBedtimeHour: map['target_bedtime_hour'] as int?,
      targetBedtimeMinute: map['target_bedtime_minute'] as int?,
      targetWakeHour: map['target_wake_hour'] as int?,
      targetWakeMinute: map['target_wake_minute'] as int?,
      birthDate: map['birth_date'] != null
          ? DateTime.parse(map['birth_date'] as String)
          : null,
      gender: map['gender'] as String?,
      createdAt: map['created_at'] != null
          ? DateTime.parse(map['created_at'] as String)
          : DateTime.now(),
    );
  }

  UserProfile copyWith({
    String? id,
    String? name,
    String? email,
    int? targetSleepHours,
    int? targetBedtimeHour,
    int? targetBedtimeMinute,
    int? targetWakeHour,
    int? targetWakeMinute,
    DateTime? birthDate,
    String? gender,
    DateTime? createdAt,
  }) {
    return UserProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      targetSleepHours: targetSleepHours ?? this.targetSleepHours,
      targetBedtimeHour: targetBedtimeHour ?? this.targetBedtimeHour,
      targetBedtimeMinute: targetBedtimeMinute ?? this.targetBedtimeMinute,
      targetWakeHour: targetWakeHour ?? this.targetWakeHour,
      targetWakeMinute: targetWakeMinute ?? this.targetWakeMinute,
      birthDate: birthDate ?? this.birthDate,
      gender: gender ?? this.gender,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
