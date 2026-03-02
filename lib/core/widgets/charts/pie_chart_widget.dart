import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../config/themes/app_colors.dart';

/// Elegant donut chart with spacing and center label
class AppPieChart extends StatelessWidget {
  final List<PieChartEntry> entries;
  final String? centerLabel;
  final String? centerValue;
  final double size;
  final int animationDelay;

  const AppPieChart({
    super.key,
    required this.entries,
    this.centerLabel,
    this.centerValue,
    this.size = 200,
    this.animationDelay = 0,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SizedBox(
          width: size,
          height: size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              PieChart(
                PieChartData(
                  sectionsSpace: 3,
                  centerSpaceRadius: size * 0.3,
                  startDegreeOffset: -90,
                  sections: entries
                      .map(
                        (e) => PieChartSectionData(
                          value: e.value,
                          color: e.color,
                          radius: size * 0.18,
                          showTitle: false,
                          borderSide: BorderSide(
                            color: isDark
                                ? Colors.black.withValues(alpha: 0.3)
                                : Colors.white.withValues(alpha: 0.8),
                            width: 1.5,
                          ),
                        ),
                      )
                      .toList(),
                  pieTouchData: PieTouchData(enabled: false),
                ),
              ),
              if (centerLabel != null || centerValue != null)
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (centerValue != null)
                      Text(
                        centerValue!,
                        style: GoogleFonts.poppins(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.5,
                          color: isDark
                              ? AppColors.darkTextPrimary
                              : AppColors.lightTextPrimary,
                        ),
                      ),
                    if (centerLabel != null)
                      Text(
                        centerLabel!,
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: isDark
                              ? AppColors.darkTextSecondary
                              : AppColors.lightTextSecondary,
                        ),
                      ),
                  ],
                ),
            ],
          ),
        )
        .animate()
        .fadeIn(
          duration: 600.ms,
          delay: Duration(milliseconds: animationDelay),
        )
        .scale(
          begin: const Offset(0.85, 0.85),
          end: const Offset(1, 1),
          curve: Curves.easeOutBack,
        );
  }
}

/// Data entry for the pie chart
class PieChartEntry {
  final double value;
  final Color color;
  final String label;

  const PieChartEntry({
    required this.value,
    required this.color,
    required this.label,
  });
}
