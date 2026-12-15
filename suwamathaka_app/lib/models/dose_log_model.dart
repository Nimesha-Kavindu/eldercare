import '../core/constants/app_constants.dart';

/// Tracks each scheduled dose event and whether it was taken, snoozed, or missed.
class DoseLogModel {
  final String id;
  final String medicationId;
  final String seniorId;
  final DateTime scheduledTime;
  final String status; // 'taken' | 'snoozed' | 'missed'
  final DateTime actionTime;
  final int snoozeCount;
  final bool synced;

  const DoseLogModel({
    required this.id,
    required this.medicationId,
    required this.seniorId,
    required this.scheduledTime,
    required this.status,
    required this.actionTime,
    this.snoozeCount = 0,
    this.synced = false,
  });

  bool get isTaken => status == AppConstants.statusTaken;
  bool get isSnoozed => status == AppConstants.statusSnoozed;
  bool get isMissed => status == AppConstants.statusMissed;

  factory DoseLogModel.fromJson(Map<String, dynamic> json) {
    return DoseLogModel(
      id: json['id']?.toString() ?? '',
      medicationId: json['medication_id']?.toString() ?? '',
      seniorId: json['senior_id']?.toString() ?? '',
      scheduledTime: DateTime.tryParse(json['scheduled_time']?.toString() ?? '') ??
          DateTime.now(),
      status: json['status']?.toString() ?? AppConstants.statusTaken,
      actionTime: DateTime.tryParse(json['action_time']?.toString() ?? '') ??
          DateTime.now(),
      snoozeCount: (json['snooze_count'] as num?)?.toInt() ?? 0,
      synced: json['synced'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'medication_id': medicationId,
      'senior_id': seniorId,
      'scheduled_time': scheduledTime.toIso8601String(),
      'status': status,
      'action_time': actionTime.toIso8601String(),
      'snooze_count': snoozeCount,
      'synced': synced,
    };
  }

  DoseLogModel copyWith({
    String? id,
    String? medicationId,
    String? seniorId,
    DateTime? scheduledTime,
    String? status,
    DateTime? actionTime,
    int? snoozeCount,
    bool? synced,
  }) {
    return DoseLogModel(
      id: id ?? this.id,
      medicationId: medicationId ?? this.medicationId,
      seniorId: seniorId ?? this.seniorId,
      scheduledTime: scheduledTime ?? this.scheduledTime,
      status: status ?? this.status,
      actionTime: actionTime ?? this.actionTime,
      snoozeCount: snoozeCount ?? this.snoozeCount,
      synced: synced ?? this.synced,
    );
  }
}
