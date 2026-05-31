import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsProvider extends ChangeNotifier {
  static const String _bgColorKey = 'bg_color';
  static const String _fontSizeKey = 'font_size';
  static const String _lockNotifyKey = 'lock_notify';

  // 배경색 옵션
  static const List<Color> bgColorOptions = [
    Color(0xFFFFFFFF), // 기본 화이트
    Color(0xFFF0F7FF), // 연한 하늘
    Color(0xFFF5F5F5), // 라이트 그레이
    Color(0xFFFFF9F0), // 크림
    Color(0xFFF0FFF4), // 민트 화이트
    Color(0xFFFFF0F0), // 연한 핑크
  ];

  static const List<String> bgColorNames = [
    '화이트',
    '하늘',
    '라이트 그레이',
    '크림',
    '민트',
    '연핑크',
  ];

  // 폰트 크기 옵션
  static const List<double> fontSizeOptions = [0.85, 1.0, 1.15, 1.3];
  static const List<String> fontSizeNames = ['작게', '보통', '크게', '매우 크게'];

  Color _bgColor = bgColorOptions[0];
  double _fontScale = fontSizeOptions[1];
  bool _lockNotifyEnabled = false;

  Color get bgColor => _bgColor;
  double get fontScale => _fontScale;
  bool get lockNotifyEnabled => _lockNotifyEnabled;

  int get bgColorIndex =>
      bgColorOptions.indexWhere((c) => c.toARGB32() == _bgColor.toARGB32());
  int get fontSizeIndex => fontSizeOptions.indexOf(_fontScale);

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final colorVal = prefs.getInt(_bgColorKey);
    final fontIdx = prefs.getInt(_fontSizeKey);
    final lockNotify = prefs.getBool(_lockNotifyKey) ?? false;

    if (colorVal != null) {
      _bgColor = Color(colorVal);
    }
    if (fontIdx != null && fontIdx >= 0 && fontIdx < fontSizeOptions.length) {
      _fontScale = fontSizeOptions[fontIdx];
    }
    _lockNotifyEnabled = lockNotify;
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

  Future<void> setLockNotify(bool enabled) async {
    _lockNotifyEnabled = enabled;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_lockNotifyKey, enabled);
    notifyListeners();
  }
}
