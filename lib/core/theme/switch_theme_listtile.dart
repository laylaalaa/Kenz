import 'package:Kenz/core/theme/app_theme_cubit.dart';
import 'package:Kenz/core/theme/glass_surface.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ThemeSwitchListTile extends StatelessWidget {
  const ThemeSwitchListTile({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: GlassSurface(
        borderRadius: BorderRadius.circular(14),
        blurIntensity: 12,
        elevated: false,
        child: SwitchListTile(
          secondary: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xff4E0189).withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.dark_mode_outlined,
              size: 22,
              color: Color(0xff4E0189),
            ),
          ),
          title: const Text(
            'Dark Theme',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
          ),
          value: isDark,
          onChanged: (newValue) {
            BlocProvider.of<AppThemeCubit>(
              context,
            ).changeAppTheme(newValue ? ThemeMode.dark : ThemeMode.light);
          },
        ),
      ),
    );
  }
}
