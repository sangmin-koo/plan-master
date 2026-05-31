import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'models/plan_item.dart';
import 'models/weekly_plan.dart';
import 'providers/plan_provider.dart';
import 'providers/settings_provider.dart';
import 'utils/notification_service.dart';
import 'widgets/main_scaffold.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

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
            title: 'Plan Master',
            debugShowCheckedModeBanner: false,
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
                seedColor: const Color(0xFF4A90D9),
                brightness: Brightness.light,
              ),
              // 배경색 전체 적용
              scaffoldBackgroundColor: settings.bgColor,
              appBarTheme: AppBarTheme(
                backgroundColor: settings.bgColor,
                elevation: 0,
                iconTheme: const IconThemeData(color: Color(0xFF333333)),
              ),
              cardTheme: CardThemeData(
                color: Colors.white,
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
