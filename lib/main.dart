import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'core/security/biometric_key_store.dart';
import 'core/security/vault_session.dart';
import 'data/local/vault_storage.dart';
import 'data/repositories/vault_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  final storage = VaultStorage();
  await storage.init();

  final session = VaultSession();
  session.attach();

  final biometric = BiometricKeyStore();
  final repo = VaultRepository(
    storage: storage,
    session: session,
    biometricKeyStore: biometric,
  );
  await repo.load();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: session),
        ChangeNotifierProvider.value(value: repo),
      ],
      child: const BlackSecretApp(),
    ),
  );
}
