import 'dart:math' as math;
import 'dart:async';
import 'dart:ui' hide TextStyle;

import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flame/extensions.dart';
import 'package:flame/game.dart';
import 'package:flame/particles.dart';
import 'package:flutter/animation.dart';
import 'package:flutter/painting.dart' show FontWeight, Shadow, TextStyle;

import '../core/theme/app_colors.dart';
import '../domain/puzzle/puzzle_event.dart';
import 'board_layout.dart';
import 'callouts.dart';
import 'components/board_component.dart';
import 'components/gem_component.dart';
import 'components/stone_layer.dart';
import 'components/tray_component.dart';
import 'game_controller.dart';
import 'gem_art.dart';

/// Flame entry point. Owns only rendering and input; all rules live in the
/// domain layer behind [GameController].
///
/// The world uses logical screen pixels: the board and tray are laid out
/// from the widget size on every resize ([BoardLayout]), so the board fills
/// whatever space the Flutter HUD leaves, on any phone.
///
/// Gems are reconciled to state: each gem component is told where the
/// current state puts it and animates there. Undo, restart, magnet and
/// boosters therefore need no special animation code.
class JewelPopGame extends FlameGame {
  JewelPopGame({required this.controller, required this.colorblind, required this.onLockedTap});

  final GameController controller;
  final bool colorblind;
  final void Function() onLockedTap;

  late final GemArt _art;
  late final BoardComponent _board;
  late final TrayComponent _tray;
  late final StoneLayer _stones;
  late final _HintRing _hintRing;
  final Map<int, GemComponent> _gems = {};
  BoardLayout? _layout;
  int _seenSerial = -1;

  /// Transparent so the Flutter gradient behind the GameWidget shows.
  @override
  Color backgroundColor() => const Color(0x00000000);

  @override
  Future<void> onLoad() async {
    camera.viewfinder.anchor = Anchor.topLeft;
    final level = controller.level;
    _art = GemArt.build(
      AppColors.gems(level.palette),
      symbols: colorblind,
      monochrome: level.palette.isMonochrome,
    );
    _board = BoardComponent(regionColors: AppColors.regions(level.palette));
    _tray = TrayComponent(
      capacity: () => controller.state.trayCapacity,
      danger: () => controller.inDanger && controller.state.tray.isNotEmpty,
      extraUsed: () => controller.session.extraSlotsActive,
    );
    _stones = StoneLayer(controller: controller, onLockedTap: onLockedTap, clip: () => _board.clip);
    _hintRing = _HintRing();
    await world.addAll([_board, _tray, _stones, _hintRing]);

    final sprites = [for (final img in _art.images) Sprite(img)];
    for (var id = 0; id < level.layout.length; id++) {
      final gem = GemComponent(
        gemId: id,
        sprite: sprites[controller.rules.gemColor[id] % sprites.length],
        onTapped: _onGemTapped,
      );
      _gems[id] = gem;
    }
    await world.addAll(_gems.values);
    controller.addListener(_sync);
    _relayout();
  }

  void _onGemTapped(int gemId) {
    if (!controller.tapGem(gemId)) _gems[gemId]?.shake();
  }

