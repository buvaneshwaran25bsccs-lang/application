import 'package:flutter/material.dart';
import '../data/dinosaur_data.dart';
import '../models/dinosaur.dart';
import '../state/game_state.dart';
import '../theme/app_theme.dart';
import '../widgets/dino_painter.dart';
import 'dig_site_screen.dart';

class DinoSelectionScreen extends StatefulWidget {
  final GameState gameState;

  const DinoSelectionScreen({super.key, required this.gameState});

  @override
  State<DinoSelectionScreen> createState() => _DinoSelectionScreenState();
}

class _DinoSelectionScreenState extends State<DinoSelectionScreen> {
  DinoDiet? _selectedDiet;

  List<Dinosaur> get _filteredDinosaurs {
    if (_selectedDiet == null) return DinosaurData.dinosaurs;
    return DinosaurData.dinosaurs
        .where((d) => d.diet == _selectedDiet)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Choose a Dinosaur'),
      ),
      body: ListenableBuilder(
        listenable: widget.gameState,
        builder: (context, _) {
          final dinos = _filteredDinosaurs;
          return SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 6, 20, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Pick a prehistoric friend to excavate!',
                        style: TextStyle(
                          color: AppColors.mutedInk,
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 12),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _FilterChipPill(
                              label: 'All Dinosaurs',
                              selected: _selectedDiet == null,
                              color: AppColors.dinoGreen,
                              onTap: () => setState(() => _selectedDiet = null),
                            ),
                            const SizedBox(width: 8),
                            _FilterChipPill(
                              label: 'Plant Eaters',
                              selected: _selectedDiet == DinoDiet.herbivore,
                              color: AppColors.leafGreen,
                              onTap: () => setState(
                                () => _selectedDiet = DinoDiet.herbivore,
                              ),
                            ),
                            const SizedBox(width: 8),
                            _FilterChipPill(
                              label: 'Meat Eaters',
                              selected: _selectedDiet == DinoDiet.carnivore,
                              color: AppColors.terracotta,
                              onTap: () => setState(
                                () => _selectedDiet = DinoDiet.carnivore,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                    itemCount: dinos.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 14),
                    itemBuilder: (context, index) {
                      final dino = dinos[index];
                      final discovered =
                          widget.gameState.isDiscovered(dino.id);
                      return _DinoSelectionCard(
                        dino: dino,
                        discovered: discovered,
                        onDigTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => DigSiteScreen(
                                dinosaur: dino,
                                gameState: widget.gameState,
                              ),
                            ),
                          );
                        },
                      );
                    },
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

class _FilterChipPill extends StatelessWidget {
  final String label;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  const _FilterChipPill({
    required this.label,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? color : AppColors.surface,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected ? color : AppColors.ink.withValues(alpha: 0.1),
            width: 1.5,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : AppColors.ink,
            fontWeight: FontWeight.w800,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}

class _DinoSelectionCard extends StatelessWidget {
  final Dinosaur dino;
  final bool discovered;
  final VoidCallback onDigTap;

  const _DinoSelectionCard({
    required this.dino,
    required this.discovered,
    required this.onDigTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.ink.withValues(alpha: 0.07),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 94,
            height: 94,
            decoration: BoxDecoration(
              color: dino.accentColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Center(
              child: DinoIllustration(
                species: dino.species,
                color: dino.accentColor,
                size: 82,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        dino.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 16.5,
                          color: AppColors.ink,
                        ),
                      ),
                    ),
                    if (discovered)
                      const Icon(
                        Icons.check_circle_rounded,
                        color: AppColors.dinoGreen,
                        size: 20,
                      ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  '"${dino.pronunciation}"',
                  style: const TextStyle(
                    fontSize: 12,
                    fontStyle: FontStyle.italic,
                    color: AppColors.mutedInk,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    _MiniBadge(
                      label: dino.dietLabel,
                      color: dino.accentColor,
                    ),
                    _MiniBadge(
                      label: dino.digDifficulty,
                      color: AppColors.sandyAmber,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: onDigTap,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: dino.accentColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    icon: const Icon(Icons.hardware_rounded, size: 18),
                    label: Text(
                      discovered ? 'Dig Again' : 'Dig ${dino.digSiteName}',
                      style: const TextStyle(fontSize: 13.5),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniBadge extends StatelessWidget {
  final String label;
  final Color color;

  const _MiniBadge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}
