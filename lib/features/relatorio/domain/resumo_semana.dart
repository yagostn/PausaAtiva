import '../../historico/domain/pausa_concluida.dart';

/// Números da semana corrente, de segunda a domingo (issue #51).
class ResumoSemana {
  ResumoSemana._(this.segunda, this.porDia, this.tempoTotal);

  /// Soma as pausas concluídas da semana que contém [agora].
  factory ResumoSemana.de(List<PausaConcluida> pausas, DateTime agora) {
    final hoje = DateTime(agora.year, agora.month, agora.day);
    final segunda = hoje.subtract(Duration(days: hoje.weekday - 1));
    final domingoFim = segunda.add(const Duration(days: 7));
    final porDia = List.filled(7, 0);
    var total = Duration.zero;
    for (final p in pausas) {
      if (p.instante.isBefore(segunda) || !p.instante.isBefore(domingoFim)) {
        continue;
      }
      porDia[p.instante.weekday - 1]++;
      total += p.duracao;
    }
    return ResumoSemana._(segunda, porDia, total);
  }

  final DateTime segunda;

  /// Quantidade de pausas por dia, índice 0 = segunda.
  final List<int> porDia;
  final Duration tempoTotal;

  int get quantidade => porDia.fold(0, (s, n) => s + n);
  DateTime get domingo => segunda.add(const Duration(days: 6));
}
