// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Korean (`ko`).
class AppLocalizationsKo extends AppLocalizations {
  AppLocalizationsKo([String locale = 'ko']) : super(locale);

  @override
  String get appTitle => '이번주 할일';

  @override
  String get navPlan => '계획';

  @override
  String get navHistory => '내역';

  @override
  String get navStats => '통계';

  @override
  String get navSettings => '설정';

  @override
  String get prevWeek => '이전주';

  @override
  String get thisWeek => '이번주';

  @override
  String get nextWeek => '다음주';

  @override
  String weekLabel(int year, int month, int week) {
    return '$year년 $month월 $week주차';
  }

  @override
  String get weekLabelPassed => '지난주';

  @override
  String get weekLabelCurrent => '이번주';

  @override
  String get weekLabelNext => '다음주';

  @override
  String get emptyPlanTitle => '이번 주 계획이 없습니다';

  @override
  String get emptyPlanSubtitle => '+ 버튼을 눌러 계획을 추가하세요';

  @override
  String get copyPrevWeekPlan => '이전 주 계획 복사';

  @override
  String scoreAchieved(int achieved, int total) {
    return '달성: $achieved/$total점 ✓';
  }

  @override
  String scoreNotAchieved(int total) {
    return '미달성: 0/$total점';
  }

  @override
  String scorePartial(int achieved, int total) {
    return '부분달성: $achieved/$total점';
  }

  @override
  String scoreTargetLabel(int score) {
    return '$score점';
  }

  @override
  String get scoreInputBtn => '입력';

  @override
  String get lockTooltip => '주간이 시작된 후 입력 가능';

  @override
  String get menuEdit => '수정';

  @override
  String get menuDelete => '삭제';

  @override
  String get menuResetScore => '점수 초기화';

  @override
  String get scoreInputTitle => '달성 점수 입력';

  @override
  String scoreRangeLabel(int max) {
    return '0점  ~  $max점';
  }

  @override
  String get scoreGoalLabel => '(목표)';

  @override
  String get quickBtnZero => '0점\n미달성';

  @override
  String quickBtnHalf(int half) {
    return '$half점\n절반';
  }

  @override
  String quickBtnFull(int score) {
    return '$score점\n목표달성';
  }

  @override
  String get btnCancel => '취소';

  @override
  String get btnReset => '초기화';

  @override
  String get btnSave => '저장';

  @override
  String get btnCopy => '복사';

  @override
  String get btnOverwrite => '덮어쓰기';

  @override
  String get copyDialogTitle => '이전 주 계획 복사';

  @override
  String get copyDialogSubtitle => '복사할 주차를 선택하세요\n(달성 점수는 초기화됩니다)';

  @override
  String planCount(int count, int total) {
    return '계획 $count개 · 총 $total점';
  }

  @override
  String get overwriteTitle => '계획 덮어쓰기';

  @override
  String get overwriteContent =>
      '이미 이번 주 계획이 있습니다.\n복사하면 기존 계획이 삭제됩니다.\n계속하시겠습니까?';

  @override
  String get copySuccess => '✅ 계획을 복사했습니다';

  @override
  String get copyNoPrev => '복사할 이전 주 계획이 없습니다';

  @override
  String get copyEmpty => '복사할 계획이 없습니다';

  @override
  String get scoreSummaryAchieved => '달성 점수';

  @override
  String get scoreSummaryTarget => '목표 점수';

  @override
  String scoreInputCount(int input, int total) {
    return '($input/$total개 입력됨)';
  }

  @override
  String achievementRate(String rate) {
    return '달성률 $rate%';
  }

  @override
  String get deletePlanTitle => '계획 삭제';

  @override
  String get deletePlanContent => '이 계획을 삭제하시겠습니까?';

  @override
  String get addPlanTitle => '계획 추가';

  @override
  String get editPlanTitle => '계획 수정';

  @override
  String get planContentLabel => '계획 내용';

  @override
  String get planContentHint => '이번 주 계획을 입력하세요';

  @override
  String get priorityLabel => '우선순위';

  @override
  String get scoreLabel => '점수';

  @override
  String get scoreMin => '1점';

  @override
  String get scoreMax => '100점';

  @override
  String get btnAddPlan => '계획 추가';

  @override
  String get btnEditDone => '수정 완료';

  @override
  String get planEmptyError => '계획 내용을 입력해주세요';

  @override
  String get historyTitle => '내역';

  @override
  String get noWeeksInMonth => '해당 월에 주차가 없습니다';

  @override
  String get selectWeekHint => '주차를 선택하면 내역을 볼 수 있어요';

  @override
  String weekChipLabel(int week) {
    return '$week주차';
  }

  @override
  String inputCountLabel(int input, int total) {
    return '$input/$total개 입력됨';
  }

  @override
  String historyScoreAchieved(int achieved, int total) {
    return '달성 $achieved/$total점';
  }

  @override
  String historyScoreNotAchieved(int total) {
    return '미달성 0/$total점';
  }

  @override
  String historyScorePartial(int achieved, int total) {
    return '부분달성 $achieved/$total점';
  }

