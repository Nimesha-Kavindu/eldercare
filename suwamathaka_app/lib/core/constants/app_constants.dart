/// Application-wide constants and environment configuration for SuwaMathaka.
class AppConstants {
  AppConstants._();

  static const String appName = 'SuwaMathaka';
  static const String appNameSi = 'සුවමතක';
  static const String appNameTa = 'சுவமதக';

  // Supabase configuration via --dart-define (falls back to offline demo mode when empty)
  static const String supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: '',
  );
  static const String supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: '',
  );

  static bool get isSupabaseConfigured =>
      supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;

  // Hive box names
  static const String medicationsBox = 'medications_box';
  static const String doseLogsBox = 'dose_logs_box';
  static const String clinicsBox = 'clinics_box';
  static const String settingsBox = 'settings_box';

  // SharedPreferences / settings keys
  static const String keyLanguage = 'language_pref';
  static const String keySeniorId = 'senior_id';
  static const String keySeniorName = 'senior_name';
  static const String keyPairingCode = 'pairing_code';
  static const String keyCaregiverPhone = 'caregiver_phone';
  static const String keyOnboardingDone = 'onboarding_done';
  static const String keyVoiceEnabled = 'voice_enabled';

  // Alarm & Escalation Rules
  static const int snoozeDurationMinutes = 15;
  static const int maxSnoozeCount = 2;
  static const int missedEscalationMinutes = 30;
  static const int lowStockDaysThreshold = 3;

  // Supported Languages
  static const String langSinhala = 'si';
  static const String langTamil = 'ta';
  static const String langEnglish = 'en';

  // Meal Timing Keys
  static const String mealBefore = 'before_meal';
  static const String mealAfter = 'after_meal';
  static const String mealWith = 'with_meal';

  // Dose Status Keys
  static const String statusTaken = 'taken';
  static const String statusSnoozed = 'snoozed';
  static const String statusMissed = 'missed';

  // Supabase Edge Function name
  static const String caregiverAlertFunction = 'trigger-caregiver-alert';
}
