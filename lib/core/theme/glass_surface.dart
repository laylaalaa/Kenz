import 'package:flutter/material.dart';
import 'package:flutter_glass_morphism/flutter_glass_morphism.dart';

class GlassAppBackground extends StatelessWidget {
  const GlassAppBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Stack(
      fit: StackFit.expand,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isDark
                  ? const [
                      Color(0xff0E0A18),
                      Color(0xff141024),
                      Color(0xff1A112A),
                    ]
                  : const [
                      Color(0xffF6F2FF),
                      Color(0xffEEF2FF),
                      Color(0xffFAF2FF),
                    ],
            ),
          ),
        ),
        // Top-left ambient orb
        Positioned(
          top: -90,
          left: -70,
          child: _GlowOrb(
            size: 280,
            color: isDark
                ? const Color(0xff6C22B6).withValues(alpha: 0.42)
                : const Color(0xffB99CF6).withValues(alpha: 0.48),
          ),
        ),
        // Mid-right ambient orb
        Positioned(
          top: 240,
          right: -95,
          child: _GlowOrb(
            size: 260,
            color: isDark
                ? const Color(0xff4E0189).withValues(alpha: 0.36)
                : const Color(0xffA5C8FF).withValues(alpha: 0.45),
          ),
        ),
        // Bottom-left ambient orb
        Positioned(
          bottom: -80,
          left: -60,
          child: _GlowOrb(
            size: 250,
            color: isDark
                ? const Color(0xff8E2DE2).withValues(alpha: 0.28)
                : const Color(0xffF3B8F2).withValues(alpha: 0.42),
          ),
        ),
        child,
      ],
    );
  }
}

class _GlowOrb extends StatelessWidget {
  const _GlowOrb({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [color, color.withValues(alpha: 0.0)],
          ),
        ),
      ),
    );
  }
}

class GlassSurface extends StatelessWidget {
  const GlassSurface({
    super.key,
    required this.child,
    this.borderRadius = const BorderRadius.all(Radius.circular(16)),
    this.padding,
    this.margin,
    this.width,
    this.height,
    this.alignment,
    this.blurIntensity = 14,
    this.opacity,
    this.glassThickness = 1.0,
    this.tintColor,
    this.enableGlassBorder = true,
    this.shadows,
    this.elevated = true,
  });

  final Widget child;
  final BorderRadius borderRadius;
  final EdgeInsets? padding;
  final EdgeInsets? margin;
  final double? width;
  final double? height;
  final AlignmentGeometry? alignment;
  final double blurIntensity;
  final double? opacity;
  final double glassThickness;
  final Color? tintColor;
  final bool enableGlassBorder;
  final List<BoxShadow>? shadows;
  final bool elevated;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final defaultTint = isDark ? const Color(0xff231C33) : Colors.white;
    final defaultOpacity = isDark ? 0.52 : 0.62;
    final defaultShadows = elevated
        ? [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.30 : 0.07),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ]
        : const <BoxShadow>[];

    return GlassMorphismContainer(
      width: width,
      height: height,
      padding: padding,
      margin: margin,
      alignment: alignment,
      borderRadius: borderRadius,
      blurIntensity: blurIntensity,
      opacity: opacity ?? defaultOpacity,
      glassThickness: glassThickness,
      tintColor: tintColor ?? defaultTint,
      enableGlassBorder: enableGlassBorder,
      enableBackgroundDistortion: false,
      shadows: shadows ?? defaultShadows,
      child: child,
    );
  }
}

/// Convenience frosted AppBar that adapts cleanly to light and dark modes.
class GlassAppBar extends StatelessWidget implements PreferredSizeWidget {
  const GlassAppBar({
    super.key,
    this.title,
    this.leading,
    this.actions,
    this.height = 56,
  });

  final Widget? title;
  final Widget? leading;
  final List<Widget>? actions;
  final double height;

  @override
  Size get preferredSize => Size.fromHeight(height);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final canPop = Navigator.canPop(context);
    final foregroundColor = isDark ? Colors.white : Colors.black;

    return GlassMorphismAppBar(
      height: height,
      backgroundColor: isDark ? const Color(0xff1E1E1E) : Colors.white,
      foregroundColor: foregroundColor,
      blurIntensity: 16,
      opacity: isDark ? 0.62 : 0.76,
      leading:
          leading ??
          (canPop
              ? IconButton(
                  icon: Icon(
                    Icons.arrow_back_ios_new,
                    color: foregroundColor,
                    size: 18,
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                )
              : null),
      title: title != null
          ? DefaultTextStyle(
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: foregroundColor,
              ),
              child: title!,
            )
          : null,
      actions: actions,
    );
  }
}

/// Glassmorphism primary action button matching the brand purple accent.
class GlassPrimaryButton extends StatelessWidget {
  const GlassPrimaryButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.height = 54,
    this.borderRadius = 14,
    this.backgroundColor = const Color(0xff4E0189),
  });

  final VoidCallback? onPressed;
  final Widget child;
  final double height;
  final double borderRadius;
  final Color backgroundColor;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: height,
      child: Opacity(
        opacity: onPressed == null ? 0.6 : 1.0,
        child: GlassSurface(
          borderRadius: BorderRadius.circular(borderRadius),
          blurIntensity: 14,
          opacity: 0.82,
          tintColor: backgroundColor,
          enableGlassBorder: true,
          shadows: [
            BoxShadow(
              color: backgroundColor.withValues(alpha: 0.30),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(borderRadius),
            child: InkWell(
              borderRadius: BorderRadius.circular(borderRadius),
              onTap: onPressed,
              child: Center(
                child: DefaultTextStyle(
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                  child: child,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
