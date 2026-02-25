import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../state/app_cubit.dart';
import '../../network/socket_service.dart';
import '../../models/room_info.dart';

class LobbyScreen extends StatefulWidget {
  final SocketService socketService;

  const LobbyScreen({super.key, required this.socketService});

  @override
  State<LobbyScreen> createState() => _LobbyScreenState();
}

class _LobbyScreenState extends State<LobbyScreen> {
  List<RoomInfo> _rooms = [];
  StreamSubscription? _roomListSub;
  StreamSubscription? _roomJoinedSub;
  final _roomNameController = TextEditingController();

  @override
  void initState() {
    super.initState();

    _roomListSub = widget.socketService.roomListStream.listen((rooms) {
      if (mounted) setState(() => _rooms = rooms);
    });

    _roomJoinedSub = widget.socketService.roomJoinedStream.listen((info) {
      if (mounted) {
        context.read<AppCubit>().joinedRoom(info.roomId, info.playerId);
      }
    });

    // Request room list
    widget.socketService.listRooms();
  }

  void _createRoom() {
    final name = _roomNameController.text.trim();
    if (name.isEmpty) return;
    widget.socketService.createRoom(name);
    _roomNameController.clear();
  }

  void _joinRoom(String roomId) {
    widget.socketService.joinRoom(roomId);
  }

  void _refresh() {
    widget.socketService.listRooms();
  }

  @override
  void dispose() {
    _roomListSub?.cancel();
    _roomJoinedSub?.cancel();
    _roomNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF16213E),
        title: const Text('Lobby', style: TextStyle(color: Colors.white)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            widget.socketService.disconnect();
            context.read<AppCubit>().backToMenu();
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white70),
            onPressed: _refresh,
          ),
        ],
      ),
      body: Column(
        children: [
          // Create room
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _roomNameController,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: 'Room name...',
                      hintStyle: const TextStyle(color: Colors.white30),
                      enabledBorder: OutlineInputBorder(
                        borderSide: const BorderSide(color: Colors.white24),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderSide: const BorderSide(color: Colors.white54),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      filled: true,
                      fillColor: Colors.white10,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                    ),
                    maxLength: 24,
                  ),
                ),
                const SizedBox(width: 12),
                ElevatedButton(
                  onPressed: _createRoom,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF27AE60),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text('Create',
                      style: TextStyle(color: Colors.white)),
                ),
              ],
            ),
          ),

          // Room list
          Expanded(
            child: _rooms.isEmpty
                ? const Center(
                    child: Text(
                      'No rooms. Create one!',
                      style: TextStyle(color: Colors.white38, fontSize: 16),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _rooms.length,
                    itemBuilder: (context, index) {
                      final room = _rooms[index];
                      return Card(
                        color: const Color(0xFF16213E),
                        margin: const EdgeInsets.only(bottom: 8),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: ListTile(
                          title: Text(
                            room.name,
                            style: const TextStyle(color: Colors.white),
                          ),
                          subtitle: Text(
                            '${room.playerCount}/${room.maxPlayers} players',
                            style: const TextStyle(color: Colors.white54),
                          ),
                          trailing: ElevatedButton(
                            onPressed: () => _joinRoom(room.id),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF3498DB),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: const Text('Join',
                                style: TextStyle(color: Colors.white)),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
