import 'dart:async';
import 'package:flutter/material.dart';

/// Shows a [CircularProgressIndicator] overlay only after [thresholdMs]
/// milliseconds of loading. Dismisses immediately when loading ends.
///
/// Requirements: 12.3, 12.4, 12.5
class DelayedLoadingOverlay extends StatefulWidget {
  final bool isLoading;
  final Widget child;
  final int thresholdMs;

  const DelayedLoadingOverlay({
    super.key,
    required this.isLoading,
    required this.child,
    this.thresholdMs = 300,
  });

  @override
  State<DelayedLoadingOverlay> createState() => _DelayedLoadingOverlayState();
}

class _DelayedLoadingOverlayState extends State<DelayedLoadingOverlay> {
  bool _showOverlay = false;
  Timer? _timer;

  @override
  void didUpdateWidget(DelayedLoadingOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isLoading && !oldWidget.isLoading) {
      _timer = Timer(Duration(milliseconds: widget.thresholdMs), () {
        if (mounted && widget.isLoading) {
          setState(() => _showOverlay = true);
        }
      });
    } else if (!widget.isLoading) {
      _timer?.cancel();
      if (_showOverlay) setState(() => _showOverlay = false);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.child,
        if (_showOverlay)
          const Positioned.fill(
            child: ColoredBox(
              color: Color(0x80000000),
              child: Center(child: CircularProgressIndicator()),
            ),
          ),
      ],
    );
  }
}
