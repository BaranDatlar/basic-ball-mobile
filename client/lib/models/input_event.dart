class InputEvent {
  final double dx;
  final double dy;
  final bool kick;
  final int seq;

  const InputEvent({
    required this.dx,
    required this.dy,
    required this.kick,
    required this.seq,
  });
}
