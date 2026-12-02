import 'dart:convert';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../domain/jornada.dart';

/// Lembrete de pausa por notificação local (issues #42, #43, #47 e #48).
///
/// É agendada no aparelho, então dispara sem internet e com o app fechado.
/// Não usa Firebase Cloud Messaging. A única permissão pedida é a de
/// notificação. Os horários vão em UTC, por isso não depende do fuso.
abstract class Notificacoes {
  Future<void> inicializar({required void Function() aoAlongar});
  Future<void> pedirPermissao();

  /// Agenda os avisos da rotina a partir de [primeira], de [Jornada.intervaloMinutos]
  /// em [Jornada.intervaloMinutos], só dentro do expediente e nos dias ativos.
  Future<void> agendarRotina(DateTime primeira, Jornada jornada);
  Future<void> cancelarRotina();

  /// Aviso de teste em 10 s. Respeita o tipo de lembrete, ignora o expediente
  /// (a apresentação pode ser à noite) e não grava pausa.
  Future<void> testar(Jornada jornada);
  Future<void> cancelarTudo();
}

/// Identificadores dos avisos: a rotina usa 1 a [_maximoRotina].
const _maximoRotina = 60;
const _idAdiado = 900;
const _idTeste = 999;

const _acaoAlongar = 'alongar';
const _acaoAdiar = 'adiar';
const _acaoDispensar = 'dispensar';

const _categoriaRotina = 'lembrete';
const _categoriaAdiado = 'lembrete_adiado';

String _texto(Jornada j) =>
    'Que tal uma pausa de ${j.duracaoMinutos} '
    '${j.duracaoMinutos == 1 ? 'minuto' : 'minutos'} para alongar sem sair da cadeira?';

/// Detalhes do aviso conforme o tipo escolhido (#43). Silencioso é só visual.
/// O aviso adiado não traz Adiar de novo: um adiamento, sem escada de avisos.
NotificationDetails _detalhes(TipoLembrete tipo, {bool permiteAdiar = true}) {
  final acoes = [
    const AndroidNotificationAction(
      _acaoAlongar,
      'Alongar',
      showsUserInterface: true,
    ),
    if (permiteAdiar)
      const AndroidNotificationAction(_acaoAdiar, 'Adiar 10 min'),
    const AndroidNotificationAction(_acaoDispensar, 'Dispensar'),
  ];
  final android = switch (tipo) {
    TipoLembrete.silencioso => AndroidNotificationDetails(
      'lembrete_silencioso',
      'Lembrete silencioso',
      channelDescription: 'Só visual, sem som e sem vibração',
      importance: Importance.low,
      priority: Priority.low,
      playSound: false,
      enableVibration: false,
      actions: acoes,
    ),
    TipoLembrete.vibracao => AndroidNotificationDetails(
      'lembrete_vibracao',
      'Lembrete com vibração suave',
      channelDescription: 'Vibração curta, sem som',
      importance: Importance.defaultImportance,
      playSound: false,
      enableVibration: true,
      vibrationPattern: Int64List.fromList([0, 250]),
      actions: acoes,
    ),
    TipoLembrete.som => AndroidNotificationDetails(
      'lembrete_som',
      'Lembrete com som discreto',
      channelDescription: 'Som padrão do aparelho, uma vez',
      importance: Importance.defaultImportance,
      playSound: true,
      enableVibration: false,
      actions: acoes,
    ),
  };
  final ios = DarwinNotificationDetails(
    presentAlert: true,
    presentBanner: true,
    presentList: true,
    presentSound: tipo == TipoLembrete.som,
    interruptionLevel: tipo == TipoLembrete.silencioso
        ? InterruptionLevel.passive
        : InterruptionLevel.active,
    categoryIdentifier: permiteAdiar ? _categoriaRotina : _categoriaAdiado,
  );
  return NotificationDetails(android: android, iOS: ios);
}

InitializationSettings _configuracao() {
  DarwinNotificationCategory categoria(String id, {required bool adiar}) =>
      DarwinNotificationCategory(
        id,
        actions: [
          DarwinNotificationAction.plain(
            _acaoAlongar,
            'Alongar',
            options: {DarwinNotificationActionOption.foreground},
          ),
          if (adiar) DarwinNotificationAction.plain(_acaoAdiar, 'Adiar 10 min'),
          DarwinNotificationAction.plain(_acaoDispensar, 'Dispensar'),
        ],
      );
  return InitializationSettings(
    android: const AndroidInitializationSettings('@mipmap/ic_launcher'),
    iOS: DarwinInitializationSettings(
      requestAlertPermission: false,
      requestSoundPermission: false,
      requestBadgePermission: false,
      notificationCategories: [
        categoria(_categoriaRotina, adiar: true),
        categoria(_categoriaAdiado, adiar: false),
      ],
    ),
  );
}

Future<void> _agendar(
  FlutterLocalNotificationsPlugin plugin, {
  required int id,
  required DateTime quando,
  required NotificationDetails detalhes,
  required String corpo,
}) => plugin.zonedSchedule(
  id: id,
  scheduledDate: tz.TZDateTime.from(quando.toUtc(), tz.UTC),
  notificationDetails: detalhes,
  // Inexato: dispensa a permissão de alarme exato. Alguns segundos de
  // diferença não mudam um lembrete de pausa.
  androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
  title: 'Hora de cuidar da postura',
  body: corpo,
  payload: _acaoAlongar,
);

