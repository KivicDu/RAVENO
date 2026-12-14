import 'package:material_ui/material_ui.dart';

import '../theme/raveno_theme.dart';

/// The R monogram from the opening title. A short light sweep crosses the
/// letter, then the mark rests for the rest of the cycle.
class RavenoMonogram extends StatefulWidget {
  const RavenoMonogram({
    super.key,
    this.size = 48,
    this.color = RavenoColors.gold,
    this.animate = true,
  });

  final double size;
  final Color color;
  final bool animate;

  @override
  State<RavenoMonogram> createState() => _RavenoMonogramState();
}

class _RavenoMonogramState extends State<RavenoMonogram>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    );
    if (widget.animate) _controller.repeat();
  }

  @override
  void didUpdateWidget(RavenoMonogram oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.animate && !_controller.isAnimating) {
      _controller.repeat();
    } else if (!widget.animate && _controller.isAnimating) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      fontFamily: 'Cormorant',
      fontSize: widget.size,
      height: 1,
      fontWeight: FontWeight.w500,
    );

    return Semantics(
      image: true,
      label: 'RAVENO',
      child: ExcludeSemantics(
        child: SizedBox.square(
          dimension: widget.size,
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              final progress = _controller.value;
              final sweep = -1.6 + (progress / 0.22).clamp(0.0, 1.0) * 3.2;
              return ShaderMask(
                blendMode: BlendMode.srcATop,
                shaderCallback: (bounds) {
                  return LinearGradient(
                    begin: Alignment(sweep - 0.3, -0.4),
                    end: Alignment(sweep + 0.3, 0.4),
                    colors: [
                      widget.color,
                      widget.color,
                      RavenoColors.ivory,
                      widget.color,
                      widget.color,
                    ],
                    stops: const [0.0, 0.4, 0.5, 0.6, 1.0],
                  ).createShader(bounds);
                },
                child: Text('R', style: style.copyWith(color: Colors.white)),
              );
            },
          ),
        ),
      ),
    );
  }
}