  /// Shake a gem whose tap was refused (called by the screen too).
  void shakeGem(int gemId) => _gems[gemId]?.shake();

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    if (isLoaded) _relayout();
  }

  void _relayout() {
    if (size.x <= 0 || size.y <= 0) return;
    final layout = BoardLayout(controller.level.geometry, size);
    _layout = layout;
    _board.relayout(layout);
    _tray.relayout(layout);
    _stones.relayout(layout);
    for (final g in _gems.values) {
      g.size = Vector2.all(layout.gemSize);
    }
    _place(animate: false);
  }

  void _sync() {
    paused = controller.paused;
    final animate = controller.eventSerial != _seenSerial;
    _place(animate: animate);
    if (animate) {
      _seenSerial = controller.eventSerial;
      _effects(controller.lastEvents);
    }
  }

  void _place({required bool animate}) {
    final layout = _layout;
    if (layout == null) return;
    final s = controller.state;
    final trayScale = layout.trayGemSize / layout.gemSize;
    for (var slot = 0; slot < s.slots.length; slot++) {
      final id = s.slots[slot];
      if (id < 0) continue;
      final gem = _gems[id]!;
      gem.hiddenUnderStone = s.isStoneIntact(controller.rules.slotRegion[slot]);
      gem.goTo(layout.slotCenter(slot), 1, animate: animate);
    }
    for (var i = 0; i < s.tray.length; i++) {
      final gem = _gems[s.tray[i]]!;
      gem.hiddenUnderStone = false;
      gem.goTo(layout.trayCenter(i), trayScale, animate: animate);
    }
    final hinted = controller.hintedGem;
    if (hinted == null) {
      _hintRing.follow(null, 0);
    } else {
      final gem = _gems[hinted]!;
      final inTray = s.tray.contains(hinted);
      _hintRing.follow(gem, (inTray ? layout.trayGemSize : layout.gemSize) * 0.62);
    }
  }

  void _effects(List<PuzzleEvent> events) {
    final layout = _layout;
    if (layout == null) return;
    for (final e in events) {
      switch (e) {
        case RegionSorted(:final region):
          final c = _regionCenter(layout, region);
          _burst(c, AppColors.gold, 26, layout.board.width * 0.5);
          _wave(layout, region, c);
          shake(4);
        case StoneBroken(:final region):
          _burst(_regionCenter(layout, region), AppColors.stone, 22, layout.board.width * 0.6);
          _burst(_regionCenter(layout, region), AppColors.gold, 10, layout.board.width * 0.3);
          shake(9);
        case GemHome(:final toSlot):
          _burst(layout.slotCenter(toSlot).toOffset(), const Color(0xFFFFFFFF), 6, 120);
        case GemToTray() || StoneCracked():
          break;
      }
    }
  }

  /// Ripple: every gem in [region] bounces, delayed by distance from [c]
  /// (a wave front travelling at ~900 px/s).
  void _wave(BoardLayout layout, int region, Offset c) {
    for (final slot in layout.geometry.regions[region].slots) {
      final id = controller.state.slots[slot];
      if (id < 0) continue;
      final d = (layout.slotCenter(slot).toOffset() - c).distance;
      _gems[id]!.pulse(4.5, delay: 0.05 + d / 900);
    }
  }

  /// Big gold callout for combos (from 3 direct moves in a row).
  void comboCallout(int combo) {
    final layout = _layout;
    final word = praiseFor(combo);
    if (layout == null || word == null) return;
    _callout(combo >= 5 ? '$word  x$combo' : word, layout.board.center, size: 34);
  }

  /// A big word over the board (sorted colors, warnings), above combos.
  void banner(String text, {double size = 40}) {
    final layout = _layout;
    if (layout == null) return;
    _callout(text, layout.board.center - const Offset(0, 56), size: size);
  }

  void _callout(String text, Offset at, {double size = 34}) {
    final label = TextComponent(
      text: text,
      anchor: Anchor.center,
      position: at.toVector2(),
      priority: 20,
      textRenderer: TextPaint(
        style: TextStyle(
          fontFamily: 'Outfit',
          fontWeight: FontWeight.w900,
          fontSize: size,
          color: const Color(0xFFFFE08A),
          shadows: const [
            Shadow(color: Color(0xFF7A4A00), offset: Offset(0, 3), blurRadius: 0),
            Shadow(color: Color(0xAA000000), offset: Offset(0, 6), blurRadius: 10),
          ],
        ),
      ),
    )..scale = Vector2.all(0.2);
    world.add(label);
    label
      ..add(ScaleEffect.to(Vector2.all(1), EffectController(duration: 0.28, curve: Curves.elasticOut)))
      ..add(MoveByEffect(Vector2(0, -50), EffectController(duration: 0.9, startDelay: 0.25, curve: Curves.easeIn)))
      ..add(RemoveEffect(delay: 1.15));
  }

  // ------------------------------------------------------------ shake

  double _shakePower = 0;
  double _shakeTime = 0;

  /// Camera shake with exponential decay (amplitude in px).
  void shake(double power) {
    _shakePower = math.max(_shakePower, power);
    _shakeTime = 0;
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (_shakePower > 0.05) {
      _shakeTime += dt;
      final a = _shakePower * math.exp(-_shakeTime * 9);
      camera.viewfinder.position = Vector2(
        a * math.sin(_shakeTime * 71),
        a * math.cos(_shakeTime * 53),
      );
      if (a < 0.05) {
        _shakePower = 0;
        camera.viewfinder.position = Vector2.zero();
      }
    }
  }

  // ------------------------------------------------------------ win

  /// Candy-style finale: every gem swells and bursts, in a wave spreading
  /// from the last gem placed. [onPop] fires per burst (sound + haptic are
  /// the screen's job). Completes when the last gem is gone.
  Future<void> celebrate({required void Function(int index, int total) onPop}) {
    final layout = _layout;
    if (layout == null) return Future.value();
    final done = Completer<void>();
    final last = controller.lastEvents.whereType<GemHome>().lastOrNull;
    final origin = last == null ? layout.board.center : layout.slotCenter(last.toSlot).toOffset();
    final gems = _gems.values.toList()
      ..sort(
        (a, b) => (a.position.toOffset() - origin).distance.compareTo((b.position.toOffset() - origin).distance),
      );
    final maxD = gems.isEmpty ? 1.0 : (gems.last.position.toOffset() - origin).distance + 1;
    // Wave lasts ~1.1 s regardless of board size.
    final colors = AppColors.gems(controller.level.palette);
    var popped = 0;
    _callout('SORTED!', layout.board.center, size: 46);
    shake(6);
    for (var i = 0; i < gems.length; i++) {
      final g = gems[i];
      final d = (g.position.toOffset() - origin).distance;
      g.crush(0.25 + 1.1 * d / maxD, () {
        popped++;
        final color = colors[controller.rules.gemColor[g.gemId] % colors.length];
        _burst(g.position.toOffset(), color, 9, 160 + layout.gemSize * 2);
        _burst(g.position.toOffset(), const Color(0xFFFFFFFF), 3, 90);
        onPop(popped, gems.length);
        if (popped == gems.length) {
          shake(10);
          _burst(layout.board.center, AppColors.gold, 40, layout.board.width * 0.8);
          Future<void>.delayed(const Duration(milliseconds: 450), done.complete);
        }
      });
    }
    if (gems.isEmpty) done.complete();
    return done.future;
  }

  Offset _regionCenter(BoardLayout layout, int region) {
    final slots = layout.geometry.regions[region].slots;
    var c = Vector2.zero();
    for (final s in slots) {
      c += layout.slotCenter(s);
    }
    return (c / slots.length.toDouble()).toOffset();
  }

  void _burst(Offset at, Color color, int count, double speed) {
    final rng = math.Random();
    final paint = Paint()..color = color;
    world.add(
      ParticleSystemComponent(
        priority: 10,
        position: at.toVector2(),
        particle: Particle.generate(
          count: count,
          lifespan: 0.7,
          generator: (i) {
            final a = rng.nextDouble() * math.pi * 2;
            final v = Vector2(math.cos(a), math.sin(a)) * (speed * (0.4 + rng.nextDouble() * 0.6));
            return AcceleratedParticle(
              speed: v,
              acceleration: -v * 1.2 + Vector2(0, 180),
              child: CircleParticle(radius: 1.5 + rng.nextDouble() * 3, paint: paint),
            );
          },
        ),
      ),
    );
  }

  @override
  void onRemove() {
    controller.removeListener(_sync);
    _art.dispose();
    super.onRemove();
  }
}

/// Pulsing gold ring that tracks the hinted gem.
class _HintRing extends PositionComponent {
  _HintRing() : super(priority: 6, anchor: Anchor.center);

  GemComponent? _target;
  double _radius = 0;
  double _t = 0;
  final Paint _paint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 4
    ..color = AppColors.gold;
  final Paint _glow = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 10
    ..color = AppColors.gold.withValues(alpha: 0.35)
    ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);

  void follow(GemComponent? gem, double radius) {
    _target = gem;
    _radius = radius;
    if (gem != null) {
      add(
        ScaleEffect.to(
          Vector2.all(1),
          EffectController(duration: 0.15, curve: Curves.easeOut),
        ),
      );
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    _t += dt;
    final t = _target;
    if (t != null) position.setFrom(t.position);
  }

  @override
  void render(Canvas canvas) {
    if (_target == null) return;
    final r = _radius * (1 + 0.08 * math.sin(_t * 6));
    canvas
      ..drawCircle(Offset.zero, r, _glow)
      ..drawCircle(Offset.zero, r, _paint);
  }
}
