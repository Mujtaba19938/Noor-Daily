import 'dart:async';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noor_daily/state.dart';

/// Changes between the dark and the light mode with a circular reveal. It is
/// around [button], or else around the place that was touched.
Future<void> changeMode(
  BuildContext context,
  WidgetRef ref, {
  required bool dark,
  BuildContext? button,
}) async {
  if (ref.read(settingsProvider).dark == dark) return;
  final settings = ref.read(settingsProvider.notifier);
  await ThemeReveal.of(context).run(
    () => unawaited(settings.change((s) => s.copyWith(dark: dark))),
    grow: dark,
    button: button?.findRenderObject() as RenderBox?,
  );
}

/// Lies around all pages. While the colours change it keeps a picture of the
/// old ones on top, cut by a circle around the place that was touched.
class ThemeReveal extends StatefulWidget {
  const new({required this.child, super.key});

  static const circle = ValueKey('circular reveal');

  static ThemeRevealState of(BuildContext context) =>
      context.findAncestorStateOfType<ThemeRevealState>()!;

  final Widget child;

  @override
  State<ThemeReveal> createState() => ThemeRevealState();
}

class ThemeRevealState extends State<ThemeReveal> with SingleTickerProviderStateMixin {
  final _pages = GlobalKey();
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 550),
  );
  late final _progress = CurvedAnimation(parent: _controller, curve: Curves.easeInOutCubic);
  Offset? _touched;
  ui.Image? _before;
  bool _grow = true;
  bool _busy = false;

  /// Calls [change] and reveals what it does: in a growing circle, or, unless
  /// [grow], with the old look shrinking into the place that was touched.
  Future<void> run(VoidCallback change, {required bool grow, RenderBox? button}) async {
    if (_busy) return;
    if (MediaQuery.disableAnimationsOf(context)) return change();
    _busy = true;
    try {
      // Only a finished frame can be copied.
      WidgetsBinding.instance.scheduleFrame();
      await WidgetsBinding.instance.endOfFrame;
      if (!mounted) return change();
      final pages = _pages.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final before = pages.toImageSync(pixelRatio: MediaQuery.devicePixelRatioOf(context));
      if (button != null && button.attached) {
        _touched = button.localToGlobal(button.size.center(Offset.zero), ancestor: pages);
      }
      _controller.value = 0;
      setState(() {
        _before = before;
        _grow = grow;
      });
      change();
      await _controller.forward().orCancel;
    } on TickerCanceled {
      // The app was closed meanwhile.
    } finally {
      _busy = false;
      final before = _before;
      _before = null;
      if (mounted) setState(() {});
      before?.dispose();
    }
  }

  @override
  void dispose() {
    _progress.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final before = _before;
    return Listener(
      onPointerDown: (event) => _touched = event.localPosition,
      child: Stack(
        fit: StackFit.expand,
        children: [
          RepaintBoundary(key: _pages, child: widget.child),
          if (before != null)
            AbsorbPointer(
              key: ThemeReveal.circle,
              child: CustomPaint(painter: _RevealPainter(before, _touched, _progress, grow: _grow)),
            ),
        ],
      ),
    );
  }
}

class _RevealPainter extends CustomPainter {
  new(this.before, this.touched, this.progress, {required this.grow}) : super(repaint: progress);

  final ui.Image before;
  final Offset? touched;
  final Animation<double> progress;
  final bool grow;

  @override
  void paint(Canvas canvas, Size size) {
    final area = Offset.zero & size;
    final centre = touched ?? area.center;
    final farthest = [
      area.topLeft,
      area.topRight,
      area.bottomLeft,
      area.bottomRight,
    ].map((corner) => (corner - centre).distance).reduce(max);
    final radius = farthest * (grow ? progress.value : 1 - progress.value);
    final path = Path()..addOval(Rect.fromCircle(center: centre, radius: radius));
    if (grow) {
      // Everything but the circle.
      path
        ..addRect(area)
        ..fillType = PathFillType.evenOdd;
    }
    canvas
      ..save()
      ..clipPath(path)
      ..drawImageRect(
        before,
        Offset.zero & Size(before.width.toDouble(), before.height.toDouble()),
        area,
        Paint(),
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_RevealPainter oldDelegate) =>
      oldDelegate.before != before || oldDelegate.grow != grow;
}
