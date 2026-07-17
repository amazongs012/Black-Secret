import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/crypto/password_generator.dart';
import '../../ui/theme/app_theme.dart';

/// 弹出密码生成底部面板；确认后返回生成的密码，取消则返回 null。
Future<String?> showPasswordGenerator(BuildContext context) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppTheme.paper,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
    ),
    builder: (_) => const _GeneratorBody(),
  );
}

class _GeneratorBody extends StatefulWidget {
  const _GeneratorBody();

  @override
  State<_GeneratorBody> createState() => _GeneratorBodyState();
}

class _GeneratorBodyState extends State<_GeneratorBody> {
  PasswordGeneratorOptions _options = const PasswordGeneratorOptions();
  late String _password;

  @override
  void initState() {
    super.initState();
    _password = PasswordGenerator.generate(_options);
  }

  void _regen() {
    setState(() => _password = PasswordGenerator.generate(_options));
  }

  void _toggleCharset({
    bool? uppercase,
    bool? lowercase,
    bool? digits,
    bool? symbols,
  }) {
    final next = _options.copyWith(
      uppercase: uppercase,
      lowercase: lowercase,
      digits: digits,
      symbols: symbols,
    );
    final enabled = [
      next.uppercase,
      next.lowercase,
      next.digits,
      next.symbols,
    ].where((e) => e).length;
    if (enabled == 0) return;
    setState(() {
      _options = next;
      _password = PasswordGenerator.generate(_options);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        16,
        20,
        20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppTheme.line,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            '密码生成器',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.8),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.line),
            ),
            child: SelectableText(
              _password,
              style: const TextStyle(
                fontFamily: 'Consolas',
                fontSize: 18,
                letterSpacing: 0.6,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              TextButton.icon(
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: _password));
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('已复制到剪贴板')),
                  );
                },
                icon: const Icon(Icons.copy_outlined),
                label: const Text('复制'),
              ),
              TextButton.icon(
                onPressed: _regen,
                icon: const Icon(Icons.refresh),
                label: const Text('重新生成'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text('长度 ${_options.length}'),
          Slider(
            value: _options.length.toDouble(),
            min: 8,
            max: 64,
            divisions: 56,
            label: '${_options.length}',
            onChanged: (v) {
              setState(() {
                _options = _options.copyWith(length: v.round());
                _password = PasswordGenerator.generate(_options);
              });
            },
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('大写字母'),
            value: _options.uppercase,
            onChanged: (v) => _toggleCharset(uppercase: v),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('小写字母'),
            value: _options.lowercase,
            onChanged: (v) => _toggleCharset(lowercase: v),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('数字'),
            value: _options.digits,
            onChanged: (v) => _toggleCharset(digits: v),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('符号'),
            value: _options.symbols,
            onChanged: (v) => _toggleCharset(symbols: v),
          ),
          const SizedBox(height: 8),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(_password),
            child: const Text('使用此密码'),
          ),
        ],
      ),
    );
  }
}
