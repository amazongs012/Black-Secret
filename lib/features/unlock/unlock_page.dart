import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/repositories/vault_repository.dart';
import '../../ui/theme/app_theme.dart';

/// 解锁页：主密码或（已启用时）指纹解锁。
class UnlockPage extends StatefulWidget {
  const UnlockPage({super.key});

  @override
  State<UnlockPage> createState() => _UnlockPageState();
}

class _UnlockPageState extends State<UnlockPage> {
  final _passCtrl = TextEditingController();
  bool _obscure = true;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final repo = context.read<VaultRepository>();
      if (repo.biometricEnabled) {
        _unlockBio();
      }
    });
  }

  @override
  void dispose() {
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _unlockPassword() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    final ok = await context
        .read<VaultRepository>()
        .unlockWithMasterPassword(_passCtrl.text);
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (!ok) _error = context.read<VaultRepository>().lastError;
    });
  }

  Future<void> _unlockBio() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    final ok = await context.read<VaultRepository>().unlockWithBiometrics();
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (!ok) _error = context.read<VaultRepository>().lastError;
    });
  }

  @override
  Widget build(BuildContext context) {
    final repo = context.watch<VaultRepository>();
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 48, 24, 24),
              children: [
                Text(
                  'Black Secret',
                  style: Theme.of(context).textTheme.displaySmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.5,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  '输入主密码解锁本地保险库',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: AppTheme.ink.withValues(alpha: 0.72),
                      ),
                ),
                const SizedBox(height: 36),
                TextField(
                  controller: _passCtrl,
                  obscureText: _obscure,
                  decoration: InputDecoration(
                    labelText: '主密码',
                    suffixIcon: IconButton(
                      onPressed: () => setState(() => _obscure = !_obscure),
                      icon: Icon(
                        _obscure
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                      ),
                    ),
                  ),
                  onSubmitted: (_) => _unlockPassword(),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 12),
                  Text(_error!, style: const TextStyle(color: AppTheme.danger)),
                ],
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: _busy ? null : _unlockPassword,
                  child: _busy
                      ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('解锁'),
                ),
                if (repo.biometricEnabled) ...[
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: _busy ? null : _unlockBio,
                    icon: const Icon(Icons.fingerprint),
                    label: const Text('指纹解锁'),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
