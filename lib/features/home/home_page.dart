import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/theme/glassmorphism.dart';
import '../auth/landing_page.dart';
import '../cart/cart_provider.dart';
import '../cart/checkout_sheet.dart';
import '../orders/orders_section.dart';
import '../products/products_section.dart';
import 'profile_bottom_sheet.dart';
import 'storefront_section.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  static const routeName = '/home';

  @override
  State<HomePage> createState() => _HomePageState();
}

enum _MenuSection { loja, compras, admin, perfil }

class _HomePageState extends State<HomePage> {
  _MenuSection _selectedSection = _MenuSection.loja;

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
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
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

  void _openCheckout() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const CheckoutSheet(),
    );
  }

  Widget _buildBody() {
    switch (_selectedSection) {
      case _MenuSection.loja:
        return const StorefrontSection();
      case _MenuSection.compras:
        return const OrdersSection();
      case _MenuSection.admin:
        return const ProductsSection();
      default:
        return const StorefrontSection();
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final cartItemCount = context.watch<CartProvider>().itemCount;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          if (_selectedSection == _MenuSection.loja)
            Stack(
              alignment: Alignment.center,
              children: [
                IconButton(
                  icon: const Icon(Icons.shopping_cart_outlined, size: 28),
                  onPressed: _openCheckout,
                ),
                if (cartItemCount > 0)
                  Positioned(
                    right: 8,
                    top: 8,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: Colors.redAccent,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        '$cartItemCount',
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          const SizedBox(width: 8),
        ],
      ),
      drawer: Drawer(
        backgroundColor: const Color(0xFF04162D), // Fluent dark forest bg
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              GlassContainer(
                blur: 20,
                opacity: 0.1,
                margin: const EdgeInsets.all(12),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const CircleAvatar(
                      radius: 36,
                      backgroundColor: Color(0xFF00FFA3),
                      child: Icon(
                        Icons.person,
                        size: 40,
                        color: Color(0xFF04162D),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      user?.displayName ?? 'Usuário',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      user?.email ?? 'Sessão autenticada',
                      style: const TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
              ),
              ListTile(
                leading: const Icon(
                  Icons.rocket_launch,
                  color: Color(0xFF00FFA3),
                ),
                selected: _selectedSection == _MenuSection.loja,
                selectedTileColor: Colors.white.withValues(alpha: 0.05),
                title: const Text(
                  'Loja',
                  style: TextStyle(color: Colors.white),
                ),
                onTap: () {
                  HapticFeedback.selectionClick();
                  _selectSection(_MenuSection.loja, closeDrawer: true);
                },
              ),
              ListTile(
                leading: const Icon(
                  Icons.receipt_long,
                  color: Color(0xFF00FFA3),
                ),
                selected: _selectedSection == _MenuSection.compras,
                selectedTileColor: Colors.white.withValues(alpha: 0.05),
                title: const Text(
                  'Minhas Compras',
                  style: TextStyle(color: Colors.white),
                ),
                onTap: () {
                  HapticFeedback.selectionClick();
                  _selectSection(_MenuSection.compras, closeDrawer: true);
                },
              ),
              const Divider(
                color: Colors.white24,
                height: 32,
                indent: 16,
                endIndent: 16,
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Text(
                  'ADMINISTRAÇÃO',
                  style: TextStyle(
                    color: Colors.white54,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              ListTile(
                leading: const Icon(
                  Icons.inventory_2_outlined,
                  color: Color(0xFF00FFA3),
                ),
                selected: _selectedSection == _MenuSection.admin,
                selectedTileColor: Colors.white.withValues(alpha: 0.05),
                title: const Text(
                  'Gerenciar Inventário',
                  style: TextStyle(color: Colors.white),
                ),
                onTap: () {
                  HapticFeedback.selectionClick();
                  _selectSection(_MenuSection.admin, closeDrawer: true);
                },
              ),
              const Spacer(),
              ListTile(
                leading: const Icon(
                  Icons.manage_accounts_outlined,
                  color: Colors.white70,
                ),
                title: const Text(
                  'Meu Perfil',
                  style: TextStyle(color: Colors.white),
                ),
                onTap: () {
                  HapticFeedback.selectionClick();
                  _selectSection(_MenuSection.perfil, closeDrawer: true);
                },
              ),
              ListTile(
                leading: const Icon(Icons.logout, color: Colors.redAccent),
                title: const Text(
                  'Sair',
                  style: TextStyle(color: Colors.white),
                ),
                onTap: () async {
                  HapticFeedback.heavyImpact();
                  final navigator = Navigator.of(context);
                  navigator.pop();
                  await FirebaseAuth.instance.signOut();
                  if (!mounted) return;
                  navigator.pushAndRemoveUntil(
                    MaterialPageRoute<void>(
                      builder: (_) => const LandingPage(),
                    ),
                    (route) => false,
                  );
                },
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
      body: DecoratedBox(
        decoration: const BoxDecoration(color: Color(0xFF04162D)),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: _buildBody(),
          ),
        ),
      ),
      floatingActionButton:
          _selectedSection == _MenuSection.loja && cartItemCount > 0
          ? FloatingActionButton.extended(
              onPressed: _openCheckout,
              backgroundColor: const Color(0xFF00FFA3),
              icon: const Icon(Icons.shopping_cart, color: Color(0xFF04162D)),
              label: Text(
                'Finalizar Compra ($cartItemCount)',
                style: const TextStyle(
                  color: Color(0xFF04162D),
                  fontWeight: FontWeight.bold,
                ),
              ),
            )
          : null,
    );
  }
}

