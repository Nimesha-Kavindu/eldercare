import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../core/constants/app_constants.dart';
import '../l10n/app_translations.dart';
import '../models/clinic_model.dart';
import '../models/dose_log_model.dart';
import '../models/medication_model.dart';
import '../services/alarm_service.dart';
import '../services/local_storage_service.dart';
import '../services/supabase_service.dart';
import '../services/voice_service.dart';

/// Central state management for SuwaMathaka, coordinating offline-first Hive
/// storage, Supabase realtime sync, connectivity queue flushing, alarms,
/// and trilingual voice prompts.
class MedicationProvider extends ChangeNotifier {
  final LocalStorageService _storage;
  final SupabaseService _supabase;
  final AlarmService _alarm;
  final VoiceService _voice;

  MedicationProvider({
    required LocalStorageService storage,
    required SupabaseService supabase,
    required AlarmService alarm,
    required VoiceService voice,
  })  : _storage = storage,
        _supabase = supabase,
        _alarm = alarm,
        _voice = voice;

  String _langCode = AppConstants.langSinhala;
  String _seniorId = '';
  String _seniorName = 'Amma';
  String _pairingCode = '000000';
  bool _onboardingDone = false;
  bool _isOnline = true;
  bool _isLoading = true;

  List<MedicationModel> _medications = [];
  List<DoseLogModel> _doseLogs = [];
  List<ClinicModel> _clinics = [];
  AlarmTriggerEvent? _activeAlarm;

  StreamSubscription<List<ConnectivityResult>>? _connectivitySub;
  StreamSubscription<List<MedicationModel>>? _realtimeMedsSub;
  StreamSubscription<AlarmTriggerEvent>? _alarmSub;

  // Getters
  String get langCode => _langCode;
  String get seniorId => _seniorId;
  String get seniorName => _seniorName;
  String get pairingCode => _pairingCode;
  bool get onboardingDone => _onboardingDone;
  bool get isOnline => _isOnline;
  bool get isLoading => _isLoading;
  List<MedicationModel> get medications => List.unmodifiable(_medications);
  List<DoseLogModel> get doseLogs => List.unmodifiable(_doseLogs);
  List<ClinicModel> get clinics => List.unmodifiable(_clinics);
  AlarmTriggerEvent? get activeAlarm => _activeAlarm;
  VoiceService get voiceService => _voice;

  String tr(String key) => AppTranslations.get(key, _langCode);

  ClinicModel? get nextClinic {
    final now = DateTime.now().subtract(const Duration(hours: 6));
    for (final clinic in _clinics) {
      if (clinic.appointmentDate.isAfter(now)) {
        return clinic;
      }
    }
    return _clinics.isNotEmpty ? _clinics.first : null;
  }

  List<MedicationModel> get lowStockMedications =>
      _medications.where((m) => m.isActive && m.isLowStock).toList();

