import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import '../l10n/app_localizations.dart';
import '../models/game_engine.dart';
import '../widgets/bottle_widget.dart';
import '../widgets/animated_pour_bottle.dart';
import '../utils/ad_helper.dart';
import '../services/audio_manager.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  BannerAd? _bannerAd;
  bool _isBannerAdReady = false;
  RewardedAd? _rewardedAd;
  bool _isRewardedAdReady = false;

  @override
  void initState() {
    super.initState();
    _loadBannerAd();
    _loadRewardedAd();
  }

  void _loadBannerAd() {
    if (!(Platform.isAndroid || Platform.isIOS)) return;

    _bannerAd = BannerAd(
      adUnitId: AdHelper.bannerAdUnitId,
      request: const AdRequest(),
      size: AdSize.banner,
      listener: BannerAdListener(
        onAdLoaded: (_) {
          setState(() {
            _isBannerAdReady = true;
          });
        },
        onAdFailedToLoad: (ad, err) {
          debugPrint('Failed to load a banner ad: \${err.message}');
          _isBannerAdReady = false;
          ad.dispose();
        },
      ),
    );

    _bannerAd?.load();
  }

  void _loadRewardedAd() {
    if (!(Platform.isAndroid || Platform.isIOS)) {
      // Para desktop, simulamos que está pronto imediatamente
      setState(() {
        _isRewardedAdReady = true;
      });
      return;
    }

    RewardedAd.load(
      adUnitId: AdHelper.rewardedAdUnitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          _rewardedAd = ad;
          setState(() {
            _isRewardedAdReady = true;
          });
        },
        onAdFailedToLoad: (err) {
          debugPrint('Failed to load a rewarded ad: \${err.message}');
          _isRewardedAdReady = false;
        },
      ),
    );
  }

  void _showRewardedAd(GameEngine engine) {
    if (!(Platform.isAndroid || Platform.isIOS)) {
      // Simulação para Desktop
      engine.addExtraBottle();
      return;
    }

    if (_rewardedAd == null) return;

    _rewardedAd!.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _isRewardedAdReady = false;
        _loadRewardedAd();
      },
      onAdFailedToShowFullScreenContent: (ad, err) {
        ad.dispose();
        _isRewardedAdReady = false;
        _loadRewardedAd();
      },
    );

    _rewardedAd!.show(
      onUserEarnedReward: (AdWithoutView ad, RewardItem reward) {
        engine.addExtraBottle();
      },
    );
    _rewardedAd = null;
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    _rewardedAd?.dispose();
    super.dispose();
  }

  // State variables for animation
  final Map<int, GlobalKey> _bottleKeys = {};
  int? _animatingFrom;
  int? _animatingTo;
  Offset? _animStartOffset;
  Offset? _animEndOffset;
  int _movingBlocks = 1;
  double _transferProgress = 0.0;
  Color? _transferColor;

  void _handleBottleTap(GameEngine engine, int index) {
    if (_animatingFrom != null) return; // Ignore taps during animation

    bool shouldAnimateProvider = engine.selectBottle(index);
    if (shouldAnimateProvider) {
      int fromIndex = engine.selectedBottleIndex!;
      int toIndex = index;

      RenderBox? fromBox = _bottleKeys[fromIndex]?.currentContext?.findRenderObject() as RenderBox?;
      RenderBox? toBox = _bottleKeys[toIndex]?.currentContext?.findRenderObject() as RenderBox?;

      if (fromBox != null && toBox != null) {
        int movingBlocks = engine.calculateMovingBlocks(fromIndex, toIndex);
        setState(() {
          _animatingFrom = fromIndex;
          _animatingTo = toIndex;
          _animStartOffset = fromBox.localToGlobal(Offset.zero);
          _animEndOffset = toBox.localToGlobal(Offset.zero);
          _movingBlocks = movingBlocks;
        });
      } else {
        // Fallback se não conseguir posições
        engine.executeMove(fromIndex, toIndex);
        engine.clearSelection();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      appBar: AppBar(
        title: Consumer<GameEngine>(
          builder: (context, engine, child) {
            return Text(
              "${AppLocalizations.of(context)!.level_label} ${engine.currentLevelIndex}",
              style: const TextStyle(color: Colors.white),
            );
          },
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          Consumer<AudioManager>(
            builder: (context, audio, child) {
              return IconButton(
                icon: Icon(
                  audio.isSoundEnabled ? Icons.volume_up : Icons.volume_off,
                  color: Colors.white,
                ),
                onPressed: () => audio.toggleSound(),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: () {
              _showRestartConfirmation(context);
            },
          )
        ],
      ),
      body: SafeArea(
        child: Consumer<GameEngine>(
          builder: (context, engine, child) {
            // Check for level completion and show dialog
            if (engine.isLevelCompleted && _animatingFrom == null) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                _showWinDialog(context, engine);
              });
            }

            // Garante que todas as keys existem
            for (int i = 0; i < engine.bottles.length; i++) {
                _bottleKeys.putIfAbsent(i, () => GlobalKey());
            }

            return Stack(
              children: [
                Column(
                  children: [
                    const SizedBox(height: 40),
                    Expanded(
                      child: Center(
                        child: Wrap(
                          spacing: 20,
                          runSpacing: 40,
                          alignment: WrapAlignment.center,
                          children: List.generate(
                            engine.bottles.length,
                            (index) => BottleWidget(
                              key: _bottleKeys[index],
                              bottle: engine.bottles[index],
                              isSelected: engine.selectedBottleIndex == index,
                               isHidden: _animatingFrom == index,
                               onTap: () => _handleBottleTap(engine, index),
                               previewColor: _animatingTo == index ? _transferColor : null,
                               previewFraction: _animatingTo == index ? (_transferProgress * _movingBlocks) : 0.0,
                             ),
                          ),
                        ),
                      ),
                    ),
                    // Botão de AdReward
                    if (engine.canAddExtraBottle)
                      Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.amber,
                            foregroundColor: Colors.black,
                            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                          ),
                          onPressed: _isRewardedAdReady
                              ? () => _showRewardedAd(engine)
                              : null,
                          icon: !_isRewardedAdReady
                              ? const SizedBox(
                                  width: 24,
                                  height: 24,
                                  child: CircularProgressIndicator(strokeWidth: 2))
                              : const Icon(Icons.ondemand_video),
                          label: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              !_isRewardedAdReady 
                                  ? AppLocalizations.of(context)!.ad_loading 
                                  : AppLocalizations.of(context)!.reward_ad_button,
                              style: const TextStyle(fontWeight: FontWeight.bold),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                if (_animatingFrom != null && _animatingTo != null && _animStartOffset != null && _animEndOffset != null)
                   AnimatedPourBottle(
                      bottle: engine.bottles[_animatingFrom!],
                      startOffset: _animStartOffset!,
                      endOffset: _animEndOffset!,
                      movingBlocks: _movingBlocks,
                      targetFilledBlocks: engine.bottles[_animatingTo!].colors.length,
                      onPourStart: () {
                         engine.executeMove(_animatingFrom!, _animatingTo!);
                         setState(() {
                            _transferProgress = 0.0;
                            _transferColor = null;
                         });
                      },
                      onProgressUpdate: (progress, color) {
                         setState(() {
                            _transferProgress = progress;
                            _transferColor = color;
                         });
                      },
                      onAnimationEnd: () {
                        setState(() {
                           engine.clearSelection();
                           _animatingFrom = null;
                           _animatingTo = null;
                           _transferProgress = 0.0;
                           _transferColor = null;
                        });
                      },
                   ),
              ],
            );
          },
        ),
      ),
      // AdMob Banner
      bottomNavigationBar: SizedBox(
        height: 50.0,
        child: _isBannerAdReady
            ? AdWidget(ad: _bannerAd!)
            : Container(color: Colors.white12),
      ),
    );
  }

  void _showRestartConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1A1A2E),
          title: Text(
            AppLocalizations.of(context)!.restart_confirm_title,
            style: const TextStyle(color: Colors.white),
          ),
          content: Text(
            AppLocalizations.of(context)!.restart_confirm_message,
            style: const TextStyle(color: Colors.white70),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(AppLocalizations.of(context)!.cancel),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () {
                Navigator.of(context).pop();
                Provider.of<GameEngine>(context, listen: false).restartLevel();
              },
              child: Text(
                AppLocalizations.of(context)!.confirm,
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showWinDialog(BuildContext context, GameEngine engine) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1A1A2E),
          title: Text(
            AppLocalizations.of(context)!.congratulations,
            style: const TextStyle(color: Colors.white),
          ),
          content: Text(
            AppLocalizations.of(context)!.level_completed(engine.currentLevelIndex),
            style: const TextStyle(color: Colors.white70),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                engine.restartLevel();
              },
              child: Text(AppLocalizations.of(context)!.try_again),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
              onPressed: () {
                Navigator.of(context).pop();
                engine.nextLevel();
              },
              child: Text(
                AppLocalizations.of(context)!.next_level,
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ],
        );
      },
    );
  }
}
