import 'package:flutter/material.dart';

class KickButton extends StatelessWidget {
  final VoidCallback onPressed;
  final double size;

  const KickButton({
    super.key,
    required this.onPressed,
    this.size = 80,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => onPressed(),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: const Color(0xCCE74C3C),
          border: Border.all(color: Colors.white54, width: 2),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.3),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: const Center(
          child: Icon(
            Icons.sports_soccer,
            color: Colors.white,
            size: 36,
          ),
        ),
      ),
    );
  }
}
