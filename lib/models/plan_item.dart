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
  int score; // 계획 점수

  @HiveField(4)
  bool? isCompleted; // null=미체크, true=O, false=X

  PlanItem({
    required this.id,
    required this.title,
    required this.priority,
    required this.score,
    this.isCompleted,
  });
}
