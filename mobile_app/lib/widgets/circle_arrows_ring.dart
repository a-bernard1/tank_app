import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Dessine : un cercle fin entrecoupé de petits triangles + 2 icônes "refresh"
/// (à 3h et 9h). Les 8 emplacements sont espacés de 45°, en partant du haut.
class CircleArrowsPainter {
  CircleArrowsPainter({
    this.color = const Color(0xFF1F5FBF),
    this.opacity = 1.0,
    this.strokeWidth = 2,
    this.triangleSize = 8,
    this.iconRadius = 9,
    this.bigTriangleScale = 1.6, // haut et bas sont plus gros
    this.triangleSlots = const [0, 1, 3, 4, 5, 7],
    this.iconSlots = const [2, 6],
  });

  final Color color;

  /// Transparence globale, de 0.0 (invisible) à 1.0 (opaque).
  /// Se multiplie avec l'alpha éventuel de [color].
  final double opacity;
  final double strokeWidth;
  final double triangleSize;
  final double iconRadius;
  final double bigTriangleScale;

  /// Emplacements 0..7 (0 = haut, sens horaire).
  final List<int> triangleSlots;
  final List<int> iconSlots;

  static const int _slots = 8;
  static double _angle(int slot) => -math.pi / 2 + slot * 2 * math.pi / _slots;

  void paint(Canvas canvas, Offset center, double radius) {
    final effectiveColor =
    color.withValues(alpha: color.a * opacity.clamp(0.0, 1.0));
    final stroke = Paint()
      ..color = effectiveColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    final fill = Paint()
      ..color = effectiveColor
      ..style = PaintingStyle.fill;

    // Demi-largeur (en radians) de l'espace réservé à chaque emplacement.
    double gapFor(int slot) {
      final isIcon = iconSlots.contains(slot);
      final size = isIcon
          ? iconRadius * 1.3
          : triangleSize * (slot % 4 == 0 ? bigTriangleScale : 1) * 0.9;
      return math.asin((size / radius).clamp(0.0, 1.0)) + 0.04;
    }

    // 1) Arcs du cercle, entre chaque emplacement.
    final rect = Rect.fromCircle(center: center, radius: radius);
    for (var k = 0; k < _slots; k++) {
      final start = _angle(k) + gapFor(k);
      final end = _angle(k + 1) - gapFor(k + 1);
      if (end > start) canvas.drawArc(rect, start, end - start, false, stroke);
    }

    // 2) Triangles (pointe vers l'extérieur).
    for (final k in triangleSlots) {
      final a = _angle(k);
      final dir = Offset(math.cos(a), math.sin(a));
      final tan = Offset(-dir.dy, dir.dx);
      final s = triangleSize * (k % 4 == 0 ? bigTriangleScale : 1);
      final p = center + dir * radius;
      final path = Path()
        ..moveTo(p.dx + dir.dx * s, p.dy + dir.dy * s)
        ..lineTo(p.dx - dir.dx * s * .6 + tan.dx * s * .8,
            p.dy - dir.dy * s * .6 + tan.dy * s * .8)
        ..lineTo(p.dx - dir.dx * s * .6 - tan.dx * s * .8,
            p.dy - dir.dy * s * .6 - tan.dy * s * .8)
        ..close();
      canvas.drawPath(path, fill);
    }

    // 3) Icônes refresh (arc ouvert + pointe de flèche).
    for (final k in iconSlots) {
      final c = center + Offset(math.cos(_angle(k)), math.sin(_angle(k))) * radius;
      final sign = k < _slots / 2 ? 1.0 : -1.0; // miroir entre droite et gauche
      _paintRefresh(canvas, c, sign, stroke, fill);
    }
  }

  void _paintRefresh(Canvas canvas, Offset c, double sign, Paint stroke, Paint fill) {
    final r = iconRadius;
    final start = -math.pi / 2 + sign * 0.5;
    final sweep = sign * math.pi * 1.5;
    final end = start + sweep;
    canvas.drawArc(Rect.fromCircle(center: c, radius: r), start, sweep, false,
        stroke..strokeWidth = strokeWidth * 1.4);

    final p = c + Offset(math.cos(end), math.sin(end)) * r;
    final t = Offset(-math.sin(end), math.cos(end)) * sign; // tangente
    final n = Offset(math.cos(end), math.sin(end)); // normale
    final s = iconRadius * .7;
    final path = Path()
      ..moveTo(p.dx + t.dx * s, p.dy + t.dy * s)
      ..lineTo(p.dx + n.dx * s * .7, p.dy + n.dy * s * .7)
      ..lineTo(p.dx - n.dx * s * .7, p.dy - n.dy * s * .7)
      ..close();
    canvas.drawPath(path, fill);
    stroke.strokeWidth = strokeWidth;
  }
}

/// ① Utilisable directement dans un Container / DecoratedBox :
///
/// Container(
///   decoration: CircleArrowsDecoration(),
///   child: ...,
/// )
class CircleArrowsDecoration extends Decoration {
  const CircleArrowsDecoration({
    this.color = const Color(0xFF1F5FBF),
    this.opacity = 1.0,
    this.strokeWidth = 2,
    this.triangleSize = 8,
    this.iconRadius = 9,
    this.pad = 16,
  });

  final Color color;
  final double opacity;
  final double strokeWidth;
  final double triangleSize;
  final double iconRadius;
  final double pad;

  @override
  BoxPainter createBoxPainter([VoidCallback? onChanged]) => _Painter(this);
}

class _Painter extends BoxPainter {
  _Painter(this.d);
  final CircleArrowsDecoration d;

  @override
  void paint(Canvas canvas, Offset offset, ImageConfiguration cfg) {
    final size = cfg.size;
    if (size == null) return;
    final center = offset + size.center(Offset.zero);
    final radius = math.min(size.width, size.height) / 2 - d.pad;
    CircleArrowsPainter(
      color: d.color,
      opacity: d.opacity,
      strokeWidth: d.strokeWidth,
      triangleSize: d.triangleSize,
      iconRadius: d.iconRadius,
    ).paint(canvas, center, radius);
  }
}

/// ② Version widget (à mettre dans un Stack, par ex.)
class CircleArrowsRing extends StatelessWidget {
  const CircleArrowsRing({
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
      decoration: CircleArrowsDecoration(color: color, opacity: opacity, pad: 20),
    ),
  );
}