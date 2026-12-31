import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/dinosaur.dart';
import '../state/game_state.dart';
import '../theme/app_theme.dart';
import '../widgets/dino_animations.dart';
import '../widgets/dino_painter.dart';

class DigSiteScreen extends StatefulWidget {
  final Dinosaur dinosaur;
  final GameState gameState;

  const DigSiteScreen({
    super.key,
    required this.dinosaur,
    required this.gameState,
  });

  @override
  State<DigSiteScreen> createState() => _DigSiteScreenState();
}

class _DigSiteScreenState extends State<DigSiteScreen> {
  late int _crossAxisCount;
  late int _gridSize;
  late List<int> _layers; // 3 = rock, 2 = dirt, 1 = sand, 0 = cleared
  DigTool _selectedTool = DigTool.pickaxe;
  String _feedback =
      'Swipe your finger or tap to brush away sand and uncover the fossil!';
  bool _completed = false;
  int _starsEarnedThisDig = 0;
  int? _lastDraggedIndex;
  final List<Offset?> _brushPoints = [];

  @override
  void initState() {
    super.initState();
    _resetSite();
  }

  void _resetSite() {
    final difficulty = widget.dinosaur.digDifficulty;
    _crossAxisCount = difficulty == 'Easy'
        ? 3
        : difficulty == 'Medium'
            ? 4
            : 5;
    _gridSize = _crossAxisCount * _crossAxisCount;

    final rng = Random(widget.dinosaur.id.hashCode);
    final maxLayer = difficulty == 'Easy' ? 2 : 3;
    _layers = List.generate(_gridSize, (i) {
      if (i % 5 == 0) return 1; // Some sandy spots for instant fun
      return 1 + rng.nextInt(maxLayer);
    });
    _selectedTool = DigTool.brush;
    _feedback = 'Swipe your finger to brush away sand, or switch tools!';
    _completed = false;
    _starsEarnedThisDig = 0;
    _lastDraggedIndex = null;
    _brushPoints.clear();
  }

  void _onBoardPan(Offset localPosition, double boardSize) {
    if (_completed || boardSize <= 0) return;
    if (_selectedTool == DigTool.brush) {
      setState(() {
        _brushPoints.add(localPosition);
      });
    }
    final col = (localPosition.dx / (boardSize / _crossAxisCount))
        .floor()
        .clamp(0, _crossAxisCount - 1);
    final row = (localPosition.dy / (boardSize / _crossAxisCount))
        .floor()
        .clamp(0, _crossAxisCount - 1);
    final index = row * _crossAxisCount + col;
    if (index != _lastDraggedIndex) {
      _lastDraggedIndex = index;
      _onTileTap(index);
    }
  }

  int get _remainingLayers => _layers.fold(0, (sum, v) => sum + v);
  int get _clearedTiles => _layers.where((v) => v == 0).length;

  void _onTileTap(int index) {
    if (_completed || _layers[index] == 0) return;

    final layer = _layers[index];
    final rightTool = (layer == 3 && _selectedTool == DigTool.pickaxe) ||
        (layer == 2 && _selectedTool == DigTool.hammer) ||
        (layer == 1 && _selectedTool == DigTool.brush);

    HapticFeedback.lightImpact();
    SystemSound.play(SystemSoundType.click);

    setState(() {
      if (rightTool) {
        _layers[index] = layer - 1;
        _starsEarnedThisDig += 2;
        widget.gameState.recordTileExcavated(starBonus: 2);
        _feedback = _layers[index] == 0
            ? 'Awesome! You revealed part of the fossil!'
            : 'Great match! Keep digging!';
      } else {
        final needed = layer == 3
            ? DigTool.pickaxe
            : layer == 2
                ? DigTool.hammer
                : DigTool.brush;
        _feedback = 'Tip: Try the ${needed.label} on this layer!';
      }

      if (_remainingLayers == 0 && !_completed) {
        _completed = true;
        HapticFeedback.heavyImpact();
        SystemSound.play(SystemSoundType.alert);
        final isNew = widget.gameState.completeExcavation(widget.dinosaur.id);
        _starsEarnedThisDig += isNew ? 50 : 15;
        Future.delayed(const Duration(milliseconds: 300), () {
          if (mounted) _showDiscoveryDialog(isNew);
        });
      }
    });
  }

