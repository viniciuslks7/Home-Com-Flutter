import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Foto de perfil do usuário persistida localmente (cache). Usa
/// SharedPreferences com base64 — funciona inclusive na web (localStorage).
class ProfilePhotoController extends ChangeNotifier {
  ProfilePhotoController({ImagePicker? picker})
    : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  Uint8List? _bytes;
  String? _loadedUid;

  Uint8List? get bytes => _bytes;
  bool get hasPhoto => _bytes != null;

  static String _key(String uid) => 'profile_photo_$uid';

  /// Carrega a foto cacheada do uid uma única vez por sessão de uid.
  Future<void> ensureLoaded(String uid) async {
    if (_loadedUid == uid) return;
    _loadedUid = uid;

    final prefs = await SharedPreferences.getInstance();
    final encoded = prefs.getString(_key(uid));
    _bytes = encoded == null ? null : base64Decode(encoded);
    notifyListeners();
  }

  /// Abre a galeria, salva a imagem escolhida no cache e atualiza a UI.
  Future<bool> pickAndSave(String uid) async {
    final file = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 512,
      maxHeight: 512,
      imageQuality: 80,
    );
    if (file == null) return false;

    final data = await file.readAsBytes();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key(uid), base64Encode(data));

    _bytes = data;
    _loadedUid = uid;
    notifyListeners();
    return true;
  }

  Future<void> remove(String uid) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key(uid));
    _bytes = null;
    notifyListeners();
  }
}
