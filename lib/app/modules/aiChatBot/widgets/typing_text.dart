import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../utils/common_widgets.dart';

class TypewriterText extends StatefulWidget {
  final String rawText;
  final TextStyle? defaultStyle;
  final Duration speed;
  final VoidCallback? onStart; // <-- Callback for animation completion
  final VoidCallback? onCompleted; // <-- Callback for animation completion
  final TypewriterTextController? controller;

  const TypewriterText({
    super.key,
    required this.rawText,
    this.defaultStyle,
    this.speed = const Duration(milliseconds: 100),
    this.onStart,
    this.onCompleted, // <-- Constructor parameter
    this.controller,
  });

  @override
  State<TypewriterText> createState() => _TypewriterTextState();
}

class _TypewriterTextState extends State<TypewriterText> {
  late final List<_StyledChar> _styledChars;
  int _charIndex = 0;
  Timer? _timer;
  bool _hasCompleted = false; // To avoid multiple calls

  @override
  void initState() {
    super.initState();
    _styledChars = _explodeSpans(
      commonWidgets.parseText(
        widget.rawText,
        GoogleFonts.poppins(
          fontWeight: FontWeight.w400,
          fontSize: 12.0.sp,
          color: Colors.white,
        ),
      ),
    );
    widget.controller?._bind(_cancelTyping); // Bind cancel callback
    widget.onStart!();
    _startTyping();
  }

  void _startTyping() {
    _timer = Timer.periodic(widget.speed, (timer) {
      if (_charIndex >= _styledChars.length) {
        timer.cancel();
        if (!_hasCompleted) {
          _hasCompleted = true;
          widget.onCompleted?.call(); // <-- Call the callback here
        }
      } else {
        setState(() => _charIndex++);
      }
    });
  }

  void _cancelTyping() {
    if (_timer?.isActive ?? false) {
      _timer?.cancel();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final visibleChars = _styledChars.take(_charIndex);
    final List<TextSpan> spans = [];
    String buffer = '';
    TextStyle? currentStyle;

    for (final char in visibleChars) {
      if (char.style != currentStyle) {
        if (buffer.isNotEmpty) {
          spans.add(TextSpan(text: buffer, style: currentStyle));
        }
        buffer = char.char;
        currentStyle = char.style;
      } else {
        buffer += char.char;
      }
    }

    if (buffer.isNotEmpty) {
      spans.add(TextSpan(text: buffer, style: currentStyle));
    }

    return RichText(
      text: TextSpan(children: spans, style: widget.defaultStyle),
    );
  }
}

class _StyledChar {
  final String char;
  final TextStyle style;

  const _StyledChar(this.char, this.style);
}

List<_StyledChar> _explodeSpans(List<TextSpan> spans) {
  return spans.expand((span) {
    final style = span.style ?? const TextStyle();
    return (span.text ?? '').split('').map((char) => _StyledChar(char, style));
  }).toList();
}

class TypewriterTextController {
  void Function()? _cancelCallback;

  void _bind(void Function() cancel) {
    _cancelCallback = cancel;
  }

  void cancel() {
    _cancelCallback?.call();
  }
}
