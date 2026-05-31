import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._();
  factory NotificationService() => _instance;
  NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  /// 초기화 - main.dart에서 1회 호출
  Future<void> init() async {
    if (_initialized) return;
    if (kIsWeb) {
      _initialized = true;
      return; // Web은 알림 미지원
    }

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: androidInit);

    await _plugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (details) {
        // 알림 탭 시 아무 동작 없음 (앱 이미 실행 중)
      },
    );
    _initialized = true;
  }

  /// 잠금화면 알림 표시 (잠금 해제 시 호출)
  Future<void> showLockScreenReminder({
    required String weekLabel,
    required int achievedScore,
    required int totalScore,
  }) async {
    if (kIsWeb || !_initialized) return;

    const androidDetails = AndroidNotificationDetails(
      'lock_reminder_channel',
      '주간 계획 알림',
      channelDescription: '잠금화면 해제 시 이번 주 계획을 상단에 표시합니다',
      importance: Importance.high,
      priority: Priority.high,
      showWhen: false,
      ongoing: false,
      styleInformation: BigTextStyleInformation(''),
      visibility: NotificationVisibility.public, // 잠금화면에서도 보임
    );

    const details = NotificationDetails(android: androidDetails);

    await _plugin.show(
      0,
      'Plan Master · $weekLabel',
      '달성 점수: $achievedScore / $totalScore점',
      details,
    );
  }

  /// 지속 알림 (상단 상주 - ongoing)
  Future<void> showPersistentNotification({
    required String weekLabel,
    required int achievedScore,
    required int totalScore,
  }) async {
    if (kIsWeb || !_initialized) return;

    const androidDetails = AndroidNotificationDetails(
      'persistent_channel',
      '주간 계획 상태',
      channelDescription: '상단 바에 이번 주 달성 현황을 상시 표시합니다',
      importance: Importance.low,
      priority: Priority.low,
      showWhen: false,
      ongoing: true, // 사용자가 직접 닫기 불가
      autoCancel: false,
      visibility: NotificationVisibility.public,
    );

    const details = NotificationDetails(android: androidDetails);

    await _plugin.show(
      1,
      'Plan Master · $weekLabel',
      '달성 점수: $achievedScore / $totalScore점  |  탭해서 열기',
      details,
    );
  }

  /// 상주 알림 취소
  Future<void> cancelPersistentNotification() async {
    if (kIsWeb || !_initialized) return;
    await _plugin.cancel(1);
  }

  /// 모든 알림 취소
  Future<void> cancelAll() async {
    if (kIsWeb || !_initialized) return;
    await _plugin.cancelAll();
  }

  /// Android 알림 권한 요청
  Future<bool> requestPermission() async {
    if (kIsWeb) return false;
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    final granted = await android?.requestNotificationsPermission();
    return granted ?? false;
  }
}
