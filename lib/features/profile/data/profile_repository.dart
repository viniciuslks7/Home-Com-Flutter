import 'package:cloud_firestore/cloud_firestore.dart';

/// Persistência do perfil do usuário na coleção `usuarios` do Firestore.
class ProfileRepository {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  DocumentReference<Map<String, dynamic>> _doc(String uid) =>
      _db.collection('usuarios').doc(uid);

  Stream<Map<String, dynamic>> watch(String uid) =>
      _doc(uid).snapshots().map((snap) => snap.data() ?? <String, dynamic>{});

  Future<void> create({
    required String uid,
    required String nome,
    required String telefone,
    required String email,
  }) {
    return _doc(uid).set({
      'uid': uid,
      'nome': nome,
      'telefone': telefone,
      'email': email,
      'criadoEm': FieldValue.serverTimestamp(),
    });
  }

  Future<void> upsert({
    required String uid,
    required String nome,
    required String telefone,
    required String email,
  }) {
    return _doc(uid).set({
      'nome': nome,
      'telefone': telefone,
      'email': email,
      'atualizadoEm': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }
}
