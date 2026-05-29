import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../../auth/data/auth_service.dart';
import '../data/profile_repository.dart';

/// ViewModel do perfil: lê os dados do usuário, salva nome/telefone e troca a
/// senha. Os comandos retornam mensagem de erro (ou `null` em sucesso).
class ProfileViewModel extends ChangeNotifier {
  ProfileViewModel(this._auth, this._profiles);

  final AuthService _auth;
  final ProfileRepository _profiles;

  bool _isSaving = false;
  bool get isSaving => _isSaving;

  String get uid => _auth.currentUser!.uid;
  String get email => (_auth.currentUser?.email ?? '').toLowerCase();
  String get displayName => _auth.currentUser?.displayName ?? '';

  Stream<Map<String, dynamic>> watch() => _profiles.watch(uid);

  Future<String?> saveProfile({
    required String nome,
    required String telefone,
  }) async {
    _setSaving(true);
    try {
      await _profiles.upsert(
        uid: uid,
        nome: nome,
        telefone: telefone,
        email: email,
      );
      await _auth.updateDisplayName(nome);
      return null;
    } on FirebaseException catch (e) {
      return 'Erro do BD: ${e.message ?? e.code}';
    } catch (_) {
      return 'Nao foi possivel atualizar o perfil.';
    } finally {
      _setSaving(false);
    }
  }

  Future<String?> changePassword({
    required String current,
    required String next,
  }) async {
    _setSaving(true);
    try {
      await _auth.changePassword(currentPassword: current, newPassword: next);
      return null;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'wrong-password') return 'Senha atual incorreta.';
      return 'Erro ao alterar senha';
    } catch (_) {
      return 'Nao foi possivel alterar a senha.';
    } finally {
      _setSaving(false);
    }
  }

  void _setSaving(bool value) {
    _isSaving = value;
    notifyListeners();
  }
}
