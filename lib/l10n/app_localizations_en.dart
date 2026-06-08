// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'This Week\'s Todo';

  @override
  String get navPlan => 'Plan';

  @override
  String get navHistory => 'History';

  @override
  String get navStats => 'Stats';

  @override
  String get navSettings => 'Settings';

  @override
  String get prevWeek => 'Prev';

  @override
  String get thisWeek => 'This Week';

  @override
  String get nextWeek => 'Next';

  @override
  String weekLabel(int year, int month, int week) {
    return '$year, $month/${week}w';
  }

  @override
  String get weekLabelPassed => 'Last Week';

  @override
  String get weekLabelCurrent => 'This Week';

  @override
  String get weekLabelNext => 'Next Week';

  @override
  String get emptyPlanTitle => 'No plans this week';

  @override
  String get emptyPlanSubtitle => 'Tap + to add a plan';

  @override
  String get copyPrevWeekPlan => 'Copy last week\'s plan';

  @override
  String scoreAchieved(int achieved, int total) {
    return 'Done: $achieved/${total}pts ✓';
  }

  @override
  String scoreNotAchieved(int total) {
    return 'Not done: 0/${total}pts';
  }

  @override
  String scorePartial(int achieved, int total) {
    return 'Partial: $achieved/${total}pts';
  }

  @override
  String scoreTargetLabel(int score) {
    return '${score}pts';
  }

  @override
  String get scoreInputBtn => 'Input';

  @override
  String get lockTooltip => 'Available after the week starts';

  @override
  String get menuEdit => 'Edit';

  @override
  String get menuDelete => 'Delete';

  @override
  String get menuResetScore => 'Reset score';

  @override
  String get scoreInputTitle => 'Enter achievement score';

  @override
  String scoreRangeLabel(int max) {
    return '0  ~  ${max}pts';
  }

  @override
  String get scoreGoalLabel => '(goal)';

  @override
  String get quickBtnZero => '0pts\nNot done';

  @override
  String quickBtnHalf(int half) {
    return '${half}pts\nHalf';
  }

  @override
  String quickBtnFull(int score) {
    return '${score}pts\nCompleted';
  }

  @override
  String get btnCancel => 'Cancel';

  @override
  String get btnReset => 'Reset';

  @override
  String get btnSave => 'Save';

  @override
  String get btnCopy => 'Copy';

  @override
  String get btnOverwrite => 'Overwrite';

  @override
  String get copyDialogTitle => 'Copy last week\'s plan';

  @override
  String get copyDialogSubtitle =>
      'Select a week to copy\n(Scores will be reset)';

  @override
  String planCount(int count, int total) {
    return '$count plans · ${total}pts total';
  }

  @override
  String get overwriteTitle => 'Overwrite plans';

  @override
  String get overwriteContent =>
      'This week already has plans.\nCopying will delete existing plans.\nContinue?';

  @override
  String get copySuccess => '✅ Plans copied successfully';

  @override
  String get copyNoPrev => 'No previous plans to copy';

  @override
  String get copyEmpty => 'No plans to copy';

  @override
  String get scoreSummaryAchieved => 'Achieved';

  @override
  String get scoreSummaryTarget => 'Target';

  @override
  String scoreInputCount(int input, int total) {
    return '($input/$total entered)';
  }

  @override
  String achievementRate(String rate) {
    return 'Rate $rate%';
  }

  @override
  String get deletePlanTitle => 'Delete plan';

  @override
  String get deletePlanContent => 'Delete this plan?';

  @override
  String get addPlanTitle => 'Add Plan';

  @override
  String get editPlanTitle => 'Edit Plan';

  @override
  String get planContentLabel => 'Plan content';

  @override
  String get planContentHint => 'Enter your plan for this week';

  @override
  String get priorityLabel => 'Priority';

  @override
  String get scoreLabel => 'Score';

  @override
  String get scoreMin => '1pt';

  @override
  String get scoreMax => '100pts';

  @override
  String get btnAddPlan => 'Add Plan';

  @override
  String get btnEditDone => 'Save Changes';

  @override
  String get planEmptyError => 'Please enter plan content';

  @override
  String get historyTitle => 'History';

  @override
  String get noWeeksInMonth => 'No weeks in this month';

  @override
  String get selectWeekHint => 'Select a week to view history';

  @override
  String weekChipLabel(int week) {
    return 'W$week';
  }

  @override
  String inputCountLabel(int input, int total) {
    return '$input/$total entered';
  }

  @override
  String historyScoreAchieved(int achieved, int total) {
    return 'Done $achieved/${total}pts';
  }

  @override
  String historyScoreNotAchieved(int total) {
    return 'Not done 0/${total}pts';
  }

  @override
  String historyScorePartial(int achieved, int total) {
    return 'Partial $achieved/${total}pts';
  }

  @override
  String get statsTitle => 'Stats';

  @override
  String get statsPeriodMonth => 'Monthly';

  @override
  String get statsPeriodQuarter => 'Quarter';

  @override
  String get statsPeriodYear => 'Yearly';

  @override
  String statsYearMonth(int year, int month) {
    return '$year/$month';
  }

  @override
  String get statsTotalAchieved => 'Total Achieved';

  @override
  String get statsAvgRate => 'Avg Rate';

  @override
  String get statsMaxScore => 'Best Score';

  @override
  String get statsNoData => 'No data yet';

  @override
  String get statsNoDataSub => 'Add plans and check them to see stats';

  @override
  String get statsWeeklyScore => 'Weekly achievement score';

  @override
  String get statsLegendTarget => 'Target';

  @override
  String get statsLegendAchieved => 'Achieved';

  @override
  String statsWeekLabel(int week) {
    return 'W$week';
  }

  @override
  String get settingsTitle => 'Settings';

  @override
  String get sectionDisplay => 'Display';

  @override
  String get sectionNotification => 'Notifications';

  @override
  String get sectionData => 'Data';

  @override
  String get sectionAppInfo => 'App Info';

  @override
  String get sectionLanguage => 'Language';

  @override
  String get settingBgColor => 'Background color';

  @override
  String get settingBgColorSub => 'Change the app background color';

  @override
  String get settingFontSize => 'Font size';

  @override
  String get settingFontSizeSub => 'Adjust the app font size';

  @override
  String get fontSizeSmall => 'Small';

  @override
  String get fontSizeNormal => 'Normal';

  @override
  String get fontSizeLarge => 'Large';

  @override
  String get fontSizeXLarge => 'X-Large';

  @override
  String get fontPreviewText => 'This week\'s plan';

  @override
  String get settingResultNotify => 'Result reminder';

  @override
  String get settingResultNotifySub =>
      'Sends a reminder at 7AM\non the week\'s start day';

  @override
  String get notifyEnabled => '✅ Result reminder enabled';

  @override
  String get notifyDisabled => 'Result reminder disabled';

  @override
  String get notifyPermissionNeeded =>
      'Notification permission required. Please allow in app settings';

  @override
  String get settingAutoOpen => 'Auto open app';

  @override
  String get settingAutoOpenSub =>
      'Automatically show the plan screen\nwhen the phone screen turns on';

  @override
  String get autoOpenEnabled => '✅ Auto open enabled';

  @override
  String get autoOpenDisabled => 'Auto open disabled';

  @override
  String get autoOpenInfo =>
      'This Week\'s Todo will open automatically when screen turns on\n(Works on Android devices)';

  @override
  String get settingDataTitle => 'Export / Import';

  @override
  String get settingDataSub => 'Backup and restore via JSON file';

  @override
  String get btnExport => 'Export  (Select folder)';

  @override
  String get btnImport => 'Import  (Select file)';

  @override
  String get exportNote =>
      '※ Export: Select folder to save\n※ Import: Select a JSON backup file\n※ Import overwrites data for same weeks';

  @override
  String exportSuccess(int count) {
    return '✅ Saved  ($count weeks)';
  }

  @override
  String get exportCopyPath => 'Copy path';

  @override
  String exportFail(String error) {
    return '❌ Save failed: $error';
  }

  @override
  String get importLoading => 'Importing data...';

  @override
  String importSuccess(int count, String fileName) {
    return '✅ Imported $count weeks\nFile: $fileName';
  }

  @override
  String get importFormatError =>
      '❌ Invalid file format\nPlease select a This Week\'s Todo backup (.json) file';

  @override
  String importFail(String error) {
    return '❌ Import failed: $error';
  }

  @override
  String get importNoPath => '❌ Cannot get file path';

  @override
  String get exportDialogTitle => 'Select folder to save backup';

  @override
  String get importDialogTitle => 'Select This Week\'s Todo backup (.json)';

  @override
  String get appInfoName => 'App name';

  @override
  String get appInfoVersion => 'Version';

  @override
  String get appInfoVersionValue => '1.1.0';

  @override
  String get settingLanguage => 'Language';

  @override
  String get settingLanguageSub => 'Select the language for the app';

  @override
  String get langKorean => '한국어';

  @override
  String get langEnglish => 'English';

  @override
  String get langSystem => 'System default';
}
