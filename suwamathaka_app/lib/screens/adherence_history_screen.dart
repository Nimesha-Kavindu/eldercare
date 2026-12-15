import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../core/constants/app_constants.dart';
import '../core/theme/app_theme.dart';
import '../providers/medication_provider.dart';

/// Simple Green/Red/Amber adherence calendar & log view for family caregivers
/// and seniors to verify recent medication compliance at a glance.
class AdherenceHistoryScreen extends StatelessWidget {
  const AdherenceHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MedicationProvider>();
    final now = DateTime.now();
    final last7Days = List.generate(
      7,
      (i) => DateTime(now.year, now.month, now.day).subtract(Duration(days: 6 - i)),
    );

    return Scaffold(
      backgroundColor: AppTheme.backgroundCream,
      appBar: AppBar(
        title: Text(provider.tr('adherence_title')),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            Text(
              provider.tr('last_7_days'),
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 14),

            // 7-Day Visual Green / Red / Grey Strip
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.surfaceWhite,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppTheme.borderGrey, width: 2),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  for (final day in last7Days)
                    _DayCircle(
                      date: day,
                      status: _daySummaryStatus(provider, day),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 22),

            // Recent Dose Logs
            for (final log in provider.doseLogs.take(25)) ...[
              Builder(
                builder: (context) {
                  final medName = provider.medications
                          .where((m) => m.id == log.medicationId)
                          .map((m) => m.visualDescriptionFor(provider.langCode))
                          .firstOrNull ??
                      'Medicine';

                  final isTaken = log.status == AppConstants.statusTaken;
                  final isMissed = log.status == AppConstants.statusMissed;

                  final bgColor = isTaken
                      ? AppTheme.emeraldLight
                      : isMissed
                          ? AppTheme.alertRedLight
                          : AppTheme.amberLight;
                  final fgColor = isTaken
                      ? AppTheme.emeraldGreen
                      : isMissed
                          ? AppTheme.alertRed
                          : AppTheme.warmAmber;

                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceWhite,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: fgColor, width: 2),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 22,
                          backgroundColor: bgColor,
                          child: Icon(
                            isTaken
                                ? Icons.check_rounded
                                : isMissed
                                    ? Icons.close_rounded
                                    : Icons.snooze_rounded,
                            color: fgColor,
                            size: 28,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                medName,
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                  color: AppTheme.textCharcoal,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                DateFormat('MMM d • hh:mm a').format(log.actionTime),
                                style: const TextStyle(
                                  fontSize: 18,
                                  color: AppTheme.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          provider.tr(log.status),
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: fgColor,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _daySummaryStatus(MedicationProvider provider, DateTime day) {
    final logs = provider.doseLogs.where((l) {
      return l.scheduledTime.year == day.year &&
          l.scheduledTime.month == day.month &&
          l.scheduledTime.day == day.day;
    }).toList();

    if (logs.isEmpty) return 'none';
    if (logs.any((l) => l.isMissed)) return AppConstants.statusMissed;
    if (logs.any((l) => l.isTaken)) return AppConstants.statusTaken;
    return AppConstants.statusSnoozed;
  }
}

class _DayCircle extends StatelessWidget {
  final DateTime date;
  final String status;

  const _DayCircle({required this.date, required this.status});

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color fg;
    IconData? icon;

    switch (status) {
      case AppConstants.statusTaken:
        bg = AppTheme.emeraldGreen;
        fg = Colors.white;
        icon = Icons.check_rounded;
        break;
      case AppConstants.statusMissed:
        bg = AppTheme.alertRed;
        fg = Colors.white;
        icon = Icons.close_rounded;
        break;
      case AppConstants.statusSnoozed:
        bg = AppTheme.warmAmber;
        fg = Colors.white;
        icon = Icons.snooze_rounded;
        break;
      default:
        bg = AppTheme.backgroundCream;
        fg = AppTheme.textMuted;
        icon = null;
    }

    return Column(
      children: [
        Text(
          DateFormat('E').format(date).substring(0, 2),
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppTheme.textMuted,
          ),
        ),
        const SizedBox(height: 6),
        CircleAvatar(
          radius: 20,
          backgroundColor: bg,
          child: icon != null
              ? Icon(icon, color: fg, size: 22)
              : Text(
                  '${date.day}',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: fg,
                  ),
                ),
        ),
      ],
    );
  }
}
