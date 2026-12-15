import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import '../core/constants/app_constants.dart';
import '../models/clinic_model.dart';
import '../models/dose_log_model.dart';
import '../models/medication_model.dart';

/// Handles Supabase anonymous senior onboarding, CRUD operations, real-time
/// medication sync, and caregiver escalation Edge Function triggers.
///
/// When [AppConstants.isSupabaseConfigured] is false, all methods operate safely
/// in offline/demo mode so the UI can be previewed without backend credentials.
class SupabaseService {
  SupabaseClient? get _client =>
      AppConstants.isSupabaseConfigured ? Supabase.instance.client : null;

  static Future<void> initializeIfConfigured() async {
    if (!AppConstants.isSupabaseConfigured) {
      debugPrint(
        'SuwaMathaka: Supabase credentials not provided; running in offline demo mode.',
      );
      return;
    }
    await Supabase.initialize(
      url: AppConstants.supabaseUrl,
      anonKey: AppConstants.supabaseAnonKey,
    );
  }

  /// Generates a 6-digit pairing code and signs in anonymously so seniors
  /// never have to type an email or password.
  Future<({String seniorId, String pairingCode})> ensureSeniorProfile({
    String? existingSeniorId,
    String? existingPairingCode,
    String languagePref = AppConstants.langSinhala,
  }) async {
    final code = existingPairingCode ?? _generateSixDigitCode();

    final client = _client;
    if (client == null) {
      final fallbackId = existingSeniorId ?? const Uuid().v4();
      return (seniorId: fallbackId, pairingCode: code);
    }

    try {
      var user = client.auth.currentUser;
      if (user == null) {
        final authResponse = await client.auth.signInAnonymously();
        user = authResponse.user;
      }

      final seniorId = user?.id ?? existingSeniorId ?? const Uuid().v4();

      await client.from('senior_profiles').upsert({
        'id': seniorId,
        'language_pref': languagePref,
        'pairing_code': code,
        'timezone': 'Asia/Colombo',
      });

      return (seniorId: seniorId, pairingCode: code);
    } catch (e) {
      debugPrint('SupabaseService.ensureSeniorProfile error: $e');
      final fallbackId = existingSeniorId ?? const Uuid().v4();
      return (seniorId: fallbackId, pairingCode: code);
    }
  }

  String _generateSixDigitCode() {
    final rng = Random.secure();
    return (100000 + rng.nextInt(900000)).toString();
  }

  Future<void> updateLanguagePreference(String seniorId, String langCode) async {
    final client = _client;
    if (client == null) return;
    try {
      await client
          .from('senior_profiles')
          .update({'language_pref': langCode}).eq('id', seniorId);
    } catch (e) {
      debugPrint('SupabaseService.updateLanguagePreference error: $e');
    }
  }

  // ---------------------------------------------------------------------------
  // Medications CRUD & Realtime Subscription
  // ---------------------------------------------------------------------------

  Future<List<MedicationModel>> fetchMedications(String seniorId) async {
    final client = _client;
    if (client == null) return [];
    try {
      final rows = await client
          .from('medications')
          .select()
          .eq('senior_id', seniorId)
          .eq('is_active', true);

      return rows
          .map((row) => MedicationModel.fromJson(row))
          .toList();
    } catch (e) {
      debugPrint('SupabaseService.fetchMedications error: $e');
      return [];
    }
  }

  Future<void> upsertMedication(MedicationModel med) async {
    final client = _client;
    if (client == null) return;
    try {
      await client.from('medications').upsert(med.toJson());
    } catch (e) {
      debugPrint('SupabaseService.upsertMedication error: $e');
      rethrow;
    }
  }

  Future<void> deleteMedication(String medicationId) async {
    final client = _client;
    if (client == null) return;
    try {
      await client
          .from('medications')
          .update({'is_active': false}).eq('id', medicationId);
    } catch (e) {
      debugPrint('SupabaseService.deleteMedication error: $e');
    }
  }

  /// Subscribes to live medication changes made by a remote family caregiver.
  Stream<List<MedicationModel>> subscribeToMedications(String seniorId) {
    final client = _client;
    if (client == null) {
      return const Stream.empty();
    }
    return client
        .from('medications')
        .stream(primaryKey: ['id'])
        .eq('senior_id', seniorId)
        .map(
          (rows) => rows
              .where((r) => r['is_active'] != false)
              .map((r) => MedicationModel.fromJson(r))
              .toList(),
        );
  }

  // ---------------------------------------------------------------------------
  // Dose Logs & Clinic Appointments
  // ---------------------------------------------------------------------------

  Future<bool> syncDoseLog(DoseLogModel log) async {
    final client = _client;
    if (client == null) return false;
    try {
      final payload = log.copyWith(synced: true).toJson();
      await client.from('dose_logs').upsert(payload);
      return true;
    } catch (e) {
      debugPrint('SupabaseService.syncDoseLog error: $e');
      return false;
    }
  }

  Future<List<ClinicModel>> fetchClinics(String seniorId) async {
    final client = _client;
    if (client == null) return [];
    try {
      final rows = await client
          .from('clinic_appointments')
          .select()
          .eq('senior_id', seniorId)
          .order('appointment_date', ascending: true);

      return rows.map((r) => ClinicModel.fromJson(r)).toList();
    } catch (e) {
      debugPrint('SupabaseService.fetchClinics error: $e');
      return [];
    }
  }

  // ---------------------------------------------------------------------------
  // Caregiver Escalation Edge Function Webhook
  // ---------------------------------------------------------------------------

  /// Calls the Supabase Edge Function (`trigger-caregiver-alert`) to send a
  /// WhatsApp or SMS alert to the linked family caregiver on missed doses or
  /// low pill stock.
  Future<bool> triggerCaregiverAlert({
    required String seniorId,
    required String alertType, // 'missed_dose' | 'refill_needed'
    required String medicationName,
    String? details,
  }) async {
    final client = _client;
    if (client == null) {
      debugPrint(
        'Demo mode: Caregiver alert [$alertType] for $medicationName ($details)',
      );
      return true;
    }

    try {
      await client.functions.invoke(
        AppConstants.caregiverAlertFunction,
        body: {
          'senior_id': seniorId,
          'alert_type': alertType,
          'medication_name': medicationName,
          'details': details ?? '',
          'timestamp': DateTime.now().toIso8601String(),
        },
      );
      return true;
    } catch (e) {
      debugPrint('SupabaseService.triggerCaregiverAlert error: $e');
      return false;
    }
  }
}
