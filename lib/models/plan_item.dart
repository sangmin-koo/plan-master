import 'package:hive/hive.dart';

part 'plan_item.g.dart';

@HiveType(typeId: 0)
class PlanItem extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String title;

  @HiveField(2)
  int priority; // 1~10

  @HiveField(3)
  int score; // 목표 점수

  @HiveField(4)
  bool? isCompleted; // 하위호환용 (더 이상 사용 안함)

  @HiveField(5)
  int? achievedScore; // 실제 달성 점수 (0 ~ score)

  PlanItem({
    required this.id,
    required this.title,
    required this.priority,
    required this.score,
    this.isCompleted,
    this.achievedScore,
  });

  // 체크 여부: 달성점수가 입력됐으면 완료
  bool get isChecked => achievedScore != null;

  // 달성률
  double get achievementRate =>
      score > 0 ? (achievedScore ?? 0) / score * 100 : 0;
}
