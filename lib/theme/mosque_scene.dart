import 'package:material_ui/material_ui.dart';
import 'package:noor_daily/theme/app_theme.dart';
import 'package:noor_daily/theme/night_sky.dart';

enum MosqueView {
  /// A crescent rising behind a dome, under an arch.
  crescent,

  /// A town at night through an arched window.
  window,

  /// A large dome inside an arch.
  dome,
}

/// The drawn scenes of the welcome and completion pages.
class MosqueScene extends StatelessWidget {
  const new(this.view, {super.key});

  final MosqueView view;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(painter: _MosquePainter(view, context.colors), size: Size.infinite),
  );
}

class _MosquePainter extends CustomPainter {
  const new(this.view, this.colors);

  final MosqueView view;
  final AppColors colors;

  Color get _silhouette => colors.scene.ground;
  Color get _archDark => colors.scene.arch[0];
  Color get _archLight => colors.scene.arch[1];

  @override
  void paint(Canvas canvas, Size size) {
    final area = Offset.zero & size;
    canvas
      ..save()
      ..clipRect(area)
      ..drawRect(
        area,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [...colors.scene.sky, _silhouette],
            stops: const [0, 0.6, 1],
          ).createShader(area),
      );
    paintGirih(canvas, area, cell: 56, opacity: 0.09, color: colors.accent);
    paintStars(
      canvas,
      Size(size.width, size.height * 0.75),
      count: 34,
      seed: 3,
      color: colors.star,
    );
    switch (view) {
      case MosqueView.crescent:
        _paintCrescent(canvas, size);
      case MosqueView.window:
        _paintWindow(canvas, size);
      case MosqueView.dome:
        _paintDome(canvas, size);
    }
    // Lets the page's text begin on an even colour.
    canvas
      ..drawRect(
        Rect.fromLTRB(0, size.height * 0.82, size.width, size.height),
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [_silhouette.withValues(alpha: 0), _silhouette],
          ).createShader(Rect.fromLTRB(0, size.height * 0.82, size.width, size.height)),
      )
      ..restore();
  }

  void _paintCrescent(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final moon = Offset(w / 2, h * 0.46);
    _paintGlow(canvas, moon, w * 0.36);
    _paintArchBand(canvas, size, peak: h * 0.13, shoulder: h * 0.4);

    final base = h * 1.02;
    final dark = Paint()..color = _silhouette;
    for (final side in [0.02, 0.98]) {
      canvas.drawPath(_dome(Offset(w * side, base - h * 0.16), w * 0.26, h * 0.16), dark);
    }
    final dome = Rect.fromLTRB(w * 0.16, h * 0.64, w * 0.84, base);
    canvas.drawPath(_dome(Offset(w / 2, dome.top), dome.width, dome.height * 0.72), dark);
    _paintFinial(canvas, Offset(w / 2, dome.top + 6), h * 0.075, dark);
    canvas.drawPath(crescent(moon, w * 0.075), dark);
  }

  void _paintWindow(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final outer = Rect.fromLTRB(w * 0.13, h * 0.1, w * 0.87, h * 0.94);
    canvas
      ..drawPath(_windowPath(outer), Paint()..color = _archDark)
      ..drawPath(_windowPath(outer.deflate(5)), Paint()..color = _archLight)
      ..drawPath(_windowPath(outer.deflate(9)), Paint()..color = const Color(0xFF1D5F80));
    final glass = outer.deflate(17);
    canvas
      ..save()
      ..clipPath(_windowPath(glass))
      ..drawRect(
        glass,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF00121D), Color(0xFF05303F), Color(0xFF1C6A7D)],
            stops: [0, 0.5, 1],
          ).createShader(glass),
      )
      ..translate(glass.left, glass.top);
    paintStars(
      canvas,
      Size(glass.width, glass.height * 0.6),
      count: 26,
      seed: 11,
      color: AppColors.dark.star,
    );
    canvas.translate(-glass.left, -glass.top);

    final moon = Offset(w / 2, h * 0.34);
    _paintGlow(canvas, moon, w * 0.16);
    canvas.drawPath(crescent(moon, w * 0.055), Paint()..color = const Color(0xFF8FE3F5));

    final dark = Paint()..color = const Color(0xFF001722);
    final ground = h * 0.8;
    canvas.drawRect(Rect.fromLTRB(0, ground, w, h), dark);
    for (final (x, width, height) in [
      (0.5, 0.26, 0.13),
      (0.33, 0.17, 0.08),
      (0.67, 0.17, 0.08),
      (0.2, 0.12, 0.06),
      (0.8, 0.12, 0.06),
    ]) {
      canvas
        ..drawPath(_dome(Offset(w * x, ground - h * height), w * width, h * height), dark)
        ..drawPath(crescent(Offset(w * x, ground - h * (height + 0.028)), w * width * 0.055), dark)
        ..drawRect(
          Rect.fromCenter(
            center: Offset(w * x, ground - h * (height + 0.007)),
            width: 1.6,
            height: h * 0.022,
          ),
          dark,
        );
    }
    for (final x in [0.255, 0.415, 0.585, 0.745]) {
      _paintMinaret(canvas, Offset(w * x, ground), h * 0.2, dark);
    }
    canvas.restore();
  }

  void _paintDome(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final inside = _archPath(size, peak: h * 0.16, shoulder: h * 0.42)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
      inside,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: colors.scene.inside,
        ).createShader(Offset.zero & size),
    );
    _paintArchBand(canvas, size, peak: h * 0.13, shoulder: h * 0.4);

    final dark = Paint()..color = _silhouette;
    final drum = h * 0.8;
    canvas.drawPath(_bulb(Offset(w / 2, h * 0.47), w * 0.62, drum - h * 0.47), dark);
    _paintFinial(canvas, Offset(w / 2, h * 0.485), h * 0.2, dark);
    for (final side in [0.0, 1.0]) {
      canvas.drawPath(_bulb(Offset(w * side, h * 0.68), w * 0.26, h * 0.14), dark);
    }
    canvas
      ..drawRRect(
        RRect.fromLTRBR(w * 0.17, drum - 3, w * 0.83, drum + 9, const Radius.circular(4)),
        dark,
      )
      ..drawRect(Rect.fromLTRB(0, drum + 40, w, h), dark);
    for (var i = 0; i <= 6; i++) {
      final x = w * (0.2 + 0.1 * i);
      canvas.drawRect(Rect.fromCenter(center: Offset(x, drum + 26), width: 9, height: 36), dark);
    }
  }

  void _paintGlow(Canvas canvas, Offset centre, double radius) {
    final circle = Rect.fromCircle(center: centre, radius: radius);
    canvas.drawCircle(
      centre,
      radius,
      Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFFBFE6F2).withValues(alpha: 0.75),
            const Color(0xFF6FB5CF).withValues(alpha: 0.3),
            const Color(0xFF6FB5CF).withValues(alpha: 0),
          ],
          stops: const [0, 0.4, 1],
        ).createShader(circle),
    );
  }

  /// The lower edge of a pointed arch, from the left wall to the right.
  Path _archPath(Size size, {required double peak, required double shoulder}) {
    final w = size.width;
    final rise = shoulder - peak;
    return Path()
      ..moveTo(0, shoulder)
      ..cubicTo(w * 0.1, shoulder - rise * 0.62, w * 0.36, peak + rise * 0.42, w / 2, peak)
      ..cubicTo(w * 0.64, peak + rise * 0.42, w * 0.9, shoulder - rise * 0.62, w, shoulder);
  }

  void _paintArchBand(Canvas canvas, Size size, {required double peak, required double shoulder}) {
    final path = _archPath(size, peak: peak, shoulder: shoulder);
    for (final (width, colour, down) in [
      (26.0, _archDark, 8.0),
      (15.0, _archLight, 3.0),
      (4.0, colors.scene.arch[2], -3.0),
    ]) {
      canvas.drawPath(
        path.shift(Offset(0, down)),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = width
          ..strokeJoin = StrokeJoin.miter
          ..color = colour,
      );
    }
  }

  /// A dome whose tip is at [tip], standing on its full width.
  Path _dome(Offset tip, double width, double height) {
    final half = width / 2;
    final base = tip.dy + height;
    return Path()
      ..moveTo(tip.dx, tip.dy)
      ..cubicTo(
        tip.dx + half * 0.25,
        tip.dy + height * 0.3,
        tip.dx + half * 0.98,
        tip.dy + height * 0.3,
        tip.dx + half,
        base,
      )
      ..lineTo(tip.dx + half, base + 400)
      ..lineTo(tip.dx - half, base + 400)
      ..lineTo(tip.dx - half, base)
      ..cubicTo(
        tip.dx - half * 0.98,
        tip.dy + height * 0.3,
        tip.dx - half * 0.25,
        tip.dy + height * 0.3,
        tip.dx,
        tip.dy,
      )
      ..close();
  }

  /// A dome that is wider than its foot.
  Path _bulb(Offset tip, double width, double height) {
    final half = width / 2;
    final base = tip.dy + height;
    Path side(double sign) => Path()
      ..moveTo(tip.dx, tip.dy)
      ..cubicTo(
        tip.dx + sign * half * 0.22,
        tip.dy + height * 0.24,
        tip.dx + sign * half * 1.02,
        tip.dy + height * 0.26,
        tip.dx + sign * half,
        tip.dy + height * 0.62,
      )
      ..quadraticBezierTo(
        tip.dx + sign * half * 0.98,
        tip.dy + height * 0.88,
        tip.dx + sign * half * 0.84,
        base,
      )
      ..lineTo(tip.dx, base)
      ..close();
    return Path()
      ..addPath(side(1), Offset.zero)
      ..addPath(side(-1), Offset.zero);
  }

  void _paintFinial(Canvas canvas, Offset foot, double height, Paint paint) {
    final top = foot.dy - height;
    canvas.drawPath(
      Path()
        ..moveTo(foot.dx, top)
        ..lineTo(foot.dx + height * 0.05, foot.dy)
        ..lineTo(foot.dx - height * 0.05, foot.dy)
        ..close(),
      paint,
    );
    for (final (at, radius) in [(0.4, 0.065), (0.55, 0.085), (0.75, 0.06)]) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(foot.dx, top + height * at),
          width: height * radius * 2.6,
          height: height * radius * 1.8,
        ),
        paint,
      );
    }
  }

  void _paintMinaret(Canvas canvas, Offset foot, double height, Paint paint) {
    Rect block(double from, double to, double width) => Rect.fromLTRB(
      foot.dx - width / 2,
      foot.dy - height * to,
      foot.dx + width / 2,
      foot.dy - height * from,
    );
    canvas
      ..drawRect(block(0, 0.86, 5), paint)
      ..drawRect(block(0.45, 0.49, 10), paint)
      ..drawRect(block(0.74, 0.78, 10), paint)
      ..drawPath(
        Path()
          ..moveTo(foot.dx, foot.dy - height)
          ..lineTo(foot.dx + 3.5, foot.dy - height * 0.85)
          ..lineTo(foot.dx - 3.5, foot.dy - height * 0.85)
          ..close(),
        paint,
      );
  }

  Path _windowPath(Rect r) {
    final tip = r.height * 0.065;
    final top = r.top + tip;
    final bottom = r.bottom - tip;
    final corner = r.width * 0.3;
    final x = r.center.dx;
    final notch = r.width * 0.17;
    return Path()
      ..moveTo(x, r.top)
      ..quadraticBezierTo(x + notch * 0.35, top - 2, x + notch, top)
      ..lineTo(r.right - corner, top)
      ..quadraticBezierTo(r.right, top, r.right, top + corner)
      ..lineTo(r.right, bottom - corner)
      ..quadraticBezierTo(r.right, bottom, r.right - corner, bottom)
      ..lineTo(x + notch, bottom)
      ..quadraticBezierTo(x + notch * 0.35, bottom + 2, x, r.bottom)
      ..quadraticBezierTo(x - notch * 0.35, bottom + 2, x - notch, bottom)
      ..lineTo(r.left + corner, bottom)
      ..quadraticBezierTo(r.left, bottom, r.left, bottom - corner)
      ..lineTo(r.left, top + corner)
      ..quadraticBezierTo(r.left, top, r.left + corner, top)
      ..lineTo(x - notch, top)
      ..quadraticBezierTo(x - notch * 0.35, top - 2, x, r.top)
      ..close();
  }

  @override
  bool shouldRepaint(_MosquePainter oldDelegate) =>
      oldDelegate.view != view || oldDelegate.colors != colors;
}
