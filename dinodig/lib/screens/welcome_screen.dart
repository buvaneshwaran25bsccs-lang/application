import 'package:flutter/material.dart';
import '../models/dinosaur.dart';
import '../theme/app_theme.dart';
import '../widgets/dino_painter.dart';

class WelcomeScreen extends StatefulWidget {
  final VoidCallback onStart;

  const WelcomeScreen({super.key, required this.onStart});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _floatController;

  @override
  void initState() {
    super.initState();
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _floatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Fun layered sky, sun, clouds, and rolling hills background
          const CustomPaint(painter: _PrehistoricBackgroundPainter()),

          // Flying Pteranodon near the top
          AnimatedBuilder(
            animation: _floatController,
            builder: (context, child) {
              final dy = 8 * (_floatController.value - 0.5);
              return Positioned(
                top: 68 + dy,
                right: 26,
                child: child!,
              );
            },
            child: Transform.rotate(
              angle: -0.1,
              child: const DinoIllustration(
                species: DinoSpecies.pteranodon,
                color: Color(0xFF3E8E7E),
                size: 86,
              ),
            ),
          ),

          // Main content
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: Column(
                children: [
                  const SizedBox(height: 24),
                  // DinoDig Logo
                  _DinoDigLogo(),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.86),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: const Text(
                      'Dig • Discover • Learn About Dinosaurs!',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: AppColors.ink,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ),
                  const Spacer(),
                  // Dinosaur friends showcase
                  AnimatedBuilder(
                    animation: _floatController,
                    builder: (context, child) {
                      final offset = 6 * (_floatController.value - 0.5);
                      return SizedBox(
                        height: 205,
                        child: Stack(
                          alignment: Alignment.bottomCenter,
                          children: [
                            Positioned(
                              left: 0,
                              bottom: 24 - offset,
                              child: const DinoIllustration(
                                species: DinoSpecies.brachiosaurus,
                                color: AppColors.berryPurple,
                                size: 122,
                              ),
                            ),
                            Positioned(
                              right: 0,
                              bottom: 22 + offset,
                              child: const DinoIllustration(
                                species: DinoSpecies.triceratops,
                                color: AppColors.skyTeal,
                                size: 118,
                              ),
                            ),
                            Positioned(
                              bottom: 0,
                              child: const DinoIllustration(
                                species: DinoSpecies.tRex,
                                color: AppColors.terracotta,
                                size: 150,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 22),
                  // Big colorful Start button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: widget.onStart,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.sandyAmber,
                        foregroundColor: AppColors.ink,
                        elevation: 6,
                        shadowColor: AppColors.deepAmber.withValues(alpha: 0.5),
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(26),
                          side: const BorderSide(
                            color: Colors.white,
                            width: 3,
                          ),
                        ),
                      ),
                      icon: const Icon(Icons.play_arrow_rounded, size: 32),
                      label: const Text(
                        'Start Adventure!',
                        style: TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.4,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DinoDigLogo extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 92,
          height: 92,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppColors.sandyAmber, AppColors.terracotta],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 4),
            boxShadow: [
              BoxShadow(
                color: AppColors.ink.withValues(alpha: 0.18),
                blurRadius: 14,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: const Icon(
            Icons.explore_rounded,
            color: Colors.white,
            size: 50,
          ),
        ),
        const SizedBox(height: 12),
        Stack(
          children: [
            // White outline for playful sticker logo look
            Text(
              'DinoDig',
              style: TextStyle(
                fontSize: 48,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.2,
                foreground: Paint()
                  ..style = PaintingStyle.stroke
                  ..strokeWidth = 8
                  ..color = Colors.white,
              ),
            ),
            const Text(
              'DinoDig',
              style: TextStyle(
                fontSize: 48,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.2,
                color: AppColors.dinoGreen,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _PrehistoricBackgroundPainter extends CustomPainter {
  const _PrehistoricBackgroundPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Bright tropical sky gradient
    final skyPaint = Paint()
      ..shader = const LinearGradient(
        colors: [
          Color(0xFF6DD5FA),
          Color(0xFFB6F0E8),
          Color(0xFFFFF3C4),
        ],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), skyPaint);

    // Warm sun with soft glow
    canvas.drawCircle(
      Offset(w * 0.18, h * 0.12),
      56,
      Paint()..color = const Color(0xFFFFE57F).withValues(alpha: 0.45),
    );
    canvas.drawCircle(
      Offset(w * 0.18, h * 0.12),
      34,
      Paint()..color = const Color(0xFFFFD54F),
    );

    // Fluffy clouds
    _drawCloud(canvas, Offset(w * 0.72, h * 0.16), 26);
    _drawCloud(canvas, Offset(w * 0.28, h * 0.24), 20);

    // Distant teal mountain hills
    final backHill = Path()
      ..moveTo(0, h * 0.64)
      ..quadraticBezierTo(w * 0.26, h * 0.50, w * 0.58, h * 0.62)
      ..quadraticBezierTo(w * 0.84, h * 0.52, w, h * 0.60)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(backHill, Paint()..color = const Color(0xFF7AD3B5));

    // Mid green hill
    final midHill = Path()
      ..moveTo(0, h * 0.72)
      ..quadraticBezierTo(w * 0.35, h * 0.62, w * 0.70, h * 0.74)
      ..quadraticBezierTo(w * 0.88, h * 0.69, w, h * 0.73)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(midHill, Paint()..color = AppColors.leafGreen);

    // Sandy foreground
    final ground = Path()
      ..moveTo(0, h * 0.82)
      ..quadraticBezierTo(w * 0.50, h * 0.76, w, h * 0.83)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(ground, Paint()..color = AppColors.sandLight);
  }

  void _drawCloud(Canvas canvas, Offset center, double r) {
    final paint = Paint()..color = Colors.white.withValues(alpha: 0.85);
    canvas.drawCircle(center, r, paint);
    canvas.drawCircle(center + Offset(-r * 0.8, r * 0.25), r * 0.72, paint);
    canvas.drawCircle(center + Offset(r * 0.85, r * 0.22), r * 0.78, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
