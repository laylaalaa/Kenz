import 'package:Kenz/features/products/presentation/screens/cart_screen.dart';
import 'package:Kenz/features/products/presentation/screens/favourites_screen.dart';
import 'package:Kenz/features/products/presentation/screens/product_screen.dart';
import 'package:Kenz/l10n/app_localizations.dart';
import 'package:Kenz/view_models/nav_view_model.dart';
import 'package:Kenz/widgets/app_drawer.dart';
import 'package:crystal_navigation_bar/crystal_navigation_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_glass_morphism/flutter_glass_morphism.dart';
import 'package:provider/provider.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  final List<Widget> _screens = const [
    ProductsScreen(),
    FavouritesScreen(),
    CartScreen(),
  ];

  int _screenToTabIndex(int screenIndex) => screenIndex == 0 ? 3 : screenIndex;

  int _tabToScreenIndex(int tabIndex) => tabIndex == 3 ? 0 : tabIndex;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final selectedColor = isDark
        ? const Color(0xffC084FC)
        : const Color(0xff4E0189);
    final unselectedColor = isDark ? Colors.grey[400] : Colors.grey[600];
    final strings = AppLocalizations.of(context)!;

    return Consumer<NavViewModel>(
      builder: (context, navViewModel, child) {
        final safeIndex = navViewModel.currentIndex < _screens.length
            ? navViewModel.currentIndex
            : 0;
        final targetTabIndex = _screenToTabIndex(safeIndex);

        return Scaffold(
          key: _scaffoldKey,
          drawer: const AppDrawer(),
          body: _screens[safeIndex],
          bottomNavigationBar: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: GlassMorphismContainer(
                borderRadius: BorderRadius.circular(30),
                blurIntensity: 18,
                opacity: isDark ? 0.55 : 0.72,
                glassThickness: 1.2,
                tintColor: isDark ? const Color(0xff1E1E1E) : Colors.white,
                enableGlassBorder: true,
                enableBackgroundDistortion: false,
                shadows: [
                  BoxShadow(
                    blurRadius: 20,
                    offset: const Offset(0, 6),
                    color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.12),
                  ),
                ],
                child: SizedBox(
                  height: 70,
                  child: CrystalNavigationBar(
                    enableFloatingNavBar: false,
                    blurSigma: 0,
                    backgroundColor: Colors.transparent,
                    outlineBorderColor: Colors.transparent,
                    borderWidth: 0,
                    margin: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    itemPadding: const EdgeInsets.symmetric(
                      vertical: 6,
                      horizontal: 8,
                    ),
                    currentIndex: targetTabIndex,
                    selectedItemColor: selectedColor,
                    unselectedItemColor: unselectedColor,
                    indicatorColor: selectedColor,
                    showLabels: true,
                    onTap: (index) {
                      if (index == 0) {
                        _scaffoldKey.currentState?.openDrawer();
                        return;
                      }
                      navViewModel.updateIndex(_tabToScreenIndex(index));
                    },
                    items: [
                      CrystalNavigationBarItem(
                        icon: Icons.menu,
                        label: strings.menu,
                      ),
                      CrystalNavigationBarItem(
                        icon: Icons.favorite,
                        unselectedIcon: Icons.favorite_border,
                        label: strings.favourites,
                      ),
                      CrystalNavigationBarItem(
                        icon: Icons.shopping_cart,
                        unselectedIcon: Icons.shopping_cart_outlined,
                        label: strings.cart,
                      ),
                      CrystalNavigationBarItem(
                        icon: Icons.home,
                        unselectedIcon: Icons.home_outlined,
                        label: strings.home,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
