import 'dart:convert';

import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants/app_constants.dart';
import '../models/clinic_model.dart';
import '../models/dose_log_model.dart';
import '../models/medication_model.dart';

/// Offline-first persistence layer using Hive for structured JSON caches
/// (medications, dose logs, clinic visits) and SharedPreferences for lightweight
/// user settings and pairing metadata.
class LocalStorageService {
  late Box<String> _medicationsBox;
  late Box<String> _doseLogsBox;
  late Box<String> _clinicsBox;
  late SharedPreferences _prefs;
  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;
    await Hive.initFlutter();
    _medicationsBox = await Hive.openBox<String>(AppConstants.medicationsBox);
    _doseLogsBox = await Hive.openBox<String>(AppConstants.doseLogsBox);
    _clinicsBox = await Hive.openBox<String>(AppConstants.clinicsBox);
    _prefs = await SharedPreferences.getInstance();
    _initialized = true;
  }

  // ---------------------------------------------------------------------------
  // Settings & Onboarding Metadata
  // ---------------------------------------------------------------------------

  String getLanguage() =>
      _prefs.getString(AppConstants.keyLanguage) ?? AppConstants.langSinhala;

  Future<void> setLanguage(String langCode) =>
      _prefs.setString(AppConstants.keyLanguage, langCode);

  String? getSeniorId() => _prefs.getString(AppConstants.keySeniorId);

  Future<void> setSeniorId(String id) =>
      _prefs.setString(AppConstants.keySeniorId, id);

  String getSeniorName() =>
      _prefs.getString(AppConstants.keySeniorName) ?? 'Amma';

  Future<void> setSeniorName(String name) =>
      _prefs.setString(AppConstants.keySeniorName, name);

  String? getPairingCode() => _prefs.getString(AppConstants.keyPairingCode);

  Future<void> setPairingCode(String code) =>
      _prefs.setString(AppConstants.keyPairingCode, code);

  String? getCaregiverPhone() =>
      _prefs.getString(AppConstants.keyCaregiverPhone);

  Future<void> setCaregiverPhone(String phone) =>
      _prefs.setString(AppConstants.keyCaregiverPhone, phone);

  bool isOnboardingDone() =>
      _prefs.getBool(AppConstants.keyOnboardingDone) ?? false;

  Future<void> setOnboardingDone(bool value) =>
      _prefs.setBool(AppConstants.keyOnboardingDone, value);

  bool isVoiceEnabled() =>
      _prefs.getBool(AppConstants.keyVoiceEnabled) ?? true;

  Future<void> setVoiceEnabled(bool value) =>
      _prefs.setBool(AppConstants.keyVoiceEnabled, value);

  // ---------------------------------------------------------------------------
  // Medications Cache
  // ---------------------------------------------------------------------------

  List<MedicationModel> getMedications() {
    return _medicationsBox.values.map((raw) {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return MedicationModel.fromJson(map);
    }).toList();
  }

  Future<void> saveMedication(MedicationModel med) async {
    await _medicationsBox.put(med.id, jsonEncode(med.toJson()));
  }

  Future<void> saveAllMedications(List<MedicationModel> meds) async {
    await _medicationsBox.clear();
    final entries = <String, String>{
      for (final med in meds) med.id: jsonEncode(med.toJson()),
    };
    await _medicationsBox.putAll(entries);
  }

  Future<void> deleteMedication(String id) async {
    await _medicationsBox.delete(id);
  }

  // ---------------------------------------------------------------------------
  // Dose Logs & Offline Sync Queue
  // ---------------------------------------------------------------------------

  List<DoseLogModel> getDoseLogs() {
    return _doseLogsBox.values.map((raw) {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return DoseLogModel.fromJson(map);
    }).toList()
      ..sort((a, b) => b.scheduledTime.compareTo(a.scheduledTime));
  }

  Future<void> saveDoseLog(DoseLogModel log) async {
    await _doseLogsBox.put(log.id, jsonEncode(log.toJson()));
  }

  List<DoseLogModel> getUnsyncedDoseLogs() {
    return getDoseLogs().where((log) => !log.synced).toList();
  }

  Future<void> markDoseLogSynced(String logId) async {
    final raw = _doseLogsBox.get(logId);
    if (raw == null) return;
    final log = DoseLogModel.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    await saveDoseLog(log.copyWith(synced: true));
  }

  // ---------------------------------------------------------------------------
  // Clinic Appointments Cache
  // ---------------------------------------------------------------------------

  List<ClinicModel> getClinics() {
    return _clinicsBox.values.map((raw) {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return ClinicModel.fromJson(map);
    }).toList()
      ..sort((a, b) => a.appointmentDate.compareTo(b.appointmentDate));
  }

  Future<void> saveClinic(ClinicModel clinic) async {
    await _clinicsBox.put(clinic.id, jsonEncode(clinic.toJson()));
  }

  Future<void> saveAllClinics(List<ClinicModel> clinics) async {
    await _clinicsBox.clear();
    final entries = <String, String>{
      for (final c in clinics) c.id: jsonEncode(c.toJson()),
    };
    await _clinicsBox.putAll(entries);
  }
}
