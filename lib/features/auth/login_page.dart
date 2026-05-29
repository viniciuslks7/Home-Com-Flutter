import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:rive/rive.dart' hide Image;

import '../../core/theme/app_spacing.dart';
import '../../core/utils/form_utils.dart';
import '../home/home_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _senhaController = TextEditingController();
  final _emailFocus = FocusNode();
  final _senhaFocus = FocusNode();
  bool _isLoading = false;

  // Inputs da state machine do coelho Rive (bunny_login.riv / "State Machine 1").
  SMINumber? _eyeTrack;
  SMIBool? _isPassword;
  SMITrigger? _trigSuccess;
  SMITrigger? _trigFail;

  @override
  void initState() {
    super.initState();
    _emailFocus.addListener(_onEmailFocusChange);
    _senhaFocus.addListener(_onSenhaFocusChange);
  }

  @override
  void dispose() {
    _emailFocus.removeListener(_onEmailFocusChange);
    _senhaFocus.removeListener(_onSenhaFocusChange);
    _emailFocus.dispose();
    _senhaFocus.dispose();
    _emailController.dispose();
    _senhaController.dispose();
    super.dispose();
  }

  void _onRiveInit(Artboard artboard) {
    final controller = StateMachineController.fromArtboard(
      artboard,
      'State Machine 1',
    );
    if (controller == null) {
      debugPrint(
        '[Rive] "State Machine 1" nao encontrada (artboard: ${artboard.name})',
      );
      return;
    }
    artboard.addController(controller);
    _eyeTrack = controller.findSMI<SMINumber>('eye_track');
    _isPassword = controller.findSMI<SMIBool>('IsPassword');
    _trigSuccess = controller.findSMI<SMITrigger>('login_success');
    _trigFail = controller.findSMI<SMITrigger>('login_fail');
    debugPrint(
      '[Rive] eye_track=${_eyeTrack != null} IsPassword=${_isPassword != null} '
      'login_success=${_trigSuccess != null} login_fail=${_trigFail != null}',
    );
  }

  // Descobre os olhos ao voltar para o email.
  void _onEmailFocusChange() {
    if (_emailFocus.hasFocus) _isPassword?.value = false;
  }

  // Tampa os olhos enquanto a senha está em foco.
  void _onSenhaFocusChange() {
    _isPassword?.value = _senhaFocus.hasFocus;
  }

  // Acompanha o texto digitado no email.
  void _onEmailChanged(String value) {
    _isPassword?.value = false;
    _eyeTrack?.value = value.length.clamp(0, 100).toDouble();
  }

  Future<void> _entrar() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _emailController.text.trim().toLowerCase(),
        password: _senhaController.text,
      );

      _trigSuccess?.fire();

      if (!mounted) {
        return;
      }

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute<void>(builder: (_) => const HomePage()),
        (route) => false,
      );
    } on FirebaseAuthException catch (e) {
      _isPassword?.value = false;
      _trigFail?.fire();

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(_mapAuthErrorMessage(e))));
    } catch (_) {
      _isPassword?.value = false;
      _trigFail?.fire();

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Nao foi possivel entrar. Tente novamente.'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  String _mapAuthErrorMessage(FirebaseAuthException exception) {
    switch (exception.code) {
      case 'invalid-email':
        return 'Email invalido.';
      case 'user-disabled':
        return 'Usuario desabilitado.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email ou senha incorretos.';
      case 'too-many-requests':
        return 'Muitas tentativas. Tente novamente mais tarde.';
      default:
        return 'Erro ao autenticar: ${exception.message ?? exception.code}';
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Entrar')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.xl,
              AppSpacing.lg,
              AppSpacing.xl,
              AppSpacing.xl,
            ),
            children: [
              Center(
                child: ClipRect(
                  child: SizedBox(
                    height: 220,
                    width: 240,
                    child: RiveAnimation.asset(
                      'assets/rive/bunny_login.riv',
                      fit: BoxFit.contain,
                      onInit: _onRiveInit,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                'Bem-vindo de volta',
                style: theme.textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Acesse sua conta para continuar.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.xl),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  child: Form(
                    key: _formKey,
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextFormField(
                          controller: _emailController,
                          focusNode: _emailFocus,
                          keyboardType: TextInputType.emailAddress,
                          onChanged: _onEmailChanged,
                          decoration: const InputDecoration(
                            labelText: 'Email',
                            prefixIcon: Icon(Icons.alternate_email),
                          ),
                          inputFormatters: [
                            FilteringTextInputFormatter.deny(RegExp(r'\s')),
                            LowerCaseTextFormatter(),
                          ],
                          validator: (value) {
                            final text = (value ?? '').trim().toLowerCase();
                            if (text.isEmpty) {
                              return 'Informe o email';
                            }
                            if (!AppFormRegex.emailCom.hasMatch(text)) {
                              return 'Email invalido (use formato com @ e .com)';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        TextFormField(
                          controller: _senhaController,
                          focusNode: _senhaFocus,
                          obscureText: true,
                          decoration: const InputDecoration(
                            labelText: 'Senha',
                            prefixIcon: Icon(Icons.lock_outline),
                          ),
                          validator: (value) {
                            final text = value ?? '';
                            if (text.isEmpty) {
                              return 'Informe a senha';
                            }
                            if (text.length < 6) {
                              return 'Senha deve ter ao menos 6 caracteres';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: AppSpacing.xl),
                        FilledButton(
                          key: const ValueKey('btnEntrarLogin'),
                          onPressed: _isLoading ? null : _entrar,
                          child: _isLoading
                              ? SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: scheme.onPrimary,
                                  ),
                                )
                              : const Text('Entrar'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
