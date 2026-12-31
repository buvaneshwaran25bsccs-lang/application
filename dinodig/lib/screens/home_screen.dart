import 'package:flutter/material.dart';
import '../data/dinosaur_data.dart';
import '../models/dinosaur.dart';
import '../state/game_state.dart';
import '../state/sound_state.dart';
import '../theme/app_theme.dart';
import '../widgets/dino_painter.dart';
import '../widgets/responsive_layout.dart';
import 'dig_site_screen.dart';
import 'dino_selection_screen.dart';
import 'fossil_collection_screen.dart';

class HomeScreen extends StatelessWidget {
  final GameState gameState;
  final SoundState? soundState;
  final VoidCallback? onOpenProfile;
  final void Function(int tabIndex)? onNavigateTab;

  const HomeScreen({
    super.key,
    required this.gameState,
    this.soundState,
    this.onOpenProfile,
    this.onNavigateTab,
  });

  void _showSoundControls(BuildContext context) {
    final sound = soundState;
    if (sound == null) return;
    sound.playButtonClick();

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => ListenableBuilder(
        listenable: sound,
        builder: (_, __) => Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 44,
                height: 5,
                decoration: BoxDecoration(
                  color: AppColors.ink.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Sound & Music Controls',
                style: Theme.of(ctx).textTheme.titleLarge,
              ),
              const SizedBox(height: 14),
              SwitchListTile(
                title: const Text(
                  'Background Music',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: const Text('Playful prehistoric adventure music'),
                secondary: const Icon(Icons.music_note_rounded,
                    color: AppColors.dinoGreen),
                value: sound.musicEnabled,
                onChanged: sound.toggleMusic,
              ),
              SwitchListTile(
                title: const Text(
                  'Sound Effects',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: const Text('Brushing, discovery & button sounds'),
                secondary: const Icon(Icons.volume_up_rounded,
                    color: AppColors.sandyAmber),
                value: sound.sfxEnabled,
                onChanged: sound.toggleSfx,
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  const Icon(Icons.volume_down_rounded,
                      color: AppColors.mutedInk),
                  Expanded(
                    child: Slider(
                      value: sound.volume,
                      activeColor: AppColors.dinoGreen,
                      onChanged: sound.setVolume,
                    ),
                  ),
                  const Icon(Icons.volume_up_rounded,
                      color: AppColors.mutedInk),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showRandomFact(BuildContext context) {
    final dinos = DinosaurData.dinosaurs;
    final dino = dinos[DateTime.now().second % dinos.length];
    final fact = dino.funFacts[DateTime.now().millisecond % dino.funFacts.length];

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 44,
              height: 5,
              decoration: BoxDecoration(
                color: AppColors.ink.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            const SizedBox(height: 14),
            DinoIllustration(
              species: dino.species,
              color: dino.accentColor,
              size: 96,
            ),
            const SizedBox(height: 8),
            Text(
              '${dino.name} Fact!',
              style: Theme.of(ctx).textTheme.titleLarge,
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Text(
                fact,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppColors.ink,
                  height: 1.4,
                ),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cool!'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: gameState,
      builder: (context, _) {
        final nextDino = DinosaurData.dinosaurs.firstWhere(
          (d) => !gameState.isDiscovered(d.id),
          orElse: () => DinosaurData.dinosaurs.first,
        );

        void openDigSite() {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => DigSiteScreen(
                dinosaur: nextDino,
                gameState: gameState,
              ),
            ),
          );
        }

        return SafeArea(
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Icon(
                                    Icons.explore_rounded,
                                    color: AppColors.dinoGreen,
                                    size: 28,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    'DinoDig',
                                    style: Theme.of(context)
                                        .textTheme
                                        .headlineMedium,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                gameState.explorerRank,
                                style: const TextStyle(
                                  color: AppColors.mutedInk,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13.5,
                                ),
                              ),
                            ],
                          ),
                          Row(
                            children: [
                              if (onOpenProfile != null)
                                Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: IconButton.filledTonal(
                                    onPressed: onOpenProfile,
                                    icon: const Icon(
                                      Icons.person_rounded,
                                      color: AppColors.berryPurple,
                                    ),
                                    tooltip: 'Explorer Profile',
                                  ),
                                ),
                              if (soundState != null)
                                Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: IconButton.filledTonal(
                                    onPressed: () =>
                                        _showSoundControls(context),
                                    icon: Icon(
                                      soundState!.musicEnabled ||
                                              soundState!.sfxEnabled
                                          ? Icons.volume_up_rounded
                                          : Icons.volume_off_rounded,
                                      color: AppColors.dinoGreen,
                                    ),
                                    tooltip: 'Sound Controls',
                                  ),
                                ),
                              _StatPill(
                                icon: Icons.star_rounded,
                                value: '${gameState.stars}',
                                color: AppColors.sandyAmber,
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      _HeroBanner(
                        dino: nextDino,
                        discovered: gameState.discoveredCount,
                        total: gameState.totalDinosaurs,
                        onStartDig: openDigSite,
                      ),
                      const SizedBox(height: 20),
                      Text(
                        'Explore DinoDig',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 12),
                      GridView.count(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisCount: 2,
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 12,
                        childAspectRatio: 1.48,
                        children: [
                          _QuickActionTile(
                            title: 'Explore Dinosaurs',
                            subtitle: 'Choose a dinosaur',
                            icon: Icons.travel_explore_rounded,
                            color: AppColors.skyTeal,
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => DinoSelectionScreen(
                                    gameState: gameState,
                                  ),
                                ),
                              );
                            },
                          ),
                          _QuickActionTile(
                            title: 'Start Digging',
                            subtitle: 'Excavate a fossil',
                            icon: Icons.hardware_rounded,
                            color: AppColors.terracotta,
                            onTap: openDigSite,
                          ),
                          _QuickActionTile(
                            title: 'Dinosaur Facts',
                            subtitle: 'Fun dino trivia',
                            icon: Icons.lightbulb_rounded,
                            color: AppColors.sandyAmber,
                            onTap: () => _showRandomFact(context),
                          ),
                          _QuickActionTile(
                            title: 'Quiz',
                            subtitle: 'Win explorer stars',
                            icon: Icons.quiz_rounded,
                            color: AppColors.dinoGreen,
                            onTap: () => onNavigateTab?.call(2),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _WideActionTile(
                        title: 'My Collection',
                        subtitle:
                            '${gameState.discoveredCount}/${gameState.totalDinosaurs} fossils unlocked • View discovered bones',
                        icon: Icons.collections_bookmark_rounded,
                        color: AppColors.berryPurple,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => FossilCollectionScreen(
                                gameState: gameState,
                              ),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 22),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Dig Sites',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          Text(
                            '${gameState.discoveredCount}/${gameState.totalDinosaurs} Found',
                            style: const TextStyle(
                              color: AppColors.dinoGreen,
                              fontWeight: FontWeight.w800,
                              fontSize: 13.5,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                sliver: SliverGrid(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: ResponsiveLayout.gridColumns(context),
                    mainAxisSpacing: 14,
                    crossAxisSpacing: 14,
                    childAspectRatio: 0.88,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final dino = DinosaurData.dinosaurs[index];
                      final found = gameState.isDiscovered(dino.id);
                      return _DigSiteCard(
                        dino: dino,
                        isDiscovered: found,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => DigSiteScreen(
                                dinosaur: dino,
                                gameState: gameState,
                              ),
                            ),
                          );
                        },
                      );
                    },
                    childCount: DinosaurData.dinosaurs.length,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _HeroBanner extends StatelessWidget {
  final Dinosaur dino;
  final int discovered;
  final int total;
  final VoidCallback onStartDig;

  const _HeroBanner({
    required this.dino,
    required this.discovered,
    required this.total,
    required this.onStartDig,
  });

  @override
  Widget build(BuildContext context) {
    final progress = total == 0 ? 0.0 : discovered / total;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.dinoGreen, AppColors.skyTeal],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: AppColors.dinoGreen.withValues(alpha: 0.28),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.22),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: const Text(
                    'READY TO EXCAVATE?',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.7,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  dino.digSiteName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Uncover a hidden fossil using your pickaxe, hammer & brush!',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.92),
                    fontSize: 13,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 8,
                    backgroundColor: Colors.white.withValues(alpha: 0.25),
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      AppColors.sandyAmber,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                ElevatedButton.icon(
                  onPressed: onStartDig,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.sandyAmber,
                    foregroundColor: AppColors.ink,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 18, vertical: 10),
                  ),
                  icon: const Icon(Icons.hardware_rounded, size: 18),
                  label: const Text('Start Digging!'),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          DinoIllustration(
            species: dino.species,
            color: Colors.white,
            isFossil: true,
            size: 92,
          ),
        ],
      ),
    );
  }
}

class _DigSiteCard extends StatelessWidget {
  final Dinosaur dino;
  final bool isDiscovered;
  final VoidCallback onTap;

