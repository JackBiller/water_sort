// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get game_title => 'Water Sort Puzzle';

  @override
  String get level_label => 'Nível';

  @override
  String get reward_ad_button => 'Ganhar Frasco Extra';

  @override
  String get congratulations => 'Parabéns!';

  @override
  String get try_again => 'Tentar novamente';

  @override
  String get ad_loading => 'Carregando anúncio...';

  @override
  String level_completed(int level) {
    return 'Você completou o Nível $level!';
  }

  @override
  String get next_level => 'Próximo Nível';

  @override
  String get restart_confirm_title => 'Reiniciar Nível';

  @override
  String get restart_confirm_message =>
      'Tem certeza que deseja reiniciar o nível atual?';

  @override
  String get cancel => 'Cancelar';

  @override
  String get confirm => 'Confirmar';
}
