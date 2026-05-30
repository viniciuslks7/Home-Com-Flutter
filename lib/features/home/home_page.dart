import 'package:animations/animations.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_spacing.dart';
import '../../core/theme/theme_controller.dart';
import '../../core/widgets/responsive_center.dart';
import '../auth/data/auth_service.dart';
import '../auth/landing_page.dart';
import '../cart/cart_provider.dart';
import '../cart/checkout_sheet.dart';
import '../cart/widgets/checkout_success.dart';
import '../discover/discover_section.dart';
import '../favorites/favorites_controller.dart';
import '../favorites/favorites_section.dart';
import '../orders/orders_section.dart';
import '../products/products_section.dart';
import 'profile_bottom_sheet.dart';
import 'profile_photo_controller.dart';
import 'storefront_section.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  static const routeName = '/home';

  @override
  State<HomePage> createState() => _HomePageState();
}

enum _MenuSection { loja, descobertas, favoritos, compras, admin, perfil }

class _HomePageState extends State<HomePage> {
  _MenuSection _selectedSection = _MenuSection.loja;

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthService>().currentUser;
    if (user != null) {
      context.read<ProfilePhotoController>().ensureLoaded(user.uid);
    }
    context.read<FavoritesController>().ensureLoaded();
  }

  void _selectSection(_MenuSection section, {bool closeDrawer = false}) {
    if (closeDrawer) {
      Navigator.of(context).pop();
    }

    if (section == _MenuSection.perfil) {
      _openProfileSheet();
      return;
    }

    setState(() {
      _selectedSection = section;
    });
  }

  String get _title {
    switch (_selectedSection) {
      case _MenuSection.loja:
        return 'Loja Astronômica';
      case _MenuSection.descobertas:
        return 'Descobertas';
      case _MenuSection.favoritos:
        return 'Favoritos';
      case _MenuSection.compras:
        return 'Minhas Compras';
      case _MenuSection.admin:
        return 'Gerenciar Inventário';
      case _MenuSection.perfil:
        return 'Perfil';
    }
  }

  Future<void> _openProfileSheet() async {
    final result = await showModalBottomSheet<ProfileUpdateResult>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const ProfileBottomSheet(),
    );

    if (!mounted || result == null) return;

    if (result.message.isNotEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(result.message)));
    }

    if (result.profileUpdated) {
      setState(() {});
    }
  }

  Future<void> _openCheckout() async {
    final paid = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const CheckoutSheet(),
    );
    if (paid == true && mounted) {
      await showCheckoutSuccess(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.read<AuthService>().currentUser;
    final cartItemCount = context.watch<CartProvider>().itemCount;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Image.asset(
              'assets/images/aurora_logo.png',
              height: 30,
              errorBuilder: (_, _, _) => const SizedBox.shrink(),
            ),
            const SizedBox(width: AppSpacing.sm),
            Flexible(child: Text(_title, overflow: TextOverflow.ellipsis)),
          ],
        ),
        actions: [
          if (_selectedSection == _MenuSection.loja)
            _CartButton(count: cartItemCount, onPressed: _openCheckout),
          const SizedBox(width: AppSpacing.sm),
        ],
      ),
      drawer: _AppDrawer(
        user: user,
        selected: _selectedSection,
        onSelect: _selectSection,
      ),
      body: SafeArea(
        child: ResponsiveCenter(
          child: PageTransitionSwitcher(
            transitionBuilder: (child, primaryAnimation, secondaryAnimation) =>
                FadeThroughTransition(
                  animation: primaryAnimation,
                  secondaryAnimation: secondaryAnimation,
                  child: child,
                ),
            child: KeyedSubtree(
              key: ValueKey(_selectedSection),
              child: switch (_selectedSection) {
                _MenuSection.descobertas => const DiscoverSection(),
                _MenuSection.favoritos => const FavoritesSection(),
                _MenuSection.compras => const OrdersSection(),
                _MenuSection.admin => const ProductsSection(),
                _MenuSection.loja ||
                _MenuSection.perfil => const StorefrontSection(),
              },
            ),
          ),
        ),
      ),
      floatingActionButton:
          _selectedSection == _MenuSection.loja && cartItemCount > 0
          ? FloatingActionButton.extended(
              onPressed: _openCheckout,
              icon: const Icon(Icons.shopping_cart_checkout),
              label: Text('Finalizar ($cartItemCount)'),
            )
          : null,
    );
  }
}

class _CartButton extends StatelessWidget {
  const _CartButton({required this.count, required this.onPressed});

