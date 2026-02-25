import 'dart:ui';
import 'package:flame/components.dart';
import '../../core/constants.dart';

class PlayerComponent extends PositionComponent {
  Color teamColor;
  bool isLocal;

  PlayerComponent({
    required this.teamColor,
    this.isLocal = false,
  }) : super(
          size: Vector2.all(playerRadius * 2),
          anchor: Anchor.center,
        );

  @override
  void render(Canvas canvas) {
    final center = Offset(playerRadius, playerRadius);

    // Local player ring
    if (isLocal) {
      canvas.drawCircle(
        center,
        playerRadius + 3,
        Paint()
          ..color = localPlayerRingColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5,
      );
    }

    // Shadow
    canvas.drawCircle(
      Offset(playerRadius + 1.5, playerRadius + 1.5),
      playerRadius,
      Paint()..color = const Color(0x30000000),
    );

    // Player disc
    canvas.drawCircle(
      center,
      playerRadius,
      Paint()..color = teamColor,
    );

    // Inner highlight
    canvas.drawCircle(
      Offset(playerRadius - 4, playerRadius - 4),
      playerRadius * 0.35,
      Paint()..color = const Color(0x25FFFFFF),
    );

    // Border
    canvas.drawCircle(
      center,
      playerRadius,
      Paint()
        ..color = const Color(0x40000000)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
  }
}
