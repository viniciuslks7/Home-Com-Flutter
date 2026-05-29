import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../../profile/data/profile_repository.dart';
import '../data/auth_service.dart';

/// ViewModel de autenticação. Expõe o estado de carregamento e os comandos de
/// login/cadastro/logout. Os comandos retornam a mensagem de erro (ou `null`
/// em caso de sucesso), deixando navegação e SnackBar a cargo da View.
class AuthViewModel extends ChangeNotifier {
  AuthViewModel(this._auth, this._profiles);

  final AuthService _auth;
  final ProfileRepository _profiles;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  Future<String?> signIn({
    required String email,
    required String password,
  }) async {
    _setLoading(true);
    try {
      await _auth.signIn(email: email.trim().toLowerCase(), password: password);
      return null;
    } on FirebaseAuthException catch (e) {
      return _loginError(e);
    } catch (_) {
      return 'Nao foi possivel entrar. Tente novamente.';
    } finally {
      _setLoading(false);
    }
  }

  Future<String?> register({
    required String nome,
    required String telefone,
    required String email,
    required String password,
  }) async {
    _setLoading(true);
    final normalizedEmail = email.trim().toLowerCase();
    try {
      final user = await _auth.register(
        email: normalizedEmail,
        password: password,
      );
      await _auth.updateDisplayName(nome);
      await _profiles.create(
        uid: user.uid,
        nome: nome,
        telefone: telefone,
        email: normalizedEmail,
      );
      await _auth.signOut();
      return null;
    } on FirebaseAuthException catch (e) {
      return _registerError(e);
    } on FirebaseException catch (e) {
      return 'Nao foi possivel salvar no Firestore: ${e.message ?? e.code}';
    } catch (_) {
      return 'Falha ao cadastrar. Tente novamente.';
    } finally {
      _setLoading(false);
    }
  }

  Future<void> signOut() => _auth.signOut();

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  String _loginError(FirebaseAuthException exception) {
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

  String _registerError(FirebaseAuthException exception) {
    switch (exception.code) {
      case 'email-already-in-use':
        return 'Este email ja esta em uso.';
      case 'invalid-email':
        return 'Email invalido.';
      case 'operation-not-allowed':
        return 'Metodo de login por email/senha nao habilitado no Firebase Auth.';
      case 'weak-password':
        return 'Senha muito fraca. Use ao menos 6 caracteres.';
      default:
        return 'Erro no cadastro: ${exception.message ?? exception.code}';
    }
  }
}