  Future<void> init() async {
    _isLoading = true;
    notifyListeners();

    await _storage.init();
    await _alarm.init();
    await _voice.init();

    _langCode = _storage.getLanguage();
    _onboardingDone = _storage.isOnboardingDone();
    _seniorName = _storage.getSeniorName();

    final profile = await _supabase.ensureSeniorProfile(
      existingSeniorId: _storage.getSeniorId(),
      existingPairingCode: _storage.getPairingCode(),
      languagePref: _langCode,
    );
    _seniorId = profile.seniorId;
    _pairingCode = profile.pairingCode;
    await _storage.setSeniorId(_seniorId);
    await _storage.setPairingCode(_pairingCode);

    // Load local offline cache first
    _medications = _storage.getMedications();
    _doseLogs = _storage.getDoseLogs();
    _clinics = _storage.getClinics();

    if (_medications.isEmpty) {
      await _seedDemoDataIfEmpty();
    }

    // Listen to alarm triggers
    _alarmSub = _alarm.onAlarmTriggered.listen((event) {
      _activeAlarm = event;
      notifyListeners();
    });

    // Schedule daily alarms from local cache
    await _alarm.syncSchedules(_medications);

    // Monitor connectivity and flush offline queue when online
    final initialConn = await Connectivity().checkConnectivity();
    _isOnline = !initialConn.every((r) => r == ConnectivityResult.none);
    _connectivitySub = Connectivity().onConnectivityChanged.listen((results) {
      final nowOnline = !results.every((r) => r == ConnectivityResult.none);
      if (nowOnline && !_isOnline) {
        _syncPendingLogs();
        _refreshFromRemote();
      }
      _isOnline = nowOnline;
      notifyListeners();
    });

    if (_isOnline) {
      await _syncPendingLogs();
      await _refreshFromRemote();
      _subscribeRealtime();
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> _seedDemoDataIfEmpty() async {
    final demoMeds = [
      MedicationModel(
        id: const Uuid().v4(),
        seniorId: _seniorId,
        name: 'Metformin 500mg',
        visualDescSi: 'සුදු පාට දිගටි පෙත්ත - 1යි',
        visualDescTa: 'வெள்ளை நீளமான மாத்திரை - 1',
        visualDescEn: 'White oblong pill - 1 tablet',
        dosageText: '1 tablet',
        mealTiming: AppConstants.mealAfter,
        scheduleTimes: const ['08:00', '20:00'],
        stockCount: 18,
        refillThreshold: 6,
      ),
      MedicationModel(
        id: const Uuid().v4(),
        seniorId: _seniorId,
        name: 'Amlodipine 5mg',
        visualDescSi: 'කහ පාට පොඩි පෙත්ත - 1යි',
        visualDescTa: 'சிறிய மஞ்சள் மாத்திரை - 1',
        visualDescEn: 'Small yellow pill - 1 tablet',
        dosageText: '1 tablet',
        mealTiming: AppConstants.mealBefore,
        scheduleTimes: const ['07:30'],
        stockCount: 2, // Intentionally low so refill banner is demonstrated
        refillThreshold: 3,
      ),
      MedicationModel(
        id: const Uuid().v4(),
        seniorId: _seniorId,
        name: 'Atorvastatin 10mg',
        visualDescSi: 'රෝස පාට පොඩි පෙත්ත - 1යි',
        visualDescTa: 'சிறிய இளஞ்சிவப்பு மாத்திரை - 1',
        visualDescEn: 'Small pink pill - 1 tablet',
        dosageText: '1 tablet',
        mealTiming: AppConstants.mealAfter,
        scheduleTimes: const ['20:30'],
        stockCount: 24,
        refillThreshold: 6,
      ),
    ];

    final demoClinic = ClinicModel(
      id: const Uuid().v4(),
      seniorId: _seniorId,
      hospitalOrDoctor: 'National Hospital Colombo (Medical Clinic)',
      appointmentDate: DateTime.now().add(const Duration(days: 7)),
      notes: 'Bring clinic book & fasting blood sugar report',
    );

    _medications = demoMeds;
    _clinics = [demoClinic];
    await _storage.saveAllMedications(demoMeds);
    await _storage.saveAllClinics([demoClinic]);
  }

  Future<void> _refreshFromRemote() async {
    if (!AppConstants.isSupabaseConfigured) return;
    final remoteMeds = await _supabase.fetchMedications(_seniorId);
    if (remoteMeds.isNotEmpty) {
      _medications = remoteMeds;
      await _storage.saveAllMedications(remoteMeds);
      await _alarm.syncSchedules(_medications);
    }
    final remoteClinics = await _supabase.fetchClinics(_seniorId);
    if (remoteClinics.isNotEmpty) {
      _clinics = remoteClinics;
      await _storage.saveAllClinics(remoteClinics);
    }
    notifyListeners();
  }

  void _subscribeRealtime() {
    if (!AppConstants.isSupabaseConfigured) return;
    _realtimeMedsSub?.cancel();
    _realtimeMedsSub = _supabase.subscribeToMedications(_seniorId).listen(
      (updatedMeds) async {
        _medications = updatedMeds;
        await _storage.saveAllMedications(updatedMeds);
        await _alarm.syncSchedules(updatedMeds);
        notifyListeners();
      },
    );
  }

  Future<void> _syncPendingLogs() async {
    final pending = _storage.getUnsyncedDoseLogs();
    for (final log in pending) {
      final ok = await _supabase.syncDoseLog(log);
      if (ok) {
        await _storage.markDoseLogSynced(log.id);
      }
    }
    _doseLogs = _storage.getDoseLogs();
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // User & Caregiver Actions
  // ---------------------------------------------------------------------------

  Future<void> setLanguage(String code) async {
    if (_langCode == code) return;
    _langCode = code;
    await _storage.setLanguage(code);
    await _supabase.updateLanguagePreference(_seniorId, code);
    notifyListeners();
  }

  Future<void> completeOnboarding() async {
    _onboardingDone = true;
    await _storage.setOnboardingDone(true);
    notifyListeners();
  }

  Future<void> saveMedication(MedicationModel med) async {
    final normalized = med.copyWith(seniorId: _seniorId);
    final idx = _medications.indexWhere((m) => m.id == normalized.id);
    if (idx >= 0) {
      _medications[idx] = normalized;
    } else {
      _medications.add(normalized);
    }

    await _storage.saveMedication(normalized);
    await _alarm.syncSchedules(_medications);
    notifyListeners();

    if (_isOnline && AppConstants.isSupabaseConfigured) {
      try {
        await _supabase.upsertMedication(normalized);
      } catch (e) {
        debugPrint('Queued medication update locally: $e');
      }
    }
  }

  Future<void> deleteMedication(String medicationId) async {
    _medications.removeWhere((m) => m.id == medicationId);
    await _storage.deleteMedication(medicationId);
    await _alarm.syncSchedules(_medications);
    notifyListeners();

    if (_isOnline && AppConstants.isSupabaseConfigured) {
      await _supabase.deleteMedication(medicationId);
    }
  }

  Future<void> markDoseTaken(
    MedicationModel med, {
    DateTime? scheduledTime,
    int snoozeCount = 0,
  }) async {
    final now = DateTime.now();
    final targetTime = scheduledTime ?? now;

    // Decrement pill stock safely
    final updatedMed = med.copyWith(
      stockCount: med.stockCount > 0 ? med.stockCount - 1 : 0,
    );
    final idx = _medications.indexWhere((m) => m.id == med.id);
    if (idx >= 0) {
      _medications[idx] = updatedMed;
      await _storage.saveMedication(updatedMed);
    }

    var log = DoseLogModel(
      id: const Uuid().v4(),
      medicationId: med.id,
      seniorId: _seniorId,
      scheduledTime: targetTime,
      status: AppConstants.statusTaken,
      actionTime: now,
      snoozeCount: snoozeCount,
      synced: false,
    );

    if (_isOnline && AppConstants.isSupabaseConfigured) {
      final ok = await _supabase.syncDoseLog(log);
      if (ok) log = log.copyWith(synced: true);
      await _supabase.upsertMedication(updatedMed);
    }

    await _storage.saveDoseLog(log);
    _doseLogs = _storage.getDoseLogs();
    _activeAlarm = null;
    notifyListeners();

    await _voice.speakTakenConfirmation(_langCode);
  }

  Future<void> snoozeDose(
    MedicationModel med, {
    required DateTime scheduledTime,
    required int currentSnoozeCount,
  }) async {
    final now = DateTime.now();
    await _voice.stop();

    // Escalate to caregiver if max snoozes reached or > 30 mins elapsed
    final exceededCount = currentSnoozeCount >= AppConstants.maxSnoozeCount;
    final exceededWindow =
        now.difference(scheduledTime).inMinutes >= AppConstants.missedEscalationMinutes;

    if (exceededCount || exceededWindow) {
      final missedLog = DoseLogModel(
        id: const Uuid().v4(),
        medicationId: med.id,
        seniorId: _seniorId,
        scheduledTime: scheduledTime,
        status: AppConstants.statusMissed,
        actionTime: now,
        snoozeCount: currentSnoozeCount,
        synced: false,
      );
      await _storage.saveDoseLog(missedLog);
      _doseLogs = _storage.getDoseLogs();

      if (_isOnline) {
        await _supabase.syncDoseLog(missedLog);
        await _supabase.triggerCaregiverAlert(
          seniorId: _seniorId,
          alertType: 'missed_dose',
          medicationName: med.name,
          details: 'Snoozed past limit ($currentSnoozeCount snoozes)',
        );
      }
      _activeAlarm = null;
      notifyListeners();
      return;
    }

    final snoozeLog = DoseLogModel(
      id: const Uuid().v4(),
      medicationId: med.id,
      seniorId: _seniorId,
      scheduledTime: scheduledTime,
      status: AppConstants.statusSnoozed,
      actionTime: now,
      snoozeCount: currentSnoozeCount + 1,
      synced: false,
    );
    await _storage.saveDoseLog(snoozeLog);
    _doseLogs = _storage.getDoseLogs();

    await _alarm.scheduleSnooze(
      medication: med,
      originalScheduledTime: scheduledTime,
      currentSnoozeCount: currentSnoozeCount,
    );

    _activeAlarm = null;
    notifyListeners();
  }

  Future<bool> notifyCaregiverRefill(MedicationModel med) async {
    return _supabase.triggerCaregiverAlert(
      seniorId: _seniorId,
      alertType: 'refill_needed',
      medicationName: med.name,
      details: '${med.stockCount} pills remaining',
    );
  }

  void triggerTestAlarm() {
    if (_medications.isEmpty) return;
    _alarm.triggerImmediateDemo(_medications.first);
  }

  void dismissActiveAlarm() {
    _voice.stop();
    _activeAlarm = null;
    notifyListeners();
  }

  /// Checks whether a medication's `HH:mm` slot for today has already been
  /// logged as taken, snoozed, or missed.
  String doseStatusForToday(String medicationId, String timeStr) {
    final parts = timeStr.split(':');
    if (parts.length != 2) return 'pending';
    final hour = int.tryParse(parts[0]) ?? 8;
    final minute = int.tryParse(parts[1]) ?? 0;

    final now = DateTime.now();
    final todayLogs = _doseLogs.where((log) {
      return log.medicationId == medicationId &&
          log.scheduledTime.year == now.year &&
          log.scheduledTime.month == now.month &&
          log.scheduledTime.day == now.day &&
          (log.scheduledTime.hour - hour).abs() <= 1 &&
          (log.scheduledTime.minute - minute).abs() <= 45;
    }).toList();

    if (todayLogs.isEmpty) return 'pending';
    if (todayLogs.any((l) => l.isTaken)) return AppConstants.statusTaken;
    if (todayLogs.any((l) => l.isMissed)) return AppConstants.statusMissed;
    return todayLogs.first.status;
  }

  @override
  void dispose() {
    _connectivitySub?.cancel();
    _realtimeMedsSub?.cancel();
    _alarmSub?.cancel();
    _alarm.dispose();
    _voice.dispose();
    super.dispose();
  }
}
