import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/theme/app_theme.dart';
import 'core/theme/theme_controller.dart';
import 'features/auth/data/auth_service.dart';
import 'features/auth/landing_page.dart';
import 'features/auth/view_model/auth_view_model.dart';
import 'features/cart/cart_provider.dart';
import 'features/cart/data/shipping_service.dart';
import 'features/discover/data/nasa_service.dart';
import 'features/favorites/favorites_controller.dart';
import 'features/home/home_page.dart';
import 'features/home/profile_photo_controller.dart';
import 'features/products/product_repository.dart';
import 'features/profile/data/profile_repository.dart';

class AuroraApp extends StatelessWidget {
  const AuroraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // Camada de dados (services / repositories).
        Provider<AuthService>(create: (_) => AuthService()),
        Provider<ProfileRepository>(create: (_) => ProfileRepository()),
        Provider<ProductRepository>(create: (_) => ProductRepository()),
        Provider<ShippingService>(create: (_) => ShippingService()),
        Provider<NasaService>(create: (_) => NasaService()),
        // ViewModels e estado global.
        ChangeNotifierProvider(
          create: (ctx) =>
              AuthViewModel(ctx.read<AuthService>(), ctx.read<ProfileRepository>()),
        ),
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => ThemeController()),
        ChangeNotifierProvider(create: (_) => ProfilePhotoController()),
        ChangeNotifierProvider(create: (_) => FavoritesController()),
      ],
      child: Consumer<ThemeController>(
        builder: (context, themeController, _) => MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Aurora Hub',
          theme: AppTheme.lightTheme(),
          darkTheme: AppTheme.darkTheme(),
          themeMode: themeController.mode,
          home: const _AuthGate(),
          routes: {HomePage.routeName: (_) => const HomePage()},
          onUnknownRoute: (_) =>
              MaterialPageRoute<void>(builder: (_) => const LandingPage()),
        ),
      ),
    );
  }
}

class _AuthGate extends StatelessWidget {
  const _AuthGate();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: context.read<AuthService>().authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasData) {
          return const HomePage();
        }

        return const LandingPage();
      },
    );
  }
}
