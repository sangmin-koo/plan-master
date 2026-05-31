import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/plan_item.dart';
import '../models/weekly_plan.dart';
import '../utils/date_utils.dart';

class PlanProvider extends ChangeNotifier {
  static const String _boxName = 'weekly_plans';
  late Box<WeeklyPlan> _box;
  bool _isInitialized = false;

  bool get isInitialized => _isInitialized;

  Future<void> init() async {
    _box = await Hive.openBox<WeeklyPlan>(_boxName);
    _isInitialized = true;
    notifyListeners();
  }

  // 특정 주의 계획 가져오기
  WeeklyPlan? getWeeklyPlan(String weekKey) {
    return _box.get(weekKey);
  }

  // 현재 주 계획 가져오기
  WeeklyPlan? getCurrentWeekPlan() {
    final weekKey = AppDateUtils.getWeekKey(DateTime.now());
    return _box.get(weekKey);
  }

  // 다음 주 계획 가져오기 (일요일에 작성할 계획)
  WeeklyPlan? getNextWeekPlan() {
    final nextWeek = DateTime.now().add(const Duration(days: 7));
    final weekKey = AppDateUtils.getWeekKey(nextWeek);
    return _box.get(weekKey);
  }

  // 모든 주간 계획 목록 (날짜 역순)
  List<WeeklyPlan> getAllPlans() {
    final plans = _box.values.toList();
    plans.sort((a, b) => b.weekStartDate.compareTo(a.weekStartDate));
    return plans;
  }

  // 특정 연도의 주간 계획 목록
  List<WeeklyPlan> getPlansByYear(int year) {
    return _box.values
        .where((plan) => plan.weekStartDate.year == year)
        .toList()
      ..sort((a, b) => a.weekStartDate.compareTo(b.weekStartDate));
  }

  // 특정 연/월의 주간 계획 목록
  List<WeeklyPlan> getPlansByYearMonth(int year, int month) {
    return _box.values.where((plan) {
      final start = plan.weekStartDate;
      final end = start.add(const Duration(days: 6));
      return (start.year == year && start.month == month) ||
          (end.year == year && end.month == month);
    }).toList()
      ..sort((a, b) => a.weekStartDate.compareTo(b.weekStartDate));
  }

  // 기간 내 주간 계획 목록 (그래프용)
  List<WeeklyPlan> getPlansByDateRange(DateTime from, DateTime to) {
    return _box.values
        .where((plan) =>
            plan.weekStartDate.isAfter(from.subtract(const Duration(days: 1))) &&
            plan.weekStartDate.isBefore(to.add(const Duration(days: 1))))
        .toList()
      ..sort((a, b) => a.weekStartDate.compareTo(b.weekStartDate));
  }

  // 주간 계획 저장 (신규/수정)
  Future<void> saveWeeklyPlan(WeeklyPlan plan) async {
    await _box.put(plan.weekKey, plan);
    notifyListeners();
  }

  // 계획 항목 추가
  Future<void> addPlanItem(String weekKey, PlanItem item) async {
    final plan = _box.get(weekKey);
    if (plan != null) {
      plan.items.add(item);
      // 우선순위 재정렬
      plan.items.sort((a, b) => a.priority.compareTo(b.priority));
      await plan.save();
      notifyListeners();
    }
  }

  // 계획 항목 수정
  Future<void> updatePlanItem(String weekKey, PlanItem updatedItem) async {
    final plan = _box.get(weekKey);
    if (plan != null) {
      final index = plan.items.indexWhere((item) => item.id == updatedItem.id);
      if (index != -1) {
        plan.items[index] = updatedItem;
        plan.items.sort((a, b) => a.priority.compareTo(b.priority));
        await plan.save();
        notifyListeners();
      }
    }
  }

  // O/X 체크 업데이트
  Future<void> updateCheckStatus(
      String weekKey, String itemId, bool? isCompleted) async {
    final plan = _box.get(weekKey);
    if (plan != null) {
      final index = plan.items.indexWhere((item) => item.id == itemId);
      if (index != -1) {
        plan.items[index].isCompleted = isCompleted;
        await plan.save();
        notifyListeners();
      }
    }
  }

  // 계획 항목 삭제
  Future<void> deletePlanItem(String weekKey, String itemId) async {
    final plan = _box.get(weekKey);
    if (plan != null) {
      plan.items.removeWhere((item) => item.id == itemId);
      await plan.save();
      notifyListeners();
    }
  }

  // 주간 계획 전체 삭제
  Future<void> deleteWeeklyPlan(String weekKey) async {
    await _box.delete(weekKey);
    notifyListeners();
  }

  // 새 주간 계획 생성
  Future<WeeklyPlan> createNewWeekPlan(DateTime weekStartDate) async {
    final weekKey = AppDateUtils.getWeekKey(weekStartDate);
    final plan = WeeklyPlan(
      weekKey: weekKey,
      weekStartDate: weekStartDate,
      items: [],
    );
    await _box.put(weekKey, plan);
    notifyListeners();
    return plan;
  }
}
