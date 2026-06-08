import 'package:intl/intl.dart';

class AppDateUtils {
  /// 주 시작 요일 기준으로 해당 주의 시작일 반환
  /// [weekStartDay] 1=월, 2=화, ... 7=일
  static DateTime getWeekStart(DateTime date, {int weekStartDay = 1}) {
    int wd = date.weekday; // 1=월 ~ 7=일
    int diff = (wd - weekStartDay + 7) % 7;
    final start = date.subtract(Duration(days: diff));
    return DateTime(start.year, start.month, start.day);
  }

  /// 해당 주의 끝일 반환
  static DateTime getWeekEnd(DateTime date, {int weekStartDay = 1}) {
    return getWeekStart(date, weekStartDay: weekStartDay)
        .add(const Duration(days: 6));
  }

  /// 주 키 생성 (시작일 기준 yyyy-MM-dd)
  static String getWeekKey(DateTime date, {int weekStartDay = 1}) {
    final start = getWeekStart(date, weekStartDay: weekStartDay);
    return DateFormat('yyyy-MM-dd').format(start);
  }

  /// 현재 주 시작일
  static DateTime getCurrentWeekStart({int weekStartDay = 1}) {
    return getWeekStart(DateTime.now(), weekStartDay: weekStartDay);
  }

  /// 다음 주 시작일
  static DateTime getNextWeekStart(DateTime date, {int weekStartDay = 1}) {
    return getWeekStart(date, weekStartDay: weekStartDay)
        .add(const Duration(days: 7));
  }

  /// 주차 표시 라벨 (예: 06.02~06.08)
  static String getShortWeekLabel(DateTime weekStart) {
    final weekEnd = weekStart.add(const Duration(days: 6));
    return '${_fmt(weekStart)}~${_fmt(weekEnd)}';
  }

  /// 긴 주차 라벨 (예: 2025년 6월 1주차 (06.02~06.08))
  static String getWeekLabel(DateTime weekStart) {
    final weekEnd = weekStart.add(const Duration(days: 6));
    final weekNum = getWeekNumberOfMonth(weekStart);
    return '${weekStart.year}년 ${weekStart.month}월 ${weekNum}주차 (${_fmt(weekStart)}~${_fmt(weekEnd)})';
  }

  /// 월 기준 주차 번호
  static int getWeekNumberOfMonth(DateTime date) {
    final firstDay = DateTime(date.year, date.month, 1);
    final diff = date.difference(firstDay).inDays;
    return (diff / 7).floor() + 1;
  }

  /// 특정 연/월의 주 목록 반환
  static List<DateTime> getWeeksInMonth(int year, int month,
      {int weekStartDay = 1}) {
    final firstDay = DateTime(year, month, 1);
    final lastDay = DateTime(year, month + 1, 0);
    final weeks = <DateTime>[];
    DateTime current = getWeekStart(firstDay, weekStartDay: weekStartDay);
    while (!current.isAfter(lastDay)) {
      final weekEnd = current.add(const Duration(days: 6));
      if (weekEnd.month == month || current.month == month) {
        weeks.add(current);
      }
      current = current.add(const Duration(days: 7));
    }
    return weeks;
  }

  /// 해당 주가 지났는지 확인 (결과 입력 가능 여부)
  static bool isWeekPassed(DateTime weekStart) {
    final weekEnd = weekStart.add(const Duration(days: 6));
    return DateTime.now().isAfter(weekEnd);
  }

  /// 오늘이 주 시작일인지 확인
  static bool isWeekStartDay(DateTime date, {int weekStartDay = 1}) {
    return date.weekday == weekStartDay;
  }

  /// 기준일 다음 주 알림 날짜 계산 (기준일 + 7일 오전 7시)
  static DateTime getNextResultNotifyTime(
      DateTime weekStart, {int weekStartDay = 1}) {
    final notifyDate = weekStart.add(const Duration(days: 7));
    return DateTime(
        notifyDate.year, notifyDate.month, notifyDate.day, 7, 0, 0);
  }

  static String _fmt(DateTime d) =>
      '${d.month.toString().padLeft(2, '0')}.${d.day.toString().padLeft(2, '0')}';
}
