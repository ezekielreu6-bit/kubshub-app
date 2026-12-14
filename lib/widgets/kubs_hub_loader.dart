import 'package:flutter/material.dart';

/// KubsHub "Assemble" loading animation. No packages required.
///
/// Usage: const KubsHubLoader()  or  const KubsHubLoader(size: 120, showWordmark: false)
class KubsHubLoader extends StatefulWidget {
  const KubsHubLoader({super.key, this.size = 220, this.showWordmark = true});

  final double size;
  final bool showWordmark;

  @override
  State<KubsHubLoader> createState() => _KubsHubLoaderState();
}

class _KubsHubLoaderState extends State<KubsHubLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2200),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.of(context).disableAnimations) {
      _controller
        ..stop()
        ..value = 0.75;
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fontSize = widget.size * 0.21;

    return Semantics(
      label: 'KubsHub loading',
      child: ExcludeSemantics(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RepaintBoundary(
              child: CustomPaint(
                size: Size.square(widget.size),
                painter: _AssemblePainter(_controller),
              ),
            ),
            if (widget.showWordmark) ...[
              const SizedBox(height: 12),
              Text.rich(
                const TextSpan(
                  text: 'kubs',
                  children: [
                    TextSpan(
                      text: 'hub',
                      style: TextStyle(color: Color(0xFF8B4DFF)),
                    ),
                  ],
                ),
                style: TextStyle(
                  color: Colors.white,
                  fontSize: fontSize,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -fontSize * 0.035,
                  decoration: TextDecoration.none,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _AssemblePainter extends CustomPainter {
  _AssemblePainter(this.animation) : super(repaint: animation);

  final Animation<double> animation;

  static final Path _stem = Path()
    ..moveTo(362, 302)
    ..lineTo(452, 262)
    ..lineTo(452, 578)
    ..lineTo(362, 544)
    ..close();

  static final Path _upperArm = Path()
    ..moveTo(470, 376)
    ..lineTo(550, 298)
    ..lineTo(662, 298)
    ..lineTo(553, 420)
    ..lineTo(470, 420)
    ..close();

  static final Path _lowerArm = Path()
    ..moveTo(470, 430)
    ..lineTo(553, 430)
    ..lineTo(662, 554)
    ..lineTo(550, 554)
    ..lineTo(470, 478)
    ..close();

  static final Path _play = Path()
    ..moveTo(426, 376)
    ..lineTo(518, 430)
    ..lineTo(426, 486)
    ..close();

  static const _purple = LinearGradient(
    colors: [Color(0xFFB794F6), Color(0xFF6A22F5)],
  );

  double _keys(List<(double, double)> frames) {
    final t = animation.value;
    for (var i = 1; i < frames.length; i++) {
      final (end, to) = frames[i];
      final (start, from) = frames[i - 1];
      if (end > start && t <= end) {
        final progress = Curves.ease.transform((t - start) / (end - start));
        return from + (to - from) * progress;
      }
    }
    return frames.last.$2;
  }

  double _fade(double start, double end) =>
      _keys([(0, 0), (start, 0), (end, 1), (0.85, 1), (1, 0)]);

  double _away(double start, double end) =>
      _keys([(0, 1), (start, 1), (end, 0), (1, 0)]);

  void _drawShape(Canvas canvas, Path path, Shader shader, double width) {
    final paint = Paint()..shader = shader;
    canvas.drawPath(path, paint);
    canvas.drawPath(
      path,
      paint
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..strokeJoin = StrokeJoin.round,
    );
  }

  void _faded(Canvas canvas, double opacity, VoidCallback draw) {
    if (opacity <= 0) return;
    canvas.saveLayer(
      null,
      Paint()..color = Color.fromRGBO(0, 0, 0, opacity.clamp(0.0, 1.0)),
    );
    draw();
    canvas.restore();
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 420);
    canvas.translate(-300, -210);

    final purple = _purple.createShader(
      const Rect.fromLTRB(360, 260, 640, 580),
    );

    void piece(Path path, Offset from, double start, double end) {
      _faded(canvas, _fade(start, end), () {
        final offset = from * _away(start, end);
        canvas.save();
        canvas.translate(offset.dx, offset.dy);
        _drawShape(canvas, path, purple, 20);
        canvas.restore();
      });
    }

    piece(_stem, const Offset(-90, 0), 0, 0.25);
    piece(_upperArm, const Offset(70, -70), 0.10, 0.38);
    piece(_lowerArm, const Offset(70, 70), 0.18, 0.46);

    final scale = _keys([(0, 0), (0.40, 0), (0.55, 1.25), (0.65, 1), (1, 1)]);
    final opacity = _keys([(0, 1), (0.85, 1), (1, 0)]);

    if (scale > 0) {
      _faded(canvas, opacity, () {
        final center = _play.getBounds().center;
        canvas.save();
        canvas.translate(center.dx, center.dy);
        canvas.scale(scale);
        canvas.translate(-center.dx, -center.dy);

        const outline = Color(0xFF0B0712);
        canvas.drawPath(_play, Paint()..color = outline);
        canvas.drawPath(
          _play,
          Paint()
            ..color = outline
            ..style = PaintingStyle.stroke
            ..strokeWidth = 40
            ..strokeJoin = StrokeJoin.round,
        );

        final white = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.white, Color(0xFFCBB5FB)],
        ).createShader(_play.getBounds());
        _drawShape(canvas, _play, white, 14);
        canvas.restore();
      });
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(_AssemblePainter oldDelegate) =>
      oldDelegate.animation != animation;
}
