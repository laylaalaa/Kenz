import 'dart:async';

import 'package:Kenz/core/theme/glass_surface.dart';
import 'package:Kenz/services/local_user_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  static const Color _splashPurple = Color(0xFF4A007E);

  late final AnimationController _controller;
  late final Animation<double> _fadeAnimation;
  late final Animation<double> _scaleAnimation;
  Timer? _navigationTimer;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
    );

    _scaleAnimation = Tween<double>(
      begin: 0.88,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutBack));

    _controller.forward();

    _navigationTimer = Timer(const Duration(seconds: 3), () async {
      if (!mounted) return;
      final user = await LocalUserStore.currentUser();
      if (!mounted) return;
      Navigator.of(context).pushReplacementNamed(
        user == null ? '/onboarding' : '/main',
      );
    });
  }

  @override
  void dispose() {
    _navigationTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: _splashPurple,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: _splashPurple,
        body: Center(
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: ScaleTransition(
              scale: _scaleAnimation,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 210,
                    height: 150,
                    child: Stack(
                      alignment: Alignment.center,
                      clipBehavior: Clip.none,
                      children: [
                        _buildConcentricRing(size: 204, opacity: 0.08),
                        _buildConcentricRing(size: 168, opacity: 0.11),
                        _buildConcentricRing(size: 132, opacity: 0.14),
                        GlassSurface(
                          width: 94,
                          height: 94,
                          borderRadius: BorderRadius.circular(24),
                          blurIntensity: 18,
                          opacity: 0.88,
                          tintColor: Colors.white,
                          shadows: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.18),
                              blurRadius: 20,
                              offset: const Offset(0, 8),
                            ),
                          ],
                          child: Center(
                            child: CustomPaint(
                              size: const Size(44, 48),
                              painter: _ShoppingBagPainter(
                                bagColor: _splashPurple,
                                dotColor: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Kenz',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 34,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 2.0,
                      height: 1.1,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Shopping made simple.',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.85),
                      fontSize: 13.5,
                      fontWeight: FontWeight.w400,
                      letterSpacing: 0.3,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildConcentricRing({required double size, required double opacity}) {
    return OverflowBox(
      maxWidth: size,
      maxHeight: size,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: Colors.white.withValues(alpha: opacity),
            width: 1.2,
          ),
        ),
      ),
    );
  }
}

class _ShoppingBagPainter extends CustomPainter {
  final Color bagColor;
  final Color dotColor;

  const _ShoppingBagPainter({required this.bagColor, required this.dotColor});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final bagPaint = Paint()
      ..color = bagColor
      ..style = PaintingStyle.fill;

    // Handle arch
    final handlePaint = Paint()
      ..color = bagColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.085
      ..strokeCap = StrokeCap.round;

    final handleRect = Rect.fromLTRB(w * 0.30, h * 0.05, w * 0.70, h * 0.38);
    canvas.drawArc(handleRect, 3.14159, 3.14159, false, handlePaint);

    // Tapered shopping bag body with rounded corners
    final topY = h * 0.24;
    final bottomY = h * 0.92;
    final topLeftX = w * 0.14;
    final topRightX = w * 0.86;
    final bottomLeftX = w * 0.07;
    final bottomRightX = w * 0.93;
    final rTop = w * 0.10;
    final rBottom = w * 0.16;

    final bodyPath = Path()
      ..moveTo(topLeftX + rTop, topY)
      ..lineTo(topRightX - rTop, topY)
      ..quadraticBezierTo(topRightX, topY, topRightX + w * 0.015, topY + rTop)
      ..lineTo(bottomRightX, bottomY - rBottom)
      ..quadraticBezierTo(
        bottomRightX,
        bottomY,
        bottomRightX - rBottom,
        bottomY,
      )
      ..lineTo(bottomLeftX + rBottom, bottomY)
      ..quadraticBezierTo(bottomLeftX, bottomY, bottomLeftX, bottomY - rBottom)
      ..lineTo(topLeftX - w * 0.015, topY + rTop)
      ..quadraticBezierTo(topLeftX, topY, topLeftX + rTop, topY)
      ..close();

    canvas.drawPath(bodyPath, bagPaint);

    final dotPaint = Paint()
      ..color = dotColor
      ..style = PaintingStyle.fill;
    final dotRadius = w * 0.045;
    final dotY = topY + h * 0.10;
    canvas.drawCircle(Offset(w * 0.35, dotY), dotRadius, dotPaint);
    canvas.drawCircle(Offset(w * 0.65, dotY), dotRadius, dotPaint);
  }

  @override
  bool shouldRepaint(covariant _ShoppingBagPainter oldDelegate) {
    return oldDelegate.bagColor != bagColor || oldDelegate.dotColor != dotColor;
  }
}
