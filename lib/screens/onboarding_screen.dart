import 'dart:math' as math;

import 'package:Kenz/core/theme/glass_surface.dart';
import 'package:Kenz/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  static const Color _purple = Color(0xFF4A007E);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: isDark
            ? const Color(0xff121212)
            : Colors.white,
        systemNavigationBarIconBrightness: isDark
            ? Brightness.light
            : Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: _purple,
        body: Column(
          children: [
            // Top Purple Section with Kenz title & Orbital Graphic
            Expanded(
              flex: 12,
              child: SafeArea(
                bottom: false,
                child: Column(
                  children: [
                    const SizedBox(height: 16),
                    // Kenz Title Header
                    const Text(
                      'Kenz',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),
                    Expanded(
                      child: Center(
                        child: SizedBox(
                          width: 280,
                          height: 280,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              // Concentric Orbital Rings
                              _buildRing(size: 260, opacity: 0.12),
                              _buildRing(size: 215, opacity: 0.18),
                              _buildRing(size: 170, opacity: 0.25),
                              _buildRing(size: 125, opacity: 0.32),

                              // Scattered Star / Dot Markers on Orbits
                              _buildOrbitDot(angle: -0.6, distance: 130),
                              _buildOrbitDot(angle: 0.8, distance: 107.5),
                              _buildOrbitDot(angle: 2.2, distance: 85),
                              _buildOrbitDot(angle: 3.6, distance: 130),
                              _buildOrbitDot(angle: -2.3, distance: 62.5),
                              _buildOrbitDot(angle: 1.4, distance: 62.5),

                              // Central White Squircle Container with Shopping Bag Icon
                              Transform.rotate(
                                angle: -0.08,
                                child: GlassSurface(
                                  width: 105,
                                  height: 105,
                                  borderRadius: BorderRadius.circular(26),
                                  blurIntensity: 16,
                                  opacity: 0.88,
                                  tintColor: Colors.white,
                                  shadows: [
                                    BoxShadow(
                                      color: Colors.black.withValues(
                                        alpha: 0.25,
                                      ),
                                      blurRadius: 24,
                                      offset: const Offset(0, 10),
                                    ),
                                  ],
                                  child: Center(
                                    child: CustomPaint(
                                      size: const Size(46, 50),
                                      painter: _ShoppingBagPainter(
                                        bagColor: _purple,
                                        dotColor: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Bottom White / Dark Sheet
            GlassSurface(
              width: double.infinity,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(36),
              ),
              blurIntensity: 20,
              opacity: isDark ? 0.85 : 0.92,
              padding: const EdgeInsets.fromLTRB(28, 36, 28, 36),
              child: SafeArea(
                top: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // WELCOME TO KENZ Subtitle
                    Text(
                      AppLocalizations.of(context)!.welcome_to_kenz,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.5,
                        color: isDark ? const Color(0xffC084FC) : _purple,
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Shopping made simple Headline
                    Text(
                      AppLocalizations.of(context)!.shopping_made_simple,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w900,
                        height: 1.15,
                        color: isDark ? Colors.white : const Color(0xff1A1A1A),
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Description text
                    Text(
                      AppLocalizations.of(context)!.onboarding_desc,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 15,
                        height: 1.4,
                        color: isDark
                            ? Colors.grey.shade400
                            : Colors.grey.shade600,
                      ),
                    ),
                    const SizedBox(height: 32),

                    // Get Started Button -> Navigates to Login Screen
                    GlassPrimaryButton(
                      height: 56,
                      borderRadius: 28,
                      backgroundColor: _purple,
                      onPressed: () {
                        Navigator.of(context).pushReplacementNamed('/login');
                      },
                      child: Text(
                        AppLocalizations.of(context)!.get_started,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Don't have an account? Sign up -> Navigates to Sign Up Screen
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '${AppLocalizations.of(context)!.dont_have_account} ',
                          style: TextStyle(
                            fontSize: 14,
                            color: isDark
                                ? Colors.grey.shade400
                                : Colors.grey.shade600,
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            Navigator.of(
                              context,
                            ).pushReplacementNamed('/sign_up');
                          },
                          child: Text(
                            AppLocalizations.of(context)!.sign_up,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: isDark ? const Color(0xffC084FC) : _purple,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRing({required double size, required double opacity}) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: Colors.white.withValues(alpha: opacity),
          width: 1.0,
        ),
      ),
    );
  }

  Widget _buildOrbitDot({required double angle, required double distance}) {
    final x = distance * math.cos(angle);
    final y = distance * math.sin(angle);
    return Transform.translate(
      offset: Offset(x, y),
      child: Container(
        width: 6,
        height: 6,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.85),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.white.withValues(alpha: 0.6),
              blurRadius: 4,
            ),
          ],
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