  final int count;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Stack(
      alignment: Alignment.center,
      children: [
        IconButton(
          icon: const Icon(Icons.shopping_cart_outlined),
          onPressed: onPressed,
        ),
        if (count > 0)
          Positioned(
            right: 6,
            top: 6,
            child:
                Container(
                  padding: const EdgeInsets.all(4),
                  constraints: const BoxConstraints(
                    minWidth: 18,
                    minHeight: 18,
                  ),
                  decoration: BoxDecoration(
                    color: scheme.error,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '$count',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: scheme.onError,
                    ),
                  ),
                ).animate(key: ValueKey(count)).scaleXY(
                  begin: 1.5,
                  end: 1,
                  duration: 250.ms,
                  curve: Curves.easeOutBack,
                ),
          ),
      ],
    );
  }
}

class _AppDrawer extends StatelessWidget {
  const _AppDrawer({
    required this.user,
    required this.selected,
    required this.onSelect,
  });

  final User? user;
  final _MenuSection selected;
  final void Function(_MenuSection, {bool closeDrawer}) onSelect;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final themeController = context.watch<ThemeController>();
    final photo = context.watch<ProfilePhotoController>().bytes;

    return Drawer(
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: scheme.primaryContainer,
                    backgroundImage: photo != null ? MemoryImage(photo) : null,
                    child: photo == null
                        ? Icon(Icons.person, color: scheme.onPrimaryContainer)
                        : null,
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user?.displayName ?? 'Usuário',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleMedium,
                        ),
                        Text(
                          user?.email ?? 'Sessão autenticada',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            const SizedBox(height: AppSpacing.sm),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: Column(
                children: [
                  _DrawerItem(
                    icon: Icons.storefront_outlined,
                    label: 'Loja',
                    selected: selected == _MenuSection.loja,
                    onTap: () {
                      HapticFeedback.selectionClick();
                      onSelect(_MenuSection.loja, closeDrawer: true);
                    },
                  ),
                  _DrawerItem(
                    icon: Icons.rocket_launch_outlined,
                    label: 'Descobertas',
                    selected: selected == _MenuSection.descobertas,
                    onTap: () {
                      HapticFeedback.selectionClick();
                      onSelect(_MenuSection.descobertas, closeDrawer: true);
                    },
                  ),
                  _DrawerItem(
                    icon: Icons.favorite_outline,
                    label: 'Favoritos',
                    selected: selected == _MenuSection.favoritos,
                    onTap: () {
                      HapticFeedback.selectionClick();
                      onSelect(_MenuSection.favoritos, closeDrawer: true);
                    },
                  ),
                  _DrawerItem(
                    icon: Icons.receipt_long_outlined,
                    label: 'Minhas Compras',
                    selected: selected == _MenuSection.compras,
                    onTap: () {
                      HapticFeedback.selectionClick();
                      onSelect(_MenuSection.compras, closeDrawer: true);
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xl,
                AppSpacing.sm,
                AppSpacing.xl,
                AppSpacing.xs,
              ),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'ADMINISTRAÇÃO',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: _DrawerItem(
                icon: Icons.inventory_2_outlined,
                label: 'Gerenciar Inventário',
                selected: selected == _MenuSection.admin,
                onTap: () {
                  HapticFeedback.selectionClick();
                  onSelect(_MenuSection.admin, closeDrawer: true);
                },
              ),
            ),
            const Spacer(),
            const Divider(height: 1),
            SwitchListTile(
              secondary: Icon(
                themeController.isDark(context)
                    ? Icons.dark_mode_outlined
                    : Icons.light_mode_outlined,
              ),
              title: const Text('Tema escuro'),
              value: themeController.isDark(context),
              onChanged: (value) => themeController.setMode(
                value ? ThemeMode.dark : ThemeMode.light,
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: _DrawerItem(
                icon: Icons.manage_accounts_outlined,
                label: 'Meu Perfil',
                selected: false,
                onTap: () {
                  HapticFeedback.selectionClick();
                  onSelect(_MenuSection.perfil, closeDrawer: true);
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                0,
                AppSpacing.md,
                AppSpacing.md,
              ),
              child: ListTile(
                leading: Icon(Icons.logout, color: scheme.error),
                title: Text('Sair', style: TextStyle(color: scheme.error)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                onTap: () async {
                  HapticFeedback.heavyImpact();
                  final navigator = Navigator.of(context);
                  final auth = context.read<AuthService>();
                  navigator.pop();
                  await auth.signOut();
                  navigator.pushAndRemoveUntil(
                    MaterialPageRoute<void>(builder: (_) => const LandingPage()),
                    (route) => false,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DrawerItem extends StatelessWidget {
  const _DrawerItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon),
      title: Text(label),
      selected: selected,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      onTap: onTap,
    );
  }
}
