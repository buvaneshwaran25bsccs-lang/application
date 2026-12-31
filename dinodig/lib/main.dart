import 'package:flutter/material.dart';
import 'screens/dino_selection_screen.dart';
import 'screens/fossil_collection_screen.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/quiz_screen.dart';
import 'screens/welcome_screen.dart';
import 'services/firebase_service.dart';
import 'state/auth_state.dart';
import 'state/game_state.dart';
import 'state/sound_state.dart';
import 'theme/app_theme.dart';
import 'widgets/responsive_layout.dart';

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
      DinoSelectionScreen(gameState: _gameState),
      QuizScreen(gameState: _gameState),
      FossilCollectionScreen(gameState: _gameState),
      ProfileScreen(
        authState: _authState,
        gameState: _gameState,
        onLogout: () => setState(() => _authState.logout()),
      ),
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
                  body: ResponsiveLayout(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 240),
                      child: KeyedSubtree(
                        key: ValueKey(_currentIndex),
                        child: screens[_currentIndex],
                      ),
                    ),
                  ),
                  bottomNavigationBar: NavigationBar(
                    selectedIndex: _currentIndex,
                    backgroundColor: AppColors.surface,
                    indicatorColor: AppColors.dinoGreen.withValues(alpha: 0.16),
                    onDestinationSelected: (index) {
                      _soundState.playButtonClick();
                      setState(() => _currentIndex = index);
                    },
                    destinations: const [
                      NavigationDestination(
                        icon: Icon(Icons.home_outlined),
                        selectedIcon:
                            Icon(Icons.home_rounded, color: AppColors.dinoGreen),
                        label: 'Home',
                      ),
                      NavigationDestination(
                        icon: Icon(Icons.hardware_outlined),
                        selectedIcon: Icon(Icons.hardware_rounded,
                            color: AppColors.dinoGreen),
                        label: 'Dig',
                      ),
                      NavigationDestination(
                        icon: Icon(Icons.quiz_outlined),
                        selectedIcon:
                            Icon(Icons.quiz_rounded, color: AppColors.dinoGreen),
                        label: 'Quiz',
                      ),
                      NavigationDestination(
                        icon: Icon(Icons.collections_bookmark_outlined),
                        selectedIcon: Icon(Icons.collections_bookmark_rounded,
                            color: AppColors.dinoGreen),
                        label: 'Collection',
                      ),
                      NavigationDestination(
                        icon: Icon(Icons.person_outline_rounded),
                        selectedIcon: Icon(Icons.person_rounded,
                            color: AppColors.dinoGreen),
                        label: 'Profile',
                      ),
                    ],
                  ),
                ),
    );
  }
}
