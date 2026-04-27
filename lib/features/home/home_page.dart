import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';
import 'package:provider/provider.dart';

import '../../core/utils/form_utils.dart';
import '../auth/landing_page.dart';
import '../cart/cart_provider.dart';
import '../cart/checkout_sheet.dart';
import '../orders/orders_section.dart';
import '../products/products_section.dart';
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
    final result = await showModalBottomSheet<_ProfileUpdateResult>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => const _ProfileBottomSheet(),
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
              Container(
                margin: const EdgeInsets.all(12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  color: const Color(0xFF0D3D73).withValues(alpha: 0.8),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.1),
                  ),
                ),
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
                onTap: () =>
                    _selectSection(_MenuSection.loja, closeDrawer: true),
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
                onTap: () =>
                    _selectSection(_MenuSection.compras, closeDrawer: true),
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
                onTap: () =>
                    _selectSection(_MenuSection.admin, closeDrawer: true),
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
                onTap: () =>
                    _selectSection(_MenuSection.perfil, closeDrawer: true),
              ),
              ListTile(
                leading: const Icon(Icons.logout, color: Colors.redAccent),
                title: const Text(
                  'Sair',
                  style: TextStyle(color: Colors.white),
                ),
                onTap: () async {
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

// Keeping the _ProfileBottomSheet intact
class _ProfileUpdateResult {
  const _ProfileUpdateResult({
    required this.profileUpdated,
    required this.message,
  });

  final bool profileUpdated;
  final String message;
}

class _ProfileBottomSheet extends StatefulWidget {
  const _ProfileBottomSheet();

  @override
  State<_ProfileBottomSheet> createState() => _ProfileBottomSheetState();
}

class _ProfileBottomSheetState extends State<_ProfileBottomSheet> {
  final _formKey = GlobalKey<FormState>();

  final _nomeController = TextEditingController();
  final _telefoneController = TextEditingController();
  final _emailController = TextEditingController();

  final _phoneMaskFormatter = MaskTextInputFormatter(
    mask: '(##) #####-####',
    filter: {'#': RegExp(r'[0-9]')},
  );

  bool _isSaving = false;
  bool _initialized = false;

  bool _isEditingName = false;
  bool _isEditingPhone = false;
  bool _isChangingPassword = false;

  final _currentPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();

  bool _showCurrentPassword = false;
  bool _showNewPassword = false;

  @override
  void dispose() {
    _nomeController.dispose();
    _telefoneController.dispose();
    _emailController.dispose();
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    super.dispose();
  }

  void _initializeForm(User user, Map<String, dynamic> data) {
    if (_initialized) return;

    final nome = (data['nome'] as String?)?.trim();
    final telefone = (data['telefone'] as String?)?.trim();

    _nomeController.text = nome?.isNotEmpty == true
        ? nome!
        : (user.displayName ?? '');

    final telefoneDigits = AppFormSanitizer.digitsOnly(telefone ?? '');
    _telefoneController.text = telefoneDigits.isEmpty
        ? ''
        : _phoneMaskFormatter.maskText(telefoneDigits);

    _emailController.text = (user.email ?? '').toLowerCase();

    _initialized = true;
  }

  Future<void> _saveProfile(User user) async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    final nome = _nomeController.text.trim();
    final telefone = _telefoneController.text.trim();
    final email = (user.email ?? '').toLowerCase();

    try {
      await FirebaseFirestore.instance
          .collection('usuarios')
          .doc(user.uid)
          .set({
            'nome': nome,
            'telefone': telefone,
            'email': email,
            'atualizadoEm': FieldValue.serverTimestamp(),
          }, SetOptions(merge: true));

      if (user.displayName != nome) {
        await user.updateDisplayName(nome);
      }

      await user.reload();
      if (!mounted) return;

      Navigator.of(context).pop(
        const _ProfileUpdateResult(
          profileUpdated: true,
          message: 'Perfil atualizado com sucesso.',
        ),
      );
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Erro: ${e.message ?? e.code}')));
    } on FirebaseException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro do BD: ${e.message ?? e.code}')),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Não foi possível atualizar o perfil.')),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _updatePassword() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null || user.email == null) return;

    final currentPass = _currentPasswordController.text.trim();
    final newPass = _newPasswordController.text.trim();

    if (currentPass.isEmpty || newPass.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Preencha as senhas corretamente.')),
      );
      return;
    }

    if (newPass.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('A nova senha deve ter ao menos 6 caracteres.')),
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      // Re-autenticar para poder trocar a senha
      AuthCredential credential = EmailAuthProvider.credential(
        email: user.email!,
        password: currentPass,
      );

      await user.reauthenticateWithCredential(credential);
      await user.updatePassword(newPass);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Senha alterada com sucesso!')),
      );
      
      setState(() {
        _isChangingPassword = false;
        _currentPasswordController.clear();
        _newPasswordController.clear();
      });
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      String error = 'Erro ao alterar senha';
      if (e.code == 'wrong-password') error = 'Senha atual incorreta.';
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Não foi possível alterar a senha.')),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return const Padding(
        padding: EdgeInsets.all(20),
        child: Text('Nenhum usuário logado.'),
      );
    }

    return DraggableScrollableSheet(
      initialChildSize: 0.86,
      minChildSize: 0.55,
      maxChildSize: 0.95,
      expand: false,
      builder: (context, scrollController) {
        return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
          stream: FirebaseFirestore.instance
              .collection('usuarios')
              .doc(user.uid)
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting &&
                !_initialized) {
              return const Center(child: CircularProgressIndicator());
            }

            final data = snapshot.data?.data() ?? <String, dynamic>{};
            _initializeForm(user, data);

            return Container(
              decoration: const BoxDecoration(
                color: Color(0xFF0D3D73),
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: ListView(
                controller: scrollController,
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 24, top: 8),
                      decoration: BoxDecoration(
                        color: Colors.white24,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const Text(
                    'Meu Perfil',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Atualize suas informações pessoais.',
                    style: TextStyle(color: Colors.white70),
                  ),
                  if (_isSaving)
                    const LinearProgressIndicator(color: Color(0xFF00FFA3)),
                  const SizedBox(height: 24),
                  Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        TextFormField(
                          controller: _nomeController,
                          readOnly: !_isEditingName,
                          style: const TextStyle(color: Colors.white),
                          decoration: InputDecoration(
                            labelText: 'Nome Completo',
                            prefixIcon: const Icon(
                              Icons.person,
                              color: Color(0xFF00FFA3),
                            ),
                            suffixIcon: IconButton(
                              icon: const Icon(
                                Icons.edit,
                                color: Colors.white54,
                              ),
                              onPressed: () =>
                                  setState(() => _isEditingName = true),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _telefoneController,
                          readOnly: !_isEditingPhone,
                          style: const TextStyle(color: Colors.white),
                          inputFormatters: [_phoneMaskFormatter],
                          decoration: InputDecoration(
                            labelText: 'Telefone',
                            prefixIcon: const Icon(
                              Icons.phone,
                              color: Color(0xFF00FFA3),
                            ),
                            suffixIcon: IconButton(
                              icon: const Icon(
                                Icons.edit,
                                color: Colors.white54,
                              ),
                              onPressed: () =>
                                  setState(() => _isEditingPhone = true),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _emailController,
                          readOnly: true,
                          style: const TextStyle(color: Colors.white54),
                          decoration: const InputDecoration(
                            labelText: 'Email (Não alterável)',
                            prefixIcon: Icon(
                              Icons.email,
                              color: Colors.white54,
                            ),
                          ),
                        ),
                        const SizedBox(height: 32),
                         SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: _isSaving
                                ? null
                                : () => _saveProfile(user),
                            child: const Text('Salvar Alterações'),
                          ),
                        ),
                        const SizedBox(height: 24),
                        const Divider(color: Colors.white12),
                        const SizedBox(height: 16),
                        if (!_isChangingPassword)
                          TextButton.icon(
                            onPressed: () => setState(() => _isChangingPassword = true),
                            icon: const Icon(Icons.lock_reset, color: Color(0xFF00FFA3)),
                            label: const Text(
                              'Alterar Senha de Acesso',
                              style: TextStyle(color: Color(0xFF00FFA3)),
                            ),
                          )
                        else
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Alterar Senha',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 16),
                              TextFormField(
                                controller: _currentPasswordController,
                                obscureText: !_showCurrentPassword,
                                style: const TextStyle(color: Colors.white),
                                decoration: InputDecoration(
                                  labelText: 'Senha Atual',
                                  suffixIcon: IconButton(
                                    icon: Icon(
                                      _showCurrentPassword ? Icons.visibility : Icons.visibility_off,
                                      color: Colors.white54,
                                    ),
                                    onPressed: () => setState(() => _showCurrentPassword = !_showCurrentPassword),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              TextFormField(
                                controller: _newPasswordController,
                                obscureText: !_showNewPassword,
                                style: const TextStyle(color: Colors.white),
                                decoration: InputDecoration(
                                  labelText: 'Nova Senha',
                                  suffixIcon: IconButton(
                                    icon: Icon(
                                      _showNewPassword ? Icons.visibility : Icons.visibility_off,
                                      color: Colors.white54,
                                    ),
                                    onPressed: () => setState(() => _showNewPassword = !_showNewPassword),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),
                              Row(
                                children: [
                                  Expanded(
                                    child: OutlinedButton(
                                      onPressed: () => setState(() => _isChangingPassword = false),
                                      child: const Text('Cancelar'),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: ElevatedButton(
                                      onPressed: _isSaving ? null : _updatePassword,
                                      child: const Text('Confirmar'),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