  const _DigSiteCard({
    required this.dino,
    required this.isDiscovered,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(24),
      elevation: 2,
      shadowColor: AppColors.ink.withValues(alpha: 0.08),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: dino.accentColor.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      dino.digDifficulty,
                      style: TextStyle(
                        color: dino.accentColor,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  if (isDiscovered)
                    const Icon(
                      Icons.check_circle_rounded,
                      color: AppColors.dinoGreen,
                      size: 20,
                    )
                  else
                    const Icon(
                      Icons.help_outline_rounded,
                      color: AppColors.mutedInk,
                      size: 18,
                    ),
                ],
              ),
              Expanded(
                child: Center(
                  child: DinoIllustration(
                    species: dino.species,
                    color: dino.accentColor,
                    isFossil: !isDiscovered,
                    isLocked: false,
                    size: 92,
                  ),
                ),
              ),
              Text(
                dino.digSiteName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 14.5,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                isDiscovered ? dino.name : 'Mystery Fossil',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: isDiscovered ? AppColors.dinoGreen : AppColors.mutedInk,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _QuickActionTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(22),
      elevation: 2,
      shadowColor: AppColors.ink.withValues(alpha: 0.08),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 22),
              ),
              const SizedBox(height: 8),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 13.5,
                  color: AppColors.ink,
                ),
              ),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.mutedInk,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WideActionTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _WideActionTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: Colors.white, size: 24),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.mutedInk,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward_ios_rounded, color: color, size: 18),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatPill extends StatelessWidget {
  final IconData icon;
  final String value;
  final Color color;

  const _StatPill({
    required this.icon,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(999),
        boxShadow: [
          BoxShadow(
            color: AppColors.ink.withValues(alpha: 0.06),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(width: 6),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: 16,
              color: AppColors.ink,
            ),
          ),
        ],
      ),
    );
  }
}
