import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Viseur : un cercle fin coupé en 4 arcs, avec un petit trait qui traverse
/// le cercle à chaque coupure (haut, droite, bas, gauche).
class CrosshairPainter {
  CrosshairPainter({
    this.color = const Color(0xFF1F5FBF),
    this.opacity = 1.0,
    this.strokeWidth = 2,
    this.tickOutLength = 14, // partie du trait qui dépasse vers l'extérieur
    this.tickInLength = 5, // partie du trait qui dépasse vers l'intérieur
    this.gapAngle = 0.17, // demi-ouverture de la coupure, en radians
    this.tickCount = 4,
  });

  final Color color;

  /// Transparence globale, de 0.0 (invisible) à 1.0 (opaque).
  /// Se multiplie avec l'alpha éventuel de [color].
  final double opacity;
  final double strokeWidth;
  final double tickOutLength;
  final double tickInLength;
  final double gapAngle;
  final int tickCount;

  void paint(Canvas canvas, Offset center, double radius) {
    final paint = Paint()
      ..color = color.withValues(alpha: color.a * opacity.clamp(0.0, 1.0))
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final step = 2 * math.pi / tickCount;
    final rect = Rect.fromCircle(center: center, radius: radius);

    for (var k = 0; k < tickCount; k++) {
      final a = -math.pi / 2 + k * step; // 0 = haut, sens horaire

      // Arc entre ce trait et le suivant.
      canvas.drawArc(rect, a + gapAngle, step - 2 * gapAngle, false, paint);

      // Trait radial qui traverse le cercle.
      final dir = Offset(math.cos(a), math.sin(a));
      canvas.drawLine(
        center + dir * (radius - tickInLength),
        center + dir * (radius + tickOutLength),
        paint,
      );
    }
  }
}

/// ① Utilisable directement dans un Container / DecoratedBox :
///
/// Container(
///   decoration: CrosshairDecoration(color: Colors.red, opacity: 0.6),
///   child: ...,
/// )
class CrosshairDecoration extends Decoration {
  const CrosshairDecoration({
    this.color = const Color(0xFF1F5FBF),
    this.opacity = 1.0,
    this.strokeWidth = 2,
    this.tickOutLength = 14,
    this.tickInLength = 5,
    this.gapAngle = 0.17,
    this.pad = 20,
  });

  final Color color;
  final double opacity;
  final double strokeWidth;
  final double tickOutLength;
  final double tickInLength;
  final double gapAngle;

  /// Marge entre le bord de la boîte et le cercle (doit être >= tickOutLength).
  final double pad;

  @override
  BoxPainter createBoxPainter([VoidCallback? onChanged]) => _Painter(this);
}

class _Painter extends BoxPainter {
  _Painter(this.d);
  final CrosshairDecoration d;

  @override
  void paint(Canvas canvas, Offset offset, ImageConfiguration cfg) {
    final size = cfg.size;
    if (size == null) return;
    final center = offset + size.center(Offset.zero);
    final radius = math.min(size.width, size.height) / 2 - d.pad;
    CrosshairPainter(
      color: d.color,
      opacity: d.opacity,
      strokeWidth: d.strokeWidth,
      tickOutLength: d.tickOutLength,
      tickInLength: d.tickInLength,
      gapAngle: d.gapAngle,
    ).paint(canvas, center, radius);
  }
}

/// ② Version widget (à mettre dans un Stack, par ex.)
class CrosshairRing extends StatelessWidget {
  const CrosshairRing({
    super.key,
    this.size = 240,
    this.color = const Color(0xFF1F5FBF),
    this.opacity = 1.0,
  });
  final double size;
  final Color color;
  final double opacity;

  @override
  Widget build(BuildContext context) => SizedBox.square(
        dimension: size,
        child: DecoratedBox(
          decoration: CrosshairDecoration(color: color, opacity: opacity),
        ),
      );
}
