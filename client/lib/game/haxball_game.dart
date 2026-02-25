import 'dart:async';
import 'dart:ui';
import 'package:flame/game.dart';
import 'package:flame/components.dart';
import '../core/constants.dart';
import '../core/game_config.dart';
import '../network/socket_service.dart';
import 'components/field_component.dart';
import 'components/ball_component.dart';
import 'components/player_component.dart';
import 'systems/interpolation_system.dart';
import 'systems/input_system.dart';

class HaxballGame extends FlameGame {
  final SocketService socketService;
  late final InputSystem inputSystem;
  final InterpolationSystem _interpolation = InterpolationSystem();

  StreamSubscription? _gameStateSub;
  BallComponent? _ball;
  final Map<int, PlayerComponent> _playerComponents = {};
  int _localIdHash = 0;

  // Score state exposed for overlay widgets
  int scoreRed = 0;
  int scoreBlue = 0;

  HaxballGame({required this.socketService}) {
    inputSystem = InputSystem(socketService);
  }

  @override
  Color backgroundColor() => const Color(0xFF1A1A2E);

  @override
  Future<void> onLoad() async {
    // Camera setup — center on the field
    camera.viewfinder.visibleGameSize =
        Vector2(GameConfig.visibleWidth, GameConfig.visibleHeight);
    camera.viewfinder.position =
        Vector2(fieldWidth / 2, fieldHeight / 2);
    camera.viewfinder.anchor = Anchor.center;

    // Add field
    world.add(FieldComponent());

    // Add ball
    _ball = BallComponent();
    _ball!.position = Vector2(fieldWidth / 2, fieldHeight / 2);
    world.add(_ball!);

    // Compute local player id hash
    if (socketService.playerId != null) {
      _localIdHash = _hashId(socketService.playerId!);
    }

    // Listen to game state
    _gameStateSub = socketService.gameStateStream.listen((snapshot) {
      _interpolation.addSnapshot(snapshot);
    });

    // Ping timer
    Future.delayed(const Duration(seconds: 1), _pingLoop);
  }

  void _pingLoop() {
    if (!isAttached) return;
    socketService.sendPing();
    Future.delayed(const Duration(seconds: 2), _pingLoop);
  }

  @override
  void update(double dt) {
    super.update(dt);

    // Send input each frame
    inputSystem.sendInput();

    // Interpolate and apply state
    final state = _interpolation.getInterpolatedState();
    if (state == null) return;

    scoreRed = state.scoreRed;
    scoreBlue = state.scoreBlue;

    // Update ball
    _ball?.position = Vector2(state.ball.x, state.ball.y);

    // Update players
    final activeIds = <int>{};
    for (final p in state.players) {
      activeIds.add(p.idHash);

      var comp = _playerComponents[p.idHash];
      if (comp == null) {
        comp = PlayerComponent(
          teamColor: p.color,
          isLocal: p.idHash == _localIdHash,
        );
        _playerComponents[p.idHash] = comp;
        world.add(comp);
      }

      comp.position = Vector2(p.x, p.y);
      comp.teamColor = p.color;
    }

    // Remove players that left
    final toRemove = _playerComponents.keys
        .where((id) => !activeIds.contains(id))
        .toList();
    for (final id in toRemove) {
      _playerComponents[id]?.removeFromParent();
      _playerComponents.remove(id);
    }
  }

  @override
  void onRemove() {
    _gameStateSub?.cancel();
    _interpolation.clear();
    super.onRemove();
  }

  int _hashId(String id) {
    int hash = 0;
    for (int i = 0; i < id.length; i++) {
      hash = (hash * 31 + id.codeUnitAt(i)) & 0xFFFFFFFF;
    }
    return hash;
  }
}
