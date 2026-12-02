import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/nuvem/nuvem.dart';
import 'features/lembretes/data/notificacoes.dart';
import 'firebase_options.dart';
import 'shell/navegacao.dart';

/// Único ponto de inicialização (issue #28): Firebase, armazenamento local e
/// notificações, antes do `runApp`.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  final prefs = await SharedPreferences.getInstance();
  final notificacoes = NotificacoesLocais();
  await notificacoes.inicializar(aoAlongar: () => alongarPedido.value = true);
  runApp(
    PausaAtivaRoot(
      prefs: prefs,
      overrides: [
        nuvemProvider.overrideWithValue(
          NuvemFirestore(FirebaseFirestore.instance),
        ),
        notificacoesProvider.overrideWithValue(notificacoes),
      ],
    ),
  );
}
