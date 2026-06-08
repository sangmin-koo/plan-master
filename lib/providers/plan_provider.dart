import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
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
    // v1.0 → v1.1 데이터 마이그레이션:
    // 이전 weekKey 형식: "2025-W23" (ISO) → 새 형식: "2025-06-02" (날짜)
    await _migrateOldWeekKeys();
    _isInitialized = true;
    notifyListeners();
  }

  /// ISO 주차 키("2025-W23")를 날짜 키("2025-06-02")로 일괄 변환
  Future<void> _migrateOldWeekKeys() async {
    // ISO 형식 키 패턴: "YYYY-Www"
    final isoKeyPattern = RegExp(r'^\d{4}-W\d{2}$');
    final oldKeys = _box.keys
        .whereType<String>()
        .where((k) => isoKeyPattern.hasMatch(k))
        .toList();

    if (oldKeys.isEmpty) return; // 마이그레이션 불필요

    for (final oldKey in oldKeys) {
      final plan = _box.get(oldKey);
      if (plan == null) continue;

      // 기존 weekStartDate 기준으로 새 키 생성 (월요일 기준 yyyy-MM-dd)
      final newKey = DateFormat('yyyy-MM-dd').format(plan.weekStartDate);

      // 새 키가 이미 있으면 건너뜀 (충돌 방지)
      if (_box.containsKey(newKey)) {
        await _box.delete(oldKey);
        continue;
      }

      // 새 키로 저장 후 이전 키 삭제
      final migratedPlan = WeeklyPlan(
        weekKey: newKey,
        weekStartDate: plan.weekStartDate,
        items: plan.items,
      );
      await _box.put(newKey, migratedPlan);
      await _box.delete(oldKey);
    }

    if (kDebugMode) {
      debugPrint('마이그레이션 완료: ${oldKeys.length}개 주차 변환됨');
    }
  }

  WeeklyPlan? getWeeklyPlan(String weekKey) => _box.get(weekKey);

  WeeklyPlan? getCurrentWeekPlan({int weekStartDay = 1}) {
    final key = AppDateUtils.getWeekKey(DateTime.now(),
        weekStartDay: weekStartDay);
    return _box.get(key);
  }

  List<WeeklyPlan> getAllPlans() {
    final plans = _box.values.toList();
    plans.sort((a, b) => b.weekStartDate.compareTo(a.weekStartDate));
    return plans;
  }

  List<WeeklyPlan> getPlansByYear(int year) {
    return _box.values
        .where((p) => p.weekStartDate.year == year)
        .toList()
      ..sort((a, b) => a.weekStartDate.compareTo(b.weekStartDate));
  }

  List<WeeklyPlan> getPlansByYearMonth(int year, int month) {
    return _box.values.where((p) {
      final end = p.weekStartDate.add(const Duration(days: 6));
      return (p.weekStartDate.year == year && p.weekStartDate.month == month) ||
          (end.year == year && end.month == month);
    }).toList()
      ..sort((a, b) => a.weekStartDate.compareTo(b.weekStartDate));
  }

  List<WeeklyPlan> getPlansByDateRange(DateTime from, DateTime to) {
    return _box.values
        .where((p) =>
            !p.weekStartDate.isBefore(from) && !p.weekStartDate.isAfter(to))
        .toList()
      ..sort((a, b) => a.weekStartDate.compareTo(b.weekStartDate));
  }

  Future<void> saveWeeklyPlan(WeeklyPlan plan) async {
    await _box.put(plan.weekKey, plan);
    notifyListeners();
  }

  Future<WeeklyPlan> createNewWeekPlan(DateTime weekStartDate,
      {int weekStartDay = 1}) async {
    final weekKey = AppDateUtils.getWeekKey(weekStartDate,
        weekStartDay: weekStartDay);
    final plan = WeeklyPlan(
      weekKey: weekKey,
      weekStartDate: weekStartDate,
      items: [],
    );
    await _box.put(weekKey, plan);
    notifyListeners();
    return plan;
  }

  Future<void> addPlanItem(String weekKey, PlanItem item) async {
    final plan = _box.get(weekKey);
    if (plan != null) {
      plan.items.add(item);
      plan.items.sort((a, b) => a.priority.compareTo(b.priority));
      await plan.save();
      notifyListeners();
    }
  }

  Future<void> updatePlanItem(String weekKey, PlanItem updatedItem) async {
    final plan = _box.get(weekKey);
    if (plan != null) {
      final idx = plan.items.indexWhere((i) => i.id == updatedItem.id);
      if (idx != -1) {
        plan.items[idx] = updatedItem;
        plan.items.sort((a, b) => a.priority.compareTo(b.priority));
        await plan.save();
        notifyListeners();
      }
    }
  }

  /// 달성 점수 업데이트 (0~목표점수)
  Future<void> updateAchievedScore(
      String weekKey, String itemId, int? score) async {
    final plan = _box.get(weekKey);
    if (plan != null) {
      final idx = plan.items.indexWhere((i) => i.id == itemId);
      if (idx != -1) {
        plan.items[idx].achievedScore = score;
        await plan.save();
        notifyListeners();
      }
    }
  }

  Future<void> deletePlanItem(String weekKey, String itemId) async {
    final plan = _box.get(weekKey);
    if (plan != null) {
      plan.items.removeWhere((i) => i.id == itemId);
      // 마지막 항목 삭제 후 items가 비면 WeeklyPlan 자체도 삭제
      if (plan.items.isEmpty) {
        await _box.delete(weekKey);
      } else {
        await plan.save();
      }
      notifyListeners();
    }
  }

  Future<void> deleteWeeklyPlan(String weekKey) async {
    await _box.delete(weekKey);
    notifyListeners();
  }

  /// 지난주 계획 → 이번주로 복사 (달성점수는 초기화)
  Future<bool> copyPlanToNextWeek(String fromWeekKey, String toWeekKey,
      DateTime toWeekStart) async {
    final fromPlan = _box.get(fromWeekKey);
    if (fromPlan == null || fromPlan.items.isEmpty) return false;

    // 이번주 계획이 이미 있으면 덮어쓰기 확인은 호출자가 처리
    final newItems = fromPlan.items.map((item) {
      return PlanItem(
        id: DateTime.now().millisecondsSinceEpoch.toString() +
            '_${item.priority}',
        title: item.title,
        priority: item.priority,
        score: item.score,
        achievedScore: null, // 달성점수 초기화
      );
    }).toList();

    final toPlan = WeeklyPlan(
      weekKey: toWeekKey,
      weekStartDate: toWeekStart,
      items: newItems,
    );
    await _box.put(toWeekKey, toPlan);
    notifyListeners();
    return true;
  }

  /// 전체 데이터 JSON 내보내기
  Map<String, dynamic> exportData() {
    final plans = getAllPlans();
    return {
      'version': 1,
      'exportedAt': DateTime.now().toIso8601String(),
      'plans': plans.map((p) => {
        'weekKey': p.weekKey,
        'weekStartDate': p.weekStartDate.toIso8601String(),
        'items': p.items.map((i) => {
          'id': i.id,
          'title': i.title,
          'priority': i.priority,
          'score': i.score,
          'achievedScore': i.achievedScore,
        }).toList(),
      }).toList(),
    };
  }

  /// 전체 데이터 JSON 가져오기
  Future<int> importData(Map<String, dynamic> data) async {
    final plans = data['plans'] as List<dynamic>? ?? [];
    int count = 0;
    for (final planData in plans) {
      try {
        final items = (planData['items'] as List<dynamic>).map((i) {
          return PlanItem(
            id: i['id'] as String,
            title: i['title'] as String,
            priority: i['priority'] as int,
            score: i['score'] as int,
            achievedScore: i['achievedScore'] as int?,
          );
        }).toList();

        final plan = WeeklyPlan(
          weekKey: planData['weekKey'] as String,
          weekStartDate: DateTime.parse(planData['weekStartDate'] as String),
          items: items,
        );
        await _box.put(plan.weekKey, plan);
        count++;
      } catch (_) {}
    }
    notifyListeners();
    return count;
  }
}
