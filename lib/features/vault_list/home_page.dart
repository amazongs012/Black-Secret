import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../data/models/credential_entry.dart';
import '../../data/repositories/vault_repository.dart';
import '../../ui/theme/app_theme.dart';
import '../entry_edit/entry_edit_page.dart';
import '../settings/settings_page.dart';

/// 解锁后首页：条目列表、搜索、锁定与进入设置。
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String _query = '';

  List<CredentialEntry> _filtered(List<CredentialEntry> all) {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return all;
    return all
        .where((e) =>
            e.title.toLowerCase().contains(q) ||
            e.username.toLowerCase().contains(q) ||
            e.url.toLowerCase().contains(q) ||
            e.notes.toLowerCase().contains(q))
        .toList();
  }

  Future<void> _openEdit(CredentialEntry entry, {bool isNew = false}) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => EntryEditPage(entry: entry, isNew: isNew),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final repo = context.watch<VaultRepository>();
    final items = _filtered(repo.entries);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Black Secret'),
        actions: [
          IconButton(
            tooltip: '锁定',
            onPressed: () => repo.lock(),
            icon: const Icon(Icons.lock_outline),
          ),
          IconButton(
            tooltip: '设置',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const SettingsPage()),
              );
            },
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openEdit(repo.createBlank(), isNew: true),
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: TextField(
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: '搜索标题、账号、网址…',
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          Expanded(
            child: items.isEmpty
                ? Center(
                    child: Text(
                      _query.isEmpty ? '还没有条目\n点击右下角添加' : '没有匹配的条目',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppTheme.ink.withValues(alpha: 0.55),
                        height: 1.5,
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 88),
                    itemCount: items.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final e = items[index];
                      return Material(
                        color: Colors.white.withValues(alpha: 0.72),
                        borderRadius: BorderRadius.circular(12),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () => _openEdit(e),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 42,
                                  height: 42,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: AppTheme.accent.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    e.title.isNotEmpty
                                        ? e.title.characters.first.toUpperCase()
                                        : '?',
                                    style: const TextStyle(
                                      color: AppTheme.accent,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        e.title,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 16,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        e.username.isEmpty ? '无账号' : e.username,
                                        style: TextStyle(
                                          color: AppTheme.ink
                                              .withValues(alpha: 0.55),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  tooltip: '复制密码',
                                  onPressed: () {
                                    Clipboard.setData(
                                      ClipboardData(text: e.password),
                                    );
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('密码已复制，请尽快粘贴'),
                                      ),
                                    );
                                  },
                                  icon: const Icon(Icons.copy_outlined),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
