import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ko.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ko')
  ];

  /// 앱 이름
  ///
  /// In ko, this message translates to:
  /// **'이번주 할일'**
  String get appTitle;

  /// 하단 탭 - 계획
  ///
  /// In ko, this message translates to:
  /// **'계획'**
  String get navPlan;

  /// 하단 탭 - 내역
  ///
  /// In ko, this message translates to:
  /// **'내역'**
  String get navHistory;

  /// 하단 탭 - 통계
  ///
  /// In ko, this message translates to:
  /// **'통계'**
  String get navStats;

  /// 하단 탭 - 설정
  ///
  /// In ko, this message translates to:
  /// **'설정'**
  String get navSettings;

  /// 이전주 버튼
  ///
  /// In ko, this message translates to:
  /// **'이전주'**
  String get prevWeek;

  /// 이번주 버튼
  ///
  /// In ko, this message translates to:
  /// **'이번주'**
  String get thisWeek;

  /// 다음주 버튼
  ///
  /// In ko, this message translates to:
  /// **'다음주'**
  String get nextWeek;

  /// 주차 헤더
  ///
  /// In ko, this message translates to:
  /// **'{year}년 {month}월 {week}주차'**
  String weekLabel(int year, int month, int week);

  /// 지난주 뱃지
  ///
  /// In ko, this message translates to:
  /// **'지난주'**
  String get weekLabelPassed;

  /// 이번주 뱃지
  ///
  /// In ko, this message translates to:
  /// **'이번주'**
  String get weekLabelCurrent;

  /// 다음주 뱃지
  ///
  /// In ko, this message translates to:
  /// **'다음주'**
  String get weekLabelNext;

  /// 빈 상태 제목
  ///
  /// In ko, this message translates to:
  /// **'이번 주 계획이 없습니다'**
  String get emptyPlanTitle;

  /// 빈 상태 설명
  ///
  /// In ko, this message translates to:
  /// **'+ 버튼을 눌러 계획을 추가하세요'**
  String get emptyPlanSubtitle;

  /// 이전 주 계획 복사 버튼
  ///
  /// In ko, this message translates to:
  /// **'이전 주 계획 복사'**
  String get copyPrevWeekPlan;

  /// 달성 점수 표시
  ///
  /// In ko, this message translates to:
  /// **'달성: {achieved}/{total}점 ✓'**
  String scoreAchieved(int achieved, int total);

  /// 미달성 표시
  ///
  /// In ko, this message translates to:
  /// **'미달성: 0/{total}점'**
  String scoreNotAchieved(int total);

  /// 부분달성 표시
  ///
  /// In ko, this message translates to:
  /// **'부분달성: {achieved}/{total}점'**
  String scorePartial(int achieved, int total);

  /// 목표 점수 칩
  ///
  /// In ko, this message translates to:
  /// **'{score}점'**
  String scoreTargetLabel(int score);

  /// 점수 입력 버튼
  ///
  /// In ko, this message translates to:
  /// **'입력'**
  String get scoreInputBtn;

  /// 잠금 툴팁
  ///
  /// In ko, this message translates to:
  /// **'주간이 시작된 후 입력 가능'**
  String get lockTooltip;

  /// 팝업 메뉴 - 수정
  ///
  /// In ko, this message translates to:
  /// **'수정'**
  String get menuEdit;

  /// 팝업 메뉴 - 삭제
  ///
  /// In ko, this message translates to:
  /// **'삭제'**
  String get menuDelete;

  /// 팝업 메뉴 - 점수 초기화
  ///
  /// In ko, this message translates to:
  /// **'점수 초기화'**
  String get menuResetScore;

  /// 달성 점수 입력 다이얼로그 제목
  ///
  /// In ko, this message translates to:
  /// **'달성 점수 입력'**
  String get scoreInputTitle;

  /// 점수 범위 표시
  ///
  /// In ko, this message translates to:
  /// **'0점  ~  {max}점'**
  String scoreRangeLabel(int max);

  /// 목표 레이블
  ///
  /// In ko, this message translates to:
  /// **'(목표)'**
  String get scoreGoalLabel;

  /// 퀵버튼 - 미달성
  ///
  /// In ko, this message translates to:
  /// **'0점\n미달성'**
  String get quickBtnZero;

  /// 퀵버튼 - 절반
  ///
  /// In ko, this message translates to:
  /// **'{half}점\n절반'**
  String quickBtnHalf(int half);

  /// 퀵버튼 - 목표달성
  ///
  /// In ko, this message translates to:
  /// **'{score}점\n목표달성'**
  String quickBtnFull(int score);

  /// 취소 버튼
  ///
  /// In ko, this message translates to:
  /// **'취소'**
  String get btnCancel;

  /// 초기화 버튼
  ///
  /// In ko, this message translates to:
  /// **'초기화'**
  String get btnReset;

  /// 저장 버튼
  ///
  /// In ko, this message translates to:
  /// **'저장'**
  String get btnSave;

  /// 복사 버튼
  ///
  /// In ko, this message translates to:
  /// **'복사'**
  String get btnCopy;

  /// 덮어쓰기 버튼
  ///
  /// In ko, this message translates to:
  /// **'덮어쓰기'**
  String get btnOverwrite;

  /// 복사 다이얼로그 제목
  ///
  /// In ko, this message translates to:
  /// **'이전 주 계획 복사'**
  String get copyDialogTitle;

  /// 복사 다이얼로그 설명
  ///
  /// In ko, this message translates to:
  /// **'복사할 주차를 선택하세요\n(달성 점수는 초기화됩니다)'**
  String get copyDialogSubtitle;

  /// 계획 개수 표시
  ///
  /// In ko, this message translates to:
  /// **'계획 {count}개 · 총 {total}점'**
  String planCount(int count, int total);

  /// 덮어쓰기 다이얼로그 제목
  ///
  /// In ko, this message translates to:
  /// **'계획 덮어쓰기'**
  String get overwriteTitle;

  /// 덮어쓰기 다이얼로그 내용
  ///
  /// In ko, this message translates to:
  /// **'이미 이번 주 계획이 있습니다.\n복사하면 기존 계획이 삭제됩니다.\n계속하시겠습니까?'**
  String get overwriteContent;

  /// 복사 성공 메시지
  ///
  /// In ko, this message translates to:
  /// **'✅ 계획을 복사했습니다'**
  String get copySuccess;

  /// 복사할 계획 없음
  ///
  /// In ko, this message translates to:
  /// **'복사할 이전 주 계획이 없습니다'**
  String get copyNoPrev;

  /// 복사 대상 없음
  ///
  /// In ko, this message translates to:
  /// **'복사할 계획이 없습니다'**
  String get copyEmpty;

  /// 하단 카드 - 달성 점수
  ///
  /// In ko, this message translates to:
  /// **'달성 점수'**
  String get scoreSummaryAchieved;

  /// 하단 카드 - 목표 점수
  ///
  /// In ko, this message translates to:
  /// **'목표 점수'**
  String get scoreSummaryTarget;

  /// 입력 개수
  ///
  /// In ko, this message translates to:
  /// **'({input}/{total}개 입력됨)'**
  String scoreInputCount(int input, int total);

  /// 달성률 표시
  ///
  /// In ko, this message translates to:
  /// **'달성률 {rate}%'**
  String achievementRate(String rate);

  /// 삭제 다이얼로그 제목
  ///
  /// In ko, this message translates to:
  /// **'계획 삭제'**
  String get deletePlanTitle;

  /// 삭제 다이얼로그 내용
  ///
  /// In ko, this message translates to:
  /// **'이 계획을 삭제하시겠습니까?'**
  String get deletePlanContent;

  /// 계획 추가 화면 제목
  ///
  /// In ko, this message translates to:
  /// **'계획 추가'**
  String get addPlanTitle;

  /// 계획 수정 화면 제목
  ///
  /// In ko, this message translates to:
  /// **'계획 수정'**
  String get editPlanTitle;

  /// 계획 내용 레이블
  ///
  /// In ko, this message translates to:
  /// **'계획 내용'**
  String get planContentLabel;

  /// 계획 내용 힌트
  ///
  /// In ko, this message translates to:
  /// **'이번 주 계획을 입력하세요'**
  String get planContentHint;

  /// 우선순위 레이블
  ///
  /// In ko, this message translates to:
  /// **'우선순위'**
  String get priorityLabel;

  /// 점수 레이블
  ///
  /// In ko, this message translates to:
  /// **'점수'**
  String get scoreLabel;

  /// 최소 점수
  ///
  /// In ko, this message translates to:
  /// **'1점'**
  String get scoreMin;

  /// 최대 점수
  ///
  /// In ko, this message translates to:
  /// **'100점'**
  String get scoreMax;

  /// 계획 추가 버튼
  ///
  /// In ko, this message translates to:
  /// **'계획 추가'**
  String get btnAddPlan;

  /// 수정 완료 버튼
  ///
  /// In ko, this message translates to:
  /// **'수정 완료'**
  String get btnEditDone;

  /// 계획 내용 빈값 오류
  ///
  /// In ko, this message translates to:
  /// **'계획 내용을 입력해주세요'**
  String get planEmptyError;

  /// 내역 화면 제목
  ///
  /// In ko, this message translates to:
  /// **'내역'**
  String get historyTitle;

  /// 주차 없음 메시지
  ///
  /// In ko, this message translates to:
  /// **'해당 월에 주차가 없습니다'**
  String get noWeeksInMonth;

  /// 주차 선택 안내
  ///
  /// In ko, this message translates to:
  /// **'주차를 선택하면 내역을 볼 수 있어요'**
  String get selectWeekHint;

  /// 주차 칩 레이블
  ///
  /// In ko, this message translates to:
  /// **'{week}주차'**
  String weekChipLabel(int week);

  /// 입력 개수 레이블
  ///
  /// In ko, this message translates to:
  /// **'{input}/{total}개 입력됨'**
  String inputCountLabel(int input, int total);

  /// 내역 달성 표시
  ///
  /// In ko, this message translates to:
  /// **'달성 {achieved}/{total}점'**
  String historyScoreAchieved(int achieved, int total);

  /// 내역 미달성 표시
  ///
  /// In ko, this message translates to:
  /// **'미달성 0/{total}점'**
  String historyScoreNotAchieved(int total);

  /// 내역 부분달성 표시
  ///
  /// In ko, this message translates to:
  /// **'부분달성 {achieved}/{total}점'**
  String historyScorePartial(int achieved, int total);

  /// 통계 화면 제목
  ///
  /// In ko, this message translates to:
  /// **'통계'**
  String get statsTitle;

  /// 통계 기간 - 월별
  ///
  /// In ko, this message translates to:
  /// **'월별'**
  String get statsPeriodMonth;

  /// 통계 기간 - 분기
  ///
  /// In ko, this message translates to:
  /// **'분기'**
  String get statsPeriodQuarter;

  /// 통계 기간 - 연도
  ///
  /// In ko, this message translates to:
  /// **'연도'**
  String get statsPeriodYear;

  /// 연월 표시
  ///
  /// In ko, this message translates to:
  /// **'{year}년 {month}월'**
  String statsYearMonth(int year, int month);

  /// 총 달성점수
  ///
  /// In ko, this message translates to:
  /// **'총 달성점수'**
  String get statsTotalAchieved;

  /// 평균 달성률
  ///
  /// In ko, this message translates to:
  /// **'평균 달성률'**
  String get statsAvgRate;

  /// 최고 점수
  ///
  /// In ko, this message translates to:
  /// **'최고 점수'**
  String get statsMaxScore;

  /// 데이터 없음
  ///
  /// In ko, this message translates to:
  /// **'데이터가 없습니다'**
  String get statsNoData;

  /// 데이터 없음 설명
  ///
  /// In ko, this message translates to:
  /// **'계획을 작성하고 체크하면 통계가 생성됩니다'**
  String get statsNoDataSub;

  /// 그래프 제목
  ///
  /// In ko, this message translates to:
  /// **'주간 달성 점수'**
  String get statsWeeklyScore;

  /// 범례 - 목표 점수
  ///
  /// In ko, this message translates to:
  /// **'목표 점수'**
  String get statsLegendTarget;

  /// 범례 - 달성 점수
  ///
  /// In ko, this message translates to:
  /// **'달성 점수'**
  String get statsLegendAchieved;

  /// 그래프 X축 주차
  ///
  /// In ko, this message translates to:
  /// **'{week}주'**
  String statsWeekLabel(int week);

  /// 설정 화면 제목
  ///
  /// In ko, this message translates to:
  /// **'설정'**
  String get settingsTitle;

  /// 섹션 - 화면 설정
  ///
  /// In ko, this message translates to:
  /// **'화면 설정'**
  String get sectionDisplay;

  /// 섹션 - 알림 설정
  ///
  /// In ko, this message translates to:
  /// **'알림 설정'**
  String get sectionNotification;

  /// 섹션 - 데이터
  ///
  /// In ko, this message translates to:
  /// **'데이터'**
  String get sectionData;

  /// 섹션 - 앱 정보
  ///
  /// In ko, this message translates to:
  /// **'앱 정보'**
  String get sectionAppInfo;

  /// 섹션 - 언어
  ///
  /// In ko, this message translates to:
  /// **'언어'**
  String get sectionLanguage;

  /// 배경색 설정 제목
  ///
  /// In ko, this message translates to:
  /// **'배경색'**
  String get settingBgColor;

  /// 배경색 설정 설명
  ///
  /// In ko, this message translates to:
  /// **'앱 전체 배경색을 변경합니다'**
  String get settingBgColorSub;

  /// 글자 크기 설정 제목
  ///
  /// In ko, this message translates to:
  /// **'글자 크기'**
  String get settingFontSize;

  /// 글자 크기 설정 설명
  ///
  /// In ko, this message translates to:
  /// **'앱 전체 글자 크기를 조절합니다'**
  String get settingFontSizeSub;

  /// 폰트 크기 - 작게
  ///
  /// In ko, this message translates to:
  /// **'작게'**
  String get fontSizeSmall;

  /// 폰트 크기 - 보통
  ///
  /// In ko, this message translates to:
  /// **'보통'**
  String get fontSizeNormal;

  /// 폰트 크기 - 크게
  ///
  /// In ko, this message translates to:
  /// **'크게'**
  String get fontSizeLarge;

  /// 폰트 크기 - 매우 크게
  ///
  /// In ko, this message translates to:
  /// **'매우 크게'**
  String get fontSizeXLarge;

  /// 폰트 미리보기 텍스트
  ///
  /// In ko, this message translates to:
  /// **'이번주 계획'**
  String get fontPreviewText;

  /// 결과 알림 제목
  ///
  /// In ko, this message translates to:
  /// **'결과 입력 알림'**
  String get settingResultNotify;

  /// 결과 알림 설명
  ///
  /// In ko, this message translates to:
  /// **'주 시작일 오전 7시에\n결과 입력 알림을 보냅니다'**
  String get settingResultNotifySub;

  /// 알림 활성화 메시지
  ///
  /// In ko, this message translates to:
  /// **'✅ 결과 입력 알림이 활성화되었습니다'**
  String get notifyEnabled;

  /// 알림 비활성화 메시지
  ///
  /// In ko, this message translates to:
  /// **'결과 입력 알림이 비활성화되었습니다'**
  String get notifyDisabled;

  /// 알림 권한 필요 메시지
  ///
  /// In ko, this message translates to:
  /// **'알림 권한이 필요합니다. 앱 설정에서 허용해주세요'**
  String get notifyPermissionNeeded;

  /// 앱 자동 열기 제목
  ///
  /// In ko, this message translates to:
  /// **'앱 자동 열기'**
  String get settingAutoOpen;

  /// 앱 자동 열기 설명
  ///
  /// In ko, this message translates to:
  /// **'휴대폰 화면을 켤 때\n계획 화면을 자동으로 표시합니다'**
  String get settingAutoOpenSub;

  /// 자동 열기 활성화 메시지
  ///
  /// In ko, this message translates to:
  /// **'✅ 앱 자동 열기가 활성화되었습니다'**
  String get autoOpenEnabled;

  /// 자동 열기 비활성화 메시지
  ///
  /// In ko, this message translates to:
  /// **'앱 자동 열기가 비활성화되었습니다'**
  String get autoOpenDisabled;

  /// 자동 열기 안내 메시지
  ///
  /// In ko, this message translates to:
  /// **'화면이 켜질 때 이번주 할일 앱이 자동으로 열립니다\n(Android 기기에서 동작합니다)'**
  String get autoOpenInfo;

  /// 데이터 관리 제목
  ///
  /// In ko, this message translates to:
  /// **'데이터 내보내기 / 가져오기'**
  String get settingDataTitle;

  /// 데이터 관리 설명
  ///
  /// In ko, this message translates to:
  /// **'JSON 파일로 백업 및 복원합니다'**
  String get settingDataSub;

  /// 내보내기 버튼
  ///
  /// In ko, this message translates to:
  /// **'내보내기  (폴더 선택 후 저장)'**
  String get btnExport;

  /// 가져오기 버튼
  ///
  /// In ko, this message translates to:
  /// **'가져오기  (파일 직접 선택)'**
  String get btnImport;

  /// 내보내기/가져오기 안내
  ///
  /// In ko, this message translates to:
  /// **'※ 내보내기: 저장 폴더를 직접 선택합니다\n※ 가져오기: JSON 백업 파일을 직접 선택합니다\n※ 가져오기 시 같은 주차 데이터는 덮어쓰여집니다'**
  String get exportNote;

  /// 내보내기 성공 메시지
  ///
  /// In ko, this message translates to:
  /// **'✅ 저장 완료  ({count}주)'**
  String exportSuccess(int count);

  /// 경로 복사 버튼
  ///
  /// In ko, this message translates to:
  /// **'경로 복사'**
  String get exportCopyPath;

  /// 내보내기 실패 메시지
  ///
  /// In ko, this message translates to:
  /// **'❌ 저장 실패: {error}'**
  String exportFail(String error);

  /// 가져오기 로딩 메시지
  ///
  /// In ko, this message translates to:
  /// **'데이터 가져오는 중...'**
  String get importLoading;

  /// 가져오기 성공 메시지
  ///
  /// In ko, this message translates to:
  /// **'✅ {count}주 데이터를 가져왔습니다\n파일: {fileName}'**
  String importSuccess(int count, String fileName);

  /// 파일 형식 오류
  ///
  /// In ko, this message translates to:
  /// **'❌ 파일 형식이 올바르지 않습니다\n이번주 할일 백업 파일(.json)을 선택해주세요'**
  String get importFormatError;

  /// 가져오기 실패 메시지
  ///
  /// In ko, this message translates to:
  /// **'❌ 가져오기 실패: {error}'**
  String importFail(String error);

  /// 파일 경로 없음
  ///
  /// In ko, this message translates to:
  /// **'❌ 파일 경로를 가져올 수 없습니다'**
  String get importNoPath;

  /// 내보내기 폴더 선택 다이얼로그 제목
  ///
  /// In ko, this message translates to:
  /// **'백업 파일을 저장할 폴더를 선택하세요'**
  String get exportDialogTitle;

  /// 가져오기 파일 선택 다이얼로그 제목
  ///
  /// In ko, this message translates to:
  /// **'이번주 할일 백업 파일(.json)을 선택하세요'**
  String get importDialogTitle;

  /// 앱 이름 레이블
  ///
  /// In ko, this message translates to:
  /// **'앱 이름'**
  String get appInfoName;

  /// 버전 레이블
  ///
  /// In ko, this message translates to:
  /// **'버전'**
  String get appInfoVersion;

  /// 버전 값
  ///
  /// In ko, this message translates to:
  /// **'1.1.0'**
  String get appInfoVersionValue;

  /// 언어 설정 제목
  ///
  /// In ko, this message translates to:
  /// **'언어 설정'**
  String get settingLanguage;

  /// 언어 설정 설명
  ///
  /// In ko, this message translates to:
  /// **'앱에서 사용할 언어를 선택합니다'**
  String get settingLanguageSub;

  /// 한국어
  ///
  /// In ko, this message translates to:
  /// **'한국어'**
  String get langKorean;

  /// 영어
  ///
  /// In ko, this message translates to:
  /// **'English'**
  String get langEnglish;

  /// 시스템 기본 언어
  ///
  /// In ko, this message translates to:
  /// **'시스템 기본'**
  String get langSystem;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ko'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ko':
      return AppLocalizationsKo();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
