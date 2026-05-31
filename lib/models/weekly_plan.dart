import 'package:hive/hive.dart';
import 'plan_item.dart';

part 'weekly_plan.g.dart';

@HiveType(typeId: 1)
class WeeklyPlan extends HiveObject {
  @HiveField(0)
  String weekKey; // 'yyyy-Www' 형식 (예: 2025-W23)

  @HiveField(1)
  DateTime weekStartDate; // 월요일 기준

  @HiveField(2)
  List<PlanItem> items;

  WeeklyPlan({
    required this.weekKey,
    required this.weekStartDate,
    required this.items,
  });

  // 총 목표 점수
  int get totalScore => items.fold(0, (sum, item) => sum + item.score);

  // 달성 점수 (O 처리된 항목만)
  int get achievedScore => items
      .where((item) => item.isCompleted == true)
      .fold(0, (sum, item) => sum + item.score);

  // 달성률 (%)
  double get achievementRate =>
      totalScore > 0 ? achievedScore / totalScore * 100 : 0;

  // 체크 완료 여부 (모든 항목에 O/X 선택됨)
  bool get isChecked => items.every((item) => item.isCompleted != null);
}
