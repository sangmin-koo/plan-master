import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/plan_provider.dart';
import '../providers/settings_provider.dart';
import '../models/weekly_plan.dart';
import '../utils/date_utils.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  int _selectedYear = DateTime.now().year;
  int _selectedMonth = DateTime.now().month;
  DateTime? _selectedWeekStart;

  @override
  Widget build(BuildContext context) {
    return Consumer2<PlanProvider, SettingsProvider>(
      builder: (context, provider, settings, _) {
        final weeksInMonth =
            AppDateUtils.getWeeksInMonth(_selectedYear, _selectedMonth);
        final selectedPlan = _selectedWeekStart != null
            ? provider.getWeeklyPlan(
                AppDateUtils.getWeekKey(_selectedWeekStart!))
            : null;

        return Scaffold(
          backgroundColor: settings.bgColor,
          appBar: AppBar(
            backgroundColor: settings.bgColor,
            elevation: 0,
            title: const Text(
              '내역',
              style: TextStyle(
                color: Color(0xFF333333),
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          body: Column(
            children: [
              // 연/월 선택
              _buildYearMonthSelector(),
              const Divider(height: 1, color: Color(0xFFEEEEEE)),

              // 주차 목록
              _buildWeekList(provider, weeksInMonth),
              const Divider(height: 1, color: Color(0xFFEEEEEE)),

              // 선택된 주의 상세 내역
              Expanded(
                child: selectedPlan != null
                    ? _buildPlanDetail(selectedPlan)
                    : _buildNoSelection(),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildYearMonthSelector() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          // 연도 선택
          _arrowButton(Icons.chevron_left, () {
            setState(() {
              if (_selectedMonth == 1) {
                _selectedYear--;
                _selectedMonth = 12;
              } else {
                _selectedMonth--;
              }
              _selectedWeekStart = null;
            });
          }),
          Expanded(
            child: Center(
              child: Text(
                '$_selectedYear년 $_selectedMonth월',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF333333),
                ),
              ),
            ),
          ),
          _arrowButton(Icons.chevron_right, () {
            setState(() {
              if (_selectedMonth == 12) {
                _selectedYear++;
                _selectedMonth = 1;
              } else {
                _selectedMonth++;
              }
              _selectedWeekStart = null;
            });
          }),
        ],
      ),
    );
  }

  Widget _arrowButton(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(6),
        child: Icon(icon, color: const Color(0xFF4A90D9), size: 24),
      ),
    );
  }

  Widget _buildWeekList(PlanProvider provider, List<DateTime> weeks) {
    if (weeks.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Text('해당 월에 주차가 없습니다',
            style: TextStyle(color: Color(0xFFAAAAAA))),
      );
    }

    return SizedBox(
      height: 60,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        itemCount: weeks.length,
        itemBuilder: (context, index) {
          final weekStart = weeks[index];
          final weekKey = AppDateUtils.getWeekKey(weekStart);
          final hasPlan = provider.getWeeklyPlan(weekKey) != null;
          final isSelected = _selectedWeekStart != null &&
              AppDateUtils.getWeekKey(_selectedWeekStart!) == weekKey;
          final weekNum = _getWeekNumber(weekStart);

          return GestureDetector(
            onTap: () => setState(() => _selectedWeekStart = weekStart),
            child: Container(
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: isSelected
                    ? const Color(0xFF4A90D9)
                    : hasPlan
                        ? const Color(0xFFE8F4FF)
                        : const Color(0xFFF5F5F5),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isSelected
                      ? const Color(0xFF4A90D9)
                      : hasPlan
                          ? const Color(0xFF4A90D9).withValues(alpha: 0.3)
                          : const Color(0xFFEEEEEE),
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '$weekNum주차',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: isSelected
                          ? Colors.white
                          : const Color(0xFF333333),
                    ),
                  ),
                  if (hasPlan)
                    Container(
                      width: 4,
                      height: 4,
                      margin: const EdgeInsets.only(top: 2),
                      decoration: BoxDecoration(
                        color: isSelected ? Colors.white : const Color(0xFF4A90D9),
                        shape: BoxShape.circle,
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildNoSelection() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.touch_app_outlined, size: 48, color: Colors.grey.shade300),
          const SizedBox(height: 12),
          Text(
            '주차를 선택하면 내역을 볼 수 있어요',
            style: TextStyle(color: Colors.grey.shade400, fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildPlanDetail(WeeklyPlan plan) {
    final achieved = plan.achievedScore;
    final total = plan.totalScore;
    final rate = plan.achievementRate;
    final weekLabel = AppDateUtils.getShortWeekLabel(plan.weekStartDate);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 점수 요약
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFF0F7FF),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        weekLabel,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF888888),
                        ),
                      ),
                      const SizedBox(height: 4),
                      RichText(
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text: '$achieved',
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF4A90D9),
                              ),
                            ),
                            TextSpan(
                              text: ' / $total점',
                              style: const TextStyle(
                                fontSize: 14,
                                color: Color(0xFF888888),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                // 달성률 원형 표시
                Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 56,
                      height: 56,
                      child: CircularProgressIndicator(
                        value: rate / 100,
                        strokeWidth: 5,
                        backgroundColor: const Color(0xFFDDDDDD),
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          Color(0xFF4A90D9),
                        ),
                      ),
                    ),
                    Text(
                      '${rate.toStringAsFixed(0)}%',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF4A90D9),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // 계획 항목 목록
          ...plan.items.map((item) => Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFEEEEEE)),
                ),
                child: Row(
                  children: [
                    // 우선순위 뱃지
                    Container(
                      width: 24,
                      height: 24,
                      decoration: const BoxDecoration(
                        color: Color(0xFF4A90D9),
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        '${item.priority}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        item.title,
                        style: TextStyle(
                          fontSize: 13,
                          color: item.isCompleted == false
                              ? const Color(0xFFAAAAAA)
                              : const Color(0xFF333333),
                          decoration: item.isCompleted == false
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                    ),
                    // 점수 칩
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE8F4FF),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '${item.score}점',
                        style: const TextStyle(
                          fontSize: 11,
                          color: Color(0xFF4A90D9),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    // 상태 표시
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: item.isCompleted == true
                            ? const Color(0xFFE8F4FF)
                            : item.isCompleted == false
                                ? const Color(0xFFFFEEEE)
                                : const Color(0xFFF5F5F5),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        item.isCompleted == true
                            ? 'O'
                            : item.isCompleted == false
                                ? 'X'
                                : '-',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: item.isCompleted == true
                              ? const Color(0xFF4A90D9)
                              : item.isCompleted == false
                                  ? const Color(0xFFE85D5D)
                                  : const Color(0xFFAAAAAA),
                        ),
                      ),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }

  int _getWeekNumber(DateTime date) {
    final dayOfYear = date.difference(DateTime(date.year, 1, 1)).inDays + 1;
    return ((dayOfYear - date.weekday + 10) / 7).floor();
  }
}
