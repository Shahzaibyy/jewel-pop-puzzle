import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flame/game.dart';

import '../core/constants/game_constants.dart';
import 'components/board_component.dart';
import 'components/tray_component.dart';
import 'game_controller.dart';
import 'layout/board_layout.dart';

/// Flame entry point. Owns only rendering and input; all rules live in the
/// domain layer behind [GameController].
///
/// - Fixed-resolution camera: one logical 720x1280 world on every screen.
/// - Components re-render from controller state on every change, so undo,
///   restart and boosters need no special animation code paths.
class JewelPopGame extends FlameGame {
  JewelPopGame({required this.controller})
    : super(
        camera: CameraComponent.withFixedResolution(
          width: GameConstants.worldWidth,
          height: GameConstants.worldHeight,
        ),
      );

  final GameController controller;

  static const boardArea = Rect.fromLTWH(20, 150, 680, 820);
  static const trayArea = Rect.fromLTWH(30, 1010, 660, 110);

  late final BoardLayout layout;
  late final BoardComponent board;
  late final TrayComponent tray;

  /// Transparent so the Flutter gradient behind the GameWidget shows.
  @override
  Color backgroundColor() => const Color(0x00000000);

  @override
  Future<void> onLoad() async {
    camera.viewfinder.anchor = Anchor.topLeft;
    final level = controller.level;
    layout = BoardLayout(
      columns: level.columns,
      rows: level.rows,
      area: boardArea,
    );
    board = BoardComponent(layout: layout, level: level);
    tray = TrayComponent(area: trayArea);
    await world.addAll([board, tray]);

    controller.addListener(_sync);
    _sync();
  }

  void _sync() {
    board.sync(controller.state, hinted: controller.hintedGem);
    tray.sync(controller.state);
    paused = controller.paused;
  }

  @override
  void onRemove() {
    controller.removeListener(_sync);
    super.onRemove();
  }
}