  void _showDiscoveryDialog(bool isNew) {
    final dino = widget.dinosaur;
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => Dialog(
        backgroundColor: AppColors.background,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                  color: AppColors.sandyAmber.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  isNew ? 'NEW DISCOVERY!' : 'FOSSIL UNCOVERED!',
                  style: const TextStyle(
                    color: AppColors.deepAmber,
                    fontWeight: FontWeight.w900,
                    fontSize: 12,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              FossilDiscoverySparkle(
                child: DinoIllustration(
                  species: dino.species,
                  color: dino.accentColor,
                  size: 130,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                dino.name,
                textAlign: TextAlign.center,
                style: Theme.of(ctx).textTheme.headlineMedium,
              ),
              Text(
                '"${dino.pronunciation}"',
                style: const TextStyle(
                  color: AppColors.mutedInk,
                  fontStyle: FontStyle.italic,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.star_rounded,
                            color: AppColors.sandyAmber, size: 22),
                        const SizedBox(width: 4),
                        Text(
                          '+$_starsEarnedThisDig Explorer Stars!',
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            color: AppColors.ink,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      dino.funFacts.first,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 13.5,
                        color: AppColors.ink,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.of(ctx).pop();
                        setState(_resetSite);
                      },
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: const Text('Dig Again'),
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
    final progress = _clearedTiles / _gridSize;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.dinosaur.digSiteName),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Row(
                children: [
                  const Icon(Icons.star_rounded,
                      color: AppColors.sandyAmber, size: 20),
                  const SizedBox(width: 4),
                  Text(
                    '+$_starsEarnedThisDig',
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: Column(
            children: [
              // Progress & hint bar
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.ink.withValues(alpha: 0.05),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Fossil Uncovered',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        Text(
                          '${(progress * 100).round()}%',
                          style: const TextStyle(
                            color: AppColors.dinoGreen,
                            fontWeight: FontWeight.w900,
                            fontSize: 15,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 10,
                        backgroundColor: AppColors.boneCream,
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          AppColors.dinoGreen,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _feedback,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.mutedInk,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              // Excavation board
              Expanded(
                child: Center(
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.dirtDark,
                        borderRadius: BorderRadius.circular(26),
                        border: Border.all(
                          color: AppColors.dirtMid,
                          width: 6,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.ink.withValues(alpha: 0.16),
                            blurRadius: 16,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            // Underlying fossil
                            Container(
                              color: const Color(0xFF4A3728),
                              child: Center(
                                child: DinoIllustration(
                                  species: widget.dinosaur.species,
                                  color: widget.dinosaur.accentColor,
                                  isFossil: !_completed,
                                  size: 250,
                                ),
                              ),
                            ),
                            // Layered excavation grid (supports finger swipe & tap)
                            LayoutBuilder(
                              builder: (context, constraints) {
                                final boardSize = constraints.maxWidth;
                                return GestureDetector(
                                  onPanStart: (details) => _onBoardPan(
                                      details.localPosition, boardSize),
                                  onPanUpdate: (details) => _onBoardPan(
                                      details.localPosition, boardSize),
                                  onPanEnd: (_) {
                                    _lastDraggedIndex = null;
                                    if (_selectedTool == DigTool.brush) {
                                      setState(() => _brushPoints.add(null));
                                    }
                                  },
                                  child: Stack(
                                    fit: StackFit.expand,
                                    children: [
                                      GridView.builder(
                                        physics:
                                            const NeverScrollableScrollPhysics(),
                                        gridDelegate:
                                            SliverGridDelegateWithFixedCrossAxisCount(
                                          crossAxisCount: _crossAxisCount,
                                        ),
                                        itemCount: _gridSize,
                                        itemBuilder: (context, index) {
                                          final layer = _layers[index];
                                          if (layer == 0) {
                                            return const SizedBox.shrink();
                                          }
                                          return _LayerTile(
                                            layer: layer,
                                            onTap: () => _onTileTap(index),
                                          );
                                        },
                                      ),
                                      if (!_completed &&
                                          _brushPoints.isNotEmpty)
                                        IgnorePointer(
                                          child: CustomPaint(
                                            painter: _SandBrushPainter(
                                              points: List.of(_brushPoints),
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              // Tool selector
              Row(
                children: DigTool.values.map((tool) {
                  final selected = _selectedTool == tool;
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 5),
                      child: GestureDetector(
                        onTap: () {
                          HapticFeedback.selectionClick();
                          setState(() => _selectedTool = tool);
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          padding: const EdgeInsets.symmetric(
                              vertical: 12, horizontal: 6),
                          decoration: BoxDecoration(
                            color: selected ? tool.color : AppColors.surface,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: selected
                                  ? tool.color
                                  : AppColors.ink.withValues(alpha: 0.08),
                              width: 2,
                            ),
                            boxShadow: selected
                                ? [
                                    BoxShadow(
                                      color: tool.color.withValues(alpha: 0.35),
                                      blurRadius: 10,
                                      offset: const Offset(0, 4),
                                    ),
                                  ]
                                : null,
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                tool.icon,
                                color: selected ? Colors.white : tool.color,
                                size: 28,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                tool.label,
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13.5,
                                  color: selected ? Colors.white : AppColors.ink,
                                ),
                              ),
                              Text(
                                tool.hint,
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w600,
                                  color: selected
                                      ? Colors.white.withValues(alpha: 0.9)
                                      : AppColors.mutedInk,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SandBrushPainter extends CustomPainter {
  final List<Offset?> points;

  const _SandBrushPainter({required this.points});

  @override
  void paint(Canvas canvas, Size size) {
    final strokePaint = Paint()
      ..color = AppColors.sandLight.withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 26
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final path = Path();
    bool started = false;
    for (final pt in points) {
      if (pt == null) {
        started = false;
      } else if (!started) {
        path.moveTo(pt.dx, pt.dy);
        started = true;
      } else {
        path.lineTo(pt.dx, pt.dy);
      }
    }
    canvas.drawPath(path, strokePaint);
  }

  @override
  bool shouldRepaint(covariant _SandBrushPainter oldDelegate) =>
      oldDelegate.points.length != points.length;
}

class _LayerTile extends StatelessWidget {
  final int layer;
  final VoidCallback onTap;

  const _LayerTile({required this.layer, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final Color color = layer == 3
        ? AppColors.rockSlate
        : layer == 2
            ? AppColors.dirtMid
            : AppColors.sandLight;

    final IconData icon = layer == 3
        ? Icons.hexagon_rounded
        : layer == 2
            ? Icons.terrain_rounded
            : Icons.grain_rounded;

    final String label = layer == 3
        ? 'Rock'
        : layer == 2
            ? 'Dirt'
            : 'Sand';

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        margin: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.22),
            width: 1.5,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: Colors.white.withValues(alpha: 0.72),
              size: 24,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.9),
                fontSize: 10,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
