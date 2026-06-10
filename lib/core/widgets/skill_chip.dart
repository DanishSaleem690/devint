import 'package:devinterview_ai/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

class SkillChip extends StatelessWidget {
  const SkillChip({
    super.key,
    required this.label,
    this.isMissing = false,
    this.isRecommended = false,
  });

  final String label;
  final bool isMissing;
  final bool isRecommended;

  @override
  Widget build(BuildContext context) {
    Color background;
    Color foreground;

    if (isMissing) {
      background = AppColors.error.withValues(alpha: 0.15);
      foreground = AppColors.error;
    } else if (isRecommended) {
      background = AppColors.warning.withValues(alpha: 0.15);
      foreground = AppColors.warning;
    } else {
      background = AppColors.primaryBlue.withValues(alpha: 0.12);
      foreground = AppColors.primaryBlue;
    }

    return Chip(
      label: Text(label),
      backgroundColor: background,
      labelStyle: TextStyle(color: foreground, fontWeight: FontWeight.w500),
      side: BorderSide.none,
      padding: const EdgeInsets.symmetric(horizontal: 4),
    );
  }
}
