import 'dart:ui';
import 'package:flame/components.dart';
import '../../core/constants.dart';

class BallComponent extends PositionComponent {
  BallComponent()
      : super(
          size: Vector2.all(ballRadius * 2),
          anchor: Anchor.center,
        );

  @override
  void render(Canvas canvas) {
    // Shadow
    canvas.drawCircle(
      Offset(ballRadius + 2, ballRadius + 2),
      ballRadius,
      Paint()..color = const Color(0x40000000),
    );

    // Ball
    canvas.drawCircle(
      Offset(ballRadius, ballRadius),
      ballRadius,
      Paint()..color = ballColor,
    );

    // Highlight
    canvas.drawCircle(
      Offset(ballRadius - 3, ballRadius - 3),
      ballRadius * 0.3,
      Paint()..color = const Color(0x30FFFFFF),
    );
  }
}
