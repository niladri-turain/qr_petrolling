import 'dart:async';

import 'package:flutter/material.dart';

/// Live countdown to [target] that ticks every second ("04:12", "1:05:09").
/// [clockOffset] corrects the device clock to the server's.
class CountdownText extends StatefulWidget {
  final DateTime target;
  final Duration clockOffset;
  final String prefix;
  final String suffix;
  final TextStyle? style;
  final TextStyle? timeStyle;
  final TextAlign textAlign;

  /// Called once when the countdown reaches zero.
  final VoidCallback? onDone;

  const CountdownText({
    super.key,
    required this.target,
    this.clockOffset = Duration.zero,
    this.prefix = '',
    this.suffix = '',
    this.style,
    this.timeStyle,
    this.textAlign = TextAlign.center,
    this.onDone,
  });

  static String format(Duration d) {
    if (d.isNegative) d = Duration.zero;
    String two(int n) => n.toString().padLeft(2, '0');
    final h = d.inHours;
    final m = d.inMinutes % 60;
    final s = d.inSeconds % 60;
    return h > 0 ? '$h:${two(m)}:${two(s)}' : '${two(m)}:${two(s)}';
  }

  @override
  State<CountdownText> createState() => _CountdownTextState();
}

class _CountdownTextState extends State<CountdownText> {
  Timer? _timer;
  bool _fired = false;

  Duration get _left => widget.target.difference(DateTime.now().add(widget.clockOffset));

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  @override
  void didUpdateWidget(covariant CountdownText old) {
    super.didUpdateWidget(old);
    if (old.target != widget.target) _fired = false;
  }

  void _tick() {
    if (!mounted) return;
    setState(() {});
    if (!_fired && _left <= Duration.zero) {
      _fired = true;
      widget.onDone?.call();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        text: widget.prefix,
        children: [
          TextSpan(text: CountdownText.format(_left), style: widget.timeStyle),
          if (widget.suffix.isNotEmpty) TextSpan(text: widget.suffix),
        ],
      ),
      style: widget.style,
      textAlign: widget.textAlign,
    );
  }
}
