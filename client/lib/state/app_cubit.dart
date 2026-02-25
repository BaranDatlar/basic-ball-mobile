import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

enum AppScreen { splash, menu, lobby, room, game }

class AppState extends Equatable {
  final AppScreen screen;
  final String playerName;
  final String? roomId;
  final String? playerId;

  const AppState({
    this.screen = AppScreen.splash,
    this.playerName = '',
    this.roomId,
    this.playerId,
  });

  AppState copyWith({
    AppScreen? screen,
    String? playerName,
    String? roomId,
    String? playerId,
  }) {
    return AppState(
      screen: screen ?? this.screen,
      playerName: playerName ?? this.playerName,
      roomId: roomId ?? this.roomId,
      playerId: playerId ?? this.playerId,
    );
  }

  @override
  List<Object?> get props => [screen, playerName, roomId, playerId];
}

class AppCubit extends Cubit<AppState> {
  AppCubit() : super(const AppState());

  void splashDone() {
    emit(state.copyWith(screen: AppScreen.menu));
  }

  void setName(String name) {
    emit(state.copyWith(playerName: name, screen: AppScreen.lobby));
  }

  void joinedRoom(String roomId, String playerId) {
    emit(state.copyWith(
      screen: AppScreen.room,
      roomId: roomId,
      playerId: playerId,
    ));
  }

  void gameStarted() {
    emit(state.copyWith(screen: AppScreen.game));
  }

  void leaveRoom() {
    emit(state.copyWith(screen: AppScreen.lobby, roomId: null));
  }

  void leaveGame() {
    emit(state.copyWith(screen: AppScreen.room));
  }

  void backToMenu() {
    emit(state.copyWith(screen: AppScreen.menu, roomId: null));
  }
}
