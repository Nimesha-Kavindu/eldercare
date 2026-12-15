import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'core/theme/app_theme.dart';
import 'providers/medication_provider.dart';
import 'screens/alarm_ring_screen.dart';
import 'screens/onboarding_pairing_screen.dart';
import 'screens/senior_home_screen.dart';
import 'services/alarm_service.dart';
import 'services/local_storage_service.dart';
import 'services/supabase_service.dart';
import 'services/voice_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SupabaseService.initializeIfConfigured();

  final provider = MedicationProvider(
    storage: LocalStorageService(),
    supabase: SupabaseService(),
    alarm: MockWebAlarmService(),
    voice: VoiceService(),
  );
  await provider.init();

  runApp(
    ChangeNotifierProvider<MedicationProvider>.value(
      value: provider,
      child: const SuwaMathakaApp(),
    ),
  );
}

class SuwaMathakaApp extends StatelessWidget {
  const SuwaMathakaApp({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MedicationProvider>();

    return MaterialApp(
      title: 'SuwaMathaka',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.seniorTheme,
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('si'),
        Locale('ta'),
        Locale('en'),
      ],
      home: _buildRootScreen(provider),
    );
  }

  Widget _buildRootScreen(MedicationProvider provider) {
    if (provider.isLoading) {
      return const Scaffold(
        backgroundColor: AppTheme.backgroundCream,
        body: Center(
          child: CircularProgressIndicator(
            color: AppTheme.emeraldGreen,
            strokeWidth: 5,
          ),
        ),
      );
    }

    // Full-screen call-style alarm overlay takes top priority whenever active
    if (provider.activeAlarm != null) {
      return AlarmRingScreen(event: provider.activeAlarm!);
    }

    if (!provider.onboardingDone) {
      return const OnboardingPairingScreen();
    }

    return const SeniorHomeScreen();
  }
}
