import 'package:flutter/material.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_spacing.dart';
import '../../core/utils/form_utils.dart';
import '../auth/data/auth_service.dart';
import '../profile/data/profile_repository.dart';
import '../profile/view_model/profile_view_model.dart';
import 'profile_photo_controller.dart';

class ProfileUpdateResult {
  const ProfileUpdateResult({required this.profileUpdated, required this.message});

  final bool profileUpdated;
  final String message;
}

class ProfileBottomSheet extends StatelessWidget {
  const ProfileBottomSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (ctx) =>
          ProfileViewModel(ctx.read<AuthService>(), ctx.read<ProfileRepository>()),
      child: const _ProfileSheetBody(),
    );
  }
}

class _ProfileSheetBody extends StatefulWidget {
  const _ProfileSheetBody();

  @override
  State<_ProfileSheetBody> createState() => _ProfileSheetBodyState();
}

class _ProfileSheetBodyState extends State<_ProfileSheetBody> {
  final _formKey = GlobalKey<FormState>();
  final _nomeController = TextEditingController();
  final _telefoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _currentPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();

  final _phoneMaskFormatter = MaskTextInputFormatter(
    mask: '(##) #####-####',
    filter: {'#': RegExp(r'[0-9]')},
  );

  bool _initialized = false;
  bool _isEditingName = false;
  bool _isEditingPhone = false;
  bool _isChangingPassword = false;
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

  void _initializeForm(ProfileViewModel vm, Map<String, dynamic> data) {
    if (_initialized) return;

    final nome = (data['nome'] as String?)?.trim();
    final telefone = (data['telefone'] as String?)?.trim();

    _nomeController.text = nome?.isNotEmpty == true ? nome! : vm.displayName;

    final telefoneDigits = AppFormSanitizer.digitsOnly(telefone ?? '');
    _telefoneController.text = telefoneDigits.isEmpty
        ? ''
        : _phoneMaskFormatter.maskText(telefoneDigits);

    _emailController.text = vm.email;
    _initialized = true;
  }

