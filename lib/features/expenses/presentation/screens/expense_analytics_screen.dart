import 'dart:math';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';

import '../../../../config/themes/app_colors.dart';
import '../../domain/entities/budget_entity.dart';
import '../bloc/expense_bloc.dart';
import '../bloc/expense_event.dart';
import '../bloc/expense_state.dart';

class ExpenseAnalyticsScreen extends StatefulWidget {
  const ExpenseAnalyticsScreen({super.key});

  @override
  State<ExpenseAnalyticsScreen> createState() => _ExpenseAnalyticsScreenState();
}

class _ExpenseAnalyticsScreenState extends State<ExpenseAnalyticsScreen> {
  int _selectedTab = 1; // 0=weekly, 1=monthly, 2=yearly
  final _tabs = ['Weekly', 'Monthly', 'Yearly'];
  DateTime _focusDate = DateTime.now();

  final _currencyFormat = NumberFormat.currency(
    locale: 'en_IN',
    symbol: 'Rs ',
    decimalDigits: 0,
  );

  @override
  void initState() {
    super.initState();
    _loadAnalytics();
  }

  void _loadAnalytics() {
    final range = _getRange();
    context.read<ExpenseBloc>().add(
      LoadAnalytics(
        start: range.$1,
        end: range.$2,
        month: _focusDate.month,
        year: _focusDate.year,
      ),
    );
  }

  (DateTime, DateTime) _getRange() {
    switch (_selectedTab) {
      case 0: // weekly
        final weekday = _focusDate.weekday;
        final start = _focusDate.subtract(Duration(days: weekday - 1));
        return (
          DateTime(start.year, start.month, start.day),
          DateTime(start.year, start.month, start.day + 7),
        );
      case 2: // yearly
        return (
          DateTime(_focusDate.year, 1, 1),
          DateTime(_focusDate.year, 12, 31),
        );
      default: // monthly
        return (
          DateTime(_focusDate.year, _focusDate.month, 1),
          DateTime(_focusDate.year, _focusDate.month + 1, 0),
        );
    }
  }

  void _navigate(int delta) {
    setState(() {
      switch (_selectedTab) {
        case 0:
          _focusDate = _focusDate.add(Duration(days: delta * 7));
          break;
        case 2:
          _focusDate = DateTime(_focusDate.year + delta, _focusDate.month);
          break;
        default:
          _focusDate = DateTime(_focusDate.year, _focusDate.month + delta);
      }
    });
    _loadAnalytics();
  }

