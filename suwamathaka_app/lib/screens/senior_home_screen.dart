import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../core/theme/app_theme.dart';
import '../models/medication_model.dart';
import '../providers/medication_provider.dart';
import '../widgets/language_toggle_bar.dart';
import '../widgets/medication_card.dart';
import 'add_edit_medication_screen.dart';
import 'adherence_history_screen.dart';

/// Main senior home screen showing:
/// - Trilingual top switcher & connectivity status
/// - Low-stock refill alert banner with one-tap caregiver notification
/// - Next hospital/clinic visit card
/// - Today's medications grouped into Morning, Afternoon, and Night
/// - Simple 2-button bottom bar (Add Medicine | History)
class SeniorHomeScreen extends StatelessWidget {
  const SeniorHomeScreen({super.key});

  String _greetingKey() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'good_morning';
    if (hour < 17) return 'good_afternoon';
    return 'good_evening';
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MedicationProvider>();
    final lowStockMeds = provider.lowStockMedications;
    final nextClinic = provider.nextClinic;

    final grouped = _groupDosesByPeriod(provider.medications);

    return Scaffold(
      backgroundColor: AppTheme.backgroundCream,
      body: SafeArea(
        child: Column(
          children: [
            // Top Bar: Language Toggle + Demo Test Alarm
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Row(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: LanguageToggleBar(
                        currentLang: provider.langCode,
                        onLanguageChanged: provider.setLanguage,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    tooltip: provider.tr('test_alarm'),
                    onPressed: () {
                      HapticFeedback.heavyImpact();
                      provider.triggerTestAlarm();
                    },
                    style: IconButton.styleFrom(
                      backgroundColor: AppTheme.amberLight,
                      padding: const EdgeInsets.all(12),
                    ),
                    icon: const Icon(
                      Icons.alarm_rounded,
                      color: AppTheme.warmAmber,
                      size: 30,
                    ),
                  ),
                ],
              ),
            ),

            // Scrollable Content
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                children: [
                  // Greeting + Sync Status Pill
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          provider.tr(_greetingKey()),
                          style: Theme.of(context).textTheme.displaySmall,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: provider.isOnline
                              ? AppTheme.emeraldLight
                              : AppTheme.amberLight,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          provider.isOnline
                              ? Icons.cloud_done_rounded
                              : Icons.cloud_off_rounded,
                          color: provider.isOnline
                              ? AppTheme.emeraldGreen
                              : AppTheme.warmAmber,
                          size: 24,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Low Stock Refill Alert Banner
                  if (lowStockMeds.isNotEmpty)
                    _RefillAlertBanner(
                      medications: lowStockMeds,
                      provider: provider,
                    ),

                  // Next Clinic Visit Card
                  if (nextClinic != null) ...[
                    Container(
                      padding: const EdgeInsets.all(18),
                      margin: const EdgeInsets.only(bottom: 18),
                      decoration: BoxDecoration(
                        color: AppTheme.calmBlueLight,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppTheme.calmBlue, width: 2),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.local_hospital_rounded,
                            size: 40,
                            color: AppTheme.calmBlue,
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  provider.tr('next_clinic_label'),
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.calmBlue,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${DateFormat('MMM d').format(nextClinic.appointmentDate)} • ${nextClinic.hospitalOrDoctor}',
                                  style: const TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w800,
                                    color: AppTheme.textCharcoal,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  // Today's Medicines Title
                  Text(
                    provider.tr('todays_medicines'),
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 12),

                  if (provider.medications.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(28),
                      decoration: BoxDecoration(
                        color: AppTheme.surfaceWhite,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppTheme.borderGrey, width: 2),
                      ),
                      child: Text(
                        provider.tr('no_medicines_yet'),
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    )
                  else ...[
                    for (final period in ['morning', 'afternoon', 'night'])
                      if (grouped[period]!.isNotEmpty) ...[
                        _PeriodHeader(
                          title: provider.tr(period),
                          icon: period == 'morning'
                              ? Icons.wb_sunny_rounded
                              : period == 'afternoon'
                                  ? Icons.wb_cloudy_rounded
                                  : Icons.nights_stay_rounded,
                        ),
                        for (final item in grouped[period]!)
                          MedicationCard(
                            medication: item.medication,
                            timeSlot: item.timeStr,
                            status: provider.doseStatusForToday(
                              item.medication.id,
                              item.timeStr,
                            ),
                            langCode: provider.langCode,
                            onMarkTaken: () => provider.markDoseTaken(
                              item.medication,
                              scheduledTime: _todayDateTime(item.timeStr),
                            ),
                            onSpeak: () => provider.voiceService
                                .speakMedicationReminder(
                              medication: item.medication,
                              langCode: provider.langCode,
                              scheduledTime: _todayDateTime(item.timeStr),
                            ),
                            onEdit: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => AddEditMedicationScreen(
                                    existingMedication: item.medication,
                                  ),
                                ),
                              );
                            },
                          ),
                      ],
                  ],
                  const SizedBox(height: 16),
                ],
              ),
            ),

            // Bottom 2-Action Bar (Zero Clutter)
            Container(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
              decoration: const BoxDecoration(
                color: AppTheme.surfaceWhite,
                border: Border(
                  top: BorderSide(color: AppTheme.borderGrey, width: 1.5),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 62,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.emeraldGreen,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                        ),
                        onPressed: () {
                          HapticFeedback.heavyImpact();
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const AddEditMedicationScreen(),
                            ),
                          );
                        },
                        icon: const Icon(Icons.add_circle_rounded, size: 28),
                        label: Text(
                          provider.tr('add_medicine'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SizedBox(
                      height: 62,
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                        ),
                        onPressed: () {
                          HapticFeedback.heavyImpact();
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const AdherenceHistoryScreen(),
                            ),
                          );
                        },
                        icon: const Icon(Icons.calendar_month_rounded, size: 28),
                        label: Text(
                          provider.tr('history_button'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Map<String, List<({MedicationModel medication, String timeStr})>>
      _groupDosesByPeriod(List<MedicationModel> meds) {
    final Map<String, List<({MedicationModel medication, String timeStr})>>
        result = {
      'morning': [],
      'afternoon': [],
      'night': [],
    };

    for (final med in meds) {
      if (!med.isActive) continue;
      for (final timeStr in med.scheduleTimes) {
        final hour = int.tryParse(timeStr.split(':').first) ?? 8;
        if (hour < 12) {
          result['morning']!.add((medication: med, timeStr: timeStr));
        } else if (hour < 17) {
          result['afternoon']!.add((medication: med, timeStr: timeStr));
        } else {
          result['night']!.add((medication: med, timeStr: timeStr));
        }
      }
    }

    for (final list in result.values) {
      list.sort((a, b) => a.timeStr.compareTo(b.timeStr));
    }
    return result;
  }

  DateTime _todayDateTime(String timeStr) {
    final now = DateTime.now();
    final parts = timeStr.split(':');
    final hour = int.tryParse(parts[0]) ?? 8;
    final minute = parts.length > 1 ? (int.tryParse(parts[1]) ?? 0) : 0;
    return DateTime(now.year, now.month, now.day, hour, minute);
  }
}

class _PeriodHeader extends StatelessWidget {
  final String title;
  final IconData icon;

  const _PeriodHeader({required this.title, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 10),
      child: Row(
        children: [
          Icon(icon, size: 30, color: AppTheme.warmAmber),
          const SizedBox(width: 10),
          Text(
            title,
            style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w800,
              color: AppTheme.textCharcoal,
            ),
          ),
        ],
      ),
    );
  }
}

class _RefillAlertBanner extends StatelessWidget {
  final List<MedicationModel> medications;
  final MedicationProvider provider;

  const _RefillAlertBanner({
    required this.medications,
    required this.provider,
  });

  @override
  Widget build(BuildContext context) {
    final firstMed = medications.first;
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppTheme.alertRedLight,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.alertRed, width: 2.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.warning_amber_rounded,
                color: AppTheme.alertRed,
                size: 32,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  provider.tr('low_stock_title'),
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.alertRed,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          for (final med in medications)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                '• ${med.visualDescriptionFor(provider.langCode)} (${med.stockCount} ${provider.tr('pills_left')})',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textCharcoal,
                ),
              ),
            ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 58,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.alertRed,
                foregroundColor: Colors.white,
              ),
              onPressed: () async {
                HapticFeedback.heavyImpact();
                await provider.notifyCaregiverRefill(firstMed);
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      provider.tr('refill_notified_toast'),
                      style: const TextStyle(fontSize: 20),
                    ),
                    backgroundColor: AppTheme.emeraldGreen,
                  ),
                );
              },
              icon: const Icon(Icons.notifications_active_rounded, size: 26),
              label: Text(
                provider.tr('notify_refill_btn'),
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
