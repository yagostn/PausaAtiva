import 'timer_status.dart';

/// Estado da contagem até a próxima pausa (issues #38 a #40).
///
/// Em andamento, a verdade é o horário previsto da pausa (`fim`). O restante
/// é sempre `fim - agora`, por isso fechar o app ou o sistema matar o processo
/// não zera a contagem. Pausado, guarda o restante congelado.
class Contagem {
  const Contagem.pronta()
    : status = TimerStatus.pronto,
      inicio = null,
      fim = null,
      restantePausado = null;

  const Contagem.emAndamento({
    required DateTime this.inicio,
    required DateTime this.fim,
  }) : status = TimerStatus.emAndamento,
       restantePausado = null;

  const Contagem.pausada({
    required DateTime this.inicio,
    required Duration this.restantePausado,
  }) : status = TimerStatus.pausado,
       fim = null;

  final TimerStatus status;
  final DateTime? inicio;
  final DateTime? fim;
  final Duration? restantePausado;

  /// Quanto falta para a próxima pausa. Depois do horário previsto, a rotina
  /// segue: a próxima pausa é a seguinte, um intervalo depois, sem cobrança
  /// pela pausa que passou (#17).
  Duration restante(DateTime agora, Duration intervalo) => switch (status) {
    TimerStatus.pronto => intervalo,
    TimerStatus.pausado => restantePausado!,
    TimerStatus.emAndamento => proximaPausa(
      agora,
      intervalo,
    )!.difference(agora),
  };

  /// O horário da próxima pausa da rotina, ou `null` fora de andamento.
  DateTime? proximaPausa(DateTime agora, Duration intervalo) {
    if (status != TimerStatus.emAndamento) return null;
    if (fim!.isAfter(agora)) return fim;
    final passou = agora.difference(fim!).inSeconds % intervalo.inSeconds;
    return agora.add(Duration(seconds: intervalo.inSeconds - passou));
  }

  Map<String, Object?> toJson() => {
    'status': status.name,
    'inicio': inicio?.toIso8601String(),
    'fim': fim?.toIso8601String(),
    'restanteSegundos': restantePausado?.inSeconds,
  };

  factory Contagem.fromJson(Map<String, dynamic> json) {
    final inicio = DateTime.tryParse(json['inicio'] as String? ?? '');
    switch (json['status']) {
      case 'emAndamento':
        final fim = DateTime.tryParse(json['fim'] as String? ?? '');
        if (inicio != null && fim != null) {
          return Contagem.emAndamento(inicio: inicio, fim: fim);
        }
      case 'pausado':
        final segundos = json['restanteSegundos'] as int?;
        if (inicio != null && segundos != null) {
          return Contagem.pausada(
            inicio: inicio,
            restantePausado: Duration(seconds: segundos),
          );
        }
    }
    return const Contagem.pronta();
  }
}
