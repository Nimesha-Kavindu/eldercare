import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../core/constants/app_constants.dart';
import '../core/theme/app_theme.dart';
import '../providers/medication_provider.dart';
import '../services/alarm_service.dart';
import '../widgets/big_action_button.dart';

/// Full-screen incoming-call style alarm screen.
/// Speaks the reminder aloud on open and presents ONLY TWO giant buttons:
/// 1. TAKEN (Green)
/// 2. SNOOZE 15 MIN (Amber)
class AlarmRingScreen extends StatefulWidget {
  final AlarmTriggerEvent event;

  const AlarmRingScreen({super.key, required this.event});

  @override
  State<AlarmRingScreen> createState() => _AlarmRingScreenState();
}

class _AlarmRingScreenState extends State<AlarmRingScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _speakReminder();
    });
  }

  void _speakReminder() {
    if (!mounted) return;
    final provider = context.read<MedicationProvider>();
    provider.voiceService.speakMedicationReminder(
      medication: widget.event.medication,
      langCode: provider.langCode,
      scheduledTime: widget.event.scheduledTime,
    );
  }

  String _mealPeriodKey(int hour) {
    if (hour < 12) return 'morning';
    if (hour < 17) return 'afternoon';
    return 'night';
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MedicationProvider>();
    final med = widget.event.medication;
    final timeFormatted = DateFormat('hh:mm a').format(widget.event.scheduledTime);
    final periodLabel = provider.tr(_mealPeriodKey(widget.event.scheduledTime.hour));
    final isFinalReminder = widget.event.snoozeCount >= AppConstants.maxSnoozeCount;

    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: const Color(0xFF102A1D),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
            child: Column(
              children: [
                // Top Time & Period Banner
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 18),
                  decoration: BoxDecoration(
                    color: AppTheme.emeraldGreen,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    children: [
                      Text(
                        '$periodLabel • $timeFormatted',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        provider.tr('alarm_title'),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),

                if (isFinalReminder) ...[
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.alertRed,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      provider.tr('snooze_limit_reached'),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],

                const SizedBox(height: 18),

                // Center Card: Pill Photo + Visual Description + Dosage
                Expanded(
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppTheme.backgroundCream,
                      borderRadius: BorderRadius.circular(26),
                    ),
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _LargePillPhoto(imagePath: med.pillImageUrl),
                          const SizedBox(height: 16),
                          Text(
                            med.visualDescriptionFor(provider.langCode),
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 30,
                              fontWeight: FontWeight.w900,
                              color: AppTheme.textCharcoal,
                              height: 1.25,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${med.name} • ${med.dosageText}',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.textMuted,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: AppTheme.amberLight,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: AppTheme.warmAmber,
                                width: 2,
                              ),
                            ),
                            child: Text(
                              provider.tr(med.mealTiming),
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                color: AppTheme.textCharcoal,
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          TextButton.icon(
                            onPressed: () {
                              HapticFeedback.heavyImpact();
                              _speakReminder();
                            },
                            icon: const Icon(
                              Icons.volume_up_rounded,
                              size: 30,
                              color: AppTheme.calmBlue,
                            ),
                            label: Text(
                              provider.tr('speak_again'),
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.calmBlue,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 18),

                // ONLY TWO GIANT ACTION BUTTONS
                BigActionButton(
                  label: provider.tr('alarm_taken_btn'),
                  icon: Icons.check_circle_rounded,
                  backgroundColor: AppTheme.emeraldGreen,
                  height: 84,
                  fontSize: 26,
                  onPressed: () {
                    provider.markDoseTaken(
                      med,
                      scheduledTime: widget.event.scheduledTime,
                      snoozeCount: widget.event.snoozeCount,
                    );
                  },
                ),
                const SizedBox(height: 14),
                BigActionButton(
                  label: provider.tr('alarm_snooze_btn'),
                  icon: Icons.snooze_rounded,
                  backgroundColor: AppTheme.warmAmber,
                  height: 76,
                  fontSize: 24,
                  onPressed: () {
                    provider.snoozeDose(
                      med,
                      scheduledTime: widget.event.scheduledTime,
                      currentSnoozeCount: widget.event.snoozeCount,
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LargePillPhoto extends StatelessWidget {
  final String? imagePath;
  const _LargePillPhoto({this.imagePath});

  @override
  Widget build(BuildContext context) {
    Widget content;
    if (imagePath != null && imagePath!.isNotEmpty) {
      if (imagePath!.startsWith('http')) {
        content = Image.network(
          imagePath!,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _fallback(),
        );
      } else if (!kIsWeb) {
        content = Image.file(
          File(imagePath!),
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _fallback(),
        );
      } else {
        content = _fallback();
      }
    } else {
      content = _fallback();
    }

    return Container(
      width: 150,
      height: 150,
      decoration: BoxDecoration(
        color: AppTheme.surfaceWhite,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppTheme.emeraldGreen, width: 3),
      ),
      clipBehavior: Clip.antiAlias,
      child: content,
    );
  }

  Widget _fallback() {
    return const Center(
      child: Icon(
        Icons.medication_rounded,
        size: 84,
        color: AppTheme.emeraldGreen,
      ),
    );
  }
}
