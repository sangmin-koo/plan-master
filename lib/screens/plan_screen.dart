import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import '../models/plan_item.dart';
import '../models/weekly_plan.dart';
import '../providers/plan_provider.dart';
import '../providers/settings_provider.dart';
import '../utils/date_utils.dart';
import 'add_plan_screen.dart';

// 프리미엄 색상 상수
class _AppColors {
  static const deepBlue1 = Color(0xFF1B3A4B);
  static const deepBlue2 = Color(0xFF1A237E);
  static const accentBlue = Color(0xFF1E88E5);
  static const accentOrange = Color(0xFFFF9500);
  static const accentRed = Color(0xFFE85D5D);
  static const cardBarBlue = Color(0xFF1E88E5);
  static const cardBarOrange = Color(0xFFFF9500);
  static const cardBarRed = Color(0xFFE85D5D);
  static const textDark = Color(0xFF1A2332);
  static const textGray = Color(0xFF6B7A8D);
  static const textLight = Color(0xFFADB5C2);
  static const bgLight = Color(0xFFF4F6F9);
}

class PlanScreen extends StatefulWidget {
  const PlanScreen({super.key});

  @override
  State<PlanScreen> createState() => _PlanScreenState();
}

class _PlanScreenState extends State<PlanScreen> {
  late DateTime _selectedWeekStart;
  bool _weekInitialized = false;

