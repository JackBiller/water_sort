// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get game_title => 'ウォーターソートパズル';

  @override
  String get level_label => 'レベル';

  @override
  String get reward_ad_button => 'ボトルを追加';

  @override
  String get congratulations => 'おめでとうございます！';

  @override
  String get try_again => 'もう一度';

  @override
  String get ad_loading => '広告を読み込んでいます...';

  @override
  String level_completed(int level) {
    return 'レベル$levelをクリアしました！';
  }

  @override
  String get next_level => '次へ';

  @override
  String get restart_confirm_title => 'Restart Level';

  @override
  String get restart_confirm_message =>
      'Are you sure you want to restart the current level?';

  @override
  String get cancel => 'Cancel';

  @override
  String get confirm => 'Confirm';
}
