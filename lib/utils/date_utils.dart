import 'package:intl/intl.dart';

class AppDateUtils {
  // ISO 8601 주차 키 생성 (예: 2025-W23)
  static String getWeekKey(DateTime date) {
    final monday = getWeekStart(date);
    final year = monday.year;
    final weekNum = _isoWeekNumber(monday);
    return '$year-W${weekNum.toString().padLeft(2, '0')}';
  }

  // ISO 주차 번호 계산
  static int _isoWeekNumber(DateTime date) {
    final dayOfYear = int.parse(DateFormat('D').format(date));
    final dayOfWeek = date.weekday; // 1=월 ~ 7=일
    return ((dayOfYear - dayOfWeek + 10) / 7).floor();
  }

  // 해당 주의 월요일 반환
  static DateTime getWeekStart(DateTime date) {
    final weekday = date.weekday;
    final monday = date.subtract(Duration(days: weekday - 1));
    return DateTime(monday.year, monday.month, monday.day);
  }

  // 해당 주의 일요일 반환
  static DateTime getWeekEnd(DateTime date) {
    final monday = getWeekStart(date);
    return monday.add(const Duration(days: 6));
  }

  // 주차 표시 문자열 (예: 2025년 23주 (06.02~06.08))
  static String getWeekLabel(DateTime weekStart) {
    final weekEnd = weekStart.add(const Duration(days: 6));
    final weekNum = _isoWeekNumber(weekStart);
    final startStr = DateFormat('MM.dd').format(weekStart);
    final endStr = DateFormat('MM.dd').format(weekEnd);
    return '${weekStart.year}년 ${weekNum}주차 ($startStr~$endStr)';
  }

  // 짧은 주차 표시 (예: 06.02~06.08)
  static String getShortWeekLabel(DateTime weekStart) {
    final weekEnd = weekStart.add(const Duration(days: 6));
    final startStr = DateFormat('MM.dd').format(weekStart);
    final endStr = DateFormat('MM.dd').format(weekEnd);
    return '$startStr~$endStr';
  }

  // 연/월/주 표시 (예: 2025년 6월 3주)
  static String getMonthWeekLabel(DateTime weekStart) {
    final weekNum = _isoWeekNumber(weekStart);
    return '${weekStart.year}년 ${weekStart.month}월 ${weekNum}주차';
  }

  // 특정 연/월의 모든 주 시작일 목록
  static List<DateTime> getWeeksInMonth(int year, int month) {
    final firstDay = DateTime(year, month, 1);
    final lastDay = DateTime(year, month + 1, 0);
    final weeks = <DateTime>[];

    DateTime current = getWeekStart(firstDay);
    while (current.isBefore(lastDay) || current.isAtSameMomentAs(lastDay)) {
      final weekEnd = current.add(const Duration(days: 6));
      if (weekEnd.month == month || current.month == month) {
        weeks.add(current);
      }
      current = current.add(const Duration(days: 7));
    }
    return weeks;
  }

  // 오늘이 일요일인지 확인
  static bool isSunday(DateTime date) => date.weekday == DateTime.sunday;

  // 이번 주가 이미 지났는지 확인 (체크 가능 여부)
  static bool isWeekPassed(DateTime weekStart) {
    final weekEnd = weekStart.add(const Duration(days: 6));
    final now = DateTime.now();
    return now.isAfter(weekEnd);
  }

  // 다음 주 월요일 반환
  static DateTime getNextWeekStart(DateTime date) {
    final thisMonday = getWeekStart(date);
    return thisMonday.add(const Duration(days: 7));
  }

  // 이번 주 월요일 반환
  static DateTime getCurrentWeekStart() {
    return getWeekStart(DateTime.now());
  }
}
