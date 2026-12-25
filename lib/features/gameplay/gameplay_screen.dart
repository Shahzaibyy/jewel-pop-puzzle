import 'dart:async';

import 'package:flame/game.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_router.dart';
import '../../app/app_scope.dart';
import '../../app/app_services.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/game_background.dart';
import '../../core/widgets/ui_kit.dart';
import '../../data/repositories/progress_controller.dart';
import '../../domain/levels/level_def.dart';
import '../../domain/progression/star_rating.dart';
import '../../domain/puzzle/booster.dart';
import '../../domain/puzzle/puzzle_event.dart';
import '../../domain/puzzle/puzzle_session.dart';
import '../../domain/puzzle/puzzle_state.dart';
import '../../game/callouts.dart';
import '../../game/game_controller.dart';
import '../../game/jewel_pop_game.dart';
import '../../services/audio/audio_service.dart';
import '../../services/haptics/haptics_service.dart';
import '../settings/settings_panel.dart';
import '../shell/main_shell.dart';
import 'widgets/booster_bar.dart';
import 'widgets/game_hud.dart';
import 'widgets/result_panels.dart';

/// Hosts the Flame game and the Flutter HUD around it.
/// Flutter owns menus/overlays; Flame owns the board.
class GameplayScreen extends StatefulWidget {
  const GameplayScreen({super.key, required this.levelId});

  final int levelId;

  @override
  State<GameplayScreen> createState() => _GameplayScreenState();
}

class _GameplayScreenState extends State<GameplayScreen> {
  final CalloutCoach _coach = CalloutCoach();
  late final AppServices _services = AppScope.of(context);
  late final Future<LevelDef> _level = _services.levels.load(widget.levelId);

  GameController? _controller;
  JewelPopGame? _game;
  int? _earnedStars;
  WinReward? _reward;
  bool _doubled = false;
  bool _resultHandled = false;
  bool _tutorial = false;

  /// Booster bought with coins for the hammer, charged when it lands.
  bool _hammerPaidWithCoins = false;

  Timer? _heartbeat;

  @override
  void initState() {
    super.initState();
    // Intense moments: a heartbeat (sound + haptic) while moves or the
    // bracket are about to run out.
    _heartbeat = Timer.periodic(const Duration(milliseconds: 1100), (_) {
      final c = _controller;
      if (c == null || c.paused || !c.inDanger) return;
      _services.audio.play(Sfx.heartbeat, volume: 0.9);
      _services.haptics.trigger(HapticKind.medium);
    });
  }

  @override
  void dispose() {
    _heartbeat?.cancel();
    _controller?.removeListener(_onStateChanged);
    _controller?.dispose();
    super.dispose();
  }