  void _initWeek(int weekStartDay) {
    if (!_weekInitialized) {
      _selectedWeekStart =
          AppDateUtils.getCurrentWeekStart(weekStartDay: weekStartDay);
      _weekInitialized = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Consumer2<PlanProvider, SettingsProvider>(
      builder: (context, provider, settings, _) {
        if (!provider.isInitialized) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final wsd = settings.weekStartDay;
        _initWeek(wsd);

        final thisWeekStart =
            AppDateUtils.getCurrentWeekStart(weekStartDay: wsd);
        final prevWeekStart = thisWeekStart.subtract(const Duration(days: 7));
        final nextWeekStart = thisWeekStart.add(const Duration(days: 7));

        final weekKey =
            AppDateUtils.getWeekKey(_selectedWeekStart, weekStartDay: wsd);
        final plan = provider.getWeeklyPlan(weekKey);

        final isThisWeek = _selectedWeekStart.isAtSameMomentAs(thisWeekStart);
        final isPrevWeek = _selectedWeekStart.isAtSameMomentAs(prevWeekStart);
        final isNextWeek = _selectedWeekStart.isAtSameMomentAs(nextWeekStart);

        return Scaffold(
          backgroundColor: _AppColors.bgLight,
          body: Stack(
            children: [
              Column(
                children: [
                  // ── 프리미엄 그라디언트 헤더 ───────────────────
                  _buildPremiumHeader(
                    context,
                    l10n,
                    isThisWeek: isThisWeek,
                    isPrevWeek: isPrevWeek,
                    isNextWeek: isNextWeek,
                    prevWeekStart: prevWeekStart,
                    thisWeekStart: thisWeekStart,
                    nextWeekStart: nextWeekStart,
                    selectedWeekStart: _selectedWeekStart,
                    weekStartDay: wsd,
                  ),
                  Expanded(
                    child: plan == null || plan.items.isEmpty
                        ? _buildEmptyState(provider, weekKey, l10n)
                        : _buildPlanList(plan, provider, wsd, l10n),
                  ),
                  if (plan != null && plan.items.isNotEmpty)
                    _buildScoreSummary(plan, l10n),
                ],
              ),
              // ── FAB ──────────────────────────────────────
              Positioned(
                right: 16,
                bottom: 16,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [_AppColors.accentBlue, _AppColors.deepBlue2],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: _AppColors.accentBlue.withValues(alpha: 0.4),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () =>
                          _navigateToAddPlan(context, provider, weekKey, wsd),
                      child: const Padding(
                        padding: EdgeInsets.all(14),
                        child: Icon(Icons.add, color: Colors.white, size: 28),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ── 프리미엄 헤더 ─────────────────────────────────────
  Widget _buildPremiumHeader(
    BuildContext context,
    AppLocalizations l10n, {
    required bool isThisWeek,
    required bool isPrevWeek,
    required bool isNextWeek,
    required DateTime prevWeekStart,
    required DateTime thisWeekStart,
    required DateTime nextWeekStart,
    required DateTime selectedWeekStart,
    required int weekStartDay,
  }) {
    final weekEnd = selectedWeekStart.add(const Duration(days: 6));
    final weekNum = AppDateUtils.getWeekNumberOfMonth(selectedWeekStart);
    final isPassed = AppDateUtils.isWeekPassed(selectedWeekStart);
    final isNext = selectedWeekStart.isAfter(thisWeekStart);

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [_AppColors.deepBlue1, _AppColors.deepBlue2],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // 앱 타이틀 + 날짜 범위
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.appTitle,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            letterSpacing: -0.5,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            Text(
                              l10n.weekLabel(selectedWeekStart.year,
                                  selectedWeekStart.month, weekNum),
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 7, vertical: 2),
                              decoration: BoxDecoration(
                                color: isNext
                                    ? Colors.white.withValues(alpha: 0.25)
                                    : isPassed
                                        ? Colors.white.withValues(alpha: 0.15)
                                        : const Color(0xFF43A047)
                                            .withValues(alpha: 0.85),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                isNext
                                    ? l10n.weekLabelNext
                                    : isPassed
                                        ? l10n.weekLabelPassed
                                        : l10n.weekLabelCurrent,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${_fmt(selectedWeekStart)} ~ ${_fmt(weekEnd)}',
                          style: const TextStyle(
                            color: Colors.white54,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // 캡슐형 주차 선택 버튼
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Row(
                  children: [
                    _weekCapsuleBtn(
                      label: l10n.prevWeek,
                      isSelected: isPrevWeek,
                      onTap: () => setState(
                          () => _selectedWeekStart = prevWeekStart),
                    ),
                    _weekCapsuleBtn(
                      label: l10n.thisWeek,
                      isSelected: isThisWeek,
                      onTap: () => setState(
                          () => _selectedWeekStart = thisWeekStart),
                    ),
                    _weekCapsuleBtn(
                      label: l10n.nextWeek,
                      isSelected: isNextWeek,
                      onTap: () => setState(
                          () => _selectedWeekStart = nextWeekStart),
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

  Widget _weekCapsuleBtn({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(24),
            boxShadow: isSelected
                ? [
                    const BoxShadow(
                      color: Color(0x22000000),
                      blurRadius: 6,
                      offset: Offset(0, 2),
                    )
                  ]
                : null,
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: isSelected
                  ? _AppColors.deepBlue2
                  : Colors.white.withValues(alpha: 0.8),
            ),
          ),
        ),
      ),
    );
  }

  String _fmt(DateTime d) =>
      '${d.month.toString().padLeft(2, '0')}.${d.day.toString().padLeft(2, '0')}';

  // ── 빈 상태 ─────────────────────────────────────────
  Widget _buildEmptyState(
      PlanProvider provider, String weekKey, AppLocalizations l10n) {
    final prevPlans = provider.getAllPlans();
    final hasPrev = prevPlans.isNotEmpty;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: _AppColors.accentBlue.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.assignment_outlined,
                size: 40, color: _AppColors.accentBlue.withValues(alpha: 0.5)),
          ),
          const SizedBox(height: 20),
          Text(
            l10n.emptyPlanTitle,
            style: const TextStyle(
                fontSize: 16,
                color: _AppColors.textGray,
                fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.emptyPlanSubtitle,
            style: const TextStyle(fontSize: 13, color: _AppColors.textLight),
          ),
          if (hasPrev) ...[
            const SizedBox(height: 24),
            OutlinedButton.icon(
              onPressed: () =>
                  _showCopyPlanDialog(context, provider, weekKey, l10n),
              icon: const Icon(Icons.copy_outlined, size: 16),
              label: Text(l10n.copyPrevWeekPlan),
              style: OutlinedButton.styleFrom(
                foregroundColor: _AppColors.accentBlue,
                side: BorderSide(
                    color: _AppColors.accentBlue.withValues(alpha: 0.5)),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20)),
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ── 계획 목록 ────────────────────────────────────────
  Widget _buildPlanList(WeeklyPlan plan, PlanProvider provider, int wsd,
      AppLocalizations l10n) {
    final isPassed = AppDateUtils.isWeekPassed(plan.weekStartDate);
    final thisWeekStart = AppDateUtils.getCurrentWeekStart(weekStartDay: wsd);
    final isCurrentWeek = plan.weekStartDate == thisWeekStart;
    final canInput = isPassed || isCurrentWeek;

    return ReorderableListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      itemCount: plan.items.length,
      onReorder: (oldIndex, newIndex) async {
        if (newIndex > oldIndex) newIndex--;
        final items = List<PlanItem>.from(plan.items);
        final item = items.removeAt(oldIndex);
        items.insert(newIndex, item);
        for (int i = 0; i < items.length; i++) {
          items[i].priority = i + 1;
        }
        final updatedPlan = WeeklyPlan(
          weekKey: plan.weekKey,
          weekStartDate: plan.weekStartDate,
          items: items,
        );
        await provider.saveWeeklyPlan(updatedPlan);
      },
      itemBuilder: (context, index) {
        final item = plan.items[index];
        return _buildPlanItem(
          key: ValueKey(item.id),
          item: item,
          plan: plan,
          provider: provider,
          canInput: canInput,
          index: index,
          l10n: l10n,
        );
      },
    );
  }

  // ── 카드 왼쪽 컬러 바 색상 ───────────────────────────
  Color _getBarColor(PlanItem item) {
    final hasScore = item.achievedScore != null;
    if (!hasScore) {
      // 점수 미입력 상태: 전부 파랑
      return _AppColors.cardBarBlue;
    }
    // 점수 입력 후: 결과에 따라 색상 변경
    final isFullScore = item.achievedScore! >= item.score;
    final isZero = item.achievedScore! == 0;
    if (isFullScore) return _AppColors.cardBarBlue;
    if (isZero) return _AppColors.cardBarRed;
    return _AppColors.cardBarOrange;
  }

  // ── 계획 항목 (프리미엄 카드) ─────────────────────────
  Widget _buildPlanItem({
    required Key key,
    required PlanItem item,
    required WeeklyPlan plan,
    required PlanProvider provider,
    required bool canInput,
    required int index,
    required AppLocalizations l10n,
  }) {
    final hasScore = item.achievedScore != null;
    final isFullScore = hasScore && item.achievedScore! >= item.score;
    final isPartial =
        hasScore && item.achievedScore! > 0 && item.achievedScore! < item.score;
    final isZero = hasScore && item.achievedScore! == 0;

    final barColor = _getBarColor(item);

    Color cardBg = Colors.white;
    if (isFullScore) cardBg = const Color(0xFFF0F7FF);
    if (isPartial) cardBg = const Color(0xFFFFF8EE);
    if (isZero) cardBg = const Color(0xFFFFF0F0);

    // 그라디언트 뱃지 색상 (점수 입력 전=파랑, 입력 후=결과에 따라)
    List<Color> badgeColors;
    if (!hasScore) {
      // 미입력 상태: 전부 파랑
      badgeColors = [const Color(0xFF1E88E5), const Color(0xFF1565C0)];
    } else if (isFullScore) {
      badgeColors = [const Color(0xFF1E88E5), const Color(0xFF1565C0)];
    } else if (isZero) {
      badgeColors = [const Color(0xFFE85D5D), const Color(0xFFC62828)];
    } else {
      badgeColors = [const Color(0xFFFF9500), const Color(0xFFE65100)];
    }

    return Container(
      key: key,
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, 3),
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
            // 카드 내용
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: 12, vertical: 12),
                child: Row(
                  children: [
                    // 그라디언트 원형 우선순위 뱃지
                    Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: badgeColors,
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: badgeColors.first.withValues(alpha: 0.35),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        '${item.priority}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.title,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: isZero
                                  ? _AppColors.textLight
                                  : _AppColors.textDark,
                              decoration: isZero
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                          ),
                          if (hasScore) ...[
                            const SizedBox(height: 3),
                            Text(
                              isFullScore
                                  ? l10n.scoreAchieved(
                                      item.achievedScore!, item.score)
                                  : isZero
                                      ? l10n.scoreNotAchieved(item.score)
                                      : l10n.scorePartial(
                                          item.achievedScore!, item.score),
                              style: TextStyle(
                                fontSize: 11,
                                color: isFullScore
                                    ? _AppColors.accentBlue
                                    : isZero
                                        ? _AppColors.accentRed
                                        : _AppColors.accentOrange,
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
                          horizontal: 9, vertical: 4),
                      decoration: BoxDecoration(
                        color: barColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        l10n.scoreTargetLabel(item.score),
                        style: TextStyle(
                          fontSize: 12,
                          color: barColor,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),

                    // 달성 점수 입력 버튼 (캡슐형)
                    if (canInput)
                      GestureDetector(
                        onTap: () => _showScoreInputDialog(
                            context, provider, plan.weekKey, item, l10n),
                        child: Container(
                          width: 46,
                          height: 36,
                          decoration: BoxDecoration(
                            color: hasScore
                                ? (isFullScore
                                    ? _AppColors.accentBlue
                                    : isZero
                                        ? _AppColors.accentRed
                                        : _AppColors.accentOrange)
                                : const Color(0xFFEEF2F7),
                            borderRadius: BorderRadius.circular(18),
                            boxShadow: hasScore
                                ? [
                                    BoxShadow(
                                      color: (isFullScore
                                              ? _AppColors.accentBlue
                                              : isZero
                                                  ? _AppColors.accentRed
                                                  : _AppColors.accentOrange)
                                          .withValues(alpha: 0.3),
                                      blurRadius: 6,
                                      offset: const Offset(0, 2),
                                    )
                                  ]
                                : null,
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            hasScore
                                ? '${item.achievedScore}'
                                : l10n.scoreInputBtn,
                            style: TextStyle(
                              fontSize: hasScore ? 14 : 10,
                              fontWeight: FontWeight.bold,
                              color: hasScore
                                  ? Colors.white
                                  : _AppColors.textGray,
                            ),
                          ),
                        ),
                      )
                    else
                      Tooltip(
                        message: l10n.lockTooltip,
                        child: const Icon(
                          Icons.lock_outline,
                          size: 20,
                          color: _AppColors.textLight,
                        ),
                      ),

                    PopupMenuButton<String>(
                      icon: const Icon(Icons.more_vert,
                          size: 18, color: _AppColors.textLight),
                      onSelected: (value) {
                        if (value == 'edit') {
                          _navigateToEditPlan(
                              context, provider, plan.weekKey, item);
                        } else if (value == 'delete') {
                          _confirmDelete(
                              context, provider, plan.weekKey, item.id, l10n);
                        } else if (value == 'reset') {
                          provider.updateAchievedScore(
                              plan.weekKey, item.id, null);
                        }
                      },
                      itemBuilder: (context) => [
                        PopupMenuItem(
                            value: 'edit', child: Text(l10n.menuEdit)),
                        if (item.achievedScore != null)
                          PopupMenuItem(
                              value: 'reset',
                              child: Text(l10n.menuResetScore)),
                        PopupMenuItem(
                          value: 'delete',
                          child: Text(l10n.menuDelete,
                              style: const TextStyle(color: Colors.red)),
                        ),
                      ],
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

  // ── 달성 점수 입력 다이얼로그 ─────────────────────────
  Future<void> _showScoreInputDialog(BuildContext context,
      PlanProvider provider, String weekKey, PlanItem item, AppLocalizations l10n) async {
    final controller =
        TextEditingController(text: item.achievedScore?.toString() ?? '');
    int? inputScore = item.achievedScore;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlgState) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.scoreInputTitle,
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(
                item.title,
                style: const TextStyle(
                    fontSize: 13, color: _AppColors.textGray),
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(l10n.scoreRangeLabel(item.score),
                      style: const TextStyle(
                          fontSize: 13, color: _AppColors.textGray)),
                  const SizedBox(width: 4),
                  Text(
                    l10n.scoreGoalLabel,
                    style: const TextStyle(
                        fontSize: 13, color: _AppColors.textGray),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextField(
                controller: controller,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                autofocus: true,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: _AppColors.accentBlue,
                ),
                decoration: InputDecoration(
                  hintText: '0',
                  hintStyle: const TextStyle(
                      color: Color(0xFFCCCCCC), fontSize: 28),
                  suffixText: 'pts',
                  suffixStyle: const TextStyle(
                      fontSize: 16, color: _AppColors.textGray),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide:
                        const BorderSide(color: Color(0xFFEEEEEE)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                        color: _AppColors.accentBlue, width: 2),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 14),
                ),
                onChanged: (val) {
                  final n = int.tryParse(val);
                  setDlgState(() {
                    if (n != null && n >= 0 && n <= item.score) {
                      inputScore = n;
                    } else if (n != null && n > item.score) {
                      controller.text = item.score.toString();
                      controller.selection = TextSelection.fromPosition(
                        TextPosition(offset: controller.text.length),
                      );
                      inputScore = item.score;
                    } else {
                      inputScore = null;
                    }
                  });
                },
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  _quickScoreBtn(
                    label: l10n.quickBtnZero,
                    color: _AppColors.accentRed,
                    onTap: () {
                      controller.text = '0';
                      setDlgState(() => inputScore = 0);
                    },
                  ),
                  const SizedBox(width: 8),
                  _quickScoreBtn(
                    label: l10n.quickBtnHalf((item.score / 2).round()),
                    color: _AppColors.accentOrange,
                    onTap: () {
                      final half = (item.score / 2).round();
                      controller.text = half.toString();
                      setDlgState(() => inputScore = half);
                    },
                  ),
                  const SizedBox(width: 8),
                  _quickScoreBtn(
                    label: l10n.quickBtnFull(item.score),
                    color: _AppColors.accentBlue,
                    onTap: () {
                      controller.text = item.score.toString();
                      setDlgState(() => inputScore = item.score);
                    },
                  ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(l10n.btnCancel,
                  style: const TextStyle(color: _AppColors.textGray)),
            ),
            if (item.achievedScore != null)
              TextButton(
                onPressed: () async {
                  Navigator.pop(ctx);
                  await provider.updateAchievedScore(weekKey, item.id, null);
                },
                child: Text(l10n.btnReset,
                    style: const TextStyle(color: _AppColors.textLight)),
              ),
            FilledButton(
              onPressed: inputScore != null
                  ? () async {
                      Navigator.pop(ctx);
                      await provider.updateAchievedScore(
                          weekKey, item.id, inputScore);
                    }
                  : null,
              style: FilledButton.styleFrom(
                backgroundColor: _AppColors.accentBlue,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
              child: Text(l10n.btnSave),
            ),
          ],
        ),
      ),
    );
  }

  Widget _quickScoreBtn({
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: color.withValues(alpha: 0.3)),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: color,
              height: 1.4,
            ),
          ),
        ),
      ),
    );
  }

  // ── 이전 주 계획 복사 다이얼로그 ─────────────────────
  Future<void> _showCopyPlanDialog(BuildContext context, PlanProvider provider,
      String toWeekKey, AppLocalizations l10n) async {
    final allPlans = provider.getAllPlans();
    final toWeekStart =
        provider.getWeeklyPlan(toWeekKey)?.weekStartDate ?? _selectedWeekStart;

    final prevPlans = allPlans
        .where((p) => p.weekStartDate.isBefore(toWeekStart))
        .toList();

    if (prevPlans.isEmpty) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.copyNoPrev)),
        );
      }
      return;
    }

    WeeklyPlan? selectedPlan = prevPlans.first;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlgState) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(l10n.copyDialogTitle,
              style: const TextStyle(
                  fontSize: 16, fontWeight: FontWeight.bold)),
          content: SizedBox(
            width: double.maxFinite,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.copyDialogSubtitle,
                  style: const TextStyle(
                      fontSize: 12, color: _AppColors.textGray),
                ),
                const SizedBox(height: 12),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 200),
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: prevPlans.length,
                    itemBuilder: (_, i) {
                      final p = prevPlans[i];
                      final label =
                          AppDateUtils.getWeekLabel(p.weekStartDate);
                      final isSelected = selectedPlan == p;
                      return GestureDetector(
                        onTap: () =>
                            setDlgState(() => selectedPlan = p),
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 6),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 10),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? _AppColors.accentBlue.withValues(alpha: 0.08)
                                : const Color(0xFFF5F5F5),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: isSelected
                                  ? _AppColors.accentBlue
                                  : Colors.transparent,
                            ),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      label,
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w500,
                                        color: isSelected
                                            ? _AppColors.accentBlue
                                            : _AppColors.textDark,
                                      ),
                                    ),
                                    Text(
                                      l10n.planCount(
                                          p.items.length, p.totalScore),
                                      style: const TextStyle(
                                          fontSize: 11,
                                          color: _AppColors.textGray),
                                    ),
                                  ],
                                ),
                              ),
                              if (isSelected)
                                const Icon(Icons.check_circle,
                                    color: _AppColors.accentBlue, size: 18),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(l10n.btnCancel,
                  style: const TextStyle(color: _AppColors.textGray)),
            ),
            FilledButton(
              onPressed: selectedPlan == null
                  ? null
                  : () async {
                      Navigator.pop(ctx);
                      await _executeCopy(context, provider, selectedPlan!,
                          toWeekKey, toWeekStart, l10n);
                    },
              style: FilledButton.styleFrom(
                backgroundColor: _AppColors.accentBlue,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
              child: Text(l10n.btnCopy),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _executeCopy(
    BuildContext context,
    PlanProvider provider,
    WeeklyPlan fromPlan,
    String toWeekKey,
    DateTime toWeekStart,
    AppLocalizations l10n,
  ) async {
    final existing = provider.getWeeklyPlan(toWeekKey);
    if (existing != null && existing.items.isNotEmpty) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(l10n.overwriteTitle),
          content: Text(l10n.overwriteContent),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(l10n.btnCancel),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(l10n.btnOverwrite,
                  style: const TextStyle(color: Colors.red)),
            ),
          ],
        ),
      );
      if (confirmed != true) return;
    }

    final success = await provider.copyPlanToNextWeek(
        fromPlan.weekKey, toWeekKey, toWeekStart);

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(success ? l10n.copySuccess : l10n.copyEmpty),
          backgroundColor: success ? _AppColors.accentBlue : null,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  // ── 하단 점수 요약 카드 (그라디언트 진행바) ──────────────
  Widget _buildScoreSummary(WeeklyPlan plan, AppLocalizations l10n) {
    final achieved = plan.achievedScore;
    final total = plan.totalScore;
    final rate = plan.achievementRate;
    final inputCount =
        plan.items.where((i) => i.achievedScore != null).length;
    final totalCount = plan.items.length;

    // 진행바 그라디언트 색상
    List<Color> progressColors;
    if (rate >= 80) {
      progressColors = [const Color(0xFF1E88E5), const Color(0xFF1565C0)];
    } else if (rate >= 50) {
      progressColors = [const Color(0xFFFF9500), const Color(0xFFE65100)];
    } else {
      progressColors = [const Color(0xFFE85D5D), const Color(0xFFC62828)];
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 80, 10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [
            BoxShadow(
              color: Color(0x12000000),
              blurRadius: 12,
              offset: Offset(0, -3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      inputCount > 0
                          ? l10n.scoreSummaryAchieved
                          : l10n.scoreSummaryTarget,
                      style: const TextStyle(
                          fontSize: 13, color: _AppColors.textGray),
                    ),
                    if (inputCount > 0 && inputCount < totalCount)
                      Text(
                        l10n.scoreInputCount(inputCount, totalCount),
                        style: const TextStyle(
                            fontSize: 11, color: _AppColors.textLight),
                      ),
                  ],
                ),
                RichText(
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: inputCount > 0 ? '$achieved' : '$total',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: _AppColors.accentBlue,
                        ),
                      ),
                      TextSpan(
                        text:
                            inputCount > 0 ? ' / ${total}pts' : 'pts',
                        style: const TextStyle(
                          fontSize: 13,
                          color: _AppColors.textGray,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (inputCount > 0) ...[
              const SizedBox(height: 10),
              // 그라디언트 진행바
              Stack(
                children: [
                  Container(
                    height: 7,
                    decoration: BoxDecoration(
                      color: const Color(0xFFEEF2F7),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  FractionallySizedBox(
                    widthFactor: (rate / 100).clamp(0.0, 1.0),
                    child: Container(
                      height: 7,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: progressColors,
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                        ),
                        borderRadius: BorderRadius.circular(4),
                        boxShadow: [
                          BoxShadow(
                            color: progressColors.first.withValues(alpha: 0.4),
                            blurRadius: 4,
                            offset: const Offset(0, 1),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 5),
              Text(
                l10n.achievementRate(rate.toStringAsFixed(1)),
                style: const TextStyle(
                    fontSize: 11, color: _AppColors.textLight),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // ── 네비게이션 ───────────────────────────────────────
  Future<void> _navigateToAddPlan(BuildContext context, PlanProvider provider,
      String weekKey, int wsd) async {
    if (provider.getWeeklyPlan(weekKey) == null) {
      await provider.createNewWeekPlan(_selectedWeekStart, weekStartDay: wsd);
    }
    if (!context.mounted) return;
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AddPlanScreen(
          weekKey: weekKey,
          existingItems: provider.getWeeklyPlan(weekKey)?.items ?? [],
        ),
      ),
    );
  }

  Future<void> _navigateToEditPlan(BuildContext context, PlanProvider provider,
      String weekKey, PlanItem item) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AddPlanScreen(
          weekKey: weekKey,
          existingItems: provider.getWeeklyPlan(weekKey)?.items ?? [],
          editItem: item,
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context, PlanProvider provider,
      String weekKey, String itemId, AppLocalizations l10n) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.deletePlanTitle),
        content: Text(l10n.deletePlanContent),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.btnCancel),
          ),
          TextButton(
            onPressed: () {
              provider.deletePlanItem(weekKey, itemId);
              Navigator.pop(ctx);
            },
            child: Text(l10n.menuDelete,
                style: const TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
