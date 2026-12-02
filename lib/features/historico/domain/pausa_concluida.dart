/// Uma pausa concluída: o único fato que o histórico grava (issues #32 e #44).
///
/// Adiar, dispensar, ignorar o aviso, pular etapa e encerrar o timer não
/// geram registro. Um registro não se edita nem se apaga.
class PausaConcluida {
  const PausaConcluida({
    required this.instante,
    required this.duracao,
    this.rotulo = 'Alongamento',
  });

  final DateTime instante;
  final Duration duracao;
  final String rotulo;

  Map<String, Object> toJson() => {
    'instante': instante.toIso8601String(),
    'duracaoSegundos': duracao.inSeconds,
    'rotulo': rotulo,
  };

  factory PausaConcluida.fromJson(Map<String, dynamic> json) => PausaConcluida(
    instante: DateTime.parse(json['instante'] as String),
    duracao: Duration(seconds: json['duracaoSegundos'] as int),
    rotulo: json['rotulo'] as String,
  );
}
