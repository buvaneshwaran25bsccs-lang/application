import 'package:flutter/material.dart';
import '../models/dinosaur.dart';
import '../theme/app_theme.dart';
import 'dino_painter.dart';

class Dino3DViewer extends StatefulWidget {
  final Dinosaur dinosaur;
  final bool isFossil;

  const Dino3DViewer({
    super.key,
    required this.dinosaur,
    this.isFossil = false,
  });

  @override
  State<Dino3DViewer> createState() => _Dino3DViewerState();
}

class _Dino3DViewerState extends State<Dino3DViewer> {
  double _rotX = -0.15;
  double _rotY = 0.25;

  void _resetAngle() {
    setState(() {
      _rotX = -0.15;
      _rotY = 0.25;
    });
  }

  @override
  Widget build(BuildContext context) {
    final matrix = Matrix4.identity()
      ..setEntry(3, 2, 0.0016)
      ..rotateX(_rotX)
      ..rotateY(_rotY);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          onPanUpdate: (details) {
            setState(() {
              _rotY += details.delta.dx * 0.012;
              _rotX = (_rotX - details.delta.dy * 0.012).clamp(-1.1, 1.1);
            });
          },
          child: Container(
            width: 250,
            height: 230,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  widget.dinosaur.accentColor.withValues(alpha: 0.16),
                  AppColors.sandLight.withValues(alpha: 0.35),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(26),
              border: Border.all(
                color: widget.dinosaur.accentColor.withValues(alpha: 0.3),
                width: 2,
              ),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                // 3D floor shadow
                Positioned(
                  bottom: 24,
                  child: Container(
                    width: 130,
                    height: 18,
                    decoration: BoxDecoration(
                      color: AppColors.ink.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                Transform(
                  alignment: Alignment.center,
                  transform: matrix,
                  child: DinoIllustration(
                    species: widget.dinosaur.species,
                    color: widget.dinosaur.accentColor,
                    isFossil: widget.isFossil,
                    size: 165,
                  ),
                ),
                Positioned(
                  top: 10,
                  right: 10,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.85),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.threesixty_rounded,
                            size: 16, color: AppColors.ink),
                        SizedBox(width: 4),
                        Text(
                          '3D',
                          style: TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 11,
                            color: AppColors.ink,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'Drag to rotate in 3D',
              style: TextStyle(
                color: AppColors.mutedInk,
                fontWeight: FontWeight.w700,
                fontSize: 12.5,
              ),
            ),
            const SizedBox(width: 8),
            TextButton.icon(
              onPressed: _resetAngle,
              icon: const Icon(Icons.refresh_rounded, size: 16),
              label: const Text('Reset'),
            ),
          ],
        ),
      ],
    );
  }
}
