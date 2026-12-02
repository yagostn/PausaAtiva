/// A pessoa logada. Caminho A: só nome e e-mail, sem empresa nem papel.
class Conta {
  const Conta({required this.uid, required this.nome, required this.email});

  final String uid;
  final String nome;
  final String email;
}
