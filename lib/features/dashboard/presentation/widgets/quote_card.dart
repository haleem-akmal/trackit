import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../config/themes/app_colors.dart';

/// Minimal elegant quote card with random motivational quote
class QuoteCard extends StatelessWidget {
  const QuoteCard({super.key});

  static const _quotes = [
    '"The secret of getting ahead is getting started." — Mark Twain',
    '"Small daily improvements over time lead to stunning results." — Robin Sharma',
    '"It does not matter how slowly you go as long as you do not stop." — Confucius',
    '"What gets measured gets managed." — Peter Drucker',
    '"Success is the sum of small efforts repeated day in and day out." — Robert Collier',
    '"You don\'t have to be extreme, just consistent." — Unknown',
    '"Discipline is the bridge between goals and accomplishment." — Jim Rohn',
    '"Track your progress and celebrate small wins." — Unknown',
    '"The only bad workout is the one that didn\'t happen." — Unknown',
    '"A year from now you\'ll wish you had started today." — Karen Lamb',
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final today = DateTime.now().day;
    final quote = _quotes[today % _quotes.length];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark
            ? Colors.white.withValues(alpha: 0.03)
            : AppColors.primary.withValues(alpha: 0.03),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.04)
              : AppColors.primary.withValues(alpha: 0.06),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('💡', style: GoogleFonts.poppins(fontSize: 18)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              quote,
              style: GoogleFonts.poppins(
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
                fontStyle: FontStyle.italic,
                height: 1.5,
                color: isDark
                    ? AppColors.darkTextSecondary
                    : AppColors.lightTextSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
