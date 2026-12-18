import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.g.dart';

/// "Send a new code", disabled for 60 s after each send (the API's resend limit).
class ResendCodeButton extends StatefulWidget {
  const ResendCodeButton({
    super.key,
    required this.onResend,
    this.startCoolingDown = true,
  });

  /// Returns the seconds to wait before the next send (60, or what the API says).
  final Future<int> Function() onResend;
  final bool startCoolingDown;

  @override
  State<ResendCodeButton> createState() => _ResendCodeButtonState();
}

class _ResendCodeButtonState extends State<ResendCodeButton> {
  static const _cooldown = 60;
  Timer? _timer;
  int _secondsLeft = 0;

  @override
  void initState() {
    super.initState();
    if (widget.startCoolingDown) _start(_cooldown);
  }

  void _start(int seconds) {
    _timer?.cancel();
    setState(() => _secondsLeft = seconds);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_secondsLeft <= 1) t.cancel();
      setState(() => _secondsLeft--);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final waiting = _secondsLeft > 0;
    final label = waiting
        ? 'Send a new code in 0:${_secondsLeft.toString().padLeft(2, '0')}'
        : 'Send a new code';
    return Center(
      child: TextButton(
        onPressed: waiting ? null : () async => _start(await widget.onResend()),
        child: Text(
          label,
          style: context.text.button.copyWith(
            color: waiting ? GcColors.textMuted : GcColors.link,
          ),
        ),
      ),
    );
  }
}
