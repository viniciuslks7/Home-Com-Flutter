import 'dart:convert';
import 'dart:ui' as ui;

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

  /// Abre a galeria, reduz a imagem e salva no cache. Retorna a mensagem de
  /// erro (ou `null` em sucesso/cancelamento). O resize é essencial: na web o
  /// image_picker ignora maxWidth/quality, e a imagem cheia estoura o
  /// localStorage do shared_preferences.
  Future<String?> pickAndSave(String uid) async {
    final file = await _picker.pickImage(source: ImageSource.gallery);
    if (file == null) return null;

    try {
      final raw = await file.readAsBytes();
      final data = await _downscaleToPng(raw);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_key(uid), base64Encode(data));

      _bytes = data;
      _loadedUid = uid;
      notifyListeners();
      return null;
    } catch (_) {
      return 'Nao foi possivel salvar a foto.';
    }
  }

  Future<void> remove(String uid) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key(uid));
    _bytes = null;
    notifyListeners();
  }

  /// Redimensiona a imagem para no máximo [maxWidth]px e re-codifica em PNG.
  /// Usa o decoder do engine (funciona em web/CanvasKit e mobile).
  Future<Uint8List> _downscaleToPng(Uint8List input, {int maxWidth = 256}) async {
    final codec = await ui.instantiateImageCodec(input, targetWidth: maxWidth);
    final frame = await codec.getNextFrame();
    final data = await frame.image.toByteData(format: ui.ImageByteFormat.png);
    return data!.buffer.asUint8List();
  }
}
