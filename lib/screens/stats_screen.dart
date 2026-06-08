import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../providers/plan_provider.dart';
import '../providers/settings_provider.dart';
import '../models/weekly_plan.dart';

class _SC {
  static const deepBlue1 = Color(0xFF1B3A4B);
  static const deepBlue2 = Color(0xFF1A237E);
  static const accentBlue = Color(0xFF1E88E5);
  static const textDark = Color(0xFF1A2332);
  static const textGray = Color(0xFF6B7A8D);
  static const textLight = Color(0xFFADB5C2);
  static const bgLight = Color(0xFFF4F6F9);
}

class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  String _periodMode = 'month';
  int _selectedYear = DateTime.now().year;
  int _selectedMonth = DateTime.now().month;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Consumer2<PlanProvider, SettingsProvider>(
      builder: (context, provider, settings, _) {
        final plans = _getFilteredPlans(provider);

        return Scaffold(
          backgroundColor: _SC.bgLight,
          body: Column(
            children: [
              _buildHeader(l10n),
              // 기간 선택 탭 + 월 네비게이터
              Container(
                color: Colors.white,
                child: Column(
                  children: [
                    _buildPeriodSelector(l10n),
                    if (_periodMode == 'month') _buildMonthNavigator(l10n),
                    const SizedBox(height: 4),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              if (plans.isNotEmpty) _buildStatsSummary(plans, l10n),
              Expanded(
                child: plans.isEmpty
                    ? _buildNoData(l10n)
                    : _buildBarChart(plans, l10n),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeader(AppLocalizations l10n) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [_SC.deepBlue1, _SC.deepBlue2],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
          child: Row(
            children: [
              const Icon(Icons.bar_chart, color: Colors.white70, size: 22),
              const SizedBox(width: 10),
              Text(
                l10n.statsTitle,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  letterSpacing: -0.3,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPeriodSelector(AppLocalizations l10n) {
    final modes = [
      ('month', l10n.statsPeriodMonth),
      ('quarter', l10n.statsPeriodQuarter),
      ('year', l10n.statsPeriodYear),
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: const Color(0xFFF0F0F0),
          borderRadius: BorderRadius.circular(30),
        ),
        child: Row(
          children: modes.map((mode) {
            final isSelected = _periodMode == mode.$1;
            return Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _periodMode = mode.$1),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    gradient: isSelected
                        ? const LinearGradient(
                            colors: [_SC.accentBlue, _SC.deepBlue2],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          )
                        : null,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: _SC.accentBlue.withValues(alpha: 0.3),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            )
                          ]
                        : null,
                  ),
                  child: Text(
                    mode.$2,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: isSelected ? Colors.white : _SC.textGray,
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildMonthNavigator(AppLocalizations l10n) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        children: [
          GestureDetector(
            onTap: () {
              setState(() {
                if (_selectedMonth == 1) {
                  _selectedYear--;
                  _selectedMonth = 12;
                } else {
                  _selectedMonth--;
                }
              });
            },
            child:
                const Icon(Icons.chevron_left, color: _SC.accentBlue, size: 24),
          ),
          Expanded(
            child: Center(
              child: Text(
                l10n.statsYearMonth(_selectedYear, _selectedMonth),
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: _SC.textDark,
                ),
              ),
            ),
          ),
          GestureDetector(
            onTap: () {
              setState(() {
                if (_selectedMonth == 12) {
                  _selectedYear++;
                  _selectedMonth = 1;
                } else {
                  _selectedMonth++;
                }
              });
            },
            child: const Icon(Icons.chevron_right,
                color: _SC.accentBlue, size: 24),
          ),
        ],
      ),
    );
  }

  List<WeeklyPlan> _getFilteredPlans(PlanProvider provider) {
    switch (_periodMode) {
      case 'month':
        return provider.getPlansByYearMonth(_selectedYear, _selectedMonth);
      case 'quarter':
        final quarterStart =
            DateTime(_selectedYear, ((_selectedMonth - 1) ~/ 3) * 3 + 1, 1);
        final quarterEnd = DateTime(
            _selectedYear, ((_selectedMonth - 1) ~/ 3) * 3 + 4, 0);
        return provider.getPlansByDateRange(quarterStart, quarterEnd);
      case 'year':
        return provider.getPlansByYear(_selectedYear);
      default:
        return provider.getPlansByYearMonth(_selectedYear, _selectedMonth);
    }
  }

  Widget _buildStatsSummary(List<WeeklyPlan> plans, AppLocalizations l10n) {
    final totalAchieved =
        plans.fold(0, (sum, p) => sum + p.achievedScore);
    final avgRate = plans.isEmpty
        ? 0.0
        : plans.fold(0.0, (sum, p) => sum + p.achievementRate) / plans.length;
    final maxScore = plans.isEmpty
        ? 0
        : plans
            .map((p) => p.achievedScore)
            .reduce((a, b) => a > b ? a : b);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [_SC.deepBlue1, _SC.deepBlue2],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: _SC.deepBlue2.withValues(alpha: 0.2),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _statItem(
            l10n.statsTotalAchieved,
            '${totalAchieved}pts',
            Icons.emoji_events_outlined,
          ),
          Container(
              width: 1,
              height: 36,
              color: Colors.white.withValues(alpha: 0.3)),
          _statItem(
            l10n.statsAvgRate,
            '${avgRate.toStringAsFixed(1)}%',
            Icons.trending_up,
          ),
          Container(
              width: 1,
              height: 36,
              color: Colors.white.withValues(alpha: 0.3)),
          _statItem(
            l10n.statsMaxScore,
            '${maxScore}pts',
            Icons.star_outline,
          ),
        ],
      ),
    );
  }

  Widget _statItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.white70, size: 18),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(fontSize: 10, color: Colors.white60),
        ),
      ],
    );
  }

  Widget _buildBarChart(List<WeeklyPlan> plans, AppLocalizations l10n) {
    final maxY = plans
            .map((p) => p.totalScore.toDouble())
            .fold(0.0, (a, b) => a > b ? a : b) *
        1.2;
    final effectiveMaxY = maxY < 10 ? 100.0 : maxY;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.statsWeeklyScore,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: _SC.textGray,
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: effectiveMaxY,
                  minY: 0,
                  barTouchData: BarTouchData(
                    enabled: true,
                    touchTooltipData: BarTouchTooltipData(
                      getTooltipColor: (_) => _SC.textDark,
                      getTooltipItem: (group, groupIndex, rod, rodIndex) {
                        final plan = plans[groupIndex];
                        return BarTooltipItem(
                          '${plan.achievedScore}pts\n${plan.achievementRate.toStringAsFixed(0)}%',
                          const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        );
                      },
                    ),
                  ),
                  titlesData: FlTitlesData(
                    show: true,
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          final index = value.toInt();
                          if (index < 0 || index >= plans.length) {
                            return const SizedBox.shrink();
                          }
                          final plan = plans[index];
                          final weekNum =
                              _getWeekNumber(plan.weekStartDate);
                          return Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              l10n.statsWeekLabel(weekNum),
                              style: const TextStyle(
                                fontSize: 10,
                                color: _SC.textGray,
                              ),
                            ),
                          );
                        },
                        reservedSize: 28,
                      ),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 36,
                        interval: effectiveMaxY / 4,
                        getTitlesWidget: (value, meta) {
                          return Text(
                            value.toInt().toString(),
                            style: const TextStyle(
                              fontSize: 10,
                              color: _SC.textLight,
                            ),
                          );
                        },
                      ),
                    ),
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                  ),
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    horizontalInterval: effectiveMaxY / 4,
                    getDrawingHorizontalLine: (value) => FlLine(
                      color: const Color(0xFFEEF2F7),
                      strokeWidth: 1,
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  barGroups: List.generate(plans.length, (index) {
                    final plan = plans[index];
                    return BarChartGroupData(
                      x: index,
                      barRods: [
                        BarChartRodData(
                          toY: plan.totalScore.toDouble(),
                          color: _SC.accentBlue.withValues(alpha: 0.15),
                          width: 20,
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(6),
                            topRight: Radius.circular(6),
                          ),
                        ),
                        BarChartRodData(
                          toY: plan.achievedScore.toDouble(),
                          gradient: const LinearGradient(
                            colors: [_SC.accentBlue, _SC.deepBlue2],
                            begin: Alignment.bottomCenter,
                            end: Alignment.topCenter,
                          ),
                          width: 20,
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(6),
                            topRight: Radius.circular(6),
                          ),
                        ),
                      ],
                    );
                  }),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _legendItem(
                    _SC.accentBlue.withValues(alpha: 0.2),
                    l10n.statsLegendTarget),
                const SizedBox(width: 16),
                _legendItem(_SC.accentBlue, l10n.statsLegendAchieved),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _legendItem(Color color, String label) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: _SC.textGray),
        ),
      ],
    );
  }

  Widget _buildNoData(AppLocalizations l10n) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: _SC.accentBlue.withValues(alpha: 0.08),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.bar_chart_outlined,
                size: 40, color: _SC.accentBlue.withValues(alpha: 0.4)),
          ),
          const SizedBox(height: 20),
          Text(
            l10n.statsNoData,
            style: const TextStyle(
                color: _SC.textGray,
                fontSize: 15,
                fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.statsNoDataSub,
            style: const TextStyle(color: _SC.textLight, fontSize: 13),
          ),
        ],
      ),
    );
  }

  int _getWeekNumber(DateTime date) {
    final dayOfYear =
        date.difference(DateTime(date.year, 1, 1)).inDays + 1;
    return ((dayOfYear - date.weekday + 10) / 7).floor();
  }
}
