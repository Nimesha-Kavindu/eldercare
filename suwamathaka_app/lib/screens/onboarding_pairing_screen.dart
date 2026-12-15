import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../core/theme/app_theme.dart';
import '../providers/medication_provider.dart';
import '../widgets/big_action_button.dart';
import '../widgets/language_toggle_bar.dart';
import 'add_edit_medication_screen.dart';
import 'senior_home_screen.dart';

/// Zero-password onboarding screen for seniors: displays a 6-digit pairing
/// code and QR code for remote caregiver linking, plus a direct local setup
/// option.
class OnboardingPairingScreen extends StatelessWidget {
  const OnboardingPairingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MedicationProvider>();

    return Scaffold(
      backgroundColor: AppTheme.backgroundCream,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Top Language Switcher
              Align(
                alignment: Alignment.center,
                child: LanguageToggleBar(
                  currentLang: provider.langCode,
                  onLanguageChanged: provider.setLanguage,
                ),
              ),
              const SizedBox(height: 24),

              // Welcome Header
              Text(
                provider.tr('app_title'),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.displaySmall?.copyWith(
                      color: AppTheme.emeraldGreen,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                provider.tr('onboarding_welcome'),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 24),

              // Pairing Code & QR Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppTheme.surfaceWhite,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppTheme.emeraldGreen, width: 2.5),
                ),
                child: Column(
                  children: [
                    Text(
                      provider.tr('pairing_instruction'),
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    const SizedBox(height: 18),
                    Text(
                      provider.tr('pairing_code_label'),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textMuted,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 8),
                    SelectableText(
                      provider.pairingCode,
                      style: const TextStyle(
                        fontSize: 44,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 8,
                        color: AppTheme.emeraldGreen,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppTheme.backgroundCream,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: AppTheme.borderGrey, width: 1.5),
                      ),
                      child: QrImageView(
                        data: 'suwamathaka://pair?code=${provider.pairingCode}&id=${provider.seniorId}',
                        version: QrVersions.auto,
                        size: 160,
                        backgroundColor: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),

              // Primary CTA: Continue to Home
              BigActionButton(
                label: provider.tr('continue_to_home'),
                icon: Icons.home_rounded,
                backgroundColor: AppTheme.emeraldGreen,
                onPressed: () async {
                  await provider.completeOnboarding();
                  if (!context.mounted) return;
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute(
                      builder: (_) => const SeniorHomeScreen(),
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),

              // Secondary CTA: Caregiver Direct Setup on Same Phone
              SizedBox(
                width: double.infinity,
                height: 64,
                child: OutlinedButton.icon(
                  onPressed: () async {
                    HapticFeedback.heavyImpact();
                    await provider.completeOnboarding();
                    if (!context.mounted) return;
                    Navigator.of(context).pushReplacement(
                      MaterialPageRoute(
                        builder: (_) => const SeniorHomeScreen(),
                      ),
                    );
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const AddEditMedicationScreen(),
                      ),
                    );
                  },
                  icon: const Icon(Icons.add_circle_outline_rounded, size: 28),
                  label: Text(provider.tr('setup_directly')),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
