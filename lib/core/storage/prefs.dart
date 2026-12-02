import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Armazenamento local do aparelho.
///
/// O `main` abre a SharedPreferences antes do `runApp` e entrega a instância
/// aqui. Assim jornada, timer e histórico leem o disco sem esperar rede.
final prefsProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('prefsProvider sem override no main'),
);
