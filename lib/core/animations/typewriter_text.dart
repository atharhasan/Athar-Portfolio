import 'dart:async';

import 'package:athar_portfolio/core/animations/motion_config.dart';
import 'package:athar_portfolio/core/constants/app_durations.dart';
import 'package:flutter/widgets.dart';

/// Types each phrase out, holds it, erases it, then moves to the next one.
///
/// With reduced motion the first phrase is rendered statically and no timer or
/// ticker is ever created.
class TypewriterText extends StatefulWidget {
  const TypewriterText({
    required this.phrases,
    this.style,
    this.cursorColor,
    this.charDuration = AppDurations.typewriterChar,
    this.holdDuration = AppDurations.typewriterHold,
    super.key,
  });

  final List<String> phrases;
  final TextStyle? style;
  final Color? cursorColor;
  final Duration charDuration;
  final Duration holdDuration;

  @override
  State<TypewriterText> createState() => _TypewriterTextState();
}

class _TypewriterTextState extends State<TypewriterText>
    with SingleTickerProviderStateMixin {
  late final AnimationController _cursorController;

  Timer? _timer;
  int _phraseIndex = 0;
  int _charCount = 0;
  bool _erasing = false;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _cursorController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;

    if (MotionConfig.reducedOf(context) || widget.phrases.length <= 1) {
      setState(() => _charCount = _currentPhrase.length);
      return;
    }
    _cursorController.repeat(reverse: true);
    _scheduleNext();
  }

  String get _currentPhrase =>
      widget.phrases.isEmpty ? '' : widget.phrases[_phraseIndex % widget.phrases.length];

  void _scheduleNext() {
    final Duration delay;
    if (!_erasing && _charCount == _currentPhrase.length) {
      delay = widget.holdDuration;
    } else if (_erasing && _charCount == 0) {
      delay = widget.charDuration * 4;
    } else {
      // Erasing reads better slightly faster than typing.
      delay = _erasing ? widget.charDuration ~/ 2 : widget.charDuration;
    }

    _timer = Timer(delay, _tick);
  }

  void _tick() {
    if (!mounted) return;

    setState(() {
      if (_erasing) {
        if (_charCount == 0) {
          _erasing = false;
          _phraseIndex = (_phraseIndex + 1) % widget.phrases.length;
        } else {
          _charCount--;
        }
      } else {
        if (_charCount == _currentPhrase.length) {
          _erasing = true;
        } else {
          _charCount++;
        }
      }
    });

    _scheduleNext();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _cursorController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final visible = _currentPhrase.substring(0, _charCount.clamp(0, _currentPhrase.length));
    final style = widget.style;

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        Flexible(
          child: Text(
            visible,
            style: style,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: 4),
        FadeTransition(
          opacity: _cursorController.isAnimating
              ? _cursorController
              : const AlwaysStoppedAnimation<double>(1),
          child: Container(
            width: 3,
            height: (style?.fontSize ?? 20) * 1.15,
            decoration: BoxDecoration(
              color: widget.cursorColor ?? style?.color,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
      ],
    );
  }
}
