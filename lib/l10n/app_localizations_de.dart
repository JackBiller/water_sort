// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get game_title => 'Water Sort Puzzle';

  @override
  String get level_label => 'Level';

  @override
  String get reward_ad_button => 'Zusätzliche Flasche';

  @override
  String get congratulations => 'Herzlichen Glückwunsch!';

  @override
  String get try_again => 'Erneut versuchen';

  @override
  String get ad_loading => 'Werbung wird geladen...';

  @override
  String level_completed(int level) {
    return 'Du hast Level $level abgeschlossen!';
  }

  @override
  String get next_level => 'Nächstes Level';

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