  @override
  String get statsTitle => '통계';

  @override
  String get statsPeriodMonth => '월별';

  @override
  String get statsPeriodQuarter => '분기';

  @override
  String get statsPeriodYear => '연도';

  @override
  String statsYearMonth(int year, int month) {
    return '$year년 $month월';
  }

  @override
  String get statsTotalAchieved => '총 달성점수';

  @override
  String get statsAvgRate => '평균 달성률';

  @override
  String get statsMaxScore => '최고 점수';

  @override
  String get statsNoData => '데이터가 없습니다';

  @override
  String get statsNoDataSub => '계획을 작성하고 체크하면 통계가 생성됩니다';

  @override
  String get statsWeeklyScore => '주간 달성 점수';

  @override
  String get statsLegendTarget => '목표 점수';

  @override
  String get statsLegendAchieved => '달성 점수';

  @override
  String statsWeekLabel(int week) {
    return '$week주';
  }

  @override
  String get settingsTitle => '설정';

  @override
  String get sectionDisplay => '화면 설정';

  @override
  String get sectionNotification => '알림 설정';

  @override
  String get sectionData => '데이터';

  @override
  String get sectionAppInfo => '앱 정보';

  @override
  String get sectionLanguage => '언어';

  @override
  String get settingBgColor => '배경색';

  @override
  String get settingBgColorSub => '앱 전체 배경색을 변경합니다';

  @override
  String get settingFontSize => '글자 크기';

  @override
  String get settingFontSizeSub => '앱 전체 글자 크기를 조절합니다';

  @override
  String get fontSizeSmall => '작게';

  @override
  String get fontSizeNormal => '보통';

  @override
  String get fontSizeLarge => '크게';

  @override
  String get fontSizeXLarge => '매우 크게';

  @override
  String get fontPreviewText => '이번주 계획';

  @override
  String get settingResultNotify => '결과 입력 알림';

  @override
  String get settingResultNotifySub => '주 시작일 오전 7시에\n결과 입력 알림을 보냅니다';

  @override
  String get notifyEnabled => '✅ 결과 입력 알림이 활성화되었습니다';

  @override
  String get notifyDisabled => '결과 입력 알림이 비활성화되었습니다';

  @override
  String get notifyPermissionNeeded => '알림 권한이 필요합니다. 앱 설정에서 허용해주세요';

  @override
  String get settingAutoOpen => '앱 자동 열기';

  @override
  String get settingAutoOpenSub => '휴대폰 화면을 켤 때\n계획 화면을 자동으로 표시합니다';

  @override
  String get autoOpenEnabled => '✅ 앱 자동 열기가 활성화되었습니다';

  @override
  String get autoOpenDisabled => '앱 자동 열기가 비활성화되었습니다';

  @override
  String get autoOpenInfo =>
      '화면이 켜질 때 이번주 할일 앱이 자동으로 열립니다\n(Android 기기에서 동작합니다)';

  @override
  String get settingDataTitle => '데이터 내보내기 / 가져오기';

  @override
  String get settingDataSub => 'JSON 파일로 백업 및 복원합니다';

  @override
  String get btnExport => '내보내기  (폴더 선택 후 저장)';

  @override
  String get btnImport => '가져오기  (파일 직접 선택)';

  @override
  String get exportNote =>
      '※ 내보내기: 저장 폴더를 직접 선택합니다\n※ 가져오기: JSON 백업 파일을 직접 선택합니다\n※ 가져오기 시 같은 주차 데이터는 덮어쓰여집니다';

  @override
  String exportSuccess(int count) {
    return '✅ 저장 완료  ($count주)';
  }

  @override
  String get exportCopyPath => '경로 복사';

  @override
  String exportFail(String error) {
    return '❌ 저장 실패: $error';
  }

  @override
  String get importLoading => '데이터 가져오는 중...';

  @override
  String importSuccess(int count, String fileName) {
    return '✅ $count주 데이터를 가져왔습니다\n파일: $fileName';
  }

  @override
  String get importFormatError =>
      '❌ 파일 형식이 올바르지 않습니다\n이번주 할일 백업 파일(.json)을 선택해주세요';

  @override
  String importFail(String error) {
    return '❌ 가져오기 실패: $error';
  }

  @override
  String get importNoPath => '❌ 파일 경로를 가져올 수 없습니다';

  @override
  String get exportDialogTitle => '백업 파일을 저장할 폴더를 선택하세요';

  @override
  String get importDialogTitle => '이번주 할일 백업 파일(.json)을 선택하세요';

  @override
  String get appInfoName => '앱 이름';

  @override
  String get appInfoVersion => '버전';

  @override
  String get appInfoVersionValue => '1.1.0';

  @override
  String get settingLanguage => '언어 설정';

  @override
  String get settingLanguageSub => '앱에서 사용할 언어를 선택합니다';

  @override
  String get langKorean => '한국어';

  @override
  String get langEnglish => 'English';

  @override
  String get langSystem => '시스템 기본';
}
