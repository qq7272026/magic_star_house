import 'dart:math';
import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

/// 家长安全门禁弹窗（随机乘法口算或自定义 4 位 PIN 验证）
class ParentGateDialog extends StatefulWidget {
  const ParentGateDialog({
    super.key,
    required this.expectedPin,
  });

  final String expectedPin;

  static Future<bool> show(
    BuildContext context, {
    required String expectedPin,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => ParentGateDialog(expectedPin: expectedPin),
    );
    return result ?? false;
  }

  @override
  State<ParentGateDialog> createState() => _ParentGateDialogState();
}

class _ParentGateDialogState extends State<ParentGateDialog> {
  final _controller = TextEditingController();
  late final int _a;
  late final int _b;
  bool _usePinMode = false;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    final rng = Random();
    _a = rng.nextInt(7) + 3; // 3..9
    _b = rng.nextInt(7) + 3; // 3..9
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _verify() {
    final input = _controller.text.trim();
    final passed =
        _usePinMode ? input == widget.expectedPin : input == '${_a * _b}';
    if (passed) {
      Navigator.of(context).pop(true);
    } else {
      setState(() {
        _errorText = _usePinMode ? 'PIN 码不对，请重试' : '答案不对哦，再算一下吧';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: const Row(
        children: [
          Icon(Icons.lock_outline_rounded, color: AppTheme.skyePinkDark),
          SizedBox(width: 8),
          Text('家长验证', style: TextStyle(fontWeight: FontWeight.w800)),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            _usePinMode
                ? '请输入 4 位家长 PIN 码（默认 1234）：'
                : '请计算下面乘法题进入家长中心：\n$_a × $_b = ?',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _controller,
            keyboardType: TextInputType.number,
            obscureText: _usePinMode,
            autofocus: true,
            decoration: InputDecoration(
              hintText: _usePinMode ? '输入 4 位 PIN' : '输入乘积结果',
              errorText: _errorText,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            onSubmitted: (_) => _verify(),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () {
                setState(() {
                  _usePinMode = !_usePinMode;
                  _controller.clear();
                  _errorText = null;
                });
              },
              child: Text(_usePinMode ? '改用乘法题验证' : '改用 PIN 码验证'),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('取消'),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.skyePink,
            foregroundColor: Colors.white,
          ),
          onPressed: _verify,
          child: const Text('进入'),
        ),
      ],
    );
  }
}
