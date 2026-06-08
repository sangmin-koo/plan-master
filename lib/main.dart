import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'l10n/app_localizations.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'package:timezone/data/latest_all.dart' as tzData;
import 'models/plan_item.dart';
import 'models/weekly_plan.dart';
import 'providers/plan_provider.dart';
import 'providers/settings_provider.dart';
import 'utils/notification_service.dart';
import 'widgets/main_scaffold.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // timezone 초기화
  tzData.initializeTimeZones();

  // Hive 초기화
  await Hive.initFlutter();
  Hive.registerAdapter(PlanItemAdapter());
  Hive.registerAdapter(WeeklyPlanAdapter());

  // 알림 서비스 초기화
  await NotificationService().init();

  runApp(const PlanMasterApp());
}

class PlanMasterApp extends StatelessWidget {
  const PlanMasterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => PlanProvider()..init()),
        ChangeNotifierProvider(create: (_) => SettingsProvider()..init()),
      ],
      child: Consumer<SettingsProvider>(
        builder: (context, settings, _) {
          return MaterialApp(
            title: '이번주 할일',
            debugShowCheckedModeBanner: false,
            // 다국어 지원
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: const [
              Locale('ko'),
              Locale('en'),
            ],
            // null = 기기 언어 자동 감지, 값 있으면 수동 설정
            locale: settings.locale,
            // 폰트 크기 스케일 전체 적용
            builder: (context, child) {
              return MediaQuery(
                data: MediaQuery.of(context).copyWith(
                  textScaler: TextScaler.linear(settings.fontScale),
                ),
                child: child!,
              );
            },
            theme: ThemeData(
              colorScheme: ColorScheme.fromSeed(
                seedColor: const Color(0xFF1565C0),
                brightness: Brightness.light,
              ),
              scaffoldBackgroundColor: settings.bgColor,
              appBarTheme: AppBarTheme(
                backgroundColor: settings.bgColor,
                elevation: 0,
                iconTheme:
                    const IconThemeData(color: Colors.white),
              ),
              cardTheme: const CardThemeData(
                color: Colors.white,
                elevation: 0,
              ),
              useMaterial3: true,
            ),
            home: const MainScaffold(),
          );
        },
      ),
    );
  }
}
