import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flame/input.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'components.dart';
import 'config.dart';

enum PlayState { welcome, playing, gameOver, won }

class BrickBreaker extends FlameGame
    with HasCollisionDetection, KeyboardEvents, TapCallbacks {
  BrickBreaker()
    : rand = math.Random(),
      score = ValueNotifier(0),
      super(
        camera: CameraComponent.withFixedResolution(
          width: gameWidth,
          height: gameHeight,
        ),
      );

  final math.Random rand;
  final ValueNotifier<int> score;

  @override
  bool get debugMode => true;

  double get width => size.x;
  double get height => size.y;

  late PlayState _playState;
  PlayState get playState => _playState;
  set playState(PlayState value) {
    _playState = value;
    switch (value) {
      case .welcome:
      case .gameOver:
      case .won:
        overlays.add(value.name);
      case .playing:
        overlays.remove(PlayState.welcome.name);
        overlays.remove(PlayState.gameOver.name);
        overlays.remove(PlayState.won.name);
    }
  }

  @override
  FutureOr<void> onLoad() async {
    await super.onLoad();

    playState = .welcome;

    camera.viewfinder.anchor = Anchor.topLeft;

    final playArea = PlayArea();
    await world.add(playArea);
  }

  void startGame() async {
    if (playState == PlayState.playing) return;
    playState = PlayState.playing;
    score.value = 0;

    world.removeAllComponents<Ball>();
    world.removeAllComponents<Bat>();
    world.removeAllComponents<Brick>();

    final ball = Ball(
      velocity: Vector2(
        (rand.nextDouble() - 0.5) * width,
        height * 0.2,
      ).normalized()..scale(height / 4),
      position: size / 2,
      radius: ballRadius,
      difficultyModifier: difficultyModifier,
    );
    await world.add(ball);

    final bat = Bat(
      radius: const ui.Radius.circular(ballRadius / 2),
      position: Vector2(width / 2, height * 0.95),
      size: Vector2(batWidth, batHeight),
    );
    await world.add(bat);

    final bricks = [
      for (var i = 0; i < brickColors.length; i++)
        for (var j = 0; j < 5; j++)
          Brick(
            position: Vector2(
              (i + 0.5) * brickWidth + (i + 1) * brickGutter,
              (j + 2.0) * brickHeight + j + brickGutter,
            ),
            color: brickColors[i],
          ),
    ];
    await world.addAll(bricks);
  }

  @override
  void onTapUp(TapUpEvent event) {
    super.onTapUp(event);
    startGame();
  }

  @override
  KeyEventResult onKeyEvent(
    KeyEvent event,
    Set<LogicalKeyboardKey> keysPressed,
  ) {
    super.onKeyEvent(event, keysPressed);
    switch (event.logicalKey) {
      case .arrowLeft:
        world.children.query<Bat>().first.moveBy(-batStep);
        break;
      case .arrowRight:
        world.children.query<Bat>().first.moveBy(batStep);
        break;
      case .space:
      case .enter:
        startGame();
        break;
      default:
        break;
    }
    return KeyEventResult.handled;
  }

  @override
  ui.Color backgroundColor() => const ui.Color(0xfff2e8cf);

  @override
  void onDispose() {
    score.dispose();
    super.onDispose();
  }
}
