import 'package:flutter/material.dart';

class Releasebutton extends StatefulWidget {
  final Widget child;
  final VoidCallback? onPress;
  final VoidCallback? onRelease;
  final Color backgroundColor;
  final Color pressedBackgroundColor;
  final Color foregroundColor;
  final Color pressedForegroundColor;

  const Releasebutton({
    super.key,
    required this.child,
    this.onPress,
    this.onRelease,
    this.backgroundColor = const Color(0xFF0B0B0B),
    this.pressedBackgroundColor = const Color(0xFFFF6F00),
    this.foregroundColor = const Color(0xFFFF6F00),
    this.pressedForegroundColor = const Color(0xFF0B0B0B),
  });

  @override
  State<Releasebutton> createState() => _ReleasebuttonState();
}

class _ReleasebuttonState extends State<Releasebutton> {
  bool _isPressed = false;

  void _handlePress() {
    setState(() => _isPressed = true);
    widget.onPress?.call();
  }

  void _handleRelease() {
    if (!_isPressed) return;
    setState(() => _isPressed = false);
    widget.onRelease?.call();
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (_) => _handlePress(),
      onPointerUp: (_) => _handleRelease(),
      onPointerCancel: (_) => _handleRelease(),
      child: ElevatedButton(
        onPressed: () {},
        style: ElevatedButton.styleFrom(
          backgroundColor: _isPressed
              ? widget.pressedBackgroundColor
              : widget.backgroundColor,
          foregroundColor: _isPressed
              ? widget.pressedForegroundColor
              : widget.foregroundColor,
          padding: EdgeInsets.zero,
        ),
        child: widget.child,
      ),
    );
  }
}