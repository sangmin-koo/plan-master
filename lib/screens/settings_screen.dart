import 'dart:convert';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import '../providers/settings_provider.dart';
import '../providers/plan_provider.dart';
import '../utils/notification_service.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Consumer2<SettingsProvider, PlanProvider>(
      builder: (context, settings, plans, _) {
        final bgColor = settings.bgColor;

        return Scaffold(
          backgroundColor: bgColor,
          body: Column(
            children: [
              // 프리미엄 헤더
              Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF1B3A4B), Color(0xFF1A237E)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
                    child: Row(
                      children: [
                        const Icon(Icons.settings, color: Colors.white70, size: 22),
                        const SizedBox(width: 10),
                        Text(
                          l10n.settingsTitle,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            letterSpacing: -0.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Expanded(
                child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // ── 섹션 1: 화면 설정 ──────────────────────
              _sectionHeader(l10n.sectionDisplay),
              const SizedBox(height: 12),

              // 배경색
              _card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _settingTitle(
                      Icons.color_lens_outlined,
                      l10n.settingBgColor,
                      l10n.settingBgColorSub,
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 10,
                      runSpacing: 12,
                      children: List.generate(
                        SettingsProvider.bgColorOptions.length,
                        (i) {
                          final isSelected = settings.bgColorIndex == i;
                          final isDark = i >= 6;
                          return GestureDetector(
                            onTap: () => settings.setBgColor(i),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  width: 38,
                                  height: 38,
                                  decoration: BoxDecoration(
                                    color: SettingsProvider.bgColorOptions[i],
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: isSelected
                                          ? const Color(0xFF4A90D9)
                                          : isDark
                                              ? const Color(0xFF555555)
                                              : const Color(0xFFDDDDDD),
                                      width: isSelected ? 3 : 1.5,
                                    ),
                                    boxShadow: isSelected
                                        ? [
                                            const BoxShadow(
                                              color: Color(0x334A90D9),
                                              blurRadius: 6,
                                            )
                                          ]
                                        : null,
                                  ),
                                  child: isSelected
                                      ? Icon(
                                          Icons.check,
                                          size: 18,
                                          color: isDark
                                              ? Colors.white
                                              : const Color(0xFF4A90D9),
                                        )
                                      : null,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  SettingsProvider.bgColorNames[i],
                                  style: TextStyle(
                                    fontSize: 9,
                                    color: isSelected
                                        ? const Color(0xFF4A90D9)
                                        : const Color(0xFF888888),
                                    fontWeight: isSelected
                                        ? FontWeight.bold
                                        : FontWeight.normal,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // 폰트 크기
              _card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _settingTitle(
                      Icons.text_fields_outlined,
                      l10n.settingFontSize,
                      l10n.settingFontSizeSub,
                    ),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF5F8FF),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        l10n.fontPreviewText,
                        style: TextStyle(
                          fontSize: 14 * settings.fontScale,
                          color: const Color(0xFF333333),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: List.generate(
                        SettingsProvider.fontSizeOptions.length,
                        (i) {
                          final isSelected = settings.fontSizeIndex == i;
                          final fontSizeLabels = [
                            l10n.fontSizeSmall,
                            l10n.fontSizeNormal,
                            l10n.fontSizeLarge,
                            l10n.fontSizeXLarge,
                          ];
                          return Expanded(
                            child: GestureDetector(
                              onTap: () => settings.setFontScale(i),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                margin: const EdgeInsets.symmetric(
                                    horizontal: 3),
                                padding:
                                    const EdgeInsets.symmetric(vertical: 8),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? const Color(0xFF4A90D9)
                                      : const Color(0xFFF0F0F0),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Column(
                                  children: [
                                    Text(
                                      'A',
                                      style: TextStyle(
                                        fontSize: 12 + i * 3.0,
                                        fontWeight: FontWeight.bold,
                                        color: isSelected
                                            ? Colors.white
                                            : const Color(0xFF555555),
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      fontSizeLabels[i],
                                      style: TextStyle(
                                        fontSize: 10,
                                        color: isSelected
                                            ? Colors.white
                                            : const Color(0xFF888888),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // ── 섹션 2: 언어 설정 ──────────────────────
              _sectionHeader(l10n.sectionLanguage),
              const SizedBox(height: 12),

              _card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _settingTitle(
                      Icons.language_outlined,
                      l10n.settingLanguage,
                      l10n.settingLanguageSub,
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        _langBtn(
                          label: l10n.langSystem,
                          icon: Icons.phone_android_outlined,
                          isSelected: settings.localeCode == '',
                          onTap: () => settings.setLocale(null),
                        ),
                        const SizedBox(width: 8),
                        _langBtn(
                          label: l10n.langKorean,
                          flag: '🇰🇷',
                          isSelected: settings.localeCode == 'ko',
                          onTap: () => settings.setLocale(const Locale('ko')),
                        ),
                        const SizedBox(width: 8),
                        _langBtn(
                          label: l10n.langEnglish,
                          flag: '🇺🇸',
                          isSelected: settings.localeCode == 'en',
                          onTap: () => settings.setLocale(const Locale('en')),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // ── 섹션 3: 알림 설정 ──────────────────────
              _sectionHeader(l10n.sectionNotification),
              const SizedBox(height: 12),

              // 결과 입력 알림
              _card(
                child: Row(
                  children: [
                    Expanded(
                      child: _settingTitle(
                        Icons.alarm_outlined,
                        l10n.settingResultNotify,
                        l10n.settingResultNotifySub,
                      ),
                    ),
                    Switch(
                      value: settings.resultNotifyEnabled,
                      activeThumbColor: const Color(0xFF4A90D9),
                      activeTrackColor: const Color(0xFFB3D4F5),
                      onChanged: (val) async {
                        await settings.setResultNotify(val);
                        if (val) {
                          final granted =
                              await NotificationService().requestPermission();
                          if (granted) {
                            await NotificationService()
                                .scheduleWeeklyResultNotify(
                              weekStartDay: settings.weekStartDay,
                            );
                          }
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(granted
                                    ? l10n.notifyEnabled
                                    : l10n.notifyPermissionNeeded),
                                backgroundColor: granted
                                    ? const Color(0xFF4A90D9)
                                    : Colors.orange,
                                duration: const Duration(seconds: 2),
                              ),
                            );
                          }
                        } else {
                          await NotificationService().cancelResultNotify();
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(l10n.notifyDisabled),
                                duration: const Duration(seconds: 2),
                              ),
                            );
                          }
                        }
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // 앱 자동 열기
              _card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _settingTitle(
                            Icons.open_in_new_outlined,
                            l10n.settingAutoOpen,
                            l10n.settingAutoOpenSub,
                          ),
                        ),
                        Switch(
                          value: settings.autoOpenEnabled,
                          activeThumbColor: const Color(0xFF4A90D9),
                          activeTrackColor: const Color(0xFFB3D4F5),
                          onChanged: (val) async {
                            await settings.setAutoOpen(val);
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(val
                                      ? l10n.autoOpenEnabled
                                      : l10n.autoOpenDisabled),
                                  duration: const Duration(seconds: 2),
                                ),
                              );
                            }
                          },
                        ),
                      ],
                    ),
                    if (settings.autoOpenEnabled) ...[
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE8F4FF),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.info_outline,
                                size: 14, color: Color(0xFF4A90D9)),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                l10n.autoOpenInfo,
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: Color(0xFF4A90D9),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // ── 섹션 4: 데이터 ─────────────────────────
              _sectionHeader(l10n.sectionData),
              const SizedBox(height: 12),

              _card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _settingTitle(
                      Icons.import_export_outlined,
                      l10n.settingDataTitle,
                      l10n.settingDataSub,
                    ),
                    const SizedBox(height: 16),

                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: () => _exportData(context, plans, l10n),
                        icon: const Icon(Icons.save_outlined, size: 18),
                        label: Text(l10n.btnExport),
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFF4A90D9),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10)),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          textStyle: const TextStyle(
                              fontSize: 14, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),

                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () => _importData(context, plans, l10n),
                        icon: const Icon(Icons.folder_open_outlined, size: 18),
                        label: Text(l10n.btnImport),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFF4A90D9),
                          side: const BorderSide(
                              color: Color(0xFF4A90D9), width: 1.5),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10)),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          textStyle: const TextStyle(
                              fontSize: 14, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      l10n.exportNote,
                      style: const TextStyle(
                          fontSize: 11, color: Color(0xFFAAAAAA)),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // ── 섹션 5: 앱 정보 ─────────────────────────
              _sectionHeader(l10n.sectionAppInfo),
              const SizedBox(height: 12),
              _card(
                child: Column(
                  children: [
                    _infoRow(l10n.appInfoName, l10n.appTitle),
                    const Divider(height: 20, color: Color(0xFFEEEEEE)),
                    _infoRow(l10n.appInfoVersion, l10n.appInfoVersionValue),
                  ],
                ),
              ),

              const SizedBox(height: 32),
            ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ── 언어 버튼 ─────────────────────────────────────────
  Widget _langBtn({
    required String label,
    String? flag,
    IconData? icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected
                ? const Color(0xFF4A90D9)
                : const Color(0xFFF0F0F0),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isSelected
                  ? const Color(0xFF4A90D9)
                  : const Color(0xFFDDDDDD),
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (flag != null)
                Text(flag, style: const TextStyle(fontSize: 20))
              else if (icon != null)
                Icon(icon,
                    size: 20,
                    color: isSelected
                        ? Colors.white
                        : const Color(0xFF888888)),
              const SizedBox(height: 4),
              Text(
                label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: isSelected ? Colors.white : const Color(0xFF555555),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── 공통 위젯 헬퍼 ────────────────────────────────────

  Widget _sectionHeader(String title) {
    return Row(
      children: [
        Container(
          width: 3,
          height: 14,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF1E88E5), Color(0xFF1A237E)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: Color(0xFF1B3A4B),
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }

  Widget _card({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFEEEEEE)),
        boxShadow: const [
          BoxShadow(
              color: Color(0x08000000),
              blurRadius: 4,
              offset: Offset(0, 2))
        ],
      ),
      child: child,
    );
  }

  Widget _settingTitle(IconData icon, String title, String subtitle) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: const Color(0xFF4A90D9)),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF333333),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFF999999),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _infoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: const TextStyle(fontSize: 14, color: Color(0xFF555555))),
        Text(value,
            style: const TextStyle(
                fontSize: 14,
                color: Color(0xFF888888),
                fontWeight: FontWeight.w500)),
      ],
    );
  }

  // ── 내보내기 (SAF 방식 - 모든 폴더 선택 가능) ──────────
  Future<void> _exportData(
      BuildContext context, PlanProvider plans, AppLocalizations l10n) async {
    try {
      final data = plans.exportData();
      final jsonStr = const JsonEncoder.withIndent('  ').convert(data);
      final planCount = plans.getAllPlans().length;

      final timestamp = DateTime.now()
          .toString()
          .replaceAll(RegExp(r'[: .]'), '-')
          .substring(0, 19);
      final fileName = 'planmaster_backup_$timestamp.json';

      // SAF 방식: 사용자가 저장 위치 직접 선택 (다운로드 포함 모든 폴더)
      final String? savedPath = await FilePicker.platform.saveFile(
        dialogTitle: l10n.exportDialogTitle,
        fileName: fileName,
        type: FileType.custom,
        allowedExtensions: ['json'],
        bytes: const Utf8Encoder().convert(jsonStr),
      );

      if (savedPath == null) return; // 사용자가 취소

      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.exportSuccess(planCount),
                style: const TextStyle(
                    fontWeight: FontWeight.bold, fontSize: 13),
              ),
              const SizedBox(height: 2),
              Text(fileName, style: const TextStyle(fontSize: 11)),
            ],
          ),
          backgroundColor: const Color(0xFF1E88E5),
          duration: const Duration(seconds: 4),
          action: SnackBarAction(
            label: l10n.exportCopyPath,
            textColor: Colors.white,
            onPressed: () =>
                Clipboard.setData(ClipboardData(text: savedPath)),
          ),
        ),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.exportFail(e.toString())),
          backgroundColor: const Color(0xFFE85D5D),
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  // ── 가져오기 ──────────────────────────────────────────
  Future<void> _importData(
      BuildContext context, PlanProvider plans, AppLocalizations l10n) async {
    try {
      final FilePickerResult? result =
          await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
        dialogTitle: l10n.importDialogTitle,
        allowMultiple: false,
      );

      if (result == null || result.files.isEmpty) return;

      final pickedFile = result.files.first;
      final filePath = pickedFile.path;
      if (filePath == null) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(l10n.importNoPath),
              backgroundColor: const Color(0xFFE85D5D),
            ),
          );
        }
        return;
      }

      if (context.mounted) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (ctx) => Center(
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CircularProgressIndicator(
                      color: Color(0xFF4A90D9),
                    ),
                    const SizedBox(height: 16),
                    Text(l10n.importLoading),
                  ],
                ),
              ),
            ),
          ),
        );
      }

      final file = File(filePath);
      final content = await file.readAsString();
      final jsonData = jsonDecode(content) as Map<String, dynamic>;
      final count = await plans.importData(jsonData);

      if (context.mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              l10n.importSuccess(count, pickedFile.name),
              style: const TextStyle(fontSize: 13),
            ),
            backgroundColor: const Color(0xFF4A90D9),
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } on FormatException {
      if (context.mounted) {
        try { Navigator.of(context).pop(); } catch (_) {}
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.importFormatError),
            backgroundColor: const Color(0xFFE85D5D),
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        try { Navigator.of(context).pop(); } catch (_) {}
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.importFail(e.toString())),
            backgroundColor: const Color(0xFFE85D5D),
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }
}
