import 'package:flutter/material.dart';

/// An icon, or the emoji the person chose instead of one.
class GlyphIcon extends StatelessWidget {
  const GlyphIcon(this.icon, {this.emoji, this.size, this.color, super.key});

  final IconData icon;
  final String? emoji;
  final double? size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final emoji = this.emoji;
    if (emoji == null) return Icon(icon, size: size, color: color);
    final box = size ?? IconTheme.of(context).size ?? 24.0;
    return SizedBox.square(
      dimension: box,
      child: FittedBox(child: Text(emoji, textScaler: TextScaler.noScaling)),
    );
  }
}
