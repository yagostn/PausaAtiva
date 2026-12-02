/// Uma pausa concluída: o único fato que o histórico grava (issues #32 e #44).
///
/// Adiar, dispensar, ignorar o aviso, pular etapa e encerrar o timer não
/// geram registro. Um registro não se edita nem se apaga.
class PausaConcluida {
  PausaConcluida({
    String? id,
    required this.instante,
    required this.duracao,
    this.rotulo = 'Alongamento',
  }) : id = id ?? 'p${instante.microsecondsSinceEpoch}';

  /// ID estável gerado no aparelho, para o reenvio à nuvem não duplicar.
  final String id;
  final DateTime instante;
  final Duration duracao;
  final String rotulo;

  Map<String, Object> toJson() => {
    'id': id,
    'instante': instante.toIso8601String(),
    'duracaoSegundos': duracao.inSeconds,
    'rotulo': rotulo,
  };

  factory PausaConcluida.fromJson(Map<String, dynamic> json) => PausaConcluida(
    id: json['id'] as String?,
    instante: DateTime.parse(json['instante'] as String),
    duracao: Duration(seconds: json['duracaoSegundos'] as int),
    rotulo: json['rotulo'] as String,
  );
}
