import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flame/game.dart';
import '../../state/app_cubit.dart';
import '../../network/socket_service.dart';
import '../../game/haxball_game.dart';
import '../widgets/joystick_widget.dart';
import '../widgets/kick_button.dart';
import '../widgets/scoreboard_widget.dart';
import '../widgets/ping_indicator.dart';

class GameScreen extends StatefulWidget {
  final SocketService socketService;

  const GameScreen({super.key, required this.socketService});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late HaxballGame _game;
  double _ping = 0;
  StreamSubscription? _pingSub;
  StreamSubscription? _goalSub;
  StreamSubscription? _gameOverSub;
  String? _goalMessage;
  Timer? _goalTimer;

  @override
  void initState() {
    super.initState();
    _game = HaxballGame(socketService: widget.socketService);

    _pingSub = widget.socketService.pingStream.listen((ping) {
      if (mounted) setState(() => _ping = ping);
    });

    _goalSub = widget.socketService.goalStream.listen((team) {
      if (mounted) {
        setState(() {
          _goalMessage = team == 'red' ? 'RED GOAL!' : 'BLUE GOAL!';
        });
        _goalTimer?.cancel();
        _goalTimer = Timer(const Duration(seconds: 2), () {
          if (mounted) setState(() => _goalMessage = null);
        });
      }
    });

    _gameOverSub = widget.socketService.gameOverStream.listen((winner) {
      if (mounted) {
        _showGameOverDialog(winner);
      }
    });
  }

  void _showGameOverDialog(String winner) {
    final message = winner == 'draw'
        ? 'Draw!'
        : '${winner == 'red' ? 'Red' : 'Blue'} Team Wins!';

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF16213E),
        title: Text(
          'Game Over',
          style: const TextStyle(color: Colors.white),
        ),
        content: Text(
          message,
          style: TextStyle(
            color: winner == 'red'
                ? const Color(0xFFE74C3C)
                : winner == 'blue'
                    ? const Color(0xFF3498DB)
                    : Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              context.read<AppCubit>().leaveGame();
            },
            child: const Text('Back to Room',
                style: TextStyle(color: Colors.white70)),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _pingSub?.cancel();
    _goalSub?.cancel();
    _gameOverSub?.cancel();
    _goalTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Game canvas
          GameWidget(game: _game),

          // Scoreboard (top center)
          Positioned(
            top: MediaQuery.of(context).padding.top + 8,
            left: 0,
            right: 0,
            child: Center(
              child: ScoreboardWidget(
                scoreRed: _game.scoreRed,
                scoreBlue: _game.scoreBlue,
              ),
            ),
          ),

          // Ping indicator (top right)
          Positioned(
            top: MediaQuery.of(context).padding.top + 8,
            right: 16,
            child: PingIndicator(pingMs: _ping),
          ),

          // Goal message overlay
          if (_goalMessage != null)
            Center(
              child: Text(
                _goalMessage!,
                style: TextStyle(
                  color: _goalMessage!.contains('RED')
                      ? const Color(0xFFE74C3C)
                      : const Color(0xFF3498DB),
                  fontSize: 48,
                  fontWeight: FontWeight.bold,
                  shadows: [
                    Shadow(
                      color: Colors.black,
                      blurRadius: 10,
                    ),
                  ],
                ),
              ),
            ),

          // Joystick (bottom left)
          Positioned(
            bottom: 30,
            left: 30,
            child: JoystickWidget(
              onDirectionChanged: (dx, dy) {
                _game.inputSystem.setDirection(dx, dy);
              },
            ),
          ),

          // Kick button (bottom right)
          Positioned(
            bottom: 60,
            right: 40,
            child: KickButton(
              onPressed: () {
                _game.inputSystem.setKick(true);
              },
            ),
          ),
        ],
      ),
    );
  }
}
