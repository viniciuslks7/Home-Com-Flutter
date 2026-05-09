import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';

import '../../core/utils/form_utils.dart';

class ProfileUpdateResult {
  const ProfileUpdateResult({
    required this.profileUpdated,
    required this.message,
  });

  final bool profileUpdated;
  final String message;
}

class ProfileBottomSheet extends StatefulWidget {
  const ProfileBottomSheet({super.key});

  @override
  State<ProfileBottomSheet> createState() => _ProfileBottomSheetState();
}

class _ProfileBottomSheetState extends State<ProfileBottomSheet> {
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
        const ProfileUpdateResult(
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