  Future<void> _save(ProfileViewModel vm) async {
    if (!_formKey.currentState!.validate()) return;

    final error = await vm.saveProfile(
      nome: _nomeController.text.trim(),
      telefone: _telefoneController.text.trim(),
    );
    if (!mounted) return;

    if (error == null) {
      Navigator.of(context).pop(
        const ProfileUpdateResult(
          profileUpdated: true,
          message: 'Perfil atualizado com sucesso.',
        ),
      );
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error)));
    }
  }

  Future<void> _changePassword(ProfileViewModel vm) async {
    final current = _currentPasswordController.text.trim();
    final next = _newPasswordController.text.trim();

    if (current.isEmpty || next.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Preencha as senhas corretamente.')),
      );
      return;
    }
    if (next.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('A nova senha deve ter ao menos 6 caracteres.'),
        ),
      );
      return;
    }

    final error = await vm.changePassword(current: current, next: next);
    if (!mounted) return;

    if (error == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Senha alterada com sucesso!')),
      );
      setState(() {
        _isChangingPassword = false;
        _currentPasswordController.clear();
        _newPasswordController.clear();
      });
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ProfileViewModel>();

    return DraggableScrollableSheet(
      initialChildSize: 0.86,
      minChildSize: 0.55,
      maxChildSize: 0.95,
      expand: false,
      builder: (context, scrollController) {
        return StreamBuilder<Map<String, dynamic>>(
          stream: vm.watch(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting &&
                !_initialized) {
              return const Center(child: CircularProgressIndicator());
            }

            _initializeForm(vm, snapshot.data ?? const <String, dynamic>{});

            final theme = Theme.of(context);
            final scheme = theme.colorScheme;

            return Container(
              decoration: BoxDecoration(
                color: scheme.surfaceContainerLow,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(AppRadius.xl),
                ),
              ),
              child: ListView(
                controller: scrollController,
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.xl,
                  AppSpacing.sm,
                  AppSpacing.xl,
                  AppSpacing.xl,
                ),
                children: [
                  Center(
                    child: Container(
                      width: 44,
                      height: 4,
                      margin: const EdgeInsets.only(
                        bottom: AppSpacing.xl,
                        top: AppSpacing.sm,
                      ),
                      decoration: BoxDecoration(
                        color: scheme.outlineVariant,
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                      ),
                    ),
                  ),
                  Center(child: _ProfileAvatar(uid: vm.uid)),
                  const SizedBox(height: AppSpacing.xl),
                  Text('Meu perfil', style: theme.textTheme.headlineSmall),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Atualize suas informações pessoais.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  if (vm.isSaving) ...[
                    const SizedBox(height: AppSpacing.md),
                    const LinearProgressIndicator(),
                  ],
                  const SizedBox(height: AppSpacing.xl),
                  Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        TextFormField(
                          controller: _nomeController,
                          readOnly: !_isEditingName,
                          decoration: InputDecoration(
                            labelText: 'Nome completo',
                            prefixIcon: const Icon(Icons.person_outline),
                            suffixIcon: IconButton(
                              icon: const Icon(Icons.edit_outlined),
                              onPressed: () =>
                                  setState(() => _isEditingName = true),
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        TextFormField(
                          controller: _telefoneController,
                          readOnly: !_isEditingPhone,
                          inputFormatters: [_phoneMaskFormatter],
                          decoration: InputDecoration(
                            labelText: 'Telefone',
                            prefixIcon: const Icon(Icons.phone_outlined),
                            suffixIcon: IconButton(
                              icon: const Icon(Icons.edit_outlined),
                              onPressed: () =>
                                  setState(() => _isEditingPhone = true),
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        TextFormField(
                          controller: _emailController,
                          readOnly: true,
                          decoration: const InputDecoration(
                            labelText: 'Email (não alterável)',
                            prefixIcon: Icon(Icons.email_outlined),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xl),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton(
                            onPressed: vm.isSaving ? null : () => _save(vm),
                            child: const Text('Salvar alterações'),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        const Divider(),
                        const SizedBox(height: AppSpacing.xs),
                        if (!_isChangingPassword)
                          Align(
                            alignment: Alignment.centerLeft,
                            child: TextButton.icon(
                              onPressed: () =>
                                  setState(() => _isChangingPassword = true),
                              icon: const Icon(Icons.lock_reset),
                              label: const Text('Alterar senha de acesso'),
                            ),
                          )
                        else
                          _PasswordSection(
                            currentController: _currentPasswordController,
                            newController: _newPasswordController,
                            showCurrent: _showCurrentPassword,
                            showNew: _showNewPassword,
                            isSaving: vm.isSaving,
                            onToggleCurrent: () => setState(
                              () => _showCurrentPassword = !_showCurrentPassword,
                            ),
                            onToggleNew: () => setState(
                              () => _showNewPassword = !_showNewPassword,
                            ),
                            onCancel: () =>
                                setState(() => _isChangingPassword = false),
                            onConfirm: () => _changePassword(vm),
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

class _PasswordSection extends StatelessWidget {
  const _PasswordSection({
    required this.currentController,
    required this.newController,
    required this.showCurrent,
    required this.showNew,
    required this.isSaving,
    required this.onToggleCurrent,
    required this.onToggleNew,
    required this.onCancel,
    required this.onConfirm,
  });

  final TextEditingController currentController;
  final TextEditingController newController;
  final bool showCurrent;
  final bool showNew;
  final bool isSaving;
  final VoidCallback onToggleCurrent;
  final VoidCallback onToggleNew;
  final VoidCallback onCancel;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Alterar senha', style: theme.textTheme.titleMedium),
        const SizedBox(height: AppSpacing.lg),
        TextFormField(
          controller: currentController,
          obscureText: !showCurrent,
          decoration: InputDecoration(
            labelText: 'Senha atual',
            prefixIcon: const Icon(Icons.lock_outline),
            suffixIcon: IconButton(
              icon: Icon(showCurrent ? Icons.visibility : Icons.visibility_off),
              onPressed: onToggleCurrent,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        TextFormField(
          controller: newController,
          obscureText: !showNew,
          decoration: InputDecoration(
            labelText: 'Nova senha',
            prefixIcon: const Icon(Icons.lock_outline),
            suffixIcon: IconButton(
              icon: Icon(showNew ? Icons.visibility : Icons.visibility_off),
              onPressed: onToggleNew,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: onCancel,
                child: const Text('Cancelar'),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: FilledButton(
                onPressed: isSaving ? null : onConfirm,
                child: const Text('Confirmar'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _ProfileAvatar extends StatelessWidget {
  const _ProfileAvatar({required this.uid});

  final String uid;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final photo = context.watch<ProfilePhotoController>().bytes;

    return Stack(
      children: [
        CircleAvatar(
          radius: 48,
          backgroundColor: scheme.primaryContainer,
          backgroundImage: photo != null ? MemoryImage(photo) : null,
          child: photo == null
              ? Icon(Icons.person, size: 48, color: scheme.onPrimaryContainer)
              : null,
        ),
        Positioned(
          right: 0,
          bottom: 0,
          child: Material(
            color: scheme.primary,
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () async {
                final messenger = ScaffoldMessenger.of(context);
                final error = await context
                    .read<ProfilePhotoController>()
                    .pickAndSave(uid);
                if (error != null) {
                  messenger.showSnackBar(SnackBar(content: Text(error)));
                }
              },
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.sm),
                child: Icon(
                  Icons.photo_camera,
                  size: 18,
                  color: scheme.onPrimary,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