/// Adiar: um novo aviso em 10 minutos, uma vez (#47). Não grava pausa.
Future<void> _adiar(FlutterLocalNotificationsPlugin plugin) async {
  final prefs = await SharedPreferences.getInstance();
  final salvo = prefs.getString('jornada');
  final jornada = salvo == null
      ? const Jornada()
      : Jornada.fromJson(jsonDecode(salvo) as Map<String, dynamic>);
  await _agendar(
    plugin,
    id: _idAdiado,
    quando: DateTime.now().add(const Duration(minutes: 10)),
    detalhes: _detalhes(jornada.tipo, permiteAdiar: false),
    corpo: _texto(jornada),
  );
}

/// Ações tocadas com o app fechado. Adiar agenda o aviso único; Dispensar
/// só fecha o aviso, e o próximo é o horário seguinte da rotina (#48).
@pragma('vm:entry-point')
Future<void> tratarAcaoEmSegundoPlano(NotificationResponse resposta) async {
  if (resposta.actionId != _acaoAdiar) return;
  DartPluginRegistrant.ensureInitialized();
  tzdata.initializeTimeZones();
  final plugin = FlutterLocalNotificationsPlugin();
  await plugin.initialize(settings: _configuracao());
  await _adiar(plugin);
}

class NotificacoesLocais implements Notificacoes {
  final _plugin = FlutterLocalNotificationsPlugin();

  @override
  Future<void> inicializar({required void Function() aoAlongar}) async {
    tzdata.initializeTimeZones();
    await _plugin.initialize(
      settings: _configuracao(),
      onDidReceiveNotificationResponse: (resposta) {
        switch (resposta.actionId) {
          case _acaoAdiar:
            _adiar(_plugin);
          case _acaoDispensar:
            break;
          default:
            aoAlongar(); // Tocar no aviso ou em Alongar abre o guia.
        }
      },
      onDidReceiveBackgroundNotificationResponse: tratarAcaoEmSegundoPlano,
    );
    final abertura = await _plugin.getNotificationAppLaunchDetails();
    final resposta = abertura?.notificationResponse;
    if ((abertura?.didNotificationLaunchApp ?? false) &&
        resposta?.actionId != _acaoDispensar &&
        resposta?.actionId != _acaoAdiar) {
      aoAlongar();
    }
  }

  @override
  Future<void> pedirPermissao() async {
    await _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();
    await _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >()
        ?.requestPermissions(alert: true, sound: true);
  }

  @override
  Future<void> agendarRotina(DateTime primeira, Jornada jornada) async {
    await cancelarRotina();
    final horarios = horariosDaRotina(primeira, jornada, DateTime.now());
    for (var i = 0; i < horarios.length; i++) {
      await _agendar(
        _plugin,
        id: i + 1,
        quando: horarios[i],
        detalhes: _detalhes(jornada.tipo),
        corpo: _texto(jornada),
      );
    }
    debugPrint('Rotina: ${horarios.length} avisos agendados');
  }

  @override
  Future<void> cancelarRotina() async {
    for (var id = 1; id <= _maximoRotina; id++) {
      await _plugin.cancel(id: id);
    }
    await _plugin.cancel(id: _idAdiado);
  }

  @override
  Future<void> testar(Jornada jornada) async {
    await pedirPermissao();
    await _agendar(
      _plugin,
      id: _idTeste,
      quando: DateTime.now().add(const Duration(seconds: 10)),
      detalhes: _detalhes(jornada.tipo),
      corpo: _texto(jornada),
    );
  }

  @override
  Future<void> cancelarTudo() => _plugin.cancelAll();
}

/// Horários dos próximos avisos: de [primeira] em diante, a cada intervalo,
/// só dentro do expediente e dos dias ativos (#43), por até 7 dias.
@visibleForTesting
List<DateTime> horariosDaRotina(
  DateTime primeira,
  Jornada jornada,
  DateTime agora,
) {
  final passo = Duration(minutes: jornada.intervaloMinutos);
  final limite = agora.add(const Duration(days: 7));
  final horarios = <DateTime>[];
  for (
    var t = primeira;
    t.isBefore(limite) && horarios.length < _maximoRotina;
    t = t.add(passo)
  ) {
    if (t.isAfter(agora) && jornada.dentroDoExpediente(t)) horarios.add(t);
  }
  return horarios;
}

/// Sem aparelho (testes): não agenda nada.
class NotificacoesDesligadas implements Notificacoes {
  @override
  Future<void> inicializar({required void Function() aoAlongar}) async {}
  @override
  Future<void> pedirPermissao() async {}
  @override
  Future<void> agendarRotina(DateTime primeira, Jornada jornada) async {}
  @override
  Future<void> cancelarRotina() async {}
  @override
  Future<void> testar(Jornada jornada) async {}
  @override
  Future<void> cancelarTudo() async {}
}

/// O `main` troca pelas `NotificacoesLocais`.
final notificacoesProvider = Provider<Notificacoes>(
  (ref) => NotificacoesDesligadas(),
);
