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

  Duration restante(DateTime agora, Duration intervalo) => switch (status) {
    TimerStatus.pronto => intervalo,
    TimerStatus.pausado => restantePausado!,
    TimerStatus.emAndamento =>
      fim!.isAfter(agora) ? fim!.difference(agora) : Duration.zero,
  };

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
