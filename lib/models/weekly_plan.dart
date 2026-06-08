import 'package:hive/hive.dart';
import 'plan_item.dart';

part 'weekly_plan.g.dart';

@HiveType(typeId: 1)
class WeeklyPlan extends HiveObject {
  @HiveField(0)
  String weekKey;

  @HiveField(1)
  DateTime weekStartDate;

  @HiveField(2)
  List<PlanItem> items;

  WeeklyPlan({
    required this.weekKey,
    required this.weekStartDate,
    required this.items,
  });

  // 총 목표 점수
  int get totalScore => items.fold(0, (sum, item) => sum + item.score);

  // 달성 점수 (실제 입력한 달성점수 합산)
  int get achievedScore => items
      .where((item) => item.achievedScore != null)
      .fold(0, (sum, item) => sum + (item.achievedScore ?? 0));

  // 달성률 (%)
  double get achievementRate =>
      totalScore > 0 ? achievedScore / totalScore * 100 : 0;

  // 체크 완료 여부 (모든 항목에 달성점수 입력됨)
  bool get isChecked => items.every((item) => item.achievedScore != null);
}
