import 'dart:ui' as ui;

import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flame/events.dart';

import '../brick_breaker.dart';

class Bat extends PositionComponent
    with DragCallbacks, HasGameReference<BrickBreaker> {
  Bat({required this.radius, required super.position, required super.size})
    : _paint = ui.Paint()
        ..color = const ui.Color(0xff1e6091)
        ..style = ui.PaintingStyle.fill,
      super(anchor: Anchor.center, children: [RectangleHitbox()]);

  final ui.Radius radius;
  final ui.Paint _paint;

  @override
  void render(ui.Canvas canvas) {
    super.render(canvas);
    final rrect = ui.RRect.fromRectAndRadius(
      ui.Offset.zero & size.toSize(),
      radius,
    );
    canvas.drawRRect(rrect, _paint);
  }

  @override
  void onDragUpdate(DragUpdateEvent event) {
    super.onDragUpdate(event);
    position.x = (position.x + event.localDelta.x).clamp(0, game.width);
  }

  void moveBy(double dx) async {
    final destination = Vector2(
      (position.x + dx).clamp(0, game.width),
      position.y,
    );
    final controller = EffectController(duration: 0.1);
    final component = MoveToEffect(destination, controller);
    await add(component);
  }
}
