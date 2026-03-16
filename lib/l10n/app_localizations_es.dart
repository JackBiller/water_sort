// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get game_title => 'Water Sort Puzzle';

  @override
  String get level_label => 'Nivel';

  @override
  String get reward_ad_button => 'Conseguir Botella Extra';

  @override
  String get congratulations => '¡Felicidades!';

  @override
  String get try_again => 'Intentarlo de nuevo';

  @override
  String get ad_loading => 'Cargando anuncio...';

  @override
  String level_completed(int level) {
    return '¡Has completado el Nivel $level!';
  }

  @override
  String get next_level => 'Siguiente Nivel';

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
