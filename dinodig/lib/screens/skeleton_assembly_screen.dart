import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/dinosaur.dart';
import '../theme/app_theme.dart';
import '../widgets/dino_painter.dart';

enum BonePart {
  skull,
  spine,
  ribs,
  tail,
  legs,
}

extension BonePartInfo on BonePart {
  String get label {
    switch (this) {
      case BonePart.skull:
        return 'Skull';
      case BonePart.spine:
        return 'Spine';
      case BonePart.ribs:
        return 'Ribs';
      case BonePart.tail:
        return 'Tail';
      case BonePart.legs:
        return 'Legs';
    }
  }

  IconData get icon {
    switch (this) {
      case BonePart.skull:
        return Icons.psychology_rounded;
      case BonePart.spine:
        return Icons.linear_scale_rounded;
      case BonePart.ribs:
        return Icons.view_week_rounded;
      case BonePart.tail:
        return Icons.gesture_rounded;
      case BonePart.legs:
        return Icons.directions_walk_rounded;
    }
  }
}

class SkeletonAssemblyScreen extends StatefulWidget {
  final Dinosaur dinosaur;

  const SkeletonAssemblyScreen({super.key, required this.dinosaur});

  @override
  State<SkeletonAssemblyScreen> createState() => _SkeletonAssemblyScreenState();
}

class _SkeletonAssemblyScreenState extends State<SkeletonAssemblyScreen> {
  final Set<BonePart> _placedParts = {};
  late List<BonePart> _trayParts;

  @override
  void initState() {
    super.initState();
    _resetAssembly();
  }

  void _resetAssembly() {
    _placedParts.clear();
    _trayParts = List.of(BonePart.values)..shuffle();
  }

  bool get _isComplete => _placedParts.length == BonePart.values.length;

  void _onPartPlaced(BonePart part) {
    if (_placedParts.contains(part)) return;
    HapticFeedback.mediumImpact();
    setState(() {
      _placedParts.add(part);
    });
    if (_isComplete) {
      Future.delayed(const Duration(milliseconds: 250), () {
        if (mounted) _showCompleteDialog();
      });
    }
  }

  void _showCompleteDialog() {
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
              const Icon(
                Icons.workspace_premium_rounded,
                color: AppColors.sandyAmber,
                size: 68,
              ),
              const SizedBox(height: 10),
              Text(
                'Skeleton Assembled!',
                style: Theme.of(ctx).textTheme.headlineMedium,
              ),
              const SizedBox(height: 6),
              Text(
                'You put together the complete ${widget.dinosaur.name} skeleton!',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.mutedInk,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 14),
              DinoIllustration(
                species: widget.dinosaur.species,
                color: widget.dinosaur.accentColor,
                size: 120,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.of(ctx).pop();
                        setState(_resetAssembly);
                      },
                      child: const Text('Build Again'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.of(ctx).pop();
                        Navigator.of(context).pop();
                      },
                      child: const Text('Done!'),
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

  @override
  Widget build(BuildContext context) {
    final remaining =
        _trayParts.where((p) => !_placedParts.contains(p)).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text('Assemble ${widget.dinosaur.name}'),
        actions: [
          IconButton(
            onPressed: () => setState(_resetAssembly),
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Reset',
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: Column(
            children: [
              Text(
                'Drag each bone to its matching spot on the blueprint!',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.mutedInk,
                  fontWeight: FontWeight.w700,
                  fontSize: 13.5,
                ),
              ),
              const SizedBox(height: 14),
              // Blueprint drop zone
              Expanded(
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF3E2D20),
                    borderRadius: BorderRadius.circular(26),
                    border: Border.all(
                      color: AppColors.dirtMid,
                      width: 5,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      // Top row: Tail - Spine - Skull
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _BoneDropSlot(
                            part: BonePart.tail,
                            placed: _placedParts.contains(BonePart.tail),
                            onAccept: () => _onPartPlaced(BonePart.tail),
                          ),
                          _BoneDropSlot(
                            part: BonePart.spine,
                            placed: _placedParts.contains(BonePart.spine),
                            onAccept: () => _onPartPlaced(BonePart.spine),
                          ),
                          _BoneDropSlot(
                            part: BonePart.skull,
                            placed: _placedParts.contains(BonePart.skull),
                            onAccept: () => _onPartPlaced(BonePart.skull),
                          ),
                        ],
                      ),
                      // Center preview
                      DinoIllustration(
                        species: widget.dinosaur.species,
                        color: widget.dinosaur.accentColor,
                        isFossil: true,
                        isLocked: !_isComplete && _placedParts.isEmpty,
                        size: 135,
                      ),
                      // Bottom row: Ribs - Legs
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _BoneDropSlot(
                            part: BonePart.ribs,
                            placed: _placedParts.contains(BonePart.ribs),
                            onAccept: () => _onPartPlaced(BonePart.ribs),
                          ),
                          _BoneDropSlot(
                            part: BonePart.legs,
                            placed: _placedParts.contains(BonePart.legs),
                            onAccept: () => _onPartPlaced(BonePart.legs),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              // Draggable bone tray
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.ink.withValues(alpha: 0.06),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: remaining.isEmpty
                    ? const Center(
                        child: Text(
                          'All bones placed! Great job!',
                          style: TextStyle(
                            color: AppColors.dinoGreen,
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                          ),
                        ),
                      )
                    : Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        alignment: WrapAlignment.center,
                        children: remaining
                            .map((part) => _DraggableBoneChip(part: part))
                            .toList(),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BoneDropSlot extends StatelessWidget {
  final BonePart part;
  final bool placed;
  final VoidCallback onAccept;

  const _BoneDropSlot({
    required this.part,
    required this.placed,
    required this.onAccept,
  });

  @override
  Widget build(BuildContext context) {
    return DragTarget<BonePart>(
      onWillAcceptWithDetails: (details) => details.data == part && !placed,
      onAcceptWithDetails: (_) => onAccept(),
      builder: (context, candidateData, rejectedData) {
        final hovering = candidateData.isNotEmpty;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: 88,
          height: 68,
          decoration: BoxDecoration(
            color: placed
                ? AppColors.boneCream
                : hovering
                    ? AppColors.sandyAmber.withValues(alpha: 0.35)
                    : Colors.white.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: placed
                  ? AppColors.dinoGreen
                  : hovering
                      ? AppColors.sandyAmber
                      : Colors.white.withValues(alpha: 0.35),
              width: 2,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                placed ? Icons.check_circle_rounded : part.icon,
                color: placed ? AppColors.dinoGreen : AppColors.boneCream,
                size: 24,
              ),
              const SizedBox(height: 2),
              Text(
                part.label,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                  color: placed ? AppColors.ink : AppColors.boneCream,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _DraggableBoneChip extends StatelessWidget {
  final BonePart part;

  const _DraggableBoneChip({required this.part});

  @override
  Widget build(BuildContext context) {
    final chip = Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.boneCream,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.dirtMid, width: 2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(part.icon, color: AppColors.dirtDark, size: 20),
          const SizedBox(width: 6),
          Text(
            part.label,
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              color: AppColors.ink,
              fontSize: 13.5,
            ),
          ),
        ],
      ),
    );

    return Draggable<BonePart>(
      data: part,
      feedback: Material(
        color: Colors.transparent,
        child: Transform.scale(scale: 1.08, child: chip),
      ),
      childWhenDragging: Opacity(opacity: 0.35, child: chip),
      child: chip,
    );
  }
}
