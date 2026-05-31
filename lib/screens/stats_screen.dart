import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../providers/plan_provider.dart';
import '../providers/settings_provider.dart';
import '../models/weekly_plan.dart';

class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  // 기간 모드: 'month' | 'quarter' | 'year' | 'custom'
  String _periodMode = 'month';
  int _selectedYear = DateTime.now().year;
  int _selectedMonth = DateTime.now().month;

  @override
  Widget build(BuildContext context) {
    return Consumer2<PlanProvider, SettingsProvider>(
      builder: (context, provider, settings, _) {
        final plans = _getFilteredPlans(provider);

        return Scaffold(
          backgroundColor: settings.bgColor,
          appBar: AppBar(
            backgroundColor: settings.bgColor,
            elevation: 0,
            title: const Text(
              '통계',
              style: TextStyle(
                color: Color(0xFF333333),
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          body: Column(
            children: [
              // 기간 선택 탭
              _buildPeriodSelector(),
              const Divider(height: 1, color: Color(0xFFEEEEEE)),

              // 연/월 네비게이터 (month 모드일 때)
              if (_periodMode == 'month') _buildMonthNavigator(),

              // 전체 통계 요약
              if (plans.isNotEmpty) _buildStatsSummary(plans),

              // 막대 그래프
              Expanded(
                child: plans.isEmpty
                    ? _buildNoData()
                    : _buildBarChart(plans),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPeriodSelector() {
    final modes = [
      ('month', '월별'),
      ('quarter', '분기'),
      ('year', '연도'),
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: modes.map((mode) {
          final isSelected = _periodMode == mode.$1;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () => setState(() => _periodMode = mode.$1),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: isSelected
                      ? const Color(0xFF4A90D9)
                      : const Color(0xFFF0F0F0),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  mode.$2,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: isSelected ? Colors.white : const Color(0xFF888888),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildMonthNavigator() {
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
            child: const Icon(Icons.chevron_left,
                color: Color(0xFF4A90D9), size: 24),
          ),
          Expanded(
            child: Center(
              child: Text(
                '$_selectedYear년 $_selectedMonth월',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF333333),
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
                color: Color(0xFF4A90D9), size: 24),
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
        final quarterEnd = DateTime(_selectedYear,
            ((_selectedMonth - 1) ~/ 3) * 3 + 4, 0);
        return provider.getPlansByDateRange(quarterStart, quarterEnd);
      case 'year':
        return provider.getPlansByYear(_selectedYear);
      default:
        return provider.getPlansByYearMonth(_selectedYear, _selectedMonth);
    }
  }

  Widget _buildStatsSummary(List<WeeklyPlan> plans) {
    final totalAchieved =
        plans.fold(0, (sum, p) => sum + p.achievedScore);
    final avgRate = plans.isEmpty
        ? 0.0
        : plans.fold(0.0, (sum, p) => sum + p.achievementRate) / plans.length;
    final maxScore =
        plans.isEmpty ? 0 : plans.map((p) => p.achievedScore).reduce((a, b) => a > b ? a : b);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F7FF),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _statItem('총 달성점수', '$totalAchieved점', const Color(0xFF4A90D9)),
          _divider(),
          _statItem('평균 달성률', '${avgRate.toStringAsFixed(1)}%',
              const Color(0xFF4A90D9)),
          _divider(),
          _statItem('최고 점수', '$maxScore점', const Color(0xFFE85D5D)),
        ],
      ),
    );
  }

  Widget _statItem(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: Color(0xFF888888)),
        ),
      ],
    );
  }

  Widget _divider() {
    return Container(width: 1, height: 30, color: const Color(0xFFDDDDDD));
  }

  Widget _buildBarChart(List<WeeklyPlan> plans) {
    final maxY = plans
            .map((p) => p.totalScore.toDouble())
            .fold(0.0, (a, b) => a > b ? a : b) *
        1.2;
    final effectiveMaxY = maxY < 10 ? 100.0 : maxY;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '주간 달성 점수',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Color(0xFF888888),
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
                    getTooltipColor: (_) => const Color(0xFF333333),
                    getTooltipItem: (group, groupIndex, rod, rodIndex) {
                      final plan = plans[groupIndex];
                      return BarTooltipItem(
                        '${plan.achievedScore}점\n${(plan.achievementRate).toStringAsFixed(0)}%',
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
                        final weekNum = _getWeekNumber(plan.weekStartDate);
                        return Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            '${weekNum}주',
                            style: const TextStyle(
                              fontSize: 10,
                              color: Color(0xFF888888),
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
                            color: Color(0xFFAAAAAA),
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
                    color: const Color(0xFFEEEEEE),
                    strokeWidth: 1,
                  ),
                ),
                borderData: FlBorderData(show: false),
                barGroups: List.generate(plans.length, (index) {
                  final plan = plans[index];
                  return BarChartGroupData(
                    x: index,
                    barRods: [
                      // 목표 점수 (연한 파랑)
                      BarChartRodData(
                        toY: plan.totalScore.toDouble(),
                        color: const Color(0xFFCCE4FF),
                        width: 20,
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(4),
                          topRight: Radius.circular(4),
                        ),
                      ),
                      // 달성 점수 (진한 파랑)
                      BarChartRodData(
                        toY: plan.achievedScore.toDouble(),
                        color: const Color(0xFF4A90D9),
                        width: 20,
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(4),
                          topRight: Radius.circular(4),
                        ),
                      ),
                    ],
                  );
                }),
              ),
            ),
          ),
          // 범례
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _legendItem(const Color(0xFFCCE4FF), '목표 점수'),
              const SizedBox(width: 16),
              _legendItem(const Color(0xFF4A90D9), '달성 점수'),
            ],
          ),
        ],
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
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: Color(0xFF888888)),
        ),
      ],
    );
  }

  Widget _buildNoData() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.bar_chart_outlined,
              size: 64, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          Text(
            '데이터가 없습니다',
            style: TextStyle(color: Colors.grey.shade400, fontSize: 15),
          ),
          const SizedBox(height: 8),
          Text(
            '계획을 작성하고 체크하면 통계가 생성됩니다',
            style: TextStyle(color: Colors.grey.shade400, fontSize: 13),
          ),
        ],
      ),
    );
  }

  int _getWeekNumber(DateTime date) {
    final dayOfYear = date.difference(DateTime(date.year, 1, 1)).inDays + 1;
    return ((dayOfYear - date.weekday + 10) / 7).floor();
  }
}
