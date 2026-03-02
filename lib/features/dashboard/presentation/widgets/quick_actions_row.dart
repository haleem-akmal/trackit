import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';

import '../../../../config/themes/app_colors.dart';

/// Row of 3 elevated pill-shaped quick action buttons
class QuickActionsRow extends StatelessWidget {
  final VoidCallback? onAddEntry;
  final VoidCallback? onAddWater;
  final VoidCallback? onCheckHabit;

  const QuickActionsRow({
    super.key,
    this.onAddEntry,
    this.onAddWater,
    this.onCheckHabit,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _ActionPill(emoji: '➕', label: 'Add Entry', onTap: onAddEntry),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _ActionPill(
            icon: Iconsax.drop,
            label: '+250ml',
            iconColor: const Color(0xFF74B9FF),
            onTap: onAddWater,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _ActionPill(
            icon: Iconsax.tick_circle,
            label: 'Check',
            iconColor: AppColors.success,
            onTap: onCheckHabit,
          ),
        ),
      ],
    );
  }
}

class _ActionPill extends StatelessWidget {
  final String? emoji;
  final IconData? icon;
  final String label;
  final Color? iconColor;
  final VoidCallback? onTap;

  const _ActionPill({
    this.emoji,
    this.icon,
    required this.label,
    this.iconColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isDark
              ? Colors.white.withValues(alpha: 0.06)
              : Colors.white.withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isDark
                ? Colors.white.withValues(alpha: 0.06)
                : Colors.black.withValues(alpha: 0.04),
          ),
          boxShadow: [
            BoxShadow(
              color: isDark
                  ? Colors.black.withValues(alpha: 0.15)
                  : Colors.black.withValues(alpha: 0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (emoji != null)
              Text(emoji!, style: const TextStyle(fontSize: 14))
            else if (icon != null)
              Icon(icon, size: 16, color: iconColor),
            const SizedBox(width: 6),
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: isDark
                    ? AppColors.darkTextPrimary
                    : AppColors.lightTextPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
