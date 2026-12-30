import 'package:Kenz/core/localization/app_locale_cubit.dart';
import 'package:Kenz/core/theme/app_theme_cubit.dart';
import 'package:Kenz/core/theme/glass_surface.dart';
import 'package:Kenz/features/auth/presentation/screens/cubit/auth_cubit.dart';
import 'package:Kenz/features/products/presentation/screens/category_groups_screen.dart';
import 'package:Kenz/l10n/app_localizations.dart';
import 'package:Kenz/view_models/nav_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accentColor = isDark
        ? const Color(0xffC084FC)
        : const Color(0xff4E0189);
    final dividerColor = isDark
        ? Colors.white.withValues(alpha: 0.16)
        : Colors.black.withValues(alpha: 0.18);

    return Drawer(
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: ClipRect(
        child: GlassAppBackground(
          child: SafeArea(
            child: Column(
              children: [
                // Header
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
                  child: Row(
                    children: [
                      Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isDark
                              ? const Color(0xff231C33).withValues(alpha: 0.72)
                              : Colors.white.withValues(alpha: 0.8),
                          border: Border.all(color: accentColor, width: 2),
                        ),
                        child: Icon(
                          Icons.shopping_bag_outlined,
                          color: accentColor,
                          size: 32,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              strings.app_name,
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: isDark ? Colors.white : Colors.black,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              strings.menu,
                              style: TextStyle(
                                fontSize: 13,
                                color: isDark
                                    ? Colors.grey.shade400
                                    : Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Divider(height: 1, thickness: 1, color: dividerColor),
                ),

                // Links & settings
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
                    children: [
                      _DrawerTileCard(
                        icon: Icons.home_outlined,
                        title: strings.home,
                        isDark: isDark,
                        accentColor: accentColor,
                        onTap: () {
                          context.read<NavViewModel>().updateIndex(0);
                          Navigator.pop(context);
                        },
                      ),
                      const SizedBox(height: 8),
                      _DrawerTileCard(
                        icon: Icons.search,
                        title: strings.search,
                        isDark: isDark,
                        accentColor: accentColor,
                        onTap: () {
                          context.read<NavViewModel>().updateIndex(1);
                          Navigator.pop(context);
                        },
                      ),
                      const SizedBox(height: 8),
                      _DrawerTileCard(
                        icon: Icons.shopping_cart_outlined,
                        title: strings.cart,
                        isDark: isDark,
                        accentColor: accentColor,
                        onTap: () {
                          context.read<NavViewModel>().updateIndex(2);
                          Navigator.pop(context);
                        },
                      ),
                      const SizedBox(height: 8),
                      _DrawerTileCard(
                        icon: Icons.category_outlined,
                        title: strings.categories,
                        isDark: isDark,
                        accentColor: accentColor,
                        onTap: () {
                          final navigator = Navigator.of(context);
                          navigator.pop();
                          navigator.push(
                            MaterialPageRoute(
                              builder: (context) =>
                                  const CategoryGroupsScreen(),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 8),
                      _DrawerTileCard(
                        icon: Icons.favorite_outline,
                        title: strings.favourites,
                        isDark: isDark,
                        accentColor: accentColor,
                        onTap: () {
                          final navigator = Navigator.of(context);
                          navigator.pop();
                          navigator.pushNamed('/favourites');
                        },
                      ),
                      const SizedBox(height: 8),
                      _DrawerTileCard(
                        icon: Icons.notifications_outlined,
                        title: strings.notifications,
                        isDark: isDark,
                        accentColor: accentColor,
                        onTap: () {
                          final navigator = Navigator.of(context);
                          navigator.pop();
                          navigator.pushNamed('/notifications');
                        },
                      ),
                      const SizedBox(height: 8),
                      _DrawerTileCard(
                        icon: Icons.person_outline,
                        title: strings.profile,
                        isDark: isDark,
                        accentColor: accentColor,
                        onTap: () {
                          final navigator = Navigator.of(context);
                          navigator.pop();
                          navigator.pushNamed('/profile');
                        },
                      ),

                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Divider(
                          height: 1,
                          thickness: 1,
                          color: dividerColor,
                        ),
                      ),

                      // Dark mode switch
                      BlocBuilder<AppThemeCubit, ThemeMode>(
                        builder: (context, themeMode) {
                          final isDarkModeOn = themeMode == ThemeMode.dark;
                          void toggle(bool value) {
                            context.read<AppThemeCubit>().changeAppTheme(
                              value ? ThemeMode.dark : ThemeMode.light,
                            );
                          }

                          return _DrawerTileCard(
                            icon: Icons.dark_mode_outlined,
                            title: strings.dark_mode,
                            isDark: isDark,
                            accentColor: accentColor,
                            trailing: _StyledSwitch(
                              value: isDarkModeOn,
                              isDark: isDark,
                              accentColor: accentColor,
                              onChanged: toggle,
                            ),
                            onTap: () => toggle(!isDarkModeOn),
                          );
                        },
                      ),
                      const SizedBox(height: 8),

                      // Language switch
                      BlocBuilder<AppLocaleCubit, Locale>(
                        builder: (context, locale) {
                          final isArabic = locale.languageCode == 'ar';
                          void toggle(bool value) {
                            context.read<AppLocaleCubit>().setLocale(
                              value ? const Locale('ar') : const Locale('en'),
                            );
                          }

                          return _DrawerTileCard(
                            icon: Icons.language,
                            title: strings.arabic,
                            isDark: isDark,
                            accentColor: accentColor,
                            trailing: _StyledSwitch(
                              value: isArabic,
                              isDark: isDark,
                              accentColor: accentColor,
                              onChanged: toggle,
                            ),
                            onTap: () => toggle(!isArabic),
                          );
                        },
                      ),

                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Divider(
                          height: 1,
                          thickness: 1,
                          color: dividerColor,
                        ),
                      ),

                      // Log out
                      _DrawerTileCard(
                        icon: Icons.logout_rounded,
                        title: strings.log_out,
                        isDark: isDark,
                        accentColor: Colors.red,
                        titleColor: Colors.red,
                        onTap: () {
                          final navigator = Navigator.of(context);
                          context.read<AuthCubit>().logout();
                          navigator.pop();
                          navigator.pushNamedAndRemoveUntil(
                            '/login',
                            (route) => false,
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DrawerTileCard extends StatelessWidget {
  const _DrawerTileCard({
    required this.icon,
    required this.title,
    required this.isDark,
    required this.accentColor,
    required this.onTap,
    this.titleColor,
    this.trailing,
  });

  final IconData icon;
  final String title;
  final bool isDark;
  final Color accentColor;
  final Color? titleColor;
  final Widget? trailing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(16);

    return Container(
      decoration: BoxDecoration(
        color: isDark
            ? const Color(0xff231C33).withValues(alpha: 0.72)
            : Colors.white.withValues(alpha: 0.85),
        borderRadius: borderRadius,
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.08)
              : Colors.white.withValues(alpha: 0.95),
        ),
        boxShadow: [
          BoxShadow(
            color: isDark
                ? Colors.black.withValues(alpha: 0.22)
                : const Color(0xff4E0189).withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: borderRadius,
        child: InkWell(
          borderRadius: borderRadius,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: accentColor.withValues(alpha: isDark ? 0.18 : 0.10),
                  ),
                  child: Icon(icon, color: accentColor, size: 20),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color:
                          titleColor ?? (isDark ? Colors.white : Colors.black),
                    ),
                  ),
                ),
                trailing ??
                    Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 14,
                      color: isDark
                          ? Colors.grey.shade400
                          : Colors.grey.shade500,
                    ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StyledSwitch extends StatelessWidget {
  const _StyledSwitch({
    required this.value,
    required this.isDark,
    required this.accentColor,
    required this.onChanged,
  });

  final bool value;
  final bool isDark;
  final Color accentColor;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final unselectedBorder = isDark ? Colors.grey.shade400 : Colors.black87;

    return SizedBox(
      height: 30,
      child: Switch(
        value: value,
        onChanged: onChanged,
        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return isDark ? const Color(0xff141024) : Colors.white;
          }
          return unselectedBorder;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return accentColor;
          }
          return Colors.transparent;
        }),
        trackOutlineColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return accentColor;
          }
          return unselectedBorder;
        }),
        trackOutlineWidth: const WidgetStatePropertyAll(1.5),
      ),
    );
  }
}
