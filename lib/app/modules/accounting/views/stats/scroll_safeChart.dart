import 'package:flutter/material.dart';

class ScrollSafeChart extends StatefulWidget {
  final Widget child;
  const ScrollSafeChart({Key? key, required this.child}) : super(key: key);

  @override
  State<ScrollSafeChart> createState() => _ScrollSafeChartState();
}

class _ScrollSafeChartState extends State<ScrollSafeChart> {
  bool _isScrolling = false;
  Offset? _startPosition;

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (event) {
        _startPosition = event.position;
        _isScrolling = false;
      },
      onPointerMove: (event) {
        if (_startPosition != null) {
          final delta = (event.position - _startPosition!).distance;
          if (delta > 10) {
            // 👆 User is clearly scrolling, not tapping
            _isScrolling = true;
          }
        }
      },
      onPointerUp: (_) {
        _startPosition = null;
        // reset on lift
        Future.microtask(() => _isScrolling = false);
      },
      child: AbsorbPointer(
        absorbing: _isScrolling,
        child: widget.child,
      ),
    );
  }
}