  void _start(LevelDef level) {
    final controller = GameController(level, onEvents: _onEvents, onRefused: _onRefused)
      ..addListener(_onStateChanged);
    _controller = controller;
    _game = JewelPopGame(
      controller: controller,
      colorblind: _services.progress.settings.colorblind,
      onLockedTap: () => _hint('This region is locked. Place gems home to crack the stone.'),
    );
    _services.analytics.logEvent('level_start', {'level': level.id});
    _coach.reset();
    _tutorial = level.id == 1 && !_services.progress.progress.tutorialDone;
    // A bright chime and, every other level, a short hype line.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _services.audio.play(Sfx.start, volume: 0.8);
      if (level.id.isOdd) _services.voice.say('vo_start');
    });
    if (_tutorial) {
      WidgetsBinding.instance.addPostFrameCallback((_) => controller.showHint());
    }
  }

  void _onEvents(List<PuzzleEvent> events) {
    final c = _controller;
    if (c != null && c.status == PuzzleStatus.playing) {
      final callout = _coach.afterMove(
        combo: c.combo,
        sortedNow: events.any((e) => e is RegionSorted),
        unsorted: c.unsortedRegions,
        stoneBroken: events.any((e) => e is StoneBroken),
      );
      if (callout != null) {
        // Combo words are already drawn by the board's combo callout.
        if (!praiseWords.contains(callout.text)) _game?.banner(callout.text);
        _services.voice.say(callout.cue);
      }
      if (c.combo >= 9 && (c.combo - 3).isEven) {
        _services.audio.play(Sfx.comboRise, volume: 0.8);
      }
      final tension = _coach.tension(inDanger: c.inDanger, movesLeft: c.state.movesLeft);
      if (tension != null) {
        _game?.banner(tension.text, size: 44);
        _services.audio.play(Sfx.danger);
        _services.voice.say(tension.cue);
      }
    }
    for (final e in events) {
      switch (e) {
        case GemToTray():
          _services.audio.play(Sfx.toTray);
          _services.haptics.trigger(HapticKind.selection);
        case GemHome():
          final combo = _controller?.combo ?? 1;
          _services.audio.play(Sfx.land, variant: combo - 1);
          _services.haptics.trigger(combo >= 3 ? HapticKind.medium : HapticKind.light);
          _game?.comboCallout(combo);
        case RegionSorted():
          _services.audio.play(Sfx.sorted);
          _services.haptics.trigger(HapticKind.heavy);
        case StoneCracked():
          _services.audio.play(Sfx.crack, volume: 0.7);
          _services.haptics.trigger(HapticKind.light);
        case StoneBroken(:final byHammer):
          _services.audio.play(Sfx.stoneBreak);
          _services.haptics.trigger(HapticKind.heavy);
          if (byHammer) unawaited(_chargeHammer());
      }
    }
    // Keep guiding the first-time player through level 1.
    if (_tutorial && _controller?.status == PuzzleStatus.playing) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _controller?.showHint());
    }
  }

  void _onRefused(TapRefusal reason, int gemId) {
    _services.haptics.trigger(HapticKind.light);
    _services.audio.play(Sfx.refuse, volume: 0.6);
    switch (reason) {
      case TapRefusal.alreadyHome:
        _hint('That gem is already home. Tap gems sitting in the wrong color.');
      case TapRefusal.noHole:
        _hint('No space in its color yet. Move a wrong gem out of that region first.');
      case TapRefusal.trayFull:
        _hint('The bracket is full. Send a tray gem home first.');
      case TapRefusal.locked || TapRefusal.paused:
        break;
    }
  }

  void _hint(String message) {
    if (mounted) showToast(context, message);
  }

  Future<void> _chargeHammer() async {
    if (_hammerPaidWithCoins) {
      _hammerPaidWithCoins = false;
      await _services.progress.spendCoins(Booster.hammer.coinPrice);
    } else {
      await _services.progress.spendBooster(Booster.hammer);
    }
  }

  Future<void> _onStateChanged() async {
    final controller = _controller!;
    if (mounted) setState(() {});
    if (_resultHandled || !controller.isOver) return;
    _resultHandled = true;
    final level = controller.level;
    if (controller.status == PuzzleStatus.won) {
      final stars = starRating(
        moves: controller.state.moves,
        par: level.par,
        boostersUsed: controller.session.boostersUsed(),
      );
      if (_tutorial) await _services.progress.setTutorialDone(true);
      final reward = await _services.progress.recordWin(
        levelId: level.id,
        stars: stars,
        levelCount: _services.levels.levelCount,
        collectible: level.collectible,
      );
      _services.analytics.logEvent('level_win', {'level': level.id, 'stars': stars});
      // Let the last gem land, then the candy-style crush cascade.
      await Future<void>.delayed(const Duration(milliseconds: 380));
      var lastSound = -1;
      await _game?.celebrate(
        onPop: (i, total) {
          // ~24 pops worth of sound however big the board; haptic ticks too.
          final step = (total / 24).ceil();
          if (i - lastSound >= step) {
            lastSound = i;
            _services.audio.play(Sfx.crush, variant: i, volume: 0.8);
            _services.haptics.trigger(i.isEven ? HapticKind.light : HapticKind.selection);
          }
        },
      );
      _services.audio.play(Sfx.win);
      _services.voice.say('vo_win${stars.clamp(1, 3)}');
      _services.haptics.trigger(HapticKind.heavy);
      if (mounted) {
        setState(() {
          _earnedStars = stars;
          _reward = reward;
        });
      }
    } else {
      _services.audio.play(Sfx.lose);
      _services.voice.say('vo_lose');
      _services.haptics.trigger(HapticKind.heavy);
      _services.analytics.logEvent('level_fail', {'level': level.id});
      await Future<void>.delayed(const Duration(milliseconds: 400));
      if (mounted) setState(() {});
    }
  }

  bool _applicable(Booster booster) {
    final c = _controller!;
    final s = c.session;
    return switch (booster) {
      Booster.hint => c.status == PuzzleStatus.playing,
      Booster.undo => s.canUndo,
      Booster.extraSlots => !s.extraSlotsActive,
      Booster.magnet => c.status == PuzzleStatus.playing,
      Booster.hammer => s.hasIntactStone,
    };
  }

  /// Pays for a booster from inventory, else coins, else a rewarded video
  /// the player chose by tapping the "▶ FREE" button. Returns false (and
  /// explains) when none of those worked.
  Future<bool> _pay(Booster booster) async {
    final progress = _services.progress;
    if (await progress.spendBooster(booster)) return true;
    if (await progress.spendCoins(booster.coinPrice)) return true;
    if (await _services.rewarded()) {
      _services.analytics.logEvent('rewarded_booster', {'booster': booster.name});
      return true;
    }
    _hint('No video right now. Earn coins by playing or spin the Lucky wheel!');
    return false;
  }

  Future<void> _useBooster(Booster booster) async {
    final controller = _controller;
    if (controller == null || controller.paused || controller.isOver) return;
    if (booster == Booster.hammer && controller.hammerMode) {
      controller.setHammerMode(false);
      return;
    }
    if (!_applicable(booster)) {
      _hint(switch (booster) {
        Booster.undo => 'Nothing to undo yet.',
        Booster.extraSlots => '+4 Slots is already active.',
        Booster.hammer => 'No stones left to break.',
        _ => 'Not available right now.',
      });
      return;
    }
    if (booster == Booster.hammer) {
      // Charged when a stone is actually smashed.
      final p = _services.progress.progress;
      if (p.boosterCount(Booster.hammer) == 0) {
        if (p.coins >= Booster.hammer.coinPrice) {
          _hammerPaidWithCoins = true;
        } else if (await _services.rewarded()) {
          // The video pays for one Hammer, used when a stone is smashed.
          await _services.progress.grantBooster(Booster.hammer);
        } else {
          _hint('No video right now. Earn coins by playing or spin the Lucky wheel!');
          return;
        }
      }
      controller.setHammerMode(true);
      return;
    }
    if (!await _pay(booster)) return;
    switch (booster) {
      case Booster.hint:
        if (!controller.showHint()) _hint('No hint available.');
      case Booster.undo:
        controller.undo();
      case Booster.extraSlots:
        controller.addExtraSlots();
      case Booster.magnet:
        controller.magnet();
      case Booster.hammer:
        break;
    }
  }

  Future<void> _revive({required bool ad}) async {
    final controller = _controller!;
    final outOfMoves = controller.lossReason == LossReason.outOfMoves;
    if (ad) {
      if (!await _services.rewarded()) {
        _hint('No video available right now. Try coins or retry for free.');
        return;
      }
    } else if (!await _services.progress.spendCoins(Booster.extraSlots.coinPrice)) {
      _hint('Not enough coins.');
      return;
    }
    if (outOfMoves) {
      controller.addMoves(PuzzleSession.extraMoves);
    } else {
      controller.addExtraSlots();
    }
    setState(() => _resultHandled = false);
  }

  void _restart() {
    _coach.reset();
    _controller?.restart();
    setState(() {
      _resultHandled = false;
      _earnedStars = null;
      _reward = null;
      _doubled = false;
      _hammerPaidWithCoins = false;
    });
  }

  Future<void> _doubleCoins() async {
    final reward = _reward;
    if (reward == null || _doubled) return;
    if (!await _services.rewarded()) {
      _hint('No video available right now. Try again later.');
      return;
    }
    await _services.progress.addCoins(reward.coins);
    setState(() => _doubled = true);
  }

  Future<void> _next() async {
    final next = widget.levelId + 1;
    final navigator = Navigator.of(context);
    if (!_services.progress.progress.noAds && _services.interstitialPolicy.shouldShowAfter(widget.levelId)) {
      await _services.ads.showInterstitial();
    }
    if (!mounted) return;
    if (next > _services.levels.levelCount) {
      AppRouter.toShell(context, ShellTab.levels);
    } else {
      unawaited(navigator.pushReplacementNamed(AppRoutes.play, arguments: next));
    }
  }

  void _pause() {
    final controller = _controller;
    if (controller == null || controller.isOver) return;
    controller.setPaused(true);
    showSettingsPanel(
      context,
      onResume: () => controller.setPaused(false),
      onRestart: _restart,
      onQuit: () => AppRouter.toShell(context, ShellTab.levels),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          final c = _controller;
          if (c == null || c.isOver) {
            AppRouter.toShell(context, ShellTab.levels);
          } else {
            _pause();
          }
        }
      },
      child: Scaffold(
        body: GameBackground(
          child: FutureBuilder<LevelDef>(
            future: _level,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return Center(child: Text('Could not load level: ${snapshot.error}'));
              }
              final level = snapshot.data;
              if (level == null) {
                return const Center(child: CircularProgressIndicator(color: AppColors.gold));
              }
              if (_controller == null) _start(level);
              return _buildGame(_controller!, _game!);
            },
          ),
        ),
      ),
    );
  }

  Widget _buildGame(GameController controller, JewelPopGame game) {
    return ListenableBuilder(
      listenable: _services.progress,
      builder: (context, _) {
        final progress = _services.progress.progress;
        final won = controller.status == PuzzleStatus.won && _reward != null;
        final lost = controller.status == PuzzleStatus.lost && _resultHandled;
        final fourth = controller.level.stones.isNotEmpty ? Booster.hammer : Booster.magnet;
        return Stack(
          children: [
            Column(
              children: [
                GameHud(controller: controller, coins: progress.coins, onPause: _pause),
                if (_tutorial && !won)
                  const Padding(
                    padding: EdgeInsets.fromLTRB(24, 10, 24, 0),
                    child: Text(
                      'Each color has a home region. Tap a gem in the wrong region: it flies home, '
                      'or waits in the bracket below until there is space.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                    ),
                  ),
                Expanded(child: GameWidget(game: game)),
                BoosterBar(
                  items: [Booster.hint, Booster.undo, Booster.extraSlots, fourth],
                  counts: progress.boosters,
                  coins: progress.coins,
                  active: controller.hammerMode ? Booster.hammer : null,
                  onUse: _useBooster,
                ),
              ],
            ),
            if (won)
              ResultOverlay(
                child: LevelCompletePanel(
                  levelId: controller.level.id,
                  stars: _earnedStars!,
                  moves: controller.state.moves,
                  par: controller.level.par,
                  reward: _reward!,
                  gemPieces: progress.gemPieces,
                  doubled: _doubled,
                  isLast: widget.levelId >= _services.levels.levelCount,
                  onDouble: _doubleCoins,
                  onNext: _next,
                  onHome: () => AppRouter.toShell(context),
                ),
              )
            else if (lost)
              ResultOverlay(
                child: BracketFullPanel(
                  outOfMoves: controller.lossReason == LossReason.outOfMoves,
                  canAddSlots: controller.lossReason == LossReason.outOfMoves ||
                      !controller.session.extraSlotsActive,
                  coinPrice: Booster.extraSlots.coinPrice,
                  onWatchAd: () => _revive(ad: true),
                  onBuy: () => _revive(ad: false),
                  onRetry: _restart,
                  onQuit: () => AppRouter.toShell(context, ShellTab.levels),
                ),
              ),
          ],
        );
      },
    );
  }
}
