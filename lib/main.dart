import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'models/game_engine.dart';
import 'services/audio_manager.dart';
import 'screens/game_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (Platform.isAndroid || Platform.isIOS) {
    await MobileAds.instance.initialize();
  }
  final audioManager = AudioManager();
  await audioManager.init();
  runApp(WaterSortApp(audioManager: audioManager));
}

class WaterSortApp extends StatelessWidget {
  final AudioManager audioManager;
  const WaterSortApp({super.key, required this.audioManager});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => GameEngine()),
        ChangeNotifierProvider.value(value: audioManager),
      ],
      child: MaterialApp(
        title: 'Water Sort',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primarySwatch: Colors.blue,
        ),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: const [
          Locale('en'),
          Locale('de'),
          Locale('ja'),
          Locale('pt'),
          Locale('es'),
        ],
        home: const GameScreen(),
      ),
    );
  }
}
