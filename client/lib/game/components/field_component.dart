import 'dart:ui';
import 'package:flame/components.dart';
import '../../core/constants.dart';

class FieldComponent extends PositionComponent {
  FieldComponent()
      : super(
          size: Vector2(fieldWidth, fieldHeight),
          position: Vector2.zero(),
        );

  @override
  void render(Canvas canvas) {
    // Green field background
    canvas.drawRect(
      Rect.fromLTWH(0, 0, fieldWidth, fieldHeight),
      Paint()..color = fieldColor,
    );

    final linePaint = Paint()
      ..color = fieldLineColor
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    // Field border
    canvas.drawRect(
      Rect.fromLTWH(0, 0, fieldWidth, fieldHeight),
      linePaint,
    );

    // Center line
    canvas.drawLine(
      Offset(fieldWidth / 2, 0),
      Offset(fieldWidth / 2, fieldHeight),
      linePaint,
    );

    // Center circle
    canvas.drawCircle(
      Offset(fieldWidth / 2, fieldHeight / 2),
      70,
      linePaint,
    );

    // Center dot
    canvas.drawCircle(
      Offset(fieldWidth / 2, fieldHeight / 2),
      4,
      Paint()..color = fieldLineColor,
    );

    // Goal areas
    final goalYMin = (fieldHeight - goalHeight) / 2;
    final goalYMax = (fieldHeight + goalHeight) / 2;

    final goalPaint = Paint()
      ..color = goalPostColor
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke;

    // Left goal
    canvas.drawRect(
      Rect.fromLTRB(-goalDepth, goalYMin, 0, goalYMax),
      goalPaint,
    );

    // Right goal
    canvas.drawRect(
      Rect.fromLTRB(fieldWidth, goalYMin, fieldWidth + goalDepth, goalYMax),
      goalPaint,
    );

    // Penalty areas
    const penaltyWidth = 100.0;
    const penaltyHeight = 300.0;
    final penaltyY = (fieldHeight - penaltyHeight) / 2;

    // Left penalty area
    canvas.drawRect(
      Rect.fromLTWH(0, penaltyY, penaltyWidth, penaltyHeight),
      linePaint,
    );

    // Right penalty area
    canvas.drawRect(
      Rect.fromLTWH(
          fieldWidth - penaltyWidth, penaltyY, penaltyWidth, penaltyHeight),
      linePaint,
    );
  }
}
