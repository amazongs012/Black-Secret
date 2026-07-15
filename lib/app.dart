import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/security/vault_session.dart';
import 'data/repositories/vault_repository.dart';
import 'features/unlock/setup_page.dart';
import 'features/unlock/unlock_page.dart';
import 'features/vault_list/home_page.dart';
import 'ui/theme/app_theme.dart';

class BlackSecretApp extends StatelessWidget {
  const BlackSecretApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Black Secret',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const _RootGate(),
    );
  }
}

class _RootGate extends StatelessWidget {
  const _RootGate();

  @override
  Widget build(BuildContext context) {
    final repo = context.watch<VaultRepository>();
    final session = context.watch<VaultSession>();

    if (!repo.hasVault) {
      return const SetupPage();
    }
    if (!session.isUnlocked) {
      return const UnlockPage();
    }
    return const HomePage();
  }
}
