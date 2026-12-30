import 'package:Kenz/core/localization/app_locale_cubit.dart';
import 'package:Kenz/core/theme/app_theme_cubit.dart';
import 'package:Kenz/core/theme/app_theme_data.dart';
import 'package:Kenz/core/theme/glass_surface.dart';
import 'package:Kenz/features/auth/presentation/screens/cubit/auth_cubit.dart';
import 'package:Kenz/features/auth/presentation/screens/login_screen.dart';
import 'package:Kenz/features/auth/presentation/screens/sign_up_screen.dart';
import 'package:Kenz/features/notifications/presentation/screens/notifications_screen.dart';
import 'package:Kenz/features/products/presentation/cubits/products_cubit.dart';
import 'package:Kenz/features/products/presentation/screens/cart_screen.dart';
import 'package:Kenz/features/products/presentation/screens/checkout_screen.dart';
import 'package:Kenz/features/products/presentation/screens/favourites_screen.dart';
import 'package:Kenz/features/profile/presentation/screens/edit_profile_screen.dart';
import 'package:Kenz/features/profile/presentation/screens/profile_screen.dart';
import 'package:Kenz/l10n/app_localizations.dart';
import 'package:Kenz/screens/main_screen.dart';
import 'package:Kenz/screens/onboarding_screen.dart';
import 'package:Kenz/screens/splash_screen.dart';
import 'package:Kenz/view_models/cart_view_model.dart';
import 'package:Kenz/view_models/category/category_cubit.dart';
import 'package:Kenz/view_models/favourites_view_model.dart';
import 'package:Kenz/view_models/nav_view_model.dart';
import 'package:Kenz/view_models/notifications_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_glass_morphism/flutter_glass_morphism.dart';
import 'package:provider/provider.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        BlocProvider(create: (_) => AuthCubit()),
        BlocProvider(create: (_) => ProductCubit()),
        ChangeNotifierProvider(create: (_) => NavViewModel()),
        ChangeNotifierProvider(create: (_) => CartViewModel()),
        ChangeNotifierProvider(create: (_) => FavouritesViewModel()),
        ChangeNotifierProvider(create: (_) => NotificationsViewModel()),
        BlocProvider(create: (_) => CategoryCubit()),
        BlocProvider(create: (_) => AppThemeCubit()),
        BlocProvider(create: (_) => AppLocaleCubit()),
      ],
      child: BlocBuilder<AppThemeCubit, ThemeMode>(
        builder: (context, themeMode) {
          return BlocBuilder<AppLocaleCubit, Locale>(
            builder: (context, locale) {
              return MaterialApp(
                theme: AppThemeData.lightTheme,
                darkTheme: AppThemeData.darkTheme,
                themeMode: themeMode,
                locale: locale,
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                routes: {
                  '/splash': (context) => const SplashScreen(),
                  '/onboarding': (context) => const OnboardingScreen(),
                  '/login': (context) => const LoginScreen(),
                  '/sign_up': (context) => const SignUpScreen(),
                  '/main': (context) => const MainScreen(),
                  '/profile': (context) => const ProfileScreen(),
                  '/edit_profile': (context) => const EditProfileScreen(),
                  '/cart': (context) => const CartScreen(),
                  '/favourites': (context) => const FavouritesScreen(),
                  '/notifications': (context) => const NotificationsScreen(),
                  '/checkout': (context) => const CheckoutScreen(),
                },
                initialRoute: '/splash',
                debugShowCheckedModeBanner: false,
                title: 'E-Commerce',
                builder: (context, child) {
                  return GlassMorphismThemeProvider(
                    data: GlassMorphismThemeData(
                      defaultBlurIntensity: 16.0,
                      defaultOpacity: 0.62,
                      defaultBorderRadius: const BorderRadius.all(
                        Radius.circular(20),
                      ),
                      lightGlassColor: Colors.white.withValues(alpha: 0.62),
                      darkGlassColor: const Color(0xff231C33).withValues(
                        alpha: 0.56,
                      ),
                      adaptiveColoring: true,
                    ),
                    child: GlassAppBackground(
                      child: child ?? const SizedBox.shrink(),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
