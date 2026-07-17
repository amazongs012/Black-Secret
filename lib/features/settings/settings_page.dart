import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../data/repositories/vault_repository.dart';
import '../../ui/theme/app_theme.dart';

/// 设置页：指纹开关、改主密码、导入导出备份、清空保险库。
class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _busy = false;

  Future<String?> _askPassword(String title, {String? hint}) async {
    final ctrl = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: ctrl,
          obscureText: true,
          decoration: InputDecoration(labelText: hint ?? '主密码'),
          autofocus: true,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('取消')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, ctrl.text),
            child: const Text('确认'),
          ),
        ],
      ),
    );
    ctrl.dispose();
    return result;
  }

  Future<void> _changePassword() async {
    final current = await _askPassword('修改主密码', hint: '当前主密码');
    if (current == null || !mounted) return;
    final next = await _askPassword('修改主密码', hint: '新主密码（至少 8 位）');
    if (next == null || !mounted) return;
    if (next.length < 8) {
      _toast('新主密码至少 8 位');
      return;
    }
    final confirm = await _askPassword('确认新主密码', hint: '再次输入新主密码');
    if (confirm == null || !mounted) return;
    if (next != confirm) {
      _toast('两次新密码不一致');
      return;
    }
    setState(() => _busy = true);
    final ok = await context.read<VaultRepository>().changeMasterPassword(
          currentPassword: current,
          newPassword: next,
        );
    if (!mounted) return;
    setState(() => _busy = false);
    _toast(ok ? '主密码已更新' : (context.read<VaultRepository>().lastError ?? '失败'));
  }

  Future<void> _export() async {
    final password = await _askPassword('导出备份', hint: '输入主密码以加密备份');
    if (password == null || !mounted) return;
    setState(() => _busy = true);
    try {
      final bytes =
          await context.read<VaultRepository>().exportBackup(password);
      final dir = await getTemporaryDirectory();
      final stamp = DateTime.now()
          .toIso8601String()
          .replaceAll(':', '-')
          .split('.')
          .first;
      final file = File('${dir.path}/blacksecret-$stamp.bsvault');
      await file.writeAsBytes(bytes, flush: true);
      await Share.shareXFiles(
        [XFile(file.path)],
        text: 'Black Secret 加密备份（离线）',
      );
      if (mounted) _toast('备份已准备好，请保存到本地安全位置');
    } catch (e) {
      if (mounted) _toast(e.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _import() async {
    final pick = await FilePicker.platform.pickFiles(
      type: FileType.any,
      withData: true,
    );
    if (pick == null || pick.files.isEmpty || !mounted) return;
    final file = pick.files.first;
    final bytes = file.bytes ??
        (file.path != null ? await File(file.path!).readAsBytes() : null);
    if (bytes == null) {
      _toast('无法读取备份文件');
      return;
    }
    final password = await _askPassword('导入备份', hint: '备份文件的主密码');
    if (password == null || !mounted) return;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('覆盖当前保险库？'),
        content: const Text('导入将用备份内容覆盖当前全部条目。请确认已备份当前数据。'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('取消')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('覆盖导入')),
        ],
      ),
    );
    if (confirm != true || !mounted) return;
    setState(() => _busy = true);
    try {
      await context.read<VaultRepository>().importBackup(
            bytes: bytes,
            masterPassword: password,
            replace: true,
          );
      if (mounted) _toast('导入成功');
    } catch (e) {
      if (mounted) _toast('导入失败：$e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _wipe() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('清空保险库'),
        content: const Text('将删除所有条目与主密码设置，且无法恢复。'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('取消')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('清空', style: TextStyle(color: AppTheme.danger)),
          ),
        ],
      ),
    );
    if (confirm != true || !mounted) return;
    await context.read<VaultRepository>().wipeVault();
    if (mounted) Navigator.of(context).pop();
  }

  void _toast(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    final repo = context.watch<VaultRepository>();
    return Scaffold(
      appBar: AppBar(title: const Text('设置')),
      body: Stack(
        children: [
          ListView(
            children: [
              SwitchListTile(
                title: const Text('指纹解锁'),
                subtitle: const Text('主密码解锁成功后可用指纹快速打开'),
                value: repo.biometricEnabled,
                onChanged: _busy
                    ? null
                    : (v) async {
                        setState(() => _busy = true);
                        final ok = await repo.setBiometricEnabled(v);
                        if (!mounted) return;
                        setState(() => _busy = false);
                        if (!ok) _toast(repo.lastError ?? '操作失败');
                      },
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.password_outlined),
                title: const Text('修改主密码'),
                onTap: _busy ? null : _changePassword,
              ),
              ListTile(
                leading: const Icon(Icons.upload_file_outlined),
                title: const Text('导出加密备份'),
                subtitle: const Text('生成本地 .bsvault 文件'),
                onTap: _busy ? null : _export,
              ),
              ListTile(
                leading: const Icon(Icons.download_outlined),
                title: const Text('导入加密备份'),
                subtitle: const Text('覆盖当前保险库'),
                onTap: _busy ? null : _import,
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.delete_forever_outlined, color: AppTheme.danger),
                title: const Text('清空保险库', style: TextStyle(color: AppTheme.danger)),
                onTap: _busy ? null : _wipe,
              ),
              const Padding(
                padding: EdgeInsets.all(20),
                child: Text(
                  'Black Secret 完全离线运行，不访问网络。忘记主密码后数据无法解密。',
                  style: TextStyle(color: Colors.black54, height: 1.4),
                ),
              ),
            ],
          ),
          if (_busy)
            const ColoredBox(
              color: Color(0x33000000),
              child: Center(child: CircularProgressIndicator()),
            ),
        ],
      ),
    );
  }
}
