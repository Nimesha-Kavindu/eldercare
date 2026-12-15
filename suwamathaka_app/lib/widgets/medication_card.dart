import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/constants/app_constants.dart';
import '../core/theme/app_theme.dart';
import '../l10n/app_translations.dart';
import '../models/medication_model.dart';

/// Accessible medication card showing the pill photo, plain-language visual
/// description, meal timing badge, stock count, and quick Taken / Speak actions.
class MedicationCard extends StatelessWidget {
  final MedicationModel medication;
  final String timeSlot;
  final String status; // 'pending' | 'taken' | 'snoozed' | 'missed'
  final String langCode;
  final VoidCallback onMarkTaken;
  final VoidCallback onSpeak;
  final VoidCallback? onEdit;

  const MedicationCard({
    super.key,
    required this.medication,
    required this.timeSlot,
    required this.status,
    required this.langCode,
    required this.onMarkTaken,
    required this.onSpeak,
    this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final isTaken = status == AppConstants.statusTaken;
    final isMissed = status == AppConstants.statusMissed;

    final Color borderColor = isTaken
        ? AppTheme.emeraldGreen
        : isMissed
            ? AppTheme.alertRed
            : AppTheme.borderGrey;

    final Color statusBg = isTaken
        ? AppTheme.emeraldLight
        : isMissed
            ? AppTheme.alertRedLight
            : AppTheme.amberLight;

    final Color statusFg = isTaken
        ? AppTheme.emeraldGreen
        : isMissed
            ? AppTheme.alertRed
            : AppTheme.warmAmber;

    return Card(
      color: AppTheme.surfaceWhite,
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: BorderSide(color: borderColor, width: 2.5),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Row: Time + Status Badge + Edit/Speak
            Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppTheme.calmBlueLight,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    timeSlot,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.calmBlue,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: statusBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    AppTranslations.get(status, langCode),
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: statusFg,
                    ),
                  ),
                ),
                const Spacer(),
                IconButton(
                  tooltip: AppTranslations.get('speak_again', langCode),
                  onPressed: () {
                    HapticFeedback.heavyImpact();
                    onSpeak();
                  },
                  icon: const Icon(
                    Icons.volume_up_rounded,
                    size: 32,
                    color: AppTheme.calmBlue,
                  ),
                ),
                if (onEdit != null)
                  IconButton(
                    onPressed: () {
                      HapticFeedback.heavyImpact();
                      onEdit!();
                    },
                    icon: const Icon(
                      Icons.edit_rounded,
                      size: 28,
                      color: AppTheme.textMuted,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 14),

            // Middle Row: Pill Photo + Visual Description & Meal Badge
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _PillThumbnail(imagePath: medication.pillImageUrl),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        medication.visualDescriptionFor(langCode),
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.textCharcoal,
                          height: 1.25,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${medication.name} • ${medication.dosageText}',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w500,
                          color: AppTheme.textMuted,
                        ),
                      ),
                      const SizedBox(height: 10),
                      _MealBadge(
                        mealTiming: medication.mealTiming,
                        langCode: langCode,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Bottom Action: Giant Taken Button or Confirmation Chip
            if (!isTaken)
              SizedBox(
                width: double.infinity,
                height: 62,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.emeraldGreen,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onPressed: () {
                    HapticFeedback.heavyImpact();
                    onMarkTaken();
                  },
                  icon: const Icon(Icons.check_circle_rounded, size: 30),
                  label: Text(
                    AppTranslations.get('mark_taken', langCode),
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              )
            else
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: AppTheme.emeraldLight,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.check_circle_rounded,
                      color: AppTheme.emeraldGreen,
                      size: 28,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      AppTranslations.get('taken', langCode),
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.emeraldGreen,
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
}

class _PillThumbnail extends StatelessWidget {
  final String? imagePath;
  const _PillThumbnail({this.imagePath});

  @override
  Widget build(BuildContext context) {
    Widget content;
    if (imagePath != null && imagePath!.isNotEmpty) {
      if (imagePath!.startsWith('http')) {
        content = Image.network(
          imagePath!,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _fallbackIcon(),
        );
      } else if (!kIsWeb) {
        content = Image.file(
          File(imagePath!),
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _fallbackIcon(),
        );
      } else {
        content = _fallbackIcon();
      }
    } else {
      content = _fallbackIcon();
    }

    return Container(
      width: 92,
      height: 92,
      decoration: BoxDecoration(
        color: AppTheme.backgroundCream,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppTheme.borderGrey, width: 2),
      ),
      clipBehavior: Clip.antiAlias,
      child: content,
    );
  }

  Widget _fallbackIcon() {
    return const Center(
      child: Icon(
        Icons.medication_rounded,
        size: 52,
        color: AppTheme.emeraldGreen,
      ),
    );
  }
}

class _MealBadge extends StatelessWidget {
  final String mealTiming;
  final String langCode;

  const _MealBadge({required this.mealTiming, required this.langCode});

  @override
  Widget build(BuildContext context) {
    IconData icon;
    switch (mealTiming) {
      case AppConstants.mealBefore:
        icon = Icons.no_meals_rounded;
        break;
      case AppConstants.mealWith:
        icon = Icons.dinner_dining_rounded;
        break;
      case AppConstants.mealAfter:
      default:
        icon = Icons.restaurant_rounded;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppTheme.amberLight,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppTheme.warmAmber, width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 22, color: AppTheme.textCharcoal),
          const SizedBox(width: 6),
          Text(
            AppTranslations.get(mealTiming, langCode),
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppTheme.textCharcoal,
            ),
          ),
        ],
      ),
    );
  }
}
