import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/conta.dart';

/// Conta com e-mail e senha no Firebase Authentication (issues #33 a #35,
/// #49 e #50). Não há troca de e-mail nem de senha dentro do app.
class ContaRepository {
  ContaRepository(this._auth);

  final FirebaseAuth _auth;

  Stream<Conta?> get sessao => _auth.userChanges().map(_conta);

  Conta? get atual => _conta(_auth.currentUser);

  static Conta? _conta(User? u) => u == null
      ? null
      : Conta(uid: u.uid, nome: u.displayName ?? '', email: u.email ?? '');

  Future<void> entrar(String email, String senha) =>
      _auth.signInWithEmailAndPassword(email: email.trim(), password: senha);

  Future<Conta> criar({
    required String nome,
    required String email,
    required String senha,
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: senha,
    );
    await cred.user!.updateDisplayName(nome.trim());
    return Conta(uid: cred.user!.uid, nome: nome.trim(), email: email.trim());
  }

  /// Pede o e-mail de redefinição. Não confirma que a caixa foi aberta.
  Future<void> recuperarSenha(String email) =>
      _auth.sendPasswordResetEmail(email: email.trim());

  Future<void> sair() => _auth.signOut();

  /// Confirma a senha antes de apagar: o Firebase exige login recente.
  Future<void> confirmarSenha(String senha) {
    final u = _auth.currentUser!;
    return u.reauthenticateWithCredential(
      EmailAuthProvider.credential(email: u.email!, password: senha),
    );
  }

  Future<void> excluirUsuario() => _auth.currentUser!.delete();
}

/// Mensagem para cada falha, sem culpar a pessoa (estudo de caso, 2.5).
String mensagemDeFalha(Object erro) {
  final codigo = erro is FirebaseException ? erro.code : '';
  return switch (codigo) {
    'invalid-email' =>
      'Esse e-mail não parece completo. Confira e tente de novo.',
    'user-not-found' ||
    'wrong-password' ||
    'invalid-credential' => 'E-mail ou senha não conferem. Tente de novo.',
    'email-already-in-use' => 'Já existe uma conta com esse e-mail. Você pode entrar ou recuperar a senha.',
    'weak-password' => 'Use uma senha com pelo menos 6 caracteres.',
    'network-request-failed' || 'unavailable' => 'Sem conexão agora. Isso precisa de internet; tente de novo quando a rede voltar.',
    'too-many-requests' =>
      'Muitas tentativas seguidas. Espere um pouco e tente de novo.',
    'requires-recent-login' =>
      'Por segurança, confirme sua senha e tente de novo.',
    _ => 'Não deu certo desta vez. Tente de novo.',
  };
}

final contaRepositoryProvider = Provider<ContaRepository>(
  (ref) => ContaRepository(FirebaseAuth.instance),
);

/// Quem está logado agora. `null` sem sessão.
final sessaoProvider = StreamProvider<Conta?>(
  (ref) => ref.watch(contaRepositoryProvider).sessao,
);

/// O `uid` da sessão, para espelhar dados na nuvem. `null` sem sessão.
final uidProvider = Provider<String?>(
  (ref) => ref.watch(sessaoProvider).value?.uid,
);
