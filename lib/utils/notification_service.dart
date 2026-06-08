import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest_all.dart' as tzData;

class NotificationService {
  static final NotificationService _instance = NotificationService._();
  factory NotificationService() => _instance;
  NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  static const int _resultNotifyId = 10;

  /// 초기화 - main.dart에서 1회 호출
  Future<void> init() async {
    if (_initialized) return;
    if (kIsWeb) {
      _initialized = true;
      return; // Web은 알림 미지원
    }

    // timezone 초기화
    tzData.initializeTimeZones();

    const androidInit =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: androidInit);

    await _plugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (details) {
        // 알림 탭 시 앱 포커스 (별도 처리 불필요)
      },
    );
    _initialized = true;
  }

  /// Android 알림 권한 요청
  Future<bool> requestPermission() async {
    if (kIsWeb) return false;
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    final granted = await android?.requestNotificationsPermission();
    return granted ?? false;
  }

  /// 즉시 알림 표시 (테스트용)
  Future<void> showLockScreenReminder({
    required String weekLabel,
    required int achievedScore,
    required int totalScore,
  }) async {
    if (kIsWeb || !_initialized) return;

    const androidDetails = AndroidNotificationDetails(
      'lock_reminder_channel',
      '주간 계획 알림',
      channelDescription: '이번 주 계획 달성 현황을 알립니다',
      importance: Importance.high,
      priority: Priority.high,
      showWhen: false,
      ongoing: false,
    );

    const details = NotificationDetails(android: androidDetails);

    await _plugin.show(
      0,
      'Plan Master · $weekLabel',
      '달성 점수: $achievedScore / $totalScore점',
      details,
    );
  }

  /// 주간 결과 입력 예약 알림
  /// 매주 [weekStartDay] 요일 오전 7시에 알림 (zonedSchedule 반복)
  Future<void> scheduleWeeklyResultNotify({
    required int weekStartDay, // 1=월 ~ 7=일
  }) async {
    if (kIsWeb || !_initialized) return;

    // 기존 예약 알림 취소 후 재등록
    await _plugin.cancel(_resultNotifyId);

    // 현재 시각 기준으로 다음 알림 시각 계산
    final now = tz.TZDateTime.now(tz.local);
    tz.TZDateTime scheduledDate = _nextWeekday(now, weekStartDay);

    const androidDetails = AndroidNotificationDetails(
      'result_notify_channel',
      '결과 입력 알림',
      channelDescription: '주간 결과 입력을 요청하는 알림입니다',
      importance: Importance.high,
      priority: Priority.high,
      showWhen: true,
    );
    const details = NotificationDetails(android: androidDetails);

    await _plugin.zonedSchedule(
      _resultNotifyId,
      'Plan Master - 결과를 입력해주세요',
      '이번 주 계획 달성 점수를 입력할 시간입니다',
      scheduledDate,
      details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
    );
  }

  /// 결과 입력 알림 취소
  Future<void> cancelResultNotify() async {
    if (kIsWeb || !_initialized) return;
    await _plugin.cancel(_resultNotifyId);
  }

  /// 모든 알림 취소
  Future<void> cancelAll() async {
    if (kIsWeb || !_initialized) return;
    await _plugin.cancelAll();
  }

  /// 다음 특정 요일 오전 7시 계산
  /// [weekday] 1=월 ~ 7=일 (dart weekday 규칙)
  tz.TZDateTime _nextWeekday(tz.TZDateTime from, int weekday) {
    tz.TZDateTime scheduled = tz.TZDateTime(
      tz.local,
      from.year,
      from.month,
      from.day,
      7, // 오전 7시
      0,
      0,
    );

    // 목표 요일까지 날짜 이동
    while (scheduled.weekday != weekday) {
      scheduled = scheduled.add(const Duration(days: 1));
    }

    // 이미 지났으면 다음 주로
    if (scheduled.isBefore(from)) {
      scheduled = scheduled.add(const Duration(days: 7));
    }

    return scheduled;
  }
}
