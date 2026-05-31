import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/settings_provider.dart';
import '../providers/plan_provider.dart';
import '../utils/notification_service.dart';
import '../utils/date_utils.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer2<SettingsProvider, PlanProvider>(
      builder: (context, settings, plans, _) {
        final bgColor = settings.bgColor;

        return Scaffold(
          backgroundColor: bgColor,
          appBar: AppBar(
            backgroundColor: bgColor,
            elevation: 0,
            title: const Text(
              '설정',
              style: TextStyle(
                color: Color(0xFF333333),
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // ── 섹션 1: 화면 설정 ──────────────────────
              _sectionHeader('화면 설정'),
              const SizedBox(height: 12),

              // 배경색 변경
              _card(
                bgColor: bgColor,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _settingTitle(
                      Icons.color_lens_outlined,
                      '배경색',
                      '앱 전체 배경색을 변경합니다',
                    ),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: List.generate(
                        SettingsProvider.bgColorOptions.length,
                        (i) {
                          final isSelected = settings.bgColorIndex == i;
                          return GestureDetector(
                            onTap: () => settings.setBgColor(i),
                            child: Column(
                              children: [
                                AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: SettingsProvider.bgColorOptions[i],
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: isSelected
                                          ? const Color(0xFF4A90D9)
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
                                      ? const Icon(Icons.check,
                                          size: 18,
                                          color: Color(0xFF4A90D9))
                                      : null,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  SettingsProvider.bgColorNames[i],
                                  style: TextStyle(
                                    fontSize: 10,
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

              // 폰트 크기 변경
              _card(
                bgColor: bgColor,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _settingTitle(
                      Icons.text_fields_outlined,
                      '글자 크기',
                      '앱 전체 글자 크기를 조절합니다',
                    ),
                    const SizedBox(height: 14),
                    // 미리보기 텍스트
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF5F8FF),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '부동산 매물 분석 완료',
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
                                        fontSize: 12 +
                                            i * 3.0,
                                        fontWeight: FontWeight.bold,
                                        color: isSelected
                                            ? Colors.white
                                            : const Color(0xFF555555),
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      SettingsProvider.fontSizeNames[i],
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

              // ── 섹션 2: 알림 설정 ──────────────────────
              _sectionHeader('알림 설정'),
              const SizedBox(height: 12),

              // 잠금화면 해제 시 알림
              _card(
                bgColor: bgColor,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _settingTitle(
                            Icons.lock_open_outlined,
                            '잠금 해제 시 알림',
                            '화면 잠금 해제 시 이번 주 계획을\n상단 알림바에 표시합니다',
                          ),
                        ),
                        Switch(
                          value: settings.lockNotifyEnabled,
                          activeThumbColor: const Color(0xFF4A90D9),
                          activeTrackColor: const Color(0xFFB3D4F5),
                          onChanged: (val) async {
                            if (val) {
                              // 알림 권한 요청
                              final granted = await NotificationService()
                                  .requestPermission();
                              if (granted || true) {
                                // Web은 항상 허용 처리
                                await settings.setLockNotify(true);
                                // 즉시 상주 알림 표시
                                await _showCurrentWeekNotification(
                                    plans, settings);
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                          '✅ 잠금 해제 알림이 활성화되었습니다'),
                                      backgroundColor: Color(0xFF4A90D9),
                                      duration: Duration(seconds: 2),
                                    ),
                                  );
                                }
                              }
                            } else {
                              await settings.setLockNotify(false);
                              await NotificationService()
                                  .cancelPersistentNotification();
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('알림이 비활성화되었습니다'),
                                    duration: Duration(seconds: 2),
                                  ),
                                );
                              }
                            }
                          },
                        ),
                      ],
                    ),
                    if (settings.lockNotifyEnabled) ...[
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
                                size: 16, color: Color(0xFF4A90D9)),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                '안드로이드 앱에서 화면 잠금 해제 시 상단 알림바에\n이번 주 달성 현황이 표시됩니다',
                                style: TextStyle(
                                  fontSize: 11 * settings.fontScale,
                                  color: const Color(0xFF4A90D9),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      // 지금 알림 테스트 버튼
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            await _showCurrentWeekNotification(
                                plans, settings);
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('알림을 전송했습니다'),
                                  duration: Duration(seconds: 1),
                                ),
                              );
                            }
                          },
                          icon: const Icon(Icons.notifications_active_outlined,
                              size: 16),
                          label: Text(
                            '알림 테스트',
                            style: TextStyle(
                                fontSize: 13 * settings.fontScale),
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFF4A90D9),
                            side: const BorderSide(color: Color(0xFF4A90D9)),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // ── 섹션 3: 앱 정보 ─────────────────────────
              _sectionHeader('앱 정보'),
              const SizedBox(height: 12),
              _card(
                bgColor: bgColor,
                child: Column(
                  children: [
                    _infoRow('앱 이름', 'Plan Master'),
                    const Divider(height: 20, color: Color(0xFFEEEEEE)),
                    _infoRow('버전', '1.0.0'),
                    const Divider(height: 20, color: Color(0xFFEEEEEE)),
                    _infoRow('데이터 저장', '기기 내 로컬 저장'),
                  ],
                ),
              ),

              const SizedBox(height: 32),
            ],
          ),
        );
      },
    );
  }

  Widget _sectionHeader(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        color: Color(0xFF4A90D9),
        letterSpacing: 0.5,
      ),
    );
  }

  Widget _card({required Widget child, required Color bgColor}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFEEEEEE)),
        boxShadow: const [
          BoxShadow(
              color: Color(0x08000000), blurRadius: 4, offset: Offset(0, 2))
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
        Text(
          label,
          style: const TextStyle(fontSize: 14, color: Color(0xFF555555)),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            color: Color(0xFF888888),
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Future<void> _showCurrentWeekNotification(
      PlanProvider plans, SettingsProvider settings) async {
    final weekKey =
        AppDateUtils.getWeekKey(AppDateUtils.getCurrentWeekStart());
    final plan = plans.getWeeklyPlan(weekKey);
    final weekLabel =
        AppDateUtils.getShortWeekLabel(AppDateUtils.getCurrentWeekStart());

    await NotificationService().showPersistentNotification(
      weekLabel: weekLabel,
      achievedScore: plan?.achievedScore ?? 0,
      totalScore: plan?.totalScore ?? 0,
    );
  }
}
