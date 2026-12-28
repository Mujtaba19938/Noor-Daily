import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:noor_daily/theme/app_theme.dart';

/// The page background: a night gradient, a faint star pattern and stars.
class NightSky extends StatelessWidget {
  const new({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [context.colors.pageTop, context.colors.page, context.colors.page],
        stops: const [0, 0.45, 1],
      ),
    ),
    child: CustomPaint(painter: _SkyPainter(context.colors), child: child),
  );
}

class _SkyPainter extends CustomPainter {
  const new(this.colors);

  final AppColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    paintGirih(
      canvas,
      Offset.zero & Size(size.width, size.height * 0.5),
      cell: 64,
      color: colors.accent,
    );
    paintStars(
      canvas,
      Size(size.width, min(size.height * 0.3, 260)),
      count: 16,
      seed: 7,
      color: colors.star,
    );
  }

  @override
  bool shouldRepaint(_SkyPainter oldDelegate) => oldDelegate.colors != colors;
}

/// A lattice of eight-pointed stars that fades out downwards.
void paintGirih(
  Canvas canvas,
  Rect area, {
  required double cell,
  required Color color,
  double opacity = 0.07,
}) {
  final paint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 0.8
    ..shader = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        color.withValues(alpha: opacity),
        color.withValues(alpha: 0),
      ],
    ).createShader(area);
  final path = Path();
  for (var y = area.top; y < area.bottom + cell; y += cell) {
    for (var x = area.left; x < area.right + cell; x += cell) {
      final centre = Offset(x, y);
      for (final turn in [0.0, pi / 4]) {
        for (var i = 0; i <= 4; i++) {
          final angle = turn + i * pi / 2;
          final point = centre + Offset(cos(angle), sin(angle)) * cell * 0.5;
          i == 0 ? path.moveTo(point.dx, point.dy) : path.lineTo(point.dx, point.dy);
        }
      }
    }
  }
  canvas
    ..save()
    ..clipRect(area)
    ..drawPath(path, paint)
    ..restore();
}

/// Four-pointed stars in fixed places.
void paintStars(
  Canvas canvas,
  Size size, {
  required int count,
  required int seed,
  required Color color,
}) {
  final random = Random(seed);
  for (var i = 0; i < count; i++) {
    final centre = Offset(random.nextDouble() * size.width, random.nextDouble() * size.height);
    final radius = 1.5 + random.nextDouble() * 4;
    final paint = Paint()..color = color.withValues(alpha: 0.15 + random.nextDouble() * 0.35);
    final path = Path()..moveTo(centre.dx, centre.dy - radius);
    for (var corner = 1; corner <= 4; corner++) {
      final angle = -pi / 2 + corner * pi / 2;
      final tip = centre + Offset(cos(angle), sin(angle)) * radius;
      path.quadraticBezierTo(centre.dx, centre.dy, tip.dx, tip.dy);
    }
    canvas.drawPath(path, paint);
  }
}

/// A crescent that opens to the upper right.
Path crescent(Offset centre, double radius) => Path.combine(
  PathOperation.difference,
  Path()..addOval(Rect.fromCircle(center: centre, radius: radius)),
  Path()..addOval(
    Rect.fromCircle(center: centre + Offset(radius * 0.38, -radius * 0.22), radius: radius * 0.82),
  ),
);
