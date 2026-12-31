import 'package:flutter/material.dart';
import '../models/dinosaur.dart';
import '../theme/app_theme.dart';
import 'dino_painter.dart';

/// Adds a playful press-bounce effect to any child button or card.
class BouncyButton extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;

  const BouncyButton({
    super.key,
    required this.child,
    this.onTap,
  });

  @override
  State<BouncyButton> createState() => _BouncyButtonState();
}

class _BouncyButtonState extends State<BouncyButton> {
  double _scale = 1.0;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _scale = 0.94),
      onTapUp: (_) {
        setState(() => _scale = 1.0);
        widget.onTap?.call();
      },
      onTapCancel: () => setState(() => _scale = 1.0),
      child: AnimatedScale(
        scale: _scale,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOutBack,
        child: widget.child,
      ),
    );
  }
}

/// Cute bouncing dinosaur loading animation.
class DinoLoadingIndicator extends StatefulWidget {
  final String message;

  const DinoLoadingIndicator({
    super.key,
    this.message = 'Digging up dinosaurs...',
  });

  @override
  State<DinoLoadingIndicator> createState() => _DinoLoadingIndicatorState();
}

class _DinoLoadingIndicatorState extends State<DinoLoadingIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return Transform.translate(
              offset: Offset(0, -10 * _controller.value),
              child: child,
            );
          },
          child: const DinoIllustration(
            species: DinoSpecies.velociraptor,
            color: AppColors.dinoGreen,
            size: 76,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          widget.message,
          style: const TextStyle(
            fontWeight: FontWeight.w800,
            color: AppColors.mutedInk,
            fontSize: 13.5,
          ),
        ),
      ],
    );
  }
}

/// Celebratory pop-in & sparkle animation when a fossil is discovered.
class FossilDiscoverySparkle extends StatefulWidget {
  final Widget child;

  const FossilDiscoverySparkle({super.key, required this.child});

  @override
  State<FossilDiscoverySparkle> createState() => _FossilDiscoverySparkleState();
}

class _FossilDiscoverySparkleState extends State<FossilDiscoverySparkle>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    )..forward();
    _scale = CurvedAnimation(
      parent: _controller,
      curve: Curves.elasticOut,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scale,
      child: widget.child,
    );
  }
}
