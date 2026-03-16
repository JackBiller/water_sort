// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get game_title => 'Water Sort Puzzle';

  @override
  String get level_label => 'Level';

  @override
  String get reward_ad_button => 'Get Extra Bottle';

  @override
  String get congratulations => 'Congratulations!';

  @override
  String get try_again => 'Try again';

  @override
  String get ad_loading => 'Loading ad...';

  @override
  String level_completed(int level) {
    return 'You completed Level $level!';
  }

  @override
  String get next_level => 'Next Level';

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
