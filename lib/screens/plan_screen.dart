import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/plan_item.dart';
import '../models/weekly_plan.dart';
import '../providers/plan_provider.dart';
import '../providers/settings_provider.dart';
import '../utils/date_utils.dart';
import '../widgets/slide_toggle.dart';
import 'add_plan_screen.dart';

class PlanScreen extends StatefulWidget {
  const PlanScreen({super.key});

  @override
  State<PlanScreen> createState() => _PlanScreenState();
}

class _PlanScreenState extends State<PlanScreen> {
  // 현재 보여줄 주: 기본은 이번주, 일요일이면 다음주도 선택 가능
  late DateTime _selectedWeekStart;

  @override
  void initState() {
    super.initState();
    _selectedWeekStart = AppDateUtils.getCurrentWeekStart();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<PlanProvider, SettingsProvider>(
      builder: (context, provider, settings, _) {
        if (!provider.isInitialized) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final weekKey = AppDateUtils.getWeekKey(_selectedWeekStart);
        final plan = provider.getWeeklyPlan(weekKey);
        final now = DateTime.now();
        final isSunday = AppDateUtils.isSunday(now);
        final nextWeekStart = AppDateUtils.getNextWeekStart(now);

        return Scaffold(
          backgroundColor: settings.bgColor,
          appBar: AppBar(
            backgroundColor: settings.bgColor,
            elevation: 0,
            title: const Text(
              'Plan Master',
              style: TextStyle(
                color: Color(0xFF4A90D9),
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            actions: [
              // 일요일이면 다음주 계획 작성 버튼
              if (isSunday)
                TextButton(
                  onPressed: () {
                    setState(() => _selectedWeekStart = nextWeekStart);
                  },
                  child: Text(
                    '다음주',
                    style: TextStyle(
                      color: _selectedWeekStart == nextWeekStart
                          ? const Color(0xFF4A90D9)
                          : const Color(0xFFAAAAAA),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              if (isSunday)
                TextButton(
                  onPressed: () {
                    setState(
                        () => _selectedWeekStart =
                            AppDateUtils.getCurrentWeekStart());
                  },
                  child: Text(
                    '이번주',
                    style: TextStyle(
                      color: _selectedWeekStart ==
                              AppDateUtils.getCurrentWeekStart()
                          ? const Color(0xFF4A90D9)
                          : const Color(0xFFAAAAAA),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
          body: Column(
            children: [
              // 주차 헤더
              _buildWeekHeader(_selectedWeekStart),
              const Divider(height: 1, color: Color(0xFFEEEEEE)),

              // 계획 목록
              Expanded(
                child: plan == null || plan.items.isEmpty
                    ? _buildEmptyState(provider, weekKey)
                    : _buildPlanList(plan, provider),
              ),

              // 하단 점수 카드
              if (plan != null && plan.items.isNotEmpty)
                _buildScoreSummary(plan),
            ],
          ),
          floatingActionButton: FloatingActionButton(
            onPressed: () => _navigateToAddPlan(context, provider, weekKey),
            backgroundColor: const Color(0xFF4A90D9),
            elevation: 2,
            child: const Icon(Icons.add, color: Colors.white),
          ),
        );
      },
    );
  }

  Widget _buildWeekHeader(DateTime weekStart) {
    final weekEnd = weekStart.add(const Duration(days: 6));
    final weekNum = _getWeekNumber(weekStart);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      color: Colors.white,
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${weekStart.year}년 $weekNum주차',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF333333),
                ),
              ),
              Text(
                '${_fmt(weekStart)} ~ ${_fmt(weekEnd)}',
                style: const TextStyle(
                  fontSize: 13,
                  color: Color(0xFF888888),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  int _getWeekNumber(DateTime date) {
    final dayOfYear = date.difference(DateTime(date.year, 1, 1)).inDays + 1;
    return ((dayOfYear - date.weekday + 10) / 7).floor();
  }

  String _fmt(DateTime d) =>
      '${d.month.toString().padLeft(2, '0')}.${d.day.toString().padLeft(2, '0')}';

  Widget _buildEmptyState(PlanProvider provider, String weekKey) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.assignment_outlined,
              size: 64, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          Text(
            '이번 주 계획이 없습니다',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey.shade400,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '+ 버튼을 눌러 계획을 추가하세요',
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey.shade400,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlanList(WeeklyPlan plan, PlanProvider provider) {
    final isPassed = AppDateUtils.isWeekPassed(plan.weekStartDate);

    return ReorderableListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: plan.items.length,
      onReorder: (oldIndex, newIndex) async {
        if (newIndex > oldIndex) newIndex--;
        final items = List<PlanItem>.from(plan.items);
        final item = items.removeAt(oldIndex);
        items.insert(newIndex, item);
        // 우선순위 재설정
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
          isPassed: isPassed,
          index: index,
        );
      },
    );
  }

  Widget _buildPlanItem({
    required Key key,
    required PlanItem item,
    required WeeklyPlan plan,
    required PlanProvider provider,
    required bool isPassed,
    required int index,
  }) {
    return Container(
      key: key,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFEEEEEE)),
      ),
      child: Row(
        children: [
          // 우선순위 뱃지
          Container(
            width: 28,
            height: 28,
            decoration: const BoxDecoration(
              color: Color(0xFF4A90D9),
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
          const SizedBox(width: 12),

          // 계획 제목
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: item.isCompleted == false
                        ? const Color(0xFFAAAAAA)
                        : const Color(0xFF333333),
                    decoration: item.isCompleted == false
                        ? TextDecoration.lineThrough
                        : null,
                  ),
                ),
              ],
            ),
          ),

          // 점수 칩
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: const Color(0xFFE8F4FF),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '${item.score}점',
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFF4A90D9),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 10),

          // 슬라이드 토글 (지난 주이거나 현재 주)
          if (isPassed)
            SlideToggle(
              value: item.isCompleted,
              onChanged: (val) async {
                await provider.updateCheckStatus(plan.weekKey, item.id, val);
                // 잠금화면 알림용 점수 저장
                final updatedPlan = provider.getWeeklyPlan(plan.weekKey);
                if (updatedPlan != null) {
                  final prefs = await SharedPreferences.getInstance();
                  await prefs.setInt(
                      'achieved_score', updatedPlan.achievedScore);
                  await prefs.setInt('total_score', updatedPlan.totalScore);
                  await prefs.setString(
                      'week_label',
                      AppDateUtils.getShortWeekLabel(
                          updatedPlan.weekStartDate));
                }
              },
            )
          else
            // 아직 진행 중인 주는 잠금 아이콘
            Tooltip(
              message: '주간이 끝난 후 체크 가능',
              child: Icon(
                Icons.lock_outline,
                size: 20,
                color: Colors.grey.shade400,
              ),
            ),

          // 편집 메뉴
          PopupMenuButton<String>(
            icon: Icon(Icons.more_vert,
                size: 18, color: Colors.grey.shade400),
            onSelected: (value) {
              if (value == 'edit') {
                _navigateToEditPlan(context, provider, plan.weekKey, item);
              } else if (value == 'delete') {
                _confirmDelete(context, provider, plan.weekKey, item.id);
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'edit', child: Text('수정')),
              const PopupMenuItem(
                value: 'delete',
                child: Text('삭제', style: TextStyle(color: Colors.red)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildScoreSummary(WeeklyPlan plan) {
    final achieved = plan.achievedScore;
    final total = plan.totalScore;
    final rate = plan.achievementRate;
    final isPassed = AppDateUtils.isWeekPassed(plan.weekStartDate);

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFEEEEEE)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F000000),
            blurRadius: 8,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                isPassed ? '이번주 달성 점수' : '이번주 계획 점수',
                style: const TextStyle(
                  fontSize: 13,
                  color: Color(0xFF888888),
                ),
              ),
              RichText(
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: isPassed ? '$achieved' : '$total',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF4A90D9),
                      ),
                    ),
                    TextSpan(
                      text: isPassed ? ' / $total점' : '점',
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF888888),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (isPassed) ...[
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: rate / 100,
                backgroundColor: const Color(0xFFEEEEEE),
                valueColor: AlwaysStoppedAnimation<Color>(
                  rate >= 80
                      ? const Color(0xFF4A90D9)
                      : rate >= 50
                          ? const Color(0xFF4A90D9).withValues(alpha: 0.7)
                          : const Color(0xFFE85D5D),
                ),
                minHeight: 6,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '달성률 ${rate.toStringAsFixed(1)}%',
              style: const TextStyle(
                fontSize: 11,
                color: Color(0xFFAAAAAA),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _navigateToAddPlan(
      BuildContext context, PlanProvider provider, String weekKey) async {
    // 주간 계획이 없으면 생성
    if (provider.getWeeklyPlan(weekKey) == null) {
      await provider.createNewWeekPlan(_selectedWeekStart);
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
      String weekKey, String itemId) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('계획 삭제'),
        content: const Text('이 계획을 삭제하시겠습니까?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('취소'),
          ),
          TextButton(
            onPressed: () {
              provider.deletePlanItem(weekKey, itemId);
              Navigator.pop(ctx);
            },
            child: const Text('삭제', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
