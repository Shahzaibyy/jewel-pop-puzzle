import 'dart:async';

import 'package:flame/game.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_router.dart';
import '../../app/app_scope.dart';
import '../../app/app_services.dart';
import '../../core/widgets/game_background.dart';
import '../../domain/levels/level_def.dart';
import '../../domain/progression/star_rating.dart';
import '../../domain/puzzle/booster.dart';
import '../../domain/puzzle/puzzle_event.dart';
import '../../domain/puzzle/puzzle_state.dart';
import '../../game/game_controller.dart';
import '../../game/jewel_pop_game.dart';
import '../../services/audio/audio_service.dart';
import '../../services/haptics/haptics_service.dart';
import 'widgets/booster_bar.dart';
import 'widgets/game_hud.dart';
import 'widgets/result_panel.dart';

/// Hosts the Flame game and the Flutter HUD around it.
/// Flutter owns menus/overlays; Flame owns the board.
class GameplayScreen extends StatefulWidget {
  const GameplayScreen({super.key, required this.levelId});

  final int levelId;

  @override
  State<GameplayScreen> createState() => _GameplayScreenState();
}

class _GameplayScreenState extends State<GameplayScreen> {
  late final AppServices _services = AppScope.of(context);
  late final Future<LevelDef> _level = _services.levels.load(widget.levelId);

  GameController? _controller;
  JewelPopGame? _game;
  int? _earnedStars;
  bool _resultHandled = false;

  @override
  void dispose() {
    _controller?.removeListener(_onStateChanged);
    _controller?.dispose();
    super.dispose();
  }

  void _start(LevelDef level) {
    final controller = GameController(level, onEvents: _onEvents)
      ..addListener(_onStateChanged);
    _controller = controller;
    _game = JewelPopGame(controller: controller);
    _services.analytics.logEvent('level_start', {'level': level.id});
  }

  void _onEvents(List<PuzzleEvent> events) {
    for (final e in events) {
      switch (e) {
        case GemCollected():
          _services.audio.play(Sfx.collect);
          _services.haptics.trigger(HapticKind.light);
        case GemsMatched():
          _services.audio.play(Sfx.pop);
          _services.haptics.trigger(HapticKind.medium);
        case StoneBroken():
          _services.audio.play(Sfx.stoneBreak);
          _services.haptics.trigger(HapticKind.heavy);
      }
    }
  }

  Future<void> _onStateChanged() async {
    final controller = _controller!;
    if (_resultHandled || !controller.isOver) return;
    _resultHandled = true;
    final level = controller.level;
    if (controller.status == PuzzleStatus.won) {
      final stars = starRating(
        moves: controller.state.moves,
        par: level.par,
        boostersUsed: controller.session.boostersUsed(),
      );
      _services.audio.play(Sfx.win);
      await _services.progress.recordWin(
        levelId: level.id,
        stars: stars,
        levelCount: _services.levels.levelCount,
      );
      _services.analytics.logEvent('level_win', {'level': level.id, 'stars': stars});
      if (mounted) setState(() => _earnedStars = stars);
    } else {
      _services.audio.play(Sfx.lose);
      _services.analytics.logEvent('level_fail', {'level': level.id});
      if (mounted) setState(() {});
    }
  }

  Future<void> _useBooster(Booster booster) async {
    final controller = _controller;
    if (controller == null || controller.paused) return;
    final session = controller.session;
    final applicable = switch (booster) {
      Booster.hint => controller.status == PuzzleStatus.playing,
      Booster.undo => session.canUndo,
      Booster.extraSlots => !session.extraSlotsActive,
      Booster.hammer => controller.state.intactStones.isNotEmpty,
    };
    if (!applicable) return;

    if (!await _services.progress.spendBooster(booster)) {
      // Optional rewarded ad; never required to progress.
      if (_services.ads.rewardedReady && await _services.ads.showRewarded()) {
        await _services.progress.grantBooster(booster);
        await _services.progress.spendBooster(booster);
      } else {
        _toast('No ${booster.name} left');
        return;
      }
    }
    switch (booster) {
      case Booster.hint:
        controller.showHint();
      case Booster.undo:
        controller.undo();
      case Booster.extraSlots:
        controller.addExtraSlots();
        _resultHandled = false;
      case Booster.hammer:
        controller.useHammer();
    }
  }

  void _restart() {
    _controller?.restart();
    setState(() {
      _resultHandled = false;
      _earnedStars = null;
    });
  }

  Future<void> _next() async {
    final next = widget.levelId + 1;
    final navigator = Navigator.of(context);
    if (_services.interstitialPolicy.shouldShowAfter(widget.levelId)) {
      await _services.ads.showInterstitial();
    }
    if (next > _services.levels.levelCount) {
      unawaited(navigator.pushReplacementNamed(AppRoutes.levels));
    } else {
      unawaited(navigator.pushReplacementNamed(AppRoutes.play, arguments: next));
    }
  }

  void _toast(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GameBackground(
        child: FutureBuilder<LevelDef>(
          future: _level,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Center(child: Text('Could not load level: ${snapshot.error}'));
            }
            final level = snapshot.data;
            if (level == null) {
              return const Center(child: CircularProgressIndicator());
            }
            if (_controller == null) _start(level);
            return _buildGame(_controller!, _game!);
          },
        ),
      ),
    );
  }

  Widget _buildGame(GameController controller, JewelPopGame game) {
    return ListenableBuilder(
      listenable: Listenable.merge([controller, _services.progress]),
      builder: (context, _) {
        final progress = _services.progress.progress;
        return Stack(
          children: [
            Column(
              children: [
                GameHud(
                  controller: controller,
                  coins: progress.coins,
                  onPause: () => controller.setPaused(true),
                ),
                Expanded(child: GameWidget(game: game)),
                BoosterBar(counts: progress.boosters, onUse: _useBooster),
              ],
            ),
            if (controller.paused)
              ResultPanel(
                title: 'PAUSED',
                primaryLabel: 'RESUME',
                onPrimary: () => controller.setPaused(false),
                secondaryLabel: 'Restart',
                onSecondary: _restart,
              )
            else if (controller.status == PuzzleStatus.won && _earnedStars != null)
              ResultPanel(
                title: 'LEVEL ${controller.level.id} COMPLETE!',
                subtitle: '+${coinReward(_earnedStars!)} coins',
                stars: _earnedStars,
                primaryLabel: 'NEXT LEVEL',
                onPrimary: _next,
                secondaryLabel: 'Back to Home',
                onSecondary: () => Navigator.of(context).pushNamedAndRemoveUntil(
                  AppRoutes.home,
                  (_) => false,
                ),
              )
            else if (controller.status == PuzzleStatus.lost)
              ResultPanel(
                title: 'TRAY FULL',
                subtitle: 'Use +4 Slots or try again',
                primaryLabel: 'RETRY',
                onPrimary: _restart,
                secondaryLabel: '+4 Slots',
                onSecondary: () => _useBooster(Booster.extraSlots),
              ),
          ],
        );
      },
    );
  }
}
