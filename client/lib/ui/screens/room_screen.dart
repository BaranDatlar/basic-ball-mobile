import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../state/app_cubit.dart';
import '../../network/socket_service.dart';
import '../../models/room_info.dart';

class RoomScreen extends StatefulWidget {
  final SocketService socketService;

  const RoomScreen({super.key, required this.socketService});

  @override
  State<RoomScreen> createState() => _RoomScreenState();
}

class _RoomScreenState extends State<RoomScreen> {
  RoomState? _roomState;
  StreamSubscription? _roomStateSub;
  StreamSubscription? _gameStartedSub;
  StreamSubscription? _errorSub;

  bool get _isOwner =>
      _roomState?.ownerId != null &&
      _roomState!.ownerId == widget.socketService.playerId;

  @override
  void initState() {
    super.initState();

    // Read cached state first (may have arrived before this screen built)
    _roomState = widget.socketService.lastRoomState;

    _roomStateSub = widget.socketService.roomStateStream.listen((state) {
      if (mounted) setState(() => _roomState = state);
    });

    _gameStartedSub = widget.socketService.gameStartedStream.listen((_) {
      if (mounted) {
        context.read<AppCubit>().gameStarted();
      }
    });

    _errorSub = widget.socketService.errorStream.listen((error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error)),
        );
      }
    });
  }

  @override
  void dispose() {
    _roomStateSub?.cancel();
    _gameStartedSub?.cancel();
    _errorSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF16213E),
        title: Text(
          _roomState?.name ?? 'Room',
          style: const TextStyle(color: Colors.white),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            widget.socketService.leaveRoom();
            context.read<AppCubit>().leaveRoom();
          },
        ),
      ),
      body: _roomState == null
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: Column(
              children: [
                const SizedBox(height: 16),
                // Teams row
                Row(
                  children: [
                    // Red team
                    Expanded(
                      child: _teamPanel(
                        'RED',
                        const Color(0xFFE74C3C),
                        _roomState!.redTeam,
                        () => widget.socketService.chooseTeam('red'),
                      ),
                    ),
                    const SizedBox(width: 16),
                    // Blue team
                    Expanded(
                      child: _teamPanel(
                        'BLUE',
                        const Color(0xFF3498DB),
                        _roomState!.blueTeam,
                        () => widget.socketService.chooseTeam('blue'),
                      ),
                    ),
                  ],
                ),

                // Spectators
                if (_roomState!.spectators.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        const Text(
                          'Spectators',
                          style: TextStyle(color: Colors.white54),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          children: _roomState!.spectators
                              .map((s) => Chip(
                                    label: Text(s.name),
                                    backgroundColor: const Color(0xFF2C3E50),
                                    labelStyle:
                                        const TextStyle(color: Colors.white70),
                                  ))
                              .toList(),
                        ),
                      ],
                    ),
                  ),

                const SizedBox(height: 24),

                // Start button — only visible to room owner
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: _isOwner
                      ? SizedBox(
                          width: 200,
                          height: 50,
                          child: ElevatedButton(
                            onPressed: _roomState!.isPlaying
                                ? null
                                : () => widget.socketService.startGame(),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF27AE60),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(25),
                              ),
                            ),
                            child: Text(
                              _roomState!.isPlaying
                                  ? 'IN PROGRESS'
                                  : 'START GAME',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        )
                      : Text(
                          _roomState!.isPlaying
                              ? 'Game in progress...'
                              : 'Waiting for host to start...',
                          style: const TextStyle(
                              color: Colors.white38, fontSize: 14),
                        ),
                ),
              ],
            )),
    );
  }

  Widget _teamPanel(
    String label,
    Color color,
    List<RoomPlayerInfo> players,
    VoidCallback onJoin,
  ) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          ...players.map((p) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Text(
                  p.name,
                  style: const TextStyle(color: Colors.white, fontSize: 16),
                ),
              )),
          if (players.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Text(
                'Empty',
                style: TextStyle(color: Colors.white30),
              ),
            ),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: onJoin,
            style: OutlinedButton.styleFrom(
              side: BorderSide(color: color),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
            child: Text('Join', style: TextStyle(color: color)),
          ),
        ],
      ),
    );
  }
}
