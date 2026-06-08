import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import '../providers/plan_provider.dart';
import '../providers/settings_provider.dart';
import '../models/weekly_plan.dart';
import '../models/plan_item.dart';
import '../utils/date_utils.dart';

// 프리미엄 색상 (공유)
class _HC {
  static const deepBlue1 = Color(0xFF1B3A4B);
  static const deepBlue2 = Color(0xFF1A237E);
  static const accentBlue = Color(0xFF1E88E5);
  static const accentOrange = Color(0xFFFF9500);
  static const accentRed = Color(0xFFE85D5D);
  static const textDark = Color(0xFF1A2332);
  static const textGray = Color(0xFF6B7A8D);
  static const textLight = Color(0xFFADB5C2);
  static const bgLight = Color(0xFFF4F6F9);
}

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
    final l10n = AppLocalizations.of(context)!;
    return Consumer2<PlanProvider, SettingsProvider>(
      builder: (context, provider, settings, _) {
        final wsd = settings.weekStartDay;
        final weeksInMonth = AppDateUtils.getWeeksInMonth(
            _selectedYear, _selectedMonth,
            weekStartDay: wsd);

        final selectedPlan = _selectedWeekStart != null
            ? provider.getWeeklyPlan(AppDateUtils.getWeekKey(
                _selectedWeekStart!,
                weekStartDay: wsd))
            : null;

        return Scaffold(
          backgroundColor: _HC.bgLight,
          body: Column(
            children: [
              // 프리미엄 그라디언트 헤더
              _buildHeader(l10n),
              // 연/월 선택 + 주차 목록
              Container(
                color: Colors.white,
                child: Column(
                  children: [
                    _buildYearMonthSelector(l10n),
                    _buildWeekList(provider, weeksInMonth, wsd, l10n),
                    const SizedBox(height: 4),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: selectedPlan != null
                    ? _buildPlanDetail(selectedPlan, l10n)
                    : _buildNoSelection(l10n),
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
          colors: [_HC.deepBlue1, _HC.deepBlue2],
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
              const Icon(Icons.calendar_month, color: Colors.white70, size: 22),
              const SizedBox(width: 10),
              Text(
                l10n.historyTitle,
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

  Widget _buildYearMonthSelector(AppLocalizations l10n) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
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
                l10n.statsYearMonth(_selectedYear, _selectedMonth),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: _HC.textDark,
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
        child: Icon(icon, color: _HC.accentBlue, size: 24),
      ),
    );
  }

  Widget _buildWeekList(PlanProvider provider, List<DateTime> weeks, int wsd,
      AppLocalizations l10n) {
    // items가 빈 주차는 필터링
    final filteredWeeks = weeks.where((weekStart) {
      final weekKey = AppDateUtils.getWeekKey(weekStart, weekStartDay: wsd);
      final plan = provider.getWeeklyPlan(weekKey);
      return plan == null || plan.items.isNotEmpty;
    }).toList();

    if (filteredWeeks.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Text(l10n.noWeeksInMonth,
            style: const TextStyle(color: _HC.textLight)),
      );
    }

    return SizedBox(
      height: 58,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        itemCount: filteredWeeks.length,
        itemBuilder: (context, index) {
          final weekStart = filteredWeeks[index];
          final weekKey =
              AppDateUtils.getWeekKey(weekStart, weekStartDay: wsd);
          final hasPlan = provider.getWeeklyPlan(weekKey) != null;
          final isSelected = _selectedWeekStart != null &&
              AppDateUtils.getWeekKey(_selectedWeekStart!,
                      weekStartDay: wsd) ==
                  weekKey;
          final weekNum = AppDateUtils.getWeekNumberOfMonth(weekStart);

          return GestureDetector(
            onTap: () =>
                setState(() => _selectedWeekStart = weekStart),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(
                  horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                gradient: isSelected
                    ? const LinearGradient(
                        colors: [_HC.accentBlue, _HC.deepBlue2],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      )
                    : null,
                color: isSelected
                    ? null
                    : hasPlan
                        ? _HC.accentBlue.withValues(alpha: 0.08)
                        : const Color(0xFFF0F0F0),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isSelected
                      ? Colors.transparent
                      : hasPlan
                          ? _HC.accentBlue.withValues(alpha: 0.3)
                          : const Color(0xFFEEEEEE),
                ),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: _HC.accentBlue.withValues(alpha: 0.3),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        )
                      ]
                    : null,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    l10n.weekChipLabel(weekNum),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: isSelected ? Colors.white : _HC.textDark,
                    ),
                  ),
                  if (hasPlan)
                    Container(
                      width: 4,
                      height: 4,
                      margin: const EdgeInsets.only(top: 2),
                      decoration: BoxDecoration(
                        color: isSelected ? Colors.white : _HC.accentBlue,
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

  Widget _buildNoSelection(AppLocalizations l10n) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: _HC.accentBlue.withValues(alpha: 0.08),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.touch_app_outlined,
                size: 36, color: _HC.accentBlue.withValues(alpha: 0.4)),
          ),
          const SizedBox(height: 16),
          Text(
            l10n.selectWeekHint,
            style: const TextStyle(color: _HC.textGray, fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildPlanDetail(WeeklyPlan plan, AppLocalizations l10n) {
    final achieved = plan.achievedScore;
    final total = plan.totalScore;
    final rate = plan.achievementRate;
    final weekLabel = AppDateUtils.getShortWeekLabel(plan.weekStartDate);
    final inputCount =
        plan.items.where((i) => i.achievedScore != null).length;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 요약 카드 (그라디언트 배경)
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [_HC.deepBlue1, _HC.deepBlue2],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: _HC.deepBlue2.withValues(alpha: 0.25),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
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
                          color: Colors.white70,
                        ),
                      ),
                      const SizedBox(height: 6),
                      RichText(
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text: '$achieved',
                              style: const TextStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            TextSpan(
                              text: ' / ${total}pts',
                              style: const TextStyle(
                                fontSize: 14,
                                color: Colors.white70,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (inputCount < plan.items.length) ...[
                        const SizedBox(height: 2),
                        Text(
                          l10n.inputCountLabel(
                              inputCount, plan.items.length),
                          style: const TextStyle(
                              fontSize: 11, color: Colors.white54),
                        ),
                      ],
                      const SizedBox(height: 10),
                      // 그라디언트 진행바
                      Stack(
                        children: [
                          Container(
                            height: 6,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                          FractionallySizedBox(
                            widthFactor: (rate / 100).clamp(0.0, 1.0),
                            child: Container(
                              height: 6,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(3),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                // 원형 진행률
                Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 60,
                      height: 60,
                      child: CircularProgressIndicator(
                        value: rate / 100,
                        strokeWidth: 5,
                        backgroundColor: Colors.white.withValues(alpha: 0.25),
                        valueColor: const AlwaysStoppedAnimation<Color>(
                            Colors.white),
                      ),
                    ),
                    Text(
                      '${rate.toStringAsFixed(0)}%',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          ...plan.items.map((item) => _buildHistoryItem(item, l10n)),
        ],
      ),
    );
  }

  Widget _buildHistoryItem(PlanItem item, AppLocalizations l10n) {
    final hasScore = item.achievedScore != null;
    final isFullScore = hasScore && item.achievedScore! >= item.score;
    final isPartial = hasScore &&
        item.achievedScore! > 0 &&
        item.achievedScore! < item.score;
    final isZero = hasScore && item.achievedScore! == 0;

    // 왼쪽 컬러 바 색상 (점수 입력 전=파랑, 입력 후=결과에 따라)
    List<Color> badgeColors;
    if (!hasScore) {
      badgeColors = [const Color(0xFF1E88E5), const Color(0xFF1565C0)];
    } else if (isFullScore) {
      badgeColors = [const Color(0xFF1E88E5), const Color(0xFF1565C0)];
    } else if (isZero) {
      badgeColors = [const Color(0xFFE85D5D), const Color(0xFFC62828)];
    } else {
      badgeColors = [const Color(0xFFFF9500), const Color(0xFFE65100)];
    }

    Color cardBg = Colors.white;
    if (isFullScore) cardBg = const Color(0xFFF0F7FF);
    if (isPartial) cardBg = const Color(0xFFFFF8EE);
    if (isZero) cardBg = const Color(0xFFFFF0F0);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: IntrinsicHeight(
        child: Row(
          children: [
            // 왼쪽 컬러 바
            Container(
              width: 4,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: badgeColors,
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: 12, vertical: 10),
                child: Row(
                  children: [
                    // 그라디언트 원형 뱃지
                    Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: badgeColors,
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        '${item.priority}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.title,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: isZero
                                  ? _HC.textLight
                                  : _HC.textDark,
                              decoration:
                                  isZero ? TextDecoration.lineThrough : null,
                            ),
                          ),
                          if (hasScore) ...[
                            const SizedBox(height: 2),
                            Text(
                              isFullScore
                                  ? l10n.historyScoreAchieved(
                                      item.achievedScore!, item.score)
                                  : isZero
                                      ? l10n.historyScoreNotAchieved(item.score)
                                      : l10n.historyScorePartial(
                                          item.achievedScore!, item.score),
                              style: TextStyle(
                                fontSize: 11,
                                color: isFullScore
                                    ? _HC.accentBlue
                                    : isZero
                                        ? _HC.accentRed
                                        : _HC.accentOrange,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),

                    // 목표 점수 배지
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: badgeColors.first.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        l10n.scoreTargetLabel(item.score),
                        style: TextStyle(
                          fontSize: 11,
                          color: badgeColors.first,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),

                    // 달성 점수
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: hasScore
                            ? (isFullScore
                                ? _HC.accentBlue
                                : isZero
                                    ? _HC.accentRed
                                    : _HC.accentOrange)
                            : const Color(0xFFEEF2F7),
                        borderRadius: BorderRadius.circular(17),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        hasScore ? '${item.achievedScore}' : '-',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: hasScore ? Colors.white : _HC.textLight,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
