import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsProvider extends ChangeNotifier {
  static const String _bgColorKey = 'bg_color';
  static const String _fontSizeKey = 'font_size';
  static const String _resultNotifyKey = 'result_notify';
  static const String _autoOpenKey = 'auto_open';
  static const String _localeKey = 'locale'; // 'ko' | 'en' | '' (system)

  // 배경색 옵션
  static const List<Color> bgColorOptions = [
    Color(0xFFFFFFFF), // 화이트
    Color(0xFFF0F7FF), // 하늘
    Color(0xFFF5F5F5), // 라이트 그레이
    Color(0xFFFFF9F0), // 크림
    Color(0xFFF0FFF4), // 민트
    Color(0xFFFFF0F0), // 연핑크
    Color(0xFF2C2C2E), // 다크
    Color(0xFF1C1C2E), // 나이트
  ];
  static const List<String> bgColorNames = [
    '화이트', '하늘', '라이트그레이', '크림', '민트', '연핑크', '다크', '나이트',
  ];

  // 폰트 크기 옵션
  static const List<double> fontSizeOptions = [0.85, 1.0, 1.15, 1.3];
  static const List<String> fontSizeNames = ['작게', '보통', '크게', '매우 크게'];

  // 주 시작 요일 - 일요일(7)로 고정
  static const int fixedWeekStartDay = 7;

  Color _bgColor = bgColorOptions[0];
  double _fontScale = fontSizeOptions[1];
  bool _resultNotifyEnabled = false;
  bool _autoOpenEnabled = false;
  Locale? _locale; // null = 시스템 기본

  Color get bgColor => _bgColor;
  double get fontScale => _fontScale;
  int get weekStartDay => fixedWeekStartDay;
  bool get resultNotifyEnabled => _resultNotifyEnabled;
  bool get autoOpenEnabled => _autoOpenEnabled;
  Locale? get locale => _locale;

  int get bgColorIndex =>
      bgColorOptions.indexWhere((c) => c.toARGB32() == _bgColor.toARGB32());
  int get fontSizeIndex => fontSizeOptions.indexOf(_fontScale);
  String get weekStartDayName => '일요일';

  // 현재 locale 코드 반환 ('ko', 'en', '' = system)
  String get localeCode {
    if (_locale == null) return '';
    return _locale!.languageCode;
  }

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final colorVal = prefs.getInt(_bgColorKey);
    final fontIdx = prefs.getInt(_fontSizeKey);
    final resultNotify = prefs.getBool(_resultNotifyKey) ?? false;
    final autoOpen = prefs.getBool(_autoOpenKey) ?? false;
    final localeStr = prefs.getString(_localeKey) ?? '';

    if (colorVal != null) _bgColor = Color(colorVal);
    if (fontIdx != null && fontIdx >= 0 && fontIdx < fontSizeOptions.length) {
      _fontScale = fontSizeOptions[fontIdx];
    }
    _resultNotifyEnabled = resultNotify;
    _autoOpenEnabled = autoOpen;
    _locale = localeStr.isEmpty ? null : Locale(localeStr);
    notifyListeners();
  }

  Future<void> setBgColor(int index) async {
    if (index < 0 || index >= bgColorOptions.length) return;
    _bgColor = bgColorOptions[index];
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_bgColorKey, _bgColor.toARGB32());
    notifyListeners();
  }

  Future<void> setFontScale(int index) async {
    if (index < 0 || index >= fontSizeOptions.length) return;
    _fontScale = fontSizeOptions[index];
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_fontSizeKey, index);
    notifyListeners();
  }

  Future<void> setResultNotify(bool enabled) async {
    _resultNotifyEnabled = enabled;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_resultNotifyKey, enabled);
    notifyListeners();
  }

  Future<void> setAutoOpen(bool enabled) async {
    _autoOpenEnabled = enabled;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_autoOpenKey, enabled);
    notifyListeners();
  }

  /// locale 설정: null = 시스템 기본, Locale('ko') = 한국어, Locale('en') = 영어
  Future<void> setLocale(Locale? locale) async {
    _locale = locale;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_localeKey, locale?.languageCode ?? '');
    notifyListeners();
  }
}
