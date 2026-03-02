import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../config/themes/app_colors.dart';

/// Bar chart with rounded rods, no grid lines, clean aesthetic
class AppBarChart extends StatelessWidget {
  final List<BarChartEntry> entries;
  final double height;
  final Color? barColor;
  final bool showLabels;
  final int animationDelay;

  const AppBarChart({
    super.key,
    required this.entries,
    this.height = 200,
    this.barColor,
    this.showLabels = true,
    this.animationDelay = 0,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final color = barColor ?? AppColors.primary;
    final maxVal = entries.fold<double>(0, (p, e) => e.value > p ? e.value : p);

    return SizedBox(
          height: height,
          child: BarChart(
            BarChartData(
              maxY: maxVal * 1.2,
              alignment: BarChartAlignment.spaceAround,
              gridData: const FlGridData(show: false),
              borderData: FlBorderData(show: false),
              titlesData: FlTitlesData(
                topTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                rightTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                leftTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: showLabels,
                    reservedSize: 28,
                    getTitlesWidget: (value, meta) {
                      final index = value.toInt();
                      if (index < 0 || index >= entries.length) {
                        return const SizedBox.shrink();
                      }
                      return Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          entries[index].label,
                          style: GoogleFonts.poppins(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: isDark
                                ? AppColors.darkTextSecondary
                                : AppColors.grey500,
                            letterSpacing: 0.3,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              barGroups: entries.asMap().entries.map((entry) {
                final i = entry.key;
                final e = entry.value;
                return BarChartGroupData(
                  x: i,
                  barRods: [
                    BarChartRodData(
                      toY: e.value,
                      color: e.color ?? color,
                      width: 20,
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(8),
                        topRight: Radius.circular(8),
                      ),
                      gradient: LinearGradient(
                        colors: [
                          (e.color ?? color),
                          (e.color ?? color).withValues(alpha: 0.6),
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                      backDrawRodData: BackgroundBarChartRodData(
                        show: true,
                        toY: maxVal * 1.2,
                        color: isDark
                            ? AppColors.darkSurfaceVariant.withValues(
                                alpha: 0.3,
                              )
                            : AppColors.grey100,
                      ),
                    ),
                  ],
                );
              }).toList(),
              barTouchData: BarTouchData(
                touchTooltipData: BarTouchTooltipData(
                  tooltipRoundedRadius: 10,
                  getTooltipItem: (group, groupIndex, rod, rodIndex) {
                    return BarTooltipItem(
                      rod.toY.toStringAsFixed(0),
                      GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    );
                  },
                ),
              ),
            ),
            duration: const Duration(milliseconds: 800),
          ),
        )
        .animate()
        .fadeIn(
          duration: 500.ms,
          delay: Duration(milliseconds: animationDelay),
        )
        .slideY(begin: 0.1, end: 0, curve: Curves.easeOutCubic);
  }
}

/// Data entry for bar chart
class BarChartEntry {
  final double value;
  final String label;
  final Color? color;

  const BarChartEntry({required this.value, required this.label, this.color});
}
