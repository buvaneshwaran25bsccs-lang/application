import 'package:flutter/material.dart';
import '../data/dinosaur_data.dart';
import '../state/auth_state.dart';
import '../state/game_state.dart';
import '../theme/app_theme.dart';

class ProfileScreen extends StatelessWidget {
  final AuthState authState;
  final GameState gameState;
  final VoidCallback onLogout;

  const ProfileScreen({
    super.key,
    required this.authState,
    required this.gameState,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Explorer Profile'),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.of(context).pop();
              onLogout();
            },
            icon: const Icon(Icons.logout_rounded, color: AppColors.terracotta),
            tooltip: 'Log Out',
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: Listenable.merge([authState, gameState]),
        builder: (context, _) {
          final user = authState.currentUser;
          final username = user?.name ?? 'Junior Explorer';
          final email = user?.email ?? 'explorer@dinodig.app';
          final earnedBadges =
              gameState.badges.where((b) => b.unlocked).toList();
          final completedDinos = DinosaurData.dinosaurs
              .where((d) => gameState.isDiscovered(d.id))
              .toList();
          final quizProgress = DinosaurData.quizQuestions.isEmpty
              ? 0.0
              : gameState.bestQuizScore / DinosaurData.quizQuestions.length;

          return SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
              children: [
                // Profile header card
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.dinoGreen, AppColors.skyTeal],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(26),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 34,
                        backgroundColor: Colors.white,
                        child: Text(
                          username.isNotEmpty
                              ? username[0].toUpperCase()
                              : 'D',
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w900,
                            color: AppColors.dinoGreen,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              username,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            Text(
                              email,
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.88),
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.22),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                '${gameState.explorerRank} • ${gameState.stars} ★',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                // Completed Levels
                Text(
                  'Completed Levels (${completedDinos.length}/${gameState.totalDinosaurs})',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: completedDinos.isEmpty
                      ? const Text(
                          'No levels completed yet. Start digging to finish your first level!',
                          style: TextStyle(
                            color: AppColors.mutedInk,
                            fontWeight: FontWeight.w600,
                          ),
                        )
                      : Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: completedDinos
                              .map(
                                (d) => Chip(
                                  avatar: const Icon(
                                    Icons.check_circle_rounded,
                                    color: AppColors.dinoGreen,
                                    size: 18,
                                  ),
                                  label: Text(
                                    '${d.digSiteName} (${d.digDifficulty})',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 12.5,
                                    ),
                                  ),
                                  backgroundColor: AppColors.dinoGreen
                                      .withValues(alpha: 0.12),
                                ),
                              )
                              .toList(),
                        ),
                ),
                const SizedBox(height: 18),

                // Quiz Progress
                Text(
                  'Quiz Progress',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Best Score: ${gameState.bestQuizScore}/${DinosaurData.quizQuestions.length}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 14.5,
                            ),
                          ),
                          Text(
                            'Quizzes Played: ${gameState.quizzesCompleted}',
                            style: const TextStyle(
                              color: AppColors.mutedInk,
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: quizProgress,
                          minHeight: 10,
                          backgroundColor: AppColors.boneCream,
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            AppColors.sandyAmber,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                // Earned Badges
                Text(
                  'Earned Badges (${earnedBadges.length}/${gameState.badges.length})',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: earnedBadges.isEmpty
                      ? const Text(
                          'No badges earned yet. Excavate fossils and take quizzes to earn badges!',
                          style: TextStyle(
                            color: AppColors.mutedInk,
                            fontWeight: FontWeight.w600,
                          ),
                        )
                      : Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: earnedBadges
                              .map(
                                (b) => Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: b.color.withValues(alpha: 0.14),
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(b.icon, color: b.color, size: 18),
                                      const SizedBox(width: 6),
                                      Text(
                                        b.title,
                                        style: TextStyle(
                                          fontWeight: FontWeight.w800,
                                          fontSize: 12.5,
                                          color: b.color,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
