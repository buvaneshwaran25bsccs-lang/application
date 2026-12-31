import 'package:flutter/material.dart';
import '../data/dinosaur_data.dart';
import '../models/dinosaur.dart';
import '../state/game_state.dart';
import '../theme/app_theme.dart';
import '../widgets/dino_painter.dart';
import 'skeleton_assembly_screen.dart';

class FossilCollectionScreen extends StatefulWidget {
  final GameState gameState;

  const FossilCollectionScreen({super.key, required this.gameState});

  @override
  State<FossilCollectionScreen> createState() => _FossilCollectionScreenState();
}

class _FossilCollectionScreenState extends State<FossilCollectionScreen> {
  bool _showBonesOnly = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Fossil Collection'),
      ),
      body: ListenableBuilder(
        listenable: widget.gameState,
        builder: (context, _) {
          final discovered = DinosaurData.dinosaurs
              .where((d) => widget.gameState.isDiscovered(d.id))
              .toList();
          final locked = DinosaurData.dinosaurs
              .where((d) => !widget.gameState.isDiscovered(d.id))
              .toList();

          return SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              children: [
                // Summary banner
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.berryPurple, AppColors.skyTeal],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.collections_bookmark_rounded,
                        color: Colors.white,
                        size: 40,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${discovered.length} of ${DinosaurData.dinosaurs.length} Fossils Found',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w900,
                                fontSize: 18,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              discovered.isEmpty
                                  ? 'Start digging to add your first dinosaur bone!'
                                  : 'Tap any fossil below to inspect its bones!',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.9),
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                // Toggle between Bone Skeleton & Living Dino view
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Discovered Bones',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    SegmentedButton<bool>(
                      segments: const [
                        ButtonSegment(
                          value: true,
                          label: Text('Bones'),
                          icon: Icon(Icons.pets_rounded, size: 16),
                        ),
                        ButtonSegment(
                          value: false,
                          label: Text('Dino'),
                          icon: Icon(Icons.auto_awesome_rounded, size: 16),
                        ),
                      ],
                      selected: {_showBonesOnly},
                      onSelectionChanged: (val) {
                        setState(() => _showBonesOnly = val.first);
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (discovered.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: const Column(
                      children: [
                        Icon(
                          Icons.search_rounded,
                          size: 48,
                          color: AppColors.mutedInk,
                        ),
                        SizedBox(height: 8),
                        Text(
                          'No fossils in your collection yet!',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 16,
                            color: AppColors.ink,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Visit a Dig Site and brush away the sand to uncover dinosaur bones.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppColors.mutedInk,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 0.88,
                    ),
                    itemCount: discovered.length,
                    itemBuilder: (context, index) {
                      final dino = discovered[index];
                      return _FossilCard(
                        dino: dino,
                        showBone: _showBonesOnly,
                        onTap: () => _showBoneDetail(context, dino),
                      );
                    },
                  ),
                if (locked.isNotEmpty) ...[
                  const SizedBox(height: 22),
                  Text(
                    'Still Hidden (${locked.length})',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 10),
                  ...locked.map(
                    (dino) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.boneCream.withValues(alpha: 0.7),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Row(
                          children: [
                            DinoIllustration(
                              species: dino.species,
                              color: dino.accentColor,
                              isLocked: true,
                              size: 54,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Mystery Dinosaur Bone',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.ink,
                                    ),
                                  ),
                                  Text(
                                    'Dig at ${dino.digSiteName} to unlock',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.mutedInk,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(
                              Icons.lock_rounded,
                              color: AppColors.mutedInk,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  void _showBoneDetail(BuildContext context, Dinosaur dino) {
    showDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: AppColors.background,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF4A3728),
                  borderRadius: BorderRadius.circular(22),
                ),
                child: DinoIllustration(
                  species: dino.species,
                  color: dino.accentColor,
                  isFossil: true,
                  size: 130,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                '${dino.name} Skeleton',
                textAlign: TextAlign.center,
                style: Theme.of(ctx).textTheme.titleLarge,
              ),
              const SizedBox(height: 4),
              Text(
                'Found at ${dino.digSiteName} • ${dino.era}',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 12.5,
                  color: AppColors.mutedInk,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                dino.funFacts.first,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.ink,
                  height: 1.35,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(ctx).pop(),
                      child: const Text('Close'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.of(ctx).pop();
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) =>
                                SkeletonAssemblyScreen(dinosaur: dino),
                          ),
                        );
                      },
                      icon: const Icon(Icons.extension_rounded, size: 18),
                      label: const Text('Assemble'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FossilCard extends StatelessWidget {
  final Dinosaur dino;
  final bool showBone;
  final VoidCallback onTap;

  const _FossilCard({
    required this.dino,
    required this.showBone,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: showBone ? const Color(0xFF4A3728) : AppColors.surface,
      borderRadius: BorderRadius.circular(22),
      elevation: 2,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            children: [
              Expanded(
                child: Center(
                  child: DinoIllustration(
                    species: dino.species,
                    color: dino.accentColor,
                    isFossil: showBone,
                    size: 96,
                  ),
                ),
              ),
              Text(
                dino.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                  color: showBone ? AppColors.boneCream : AppColors.ink,
                ),
              ),
              Text(
                dino.digSiteName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: showBone
                      ? AppColors.boneCream.withValues(alpha: 0.78)
                      : AppColors.mutedInk,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
