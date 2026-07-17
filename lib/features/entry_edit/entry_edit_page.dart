import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../data/models/credential_entry.dart';
import '../../data/repositories/vault_repository.dart';
import '../../ui/theme/app_theme.dart';
import '../generator/generator_sheet.dart';

/// 条目编辑页：新建 / 修改 / 删除凭据，可调用密码生成器。
class EntryEditPage extends StatefulWidget {
  const EntryEditPage({super.key, required this.entry, this.isNew = false});

  final CredentialEntry entry;
  final bool isNew;

  @override
  State<EntryEditPage> createState() => _EntryEditPageState();
}

class _EntryEditPageState extends State<EntryEditPage> {
  late final TextEditingController _title;
  late final TextEditingController _username;
  late final TextEditingController _password;
  late final TextEditingController _url;
  late final TextEditingController _notes;
  bool _obscure = true;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _title = TextEditingController(text: widget.entry.title);
    _username = TextEditingController(text: widget.entry.username);
    _password = TextEditingController(text: widget.entry.password);
    _url = TextEditingController(text: widget.entry.url);
    _notes = TextEditingController(text: widget.entry.notes);
  }

  @override
  void dispose() {
    _title.dispose();
    _username.dispose();
    _password.dispose();
    _url.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_title.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请填写标题')),
      );
      return;
    }
    setState(() => _busy = true);
    final updated = widget.entry.copyWith(
      title: _title.text.trim(),
      username: _username.text.trim(),
      password: _password.text,
      url: _url.text.trim(),
      notes: _notes.text.trim(),
    );
    await context.read<VaultRepository>().saveEntry(updated);
    if (!mounted) return;
    Navigator.of(context).pop(true);
  }

  Future<void> _delete() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('删除条目'),
        content: const Text('确定删除这条账号记录？此操作不可撤销。'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('取消')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('删除', style: TextStyle(color: AppTheme.danger)),
          ),
        ],
      ),
    );
    if (confirm != true || !mounted) return;
    await context.read<VaultRepository>().deleteEntry(widget.entry.id);
    if (!mounted) return;
    Navigator.of(context).pop(true);
  }

  Future<void> _generate() async {
    final value = await showPasswordGenerator(context);
    if (value != null) {
      setState(() => _password.text = value);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isNew ? '新建条目' : '编辑条目'),
        actions: [
          if (!widget.isNew)
            IconButton(
              onPressed: _delete,
              icon: const Icon(Icons.delete_outline),
              tooltip: '删除',
            ),
          IconButton(
            onPressed: _busy ? null : _save,
            icon: const Icon(Icons.check),
            tooltip: '保存',
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          TextField(
            controller: _title,
            decoration: const InputDecoration(labelText: '标题 / 站点'),
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _username,
            decoration: const InputDecoration(labelText: '账号'),
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _password,
            obscureText: _obscure,
            decoration: InputDecoration(
              labelText: '密码',
              suffixIcon: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: _password.text));
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('密码已复制，请尽快粘贴')),
                      );
                    },
                    icon: const Icon(Icons.copy_outlined),
                  ),
                  IconButton(
                    onPressed: () => setState(() => _obscure = !_obscure),
                    icon: Icon(
                      _obscure
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: _generate,
              icon: const Icon(Icons.bolt_outlined),
              label: const Text('密码生成器'),
            ),
          ),
          TextField(
            controller: _url,
            decoration: const InputDecoration(labelText: '网址（可选）'),
            keyboardType: TextInputType.url,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _notes,
            decoration: const InputDecoration(labelText: '备注（可选）'),
            maxLines: 4,
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: _busy ? null : _save,
            child: const Text('保存'),
          ),
        ],
      ),
    );
  }
}
