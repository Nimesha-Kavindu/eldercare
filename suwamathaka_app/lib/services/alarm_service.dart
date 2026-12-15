import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/constants/app_constants.dart';
import '../models/medication_model.dart';

/// Payload delivered when an alarm fires so the UI can launch the full-screen
/// call-style reminder screen.
class AlarmTriggerEvent {
  final MedicationModel medication;
  final DateTime scheduledTime;
  final int snoozeCount;

  const AlarmTriggerEvent({
    required this.medication,
    required this.scheduledTime,
    this.snoozeCount = 0,
  });
}

/// Abstract alarm scheduler interface.
///
/// Kept strictly decoupled from UI and storage so Chrome/Web previews use
/// [MockWebAlarmService], while physical Android builds can plug in
/// `NativeAndroidAlarmService` (using `android_alarm_manager_plus` and
/// `flutter_local_notifications` with full-screen intent).
///
/// ---------------------------------------------------------------------------
/// ANDROID NATIVE INTEGRATION GUIDE (AndroidManifest.xml)
/// ---------------------------------------------------------------------------
/// Add these permissions inside `<manifest>`:
/// ```xml
/// <uses-permission android:name="android.permission.SCHEDULE_EXACT_ALARM" />
/// <uses-permission android:name="android.permission.USE_EXACT_ALARM" />
/// <uses-permission android:name="android.permission.USE_FULL_SCREEN_INTENT" />
/// <uses-permission android:name="android.permission.WAKE_LOCK" />
/// <uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED" />
/// <uses-permission android:name="android.permission.VIBRATE" />
/// <uses-permission android:name="android.permission.POST_NOTIFICATIONS" />
/// ```
///
/// Add these attributes to `<activity android:name=".MainActivity">`:
/// ```xml
/// android:showWhenLocked="true"
/// android:turnScreenOn="true"
/// ```
abstract class AlarmService {
  Stream<AlarmTriggerEvent> get onAlarmTriggered;

  Future<void> init();

  /// Schedules daily reminders for every `HH:mm` time in [medications].
  Future<void> syncSchedules(List<MedicationModel> medications);

  /// Schedules a one-off snooze reminder 15 minutes from now.
  Future<void> scheduleSnooze({
    required MedicationModel medication,
    required DateTime originalScheduledTime,
    required int currentSnoozeCount,
  });

  /// Immediately fires an alarm event (useful for testing or demo preview).
  void triggerImmediateDemo(MedicationModel medication);

  Future<void> cancelAll();

  void dispose();
}

/// Web / Chrome / Desktop-safe fallback implementation using Dart [Timer]s.
/// Keeps all scheduling logic testable without native Android SDK dependencies.
class MockWebAlarmService implements AlarmService {
  final StreamController<AlarmTriggerEvent> _controller =
      StreamController<AlarmTriggerEvent>.broadcast();

  final List<Timer> _activeTimers = [];

  @override
  Stream<AlarmTriggerEvent> get onAlarmTriggered => _controller.stream;

  @override
  Future<void> init() async {
    debugPrint('MockWebAlarmService initialized.');
  }

  @override
  Future<void> syncSchedules(List<MedicationModel> medications) async {
    await cancelAll();
    final now = DateTime.now();

    for (final med in medications) {
      if (!med.isActive) continue;
      for (final timeStr in med.scheduleTimes) {
        final parts = timeStr.split(':');
        if (parts.length != 2) continue;
        final hour = int.tryParse(parts[0]);
        final minute = int.tryParse(parts[1]);
        if (hour == null || minute == null) continue;

        var target = DateTime(now.year, now.month, now.day, hour, minute);
        if (target.isBefore(now)) {
          target = target.add(const Duration(days: 1));
        }

        final delay = target.difference(now);
        final timer = Timer(delay, () {
          _controller.add(
            AlarmTriggerEvent(
              medication: med,
              scheduledTime: target,
              snoozeCount: 0,
            ),
          );
        });
        _activeTimers.add(timer);
      }
    }
  }

  @override
  Future<void> scheduleSnooze({
    required MedicationModel medication,
    required DateTime originalScheduledTime,
    required int currentSnoozeCount,
  }) async {
    final timer = Timer(
      const Duration(minutes: AppConstants.snoozeDurationMinutes),
      () {
        _controller.add(
          AlarmTriggerEvent(
            medication: medication,
            scheduledTime: originalScheduledTime,
            snoozeCount: currentSnoozeCount + 1,
          ),
        );
      },
    );
    _activeTimers.add(timer);
  }

  @override
  void triggerImmediateDemo(MedicationModel medication) {
    _controller.add(
      AlarmTriggerEvent(
        medication: medication,
        scheduledTime: DateTime.now(),
        snoozeCount: 0,
      ),
    );
  }

  @override
  Future<void> cancelAll() async {
    for (final timer in _activeTimers) {
      timer.cancel();
    }
    _activeTimers.clear();
  }

  @override
  void dispose() {
    for (final timer in _activeTimers) {
      timer.cancel();
    }
    _activeTimers.clear();
    _controller.close();
  }
}
