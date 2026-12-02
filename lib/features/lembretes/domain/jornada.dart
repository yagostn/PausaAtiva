/// Como o lembrete avisa. Silencioso é o padrão (estudo de caso, 2.6).
enum TipoLembrete {
  silencioso('Silencioso'),
  vibracao('Vibração suave'),
  som('Som discreto');

  const TipoLembrete(this.rotulo);
  final String rotulo;
}

/// Configuração da jornada e dos lembretes, uma por conta (issue #36).
///
/// Os valores possíveis são fechados pelo estudo de caso: intervalo de 30, 45,
/// 60 ou 90 minutos e pausa de 1, 2 ou 3 minutos. Não existe opção acima de 3.
class Jornada {
  const Jornada({
    this.intervaloMinutos = 45,
    this.duracaoMinutos = 3,
    this.tipo = TipoLembrete.silencioso,
    this.inicioMinutos = 8 * 60,
    this.fimMinutos = 18 * 60,
    this.diasAtivos = const {1, 2, 3, 4, 5},
  });

  static const intervalos = [30, 45, 60, 90];
  static const duracoes = [1, 2, 3];

  final int intervaloMinutos;
  final int duracaoMinutos;
  final TipoLembrete tipo;

  /// Início e fim do expediente, em minutos desde a meia-noite.
  final int inicioMinutos;
  final int fimMinutos;

  /// Dias com lembrete, no padrão do `DateTime.weekday` (1 = segunda).
  final Set<int> diasAtivos;

  /// O horário cai num dia ativo e dentro do expediente?
  bool dentroDoExpediente(DateTime quando) {
    if (!diasAtivos.contains(quando.weekday)) return false;
    final minutos = quando.hour * 60 + quando.minute;
    return minutos >= inicioMinutos && minutos < fimMinutos;
  }

  Jornada copyWith({
    int? intervaloMinutos,
    int? duracaoMinutos,
    TipoLembrete? tipo,
    int? inicioMinutos,
    int? fimMinutos,
    Set<int>? diasAtivos,
  }) => Jornada(
    intervaloMinutos: intervaloMinutos ?? this.intervaloMinutos,
    duracaoMinutos: duracaoMinutos ?? this.duracaoMinutos,
    tipo: tipo ?? this.tipo,
    inicioMinutos: inicioMinutos ?? this.inicioMinutos,
    fimMinutos: fimMinutos ?? this.fimMinutos,
    diasAtivos: diasAtivos ?? this.diasAtivos,
  );

  Map<String, Object> toJson() => {
    'intervaloMinutos': intervaloMinutos,
    'duracaoMinutos': duracaoMinutos,
    'tipo': tipo.name,
    'inicioMinutos': inicioMinutos,
    'fimMinutos': fimMinutos,
    'diasAtivos': diasAtivos.toList()..sort(),
  };

  /// Lê o que foi salvo. Valor fora das opções volta ao padrão.
  factory Jornada.fromJson(Map<String, dynamic> json) {
    const padrao = Jornada();
    final intervalo = json['intervaloMinutos'];
    final duracao = json['duracaoMinutos'];
    return Jornada(
      intervaloMinutos: intervalos.contains(intervalo)
          ? intervalo as int
          : padrao.intervaloMinutos,
      duracaoMinutos: duracoes.contains(duracao)
          ? duracao as int
          : padrao.duracaoMinutos,
      tipo: TipoLembrete.values.firstWhere(
        (t) => t.name == json['tipo'],
        orElse: () => padrao.tipo,
      ),
      inicioMinutos: json['inicioMinutos'] as int? ?? padrao.inicioMinutos,
      fimMinutos: json['fimMinutos'] as int? ?? padrao.fimMinutos,
      diasAtivos:
          (json['diasAtivos'] as List?)?.cast<int>().toSet() ??
          padrao.diasAtivos,
    );
  }
}