  String _periodLabel() {
    switch (_selectedTab) {
      case 0:
        final range = _getRange();
        return '${DateFormat('dd MMM').format(range.$1)} – ${DateFormat('dd MMM').format(range.$2)}';
      case 2:
        return _focusDate.year.toString();
      default:
        return DateFormat('MMMM yyyy').format(_focusDate);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isDark
                ? [const Color(0xFF0F0B1A), const Color(0xFF151028)]
                : [const Color(0xFFF6F4FF), const Color(0xFFFFF6EC)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: BlocBuilder<ExpenseBloc, ExpenseState>(
            builder: (context, state) {
              return CustomScrollView(
                slivers: [
                  // ── Header
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
                      child: Row(
                        children: [
                          IconButton(
                            onPressed: () => context.pop(),
                            icon: Icon(
                              Icons.arrow_back_ios_rounded,
                              size: 20,
                              color: isDark
                                  ? AppColors.darkTextPrimary
                                  : AppColors.lightTextPrimary,
                            ),
                          ),
                          Text(
                            'Analytics',
                            style: GoogleFonts.poppins(
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                              color: isDark
                                  ? AppColors.darkTextPrimary
                                  : AppColors.lightTextPrimary,
                            ),
                          ),
                        ],
                      ).animate().fadeIn(duration: 300.ms),
                    ),
                  ),

                  // ── Tab Pills
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppColors.darkSurfaceVariant.withValues(
                                  alpha: 0.6,
                                )
                              : AppColors.grey200.withValues(alpha: 0.7),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          children: List.generate(3, (i) {
                            final sel = _selectedTab == i;
                            return Expanded(
                              child: GestureDetector(
                                onTap: () {
                                  setState(() => _selectedTab = i);
                                  _loadAnalytics();
                                },
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 250),
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 10,
                                  ),
                                  decoration: BoxDecoration(
                                    color: sel
                                        ? AppColors.expenseColor
                                        : Colors.transparent,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    _tabs[i],
                                    textAlign: TextAlign.center,
                                    style: GoogleFonts.poppins(
                                      fontSize: 13,
                                      fontWeight: sel
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                      color: sel
                                          ? Colors.white
                                          : (isDark
                                                ? AppColors.grey400
                                                : AppColors.grey600),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }),
                        ),
                      ).animate().fadeIn(duration: 300.ms, delay: 100.ms),
                    ),
                  ),

                  // ── Period Navigator
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          IconButton(
                            onPressed: () => _navigate(-1),
                            icon: const Icon(
                              Icons.chevron_left_rounded,
                              size: 28,
                            ),
                            color: AppColors.expenseColor,
                          ),
                          Text(
                            _periodLabel(),
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: isDark
                                  ? AppColors.darkTextPrimary
                                  : AppColors.lightTextPrimary,
                            ),
                          ),
                          IconButton(
                            onPressed: () => _navigate(1),
                            icon: const Icon(
                              Icons.chevron_right_rounded,
                              size: 28,
                            ),
                            color: AppColors.expenseColor,
                          ),
                        ],
                      ).animate().fadeIn(duration: 300.ms, delay: 150.ms),
                    ),
                  ),

                  if (state is ExpenseLoading)
                    const SliverFillRemaining(
                      child: Center(
                        child: CircularProgressIndicator(
                          color: AppColors.expenseColor,
                        ),
                      ),
                    ),

                  if (state is ExpenseAnalyticsLoaded) ...[
                    // ── Total Spent
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
                        child: _buildTotalSpent(state, isDark),
                      ),
                    ),

                    // ── Donut Chart
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
                        child: _buildDonutChart(state, isDark),
                      ),
                    ),

                    // ── Category Bars
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
                        child: _buildCategoryBars(state, isDark),
                      ),
                    ),

                    // ── Daily Trend
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
                        child: _buildDailyTrend(state, isDark),
                      ),
                    ),

                    // ── Budget Status
                    if (state.budgets.isNotEmpty)
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
                          child: _buildBudgetStatus(state, isDark),
                        ),
                      ),

                    const SliverToBoxAdapter(child: SizedBox(height: 60)),
                  ],

                  if (state is ExpenseError)
                    SliverFillRemaining(
                      child: Center(
                        child: Text(
                          state.message,
                          style: GoogleFonts.poppins(color: AppColors.error),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════
  // TOTAL SPENT
  // ═══════════════════════════════════════════════════
  Widget _buildTotalSpent(ExpenseAnalyticsLoaded state, bool isDark) {
    final expense = state.balance['expense'] ?? 0;
    return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: isDark
                ? AppColors.darkCard.withValues(alpha: 0.7)
                : AppColors.lightCard,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isDark ? AppColors.darkDivider : AppColors.grey200,
              width: 0.5,
            ),
          ),
          child: Column(
            children: [
              Text(
                'Total Spent',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: AppColors.grey500,
                ),
              ),
              const SizedBox(height: 4),
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: expense),
                duration: const Duration(milliseconds: 1000),
                curve: Curves.easeOutExpo,
                builder: (context, value, _) {
                  return Text(
                    _currencyFormat.format(value),
                    style: GoogleFonts.poppins(
                      fontSize: 32,
                      fontWeight: FontWeight.w900,
                      color: AppColors.error,
                      letterSpacing: -1.5,
                    ),
                  );
                },
              ),
            ],
          ),
        )
        .animate()
        .fadeIn(duration: 400.ms, delay: 200.ms)
        .slideY(begin: 0.05, end: 0);
  }

  // ═══════════════════════════════════════════════════
  // DONUT CHART
  // ═══════════════════════════════════════════════════
  Widget _buildDonutChart(ExpenseAnalyticsLoaded state, bool isDark) {
    final cats = state.categoryBreakdown;
    if (cats.isEmpty) return const SizedBox.shrink();

    final total = cats.fold<double>(0, (s, e) => s + (e['amount'] as double));
    final colors = cats.map((c) => _parseColor(c['color'] as String?)).toList();

    return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: isDark
                ? AppColors.darkCard.withValues(alpha: 0.7)
                : AppColors.lightCard,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isDark ? AppColors.darkDivider : AppColors.grey200,
              width: 0.5,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Spending Breakdown',
                style: GoogleFonts.poppins(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: isDark
                      ? AppColors.darkTextPrimary
                      : AppColors.lightTextPrimary,
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 200,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    PieChart(
                      PieChartData(
                        sectionsSpace: 3,
                        centerSpaceRadius: 55,
                        sections: List.generate(cats.length, (i) {
                          final amt = cats[i]['amount'] as double;
                          return PieChartSectionData(
                            value: amt,
                            color: colors[i],
                            radius: 35,
                            showTitle: false,
                          );
                        }),
                      ),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Total',
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            color: AppColors.grey500,
                          ),
                        ),
                        Text(
                          _currencyFormat.format(total),
                          style: GoogleFonts.poppins(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: isDark
                                ? AppColors.darkTextPrimary
                                : AppColors.lightTextPrimary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              // Legend
              _buildLegend(cats, colors, total, isDark),
            ],
          ),
        )
        .animate()
        .fadeIn(duration: 400.ms, delay: 300.ms)
        .slideY(begin: 0.05, end: 0);
  }

  Widget _buildLegend(
    List<Map<String, dynamic>> cats,
    List<Color> colors,
    double total,
    bool isDark,
  ) {
    return Wrap(
      spacing: 12,
      runSpacing: 8,
      children: List.generate(min(cats.length, 8), (i) {
        final pct = total > 0
            ? ((cats[i]['amount'] as double) / total * 100).toStringAsFixed(0)
            : '0';
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: colors[i],
                borderRadius: BorderRadius.circular(3),
              ),
            ),
            const SizedBox(width: 6),
            Text(
              '${cats[i]['icon']} ${cats[i]['name']} $pct%',
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: isDark ? AppColors.grey400 : AppColors.grey600,
              ),
            ),
          ],
        );
      }),
    );
  }

  // ═══════════════════════════════════════════════════
  // CATEGORY BARS
  // ═══════════════════════════════════════════════════
  Widget _buildCategoryBars(ExpenseAnalyticsLoaded state, bool isDark) {
    final cats = state.categoryBreakdown;
    if (cats.isEmpty) return const SizedBox.shrink();

    final maxAmt = cats.fold<double>(
      0,
      (s, e) => max(s, (e['amount'] as double)),
    );

    return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: isDark
                ? AppColors.darkCard.withValues(alpha: 0.7)
                : AppColors.lightCard,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isDark ? AppColors.darkDivider : AppColors.grey200,
              width: 0.5,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Top Categories',
                style: GoogleFonts.poppins(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: isDark
                      ? AppColors.darkTextPrimary
                      : AppColors.lightTextPrimary,
                ),
              ),
              const SizedBox(height: 16),
              ...List.generate(min(cats.length, 6), (i) {
                final cat = cats[i];
                final amt = cat['amount'] as double;
                final pct = maxAmt > 0 ? amt / maxAmt : 0.0;
                final color = _parseColor(cat['color'] as String?);

                return Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Text(
                                cat['icon'] as String,
                                style: const TextStyle(fontSize: 18),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                cat['name'] as String,
                                style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: isDark
                                      ? AppColors.darkTextPrimary
                                      : AppColors.lightTextPrimary,
                                ),
                              ),
                            ],
                          ),
                          Text(
                            _currencyFormat.format(amt),
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: isDark
                                  ? AppColors.darkTextPrimary
                                  : AppColors.lightTextPrimary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0, end: pct),
                        duration: Duration(milliseconds: 600 + i * 100),
                        curve: Curves.easeOutCubic,
                        builder: (context, value, _) {
                          return ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: LinearProgressIndicator(
                              value: value,
                              minHeight: 8,
                              backgroundColor: color.withValues(
                                alpha: isDark ? 0.15 : 0.1,
                              ),
                              valueColor: AlwaysStoppedAnimation(color),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ).animate().fadeIn(
                  duration: 300.ms,
                  delay: Duration(milliseconds: 400 + i * 80),
                );
              }),
            ],
          ),
        )
        .animate()
        .fadeIn(duration: 400.ms, delay: 400.ms)
        .slideY(begin: 0.05, end: 0);
  }

  // ═══════════════════════════════════════════════════
  // DAILY TREND BAR CHART
  // ═══════════════════════════════════════════════════
  Widget _buildDailyTrend(ExpenseAnalyticsLoaded state, bool isDark) {
    final dailyData = state.dailyTotals;
    if (dailyData.isEmpty) return const SizedBox.shrink();

    final maxAmount = dailyData.fold<double>(
      0,
      (s, e) => max(s, (e['amount'] as double)),
    );

    return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: isDark
                ? AppColors.darkCard.withValues(alpha: 0.7)
                : AppColors.lightCard,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isDark ? AppColors.darkDivider : AppColors.grey200,
              width: 0.5,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Daily Spending',
                style: GoogleFonts.poppins(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: isDark
                      ? AppColors.darkTextPrimary
                      : AppColors.lightTextPrimary,
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 180,
                child: BarChart(
                  BarChartData(
                    alignment: BarChartAlignment.spaceAround,
                    maxY: maxAmount * 1.2,
                    barTouchData: BarTouchData(
                      enabled: true,
                      touchTooltipData: BarTouchTooltipData(
                        tooltipRoundedRadius: 10,
                        tooltipPadding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        getTooltipItem: (group, groupIdx, rod, rodIdx) {
                          final date =
                              dailyData[group.x.toInt()]['date'] as String;
                          final day = DateFormat(
                            'dd MMM',
                          ).format(DateTime.parse(date));
                          return BarTooltipItem(
                            '$day\n',
                            GoogleFonts.poppins(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: Colors.white70,
                            ),
                            children: [
                              TextSpan(
                                text: _currencyFormat.format(rod.toY),
                                style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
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
                          showTitles: true,
                          getTitlesWidget: (value, meta) {
                            final idx = value.toInt();
                            if (idx >= dailyData.length) {
                              return const SizedBox.shrink();
                            }
                            final date = DateTime.parse(
                              dailyData[idx]['date'] as String,
                            );
                            return Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Text(
                                DateFormat('dd').format(date),
                                style: GoogleFonts.poppins(
                                  fontSize: 10,
                                  color: AppColors.grey500,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    barGroups: List.generate(dailyData.length, (i) {
                      final amt = dailyData[i]['amount'] as double;
                      return BarChartGroupData(
                        x: i,
                        barRods: [
                          BarChartRodData(
                            toY: amt,
                            color: AppColors.expenseColor,
                            width: dailyData.length > 15 ? 6 : 14,
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(6),
                            ),
                            backDrawRodData: BackgroundBarChartRodData(
                              show: true,
                              toY: maxAmount * 1.2,
                              color: AppColors.expenseColor.withValues(
                                alpha: isDark ? 0.08 : 0.05,
                              ),
                            ),
                          ),
                        ],
                      );
                    }),
                  ),
                ),
              ),
            ],
          ),
        )
        .animate()
        .fadeIn(duration: 400.ms, delay: 500.ms)
        .slideY(begin: 0.05, end: 0);
  }

  // ═══════════════════════════════════════════════════
  // BUDGET STATUS
  // ═══════════════════════════════════════════════════
  Widget _buildBudgetStatus(ExpenseAnalyticsLoaded state, bool isDark) {
    return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: isDark
                ? AppColors.darkCard.withValues(alpha: 0.7)
                : AppColors.lightCard,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isDark ? AppColors.darkDivider : AppColors.grey200,
              width: 0.5,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Iconsax.wallet_3,
                    size: 18,
                    color: AppColors.expenseColor,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Budget Status',
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: isDark
                          ? AppColors.darkTextPrimary
                          : AppColors.lightTextPrimary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              ...state.budgets.map((b) => _buildBudgetRow(b, isDark)),
            ],
          ),
        )
        .animate()
        .fadeIn(duration: 400.ms, delay: 600.ms)
        .slideY(begin: 0.05, end: 0);
  }

  Widget _buildBudgetRow(BudgetEntity budget, bool isDark) {
    final progress = budget.progress.clamp(0.0, 1.0);
    Color barColor;
    if (budget.isOverBudget) {
      barColor = AppColors.error;
    } else if (budget.isWarning) {
      barColor = AppColors.warning;
    } else {
      barColor = AppColors.success;
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Text(
                    budget.categoryIcon ?? '🏷️',
                    style: const TextStyle(fontSize: 18),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    budget.categoryName ?? 'Unknown',
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: isDark
                          ? AppColors.darkTextPrimary
                          : AppColors.lightTextPrimary,
                    ),
                  ),
                ],
              ),
              Text(
                '${_currencyFormat.format(budget.spent)} / ${_currencyFormat.format(budget.amount)}',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: barColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: progress),
            duration: const Duration(milliseconds: 800),
            curve: Curves.easeOutCubic,
            builder: (context, value, _) {
              return ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: value,
                  minHeight: 8,
                  backgroundColor: barColor.withValues(
                    alpha: isDark ? 0.15 : 0.1,
                  ),
                  valueColor: AlwaysStoppedAnimation(barColor),
                ),
              );
            },
          ),
          if (budget.isOverBudget) ...[
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(
                  Icons.warning_amber_rounded,
                  size: 14,
                  color: AppColors.error,
                ),
                const SizedBox(width: 4),
                Text(
                  'Over budget!',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.error,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Color _parseColor(String? hex) {
    if (hex == null || hex.isEmpty) return AppColors.grey500;
    try {
      return Color(int.parse(hex.replaceFirst('#', '0xFF')));
    } catch (_) {
      return AppColors.grey500;
    }
  }
}
