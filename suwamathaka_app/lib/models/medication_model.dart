import '../core/constants/app_constants.dart';

/// Represents a medication scheduled for a senior citizen, including
/// trilingual visual descriptions and pill stock tracking.
class MedicationModel {
  final String id;
  final String seniorId;
  final String name;
  final String visualDescSi;
  final String visualDescTa;
  final String visualDescEn;
  final String? pillImageUrl;
  final String dosageText;
  final String mealTiming; // 'before_meal' | 'after_meal' | 'with_meal'
  final List<String> scheduleTimes; // 24h strings e.g. ['08:00', '20:00']
  final int stockCount;
  final int refillThreshold;
  final bool isActive;

  const MedicationModel({
    required this.id,
    required this.seniorId,
    required this.name,
    required this.visualDescSi,
    required this.visualDescTa,
    required this.visualDescEn,
    this.pillImageUrl,
    required this.dosageText,
    required this.mealTiming,
    required this.scheduleTimes,
    required this.stockCount,
    this.refillThreshold = 6,
    this.isActive = true,
  });

  /// Returns the plain-language visual description in the active language,
  /// falling back gracefully if a particular translation was left blank.
  String visualDescriptionFor(String langCode) {
    switch (langCode) {
      case AppConstants.langSinhala:
        if (visualDescSi.trim().isNotEmpty) return visualDescSi;
        break;
      case AppConstants.langTamil:
        if (visualDescTa.trim().isNotEmpty) return visualDescTa;
        break;
      case AppConstants.langEnglish:
        if (visualDescEn.trim().isNotEmpty) return visualDescEn;
        break;
    }
    if (visualDescEn.trim().isNotEmpty) return visualDescEn;
    if (visualDescSi.trim().isNotEmpty) return visualDescSi;
    if (visualDescTa.trim().isNotEmpty) return visualDescTa;
    return name;
  }

  /// True when remaining stock covers <= 3 days of scheduled doses
  /// or drops to/below [refillThreshold].
  bool get isLowStock {
    final dailyDoses = scheduleTimes.isEmpty ? 1 : scheduleTimes.length;
    final threeDaySupply = dailyDoses * AppConstants.lowStockDaysThreshold;
    return stockCount <= threeDaySupply || stockCount <= refillThreshold;
  }

  factory MedicationModel.fromJson(Map<String, dynamic> json) {
    final rawTimes = json['schedule_times'];
    final timesList = rawTimes is List
        ? rawTimes.map((e) => e.toString()).toList()
        : <String>['08:00'];

    return MedicationModel(
      id: json['id']?.toString() ?? '',
      seniorId: json['senior_id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      visualDescSi: json['visual_desc_si']?.toString() ?? '',
      visualDescTa: json['visual_desc_ta']?.toString() ?? '',
      visualDescEn: json['visual_desc_en']?.toString() ?? '',
      pillImageUrl: json['pill_image_url']?.toString(),
      dosageText: json['dosage_text']?.toString() ?? '1 tablet',
      mealTiming: json['meal_timing']?.toString() ?? AppConstants.mealAfter,
      scheduleTimes: timesList,
      stockCount: (json['stock_count'] as num?)?.toInt() ?? 0,
      refillThreshold: (json['refill_threshold'] as num?)?.toInt() ?? 6,
      isActive: json['is_active'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'senior_id': seniorId,
      'name': name,
      'visual_desc_si': visualDescSi,
      'visual_desc_ta': visualDescTa,
      'visual_desc_en': visualDescEn,
      'pill_image_url': pillImageUrl,
      'dosage_text': dosageText,
      'meal_timing': mealTiming,
      'schedule_times': scheduleTimes,
      'stock_count': stockCount,
      'refill_threshold': refillThreshold,
      'is_active': isActive,
    };
  }

  MedicationModel copyWith({
    String? id,
    String? seniorId,
    String? name,
    String? visualDescSi,
    String? visualDescTa,
    String? visualDescEn,
    String? pillImageUrl,
    String? dosageText,
    String? mealTiming,
    List<String>? scheduleTimes,
    int? stockCount,
    int? refillThreshold,
    bool? isActive,
  }) {
    return MedicationModel(
      id: id ?? this.id,
      seniorId: seniorId ?? this.seniorId,
      name: name ?? this.name,
      visualDescSi: visualDescSi ?? this.visualDescSi,
      visualDescTa: visualDescTa ?? this.visualDescTa,
      visualDescEn: visualDescEn ?? this.visualDescEn,
      pillImageUrl: pillImageUrl ?? this.pillImageUrl,
      dosageText: dosageText ?? this.dosageText,
      mealTiming: mealTiming ?? this.mealTiming,
      scheduleTimes: scheduleTimes ?? this.scheduleTimes,
      stockCount: stockCount ?? this.stockCount,
      refillThreshold: refillThreshold ?? this.refillThreshold,
      isActive: isActive ?? this.isActive,
    );
  }
}
