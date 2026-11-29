import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../theme/raveno_theme.dart';

const _defaultBackground = Color(0xFF050607);
const _defaultBase = Color(0xFF3A1114);
const _defaultAccent = RavenoColors.gold;

/// Flutter port of Originkit's Fluid Field: two noise fields warp the domain
/// before a travelling beam is sampled. Unlike the React component this is a
/// plain Flutter painter, so it needs no WebGL, React or Tailwind.
///
/// [page] is fed directly from a live PageController. It changes while the
/// finger is still dragging, which lets the field move with the gesture rather
/// than chasing `onPageChanged` after the page has already settled.
class FluidField extends StatefulWidget {
  const FluidField({
    super.key,
    required this.page,
    required this.time,
    this.background = _defaultBackground,
    this.base = _defaultBase,
    this.accent = _defaultAccent,
    this.blur = 3.5,
  });

  /// Near-black ground. Kept explicit so marque cards can stay black-dominant
  /// while their beam carries the house colour.
  final Color background;

  /// Dominant colour of the house or chapter.
  final Color base;

  /// Secondary colour that the beam drifts toward.
  final Color accent;

  /// Softening for the field. Collection cards use 0 so their edges stay
  /// matte instead of picking up a glow from the blur overscan.
  final double blur;
  final double page;
  final double time;

  @override
  State<FluidField> createState() => _FluidFieldState();
}

class _FluidFieldState extends State<FluidField> {
  ui.FragmentShader? _shader;
  ui.UniformVec2Slot? _resolution;
  ui.UniformFloatSlot? _time;
  ui.UniformFloatSlot? _page;
  ui.UniformVec3Slot? _background;
  ui.UniformVec3Slot? _base;
  ui.UniformVec3Slot? _accent;

  @override
  void initState() {
    super.initState();
    // A shader is an enhancement, never a requirement. On platforms or test
    // environments without fragment programs, the painter below still draws
    // the same field from the supplied colours.
    ui.FragmentProgram.fromAsset('shaders/fluid_field.frag').then((program) {
      if (!mounted) return;
      final shader = program.fragmentShader();
      try {
        _resolution = shader.getUniformVec2('u_res');
        _time = shader.getUniformFloat('u_time');
        _page = shader.getUniformFloat('u_page');
        _background = shader.getUniformVec3('u_bg');
        _base = shader.getUniformVec3('u_base');
        _accent = shader.getUniformVec3('u_accent');
      } catch (_) {
        shader.dispose();
        return;
      }
      setState(() => _shader = shader);
    }, onError: (Object _) {});
  }

  @override
  void dispose() {
    _shader?.dispose();
    super.dispose();
  }

  void _setUniforms(Size pixelSize) {
    final shader = _shader;
    if (shader == null) return;
    _resolution?.set(pixelSize.width, pixelSize.height);
    _time?.set(widget.time);
    _page?.set(widget.page);
    _background?.set(
      widget.background.r,
      widget.background.g,
      widget.background.b,
    );
    _base?.set(widget.base.r, widget.base.g, widget.base.b);
    _accent?.set(widget.accent.r, widget.accent.g, widget.accent.b);
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    _setUniforms(
      Size(
        media.size.width * media.devicePixelRatio,
        media.size.height * media.devicePixelRatio,
      ),
    );

    Widget field = CustomPaint(
      painter: FluidFieldPainter(
        page: widget.page,
        time: widget.time,
        shader: _shader,
        background: widget.background,
        base: widget.base,
        accent: widget.accent,
        blur: widget.blur,
      ),
      child: const SizedBox.expand(),
    );

    if (widget.blur > 0) {
      // The blur samples outside the frame; a small overscan keeps the edges
      // as dark as the centre. Cards opt out with blur: 0 — no halo.
      field = Transform.scale(
        scale: 1.03,
        child: ImageFiltered(
          imageFilter: ui.ImageFilter.blur(
            sigmaX: widget.blur,
            sigmaY: widget.blur,
          ),
          child: field,
        ),
      );
    }

    return RepaintBoundary(child: field);
  }
}

/// Paint layer shared by the shader path and the no-shader fallback. Kept
/// public so the drag-synchronisation test can read the live page value.
class FluidFieldPainter extends CustomPainter {
  const FluidFieldPainter({
    required this.page,
    required this.time,
    required this.shader,
    required this.background,
    required this.base,
    required this.accent,
    this.blur = 3.5,
  });

  final double page;
  final double time;
  final ui.FragmentShader? shader;
  final Color background;
  final Color base;
  final Color accent;
  final double blur;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    if (shader != null) {
      canvas.drawRect(rect, Paint()..shader = shader);
      return;
    }

    canvas.drawRect(rect, Paint()..color = background);
    canvas.drawRect(
      rect,
      Paint()
        ..color = base.withValues(alpha: 0.18)
        ..blendMode = BlendMode.screen,
    );

    final progress = (page / 2).clamp(0.0, 1.0);
    final drift = math.sin(time * 0.08) * size.width * 0.04;
    final x = size.width * (0.32 + progress * 0.36) + drift;
    final y = size.height * (0.38 - progress * 0.08);

    _blob(canvas, size, Offset(x, y), size.width * 0.95, base, 0.72);
    _blob(
      canvas,
      size,
      Offset(size.width - x * 0.42, size.height * 0.62 - drift),
      size.width * 0.72,
      accent,
      0.34,
    );
    _blob(
      canvas,
      size,
      Offset(size.width * (0.16 + progress * 0.5), size.height * 0.82),
      size.width * 0.66,
      base,
      0.58,
    );

    final ribbon = Path()
      ..moveTo(-size.width * 0.2, size.height * 0.86)
      ..cubicTo(
        size.width * 0.18,
        size.height * (0.68 + progress * 0.08),
        size.width * 0.62,
        size.height * (0.28 - progress * 0.06),
        size.width * 1.2,
        size.height * 0.12,
      );
    final ribbonPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.height * 0.18
      ..color = accent.withValues(alpha: 0.1)
      ..blendMode = BlendMode.screen;
    if (blur > 0) {
      ribbonPaint.maskFilter = MaskFilter.blur(
        BlurStyle.normal,
        size.height * 0.08,
      );
    }
    canvas.drawPath(ribbon, ribbonPaint);
  }

  static void _blob(
    Canvas canvas,
    Size size,
    Offset center,
    double radius,
    Color color,
    double alpha,
  ) {
    final rect = Rect.fromCircle(center: center, radius: radius);
    final gradient = RadialGradient(
      colors: [
        color.withValues(alpha: alpha),
        color.withValues(alpha: 0),
      ],
    );
    canvas.drawRect(
      rect,
      Paint()
        ..shader = gradient.createShader(rect)
        ..blendMode = BlendMode.screen,
    );
  }

  @override
  bool shouldRepaint(covariant FluidFieldPainter old) {
    return old.page != page ||
        old.time != time ||
        old.shader != shader ||
        old.background != background ||
        old.base != base ||
        old.accent != accent ||
        old.blur != blur;
  }
}
