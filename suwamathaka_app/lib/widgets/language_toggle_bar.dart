import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/constants/app_constants.dart';
import '../core/theme/app_theme.dart';

/// Large, high-contrast trilingual switcher (සිංහල | தமிழ் | EN) placed
/// prominently on the top bar so seniors can switch languages with one tap.
class LanguageToggleBar extends StatelessWidget {
  final String currentLang;
  final ValueChanged<String> onLanguageChanged;

  const LanguageToggleBar({
    super.key,
    required this.currentLang,
    required this.onLanguageChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppTheme.surfaceWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.borderGrey, width: 2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _LangChip(
            label: 'සිංහල',
            code: AppConstants.langSinhala,
            selected: currentLang == AppConstants.langSinhala,
            onTap: () => _select(AppConstants.langSinhala),
          ),
          _LangChip(
            label: 'தமிழ்',
            code: AppConstants.langTamil,
            selected: currentLang == AppConstants.langTamil,
            onTap: () => _select(AppConstants.langTamil),
          ),
          _LangChip(
            label: 'EN',
            code: AppConstants.langEnglish,
            selected: currentLang == AppConstants.langEnglish,
            onTap: () => _select(AppConstants.langEnglish),
          ),
        ],
      ),
    );
  }

  void _select(String code) {
    HapticFeedback.heavyImpact();
    onLanguageChanged(code);
  }
}

class _LangChip extends StatelessWidget {
  final String label;
  final String code;
  final bool selected;
  final VoidCallback onTap;

  const _LangChip({
    required this.label,
    required this.code,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? AppTheme.emeraldGreen : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: selected ? Colors.white : AppTheme.textCharcoal,
          ),
        ),
      ),
    );
  }
}
