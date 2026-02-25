import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'state/app_cubit.dart';
import 'network/socket_service.dart';
import 'ui/screens/splash_screen.dart';
import 'ui/screens/menu_screen.dart';
import 'ui/screens/lobby_screen.dart';
import 'ui/screens/room_screen.dart';
import 'ui/screens/game_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Lock to landscape + immersive sticky
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

  runApp(const MobiHaxApp());
}

class MobiHaxApp extends StatefulWidget {
  const MobiHaxApp({super.key});

  @override
  State<MobiHaxApp> createState() => _MobiHaxAppState();
}

class _MobiHaxAppState extends State<MobiHaxApp> {
  final SocketService _socketService = SocketService();

  @override
  void dispose() {
    _socketService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AppCubit(),
      child: MaterialApp(
        title: 'MobiHax',
        debugShowCheckedModeBanner: false,
        theme: ThemeData.dark().copyWith(
          scaffoldBackgroundColor: const Color(0xFF1A1A2E),
        ),
        home: BlocBuilder<AppCubit, AppState>(
          builder: (context, state) {
            switch (state.screen) {
              case AppScreen.splash:
                return const SplashScreen();
              case AppScreen.menu:
                return MenuScreen(socketService: _socketService);
              case AppScreen.lobby:
                return LobbyScreen(socketService: _socketService);
              case AppScreen.room:
                return RoomScreen(socketService: _socketService);
              case AppScreen.game:
                return GameScreen(socketService: _socketService);
            }
          },
        ),
      ),
    );
  }
}
