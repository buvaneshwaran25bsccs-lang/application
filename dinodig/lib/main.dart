import 'package:flutter/material.dart';
import 'screens/badges_screen.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'screens/museum_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/quiz_screen.dart';
import 'screens/welcome_screen.dart';
import 'services/firebase_service.dart';
import 'state/auth_state.dart';
import 'state/game_state.dart';
import 'state/sound_state.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final firebaseService = FirebaseService();
  await firebaseService.init();
  runApp(DinoDigApp(firebaseService: firebaseService));
}

class DinoDigApp extends StatefulWidget {
  final FirebaseService? firebaseService;

  const DinoDigApp({super.key, this.firebaseService});

  @override
  State<DinoDigApp> createState() => _DinoDigAppState();
}

class _DinoDigAppState extends State<DinoDigApp> {
  late final GameState _gameState =
      GameState(firebaseService: widget.firebaseService);
  final AuthState _authState = AuthState();
  final SoundState _soundState = SoundState();
  bool _showWelcome = true;
  int _currentIndex = 0;

  @override
  void dispose() {
    _gameState.dispose();
    _authState.dispose();
    _soundState.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      HomeScreen(
        gameState: _gameState,
        soundState: _soundState,
        onOpenProfile: () {
          _soundState.playButtonClick();
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => ProfileScreen(
                authState: _authState,
                gameState: _gameState,
                onLogout: () => setState(() => _authState.logout()),
              ),
            ),
          );
        },
        onNavigateTab: (index) {
          _soundState.playButtonClick();
          setState(() => _currentIndex = index);
        },
      ),
      MuseumScreen(gameState: _gameState),
      QuizScreen(gameState: _gameState),
      BadgesScreen(gameState: _gameState),
    ];

    return MaterialApp(
      title: 'DinoDig',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: _showWelcome
          ? WelcomeScreen(
              onStart: () => setState(() => _showWelcome = false),
            )
          : !_authState.isAuthenticated
              ? LoginScreen(
                  authState: _authState,
                  onAuthenticated: () => setState(() {}),
                )
              : Scaffold(
        body: IndexedStack(
          index: _currentIndex,
          children: screens,
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _currentIndex,
          backgroundColor: AppColors.surface,
          indicatorColor: AppColors.dinoGreen.withValues(alpha: 0.16),
          onDestinationSelected: (index) {
            setState(() => _currentIndex = index);
          },
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.explore_outlined),
              selectedIcon:
                  Icon(Icons.explore_rounded, color: AppColors.dinoGreen),
              label: 'Dig',
            ),
            NavigationDestination(
              icon: Icon(Icons.museum_outlined),
              selectedIcon:
                  Icon(Icons.museum_rounded, color: AppColors.dinoGreen),
              label: 'Museum',
            ),
            NavigationDestination(
              icon: Icon(Icons.quiz_outlined),
              selectedIcon:
                  Icon(Icons.quiz_rounded, color: AppColors.dinoGreen),
              label: 'Quiz',
            ),
            NavigationDestination(
              icon: Icon(Icons.emoji_events_outlined),
              selectedIcon:
                  Icon(Icons.emoji_events_rounded, color: AppColors.dinoGreen),
              label: 'Badges',
            ),
          ],
        ),
      ),
    );
  }
}
