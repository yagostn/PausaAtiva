import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../domain/resumo_semana.dart';

/// Gera o PDF da semana no aparelho, com os mesmos números da tela (#52).
///
/// O arquivo não vai para o Firestore e não é enviado sozinho para ninguém:
/// quem decide é a pessoa, pelo compartilhamento do sistema.
Future<Uint8List> gerarRelatorioPdf(ResumoSemana resumo, {int? meta}) {
  const dias = ['Seg', 'Ter', 'Qua', 'Qui', 'Sex', 'Sáb', 'Dom'];
  String data(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
  final minutos = resumo.tempoTotal.inMinutes;
  final segundos = resumo.tempoTotal.inSeconds % 60;

  final doc = pw.Document(title: 'PausaAtiva - relatório da semana');
  doc.addPage(
    pw.Page(
      pageFormat: PdfPageFormat.a4,
      build: (_) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            'PausaAtiva - relatório da semana',
            style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 4),
          pw.Text('${data(resumo.segunda)} a ${data(resumo.domingo)}'),
          pw.SizedBox(height: 16),
          pw.Text('Pausas concluídas: ${resumo.quantidade}'),
          pw.Text(
            'Tempo total: $minutos min${segundos == 0 ? '' : ' $segundos s'}',
          ),
          if (meta != null) pw.Text('Meta semanal: $meta pausas'),
          pw.SizedBox(height: 16),
          pw.TableHelper.fromTextArray(
            headers: ['Dia', 'Pausas'],
            data: [
              for (var i = 0; i < 7; i++) [dias[i], '${resumo.porDia[i]}'],
            ],
          ),
        ],
      ),
    ),
  );
  return doc.save();
}

/// Nome do arquivo identifica a semana, por exemplo
/// `pausaativa-semana-2026-11-30.pdf`.
String nomeArquivoRelatorio(ResumoSemana resumo) {
  final s = resumo.segunda;
  return 'pausaativa-semana-${s.year}-'
      '${s.month.toString().padLeft(2, '0')}-'
      '${s.day.toString().padLeft(2, '0')}.pdf';
}
