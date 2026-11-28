import 'package:material_ui/material_ui.dart';

import '../theme/raveno_theme.dart';

/// Flutter-side continuation of the native launch screen.
///
/// A large gold R appears first, a short shimmer sweeps across it, then the
/// RAVENO wordmark settles underneath before the app gate replaces this route.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, required this.onDone});

  final VoidCallback onDone;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _letter;
  late final Animation<double> _shimmer;
  late final Animation<double> _wordmark;
  late final Animation<double> _fadeOut;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1700),
    );
    _letter = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.22, curve: Curves.easeOut),
    );
    _shimmer = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.26, 0.56, curve: Curves.linear),
    );
    _wordmark = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.56, 0.8, curve: Curves.easeOut),
    );
    _fadeOut = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.86, 1.0, curve: Curves.easeIn),
    );
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) widget.onDone();
    });
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const letterStyle = TextStyle(
      fontFamily: 'Cormorant',
      fontSize: 112,
      fontWeight: FontWeight.w500,
      height: 1,
    );

    return Scaffold(
      body: SafeArea(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            return Opacity(
              opacity: 1 - _fadeOut.value,
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Transform.scale(
                      scale: 0.92 + 0.08 * _letter.value,
                      child: Opacity(
                        opacity: _letter.value,
                        child: Semantics(
                          label: 'RAVENO',
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Text(
                                'R',
                                style: letterStyle.copyWith(
                                  color: RavenoColors.gold,
                                ),
                              ),
                              Opacity(
                                opacity:
                                    _shimmer.value > 0 && _shimmer.value < 1
                                    ? 1
                                    : 0,
                                child: ShaderMask(
                                  blendMode: BlendMode.srcATop,
                                  shaderCallback: (bounds) {
                                    final center = -1.0 + _shimmer.value * 2.0;
                                    return LinearGradient(
                                      begin: Alignment(center - 0.4, 0),
                                      end: Alignment(center + 0.4, 0),
                                      colors: [
                                        Colors.transparent,
                                        RavenoColors.ivory.withValues(
                                          alpha: 0.9,
                                        ),
                                        Colors.transparent,
                                      ],
                                    ).createShader(bounds);
                                  },
                                  child: Text(
                                    'R',
                                    style: letterStyle.copyWith(
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: Gap.l),
                    Opacity(
                      opacity: _wordmark.value,
                      child: Transform.translate(
                        offset: Offset(0, 8 * (1 - _wordmark.value)),
                        child: Text(
                          'RAVENO',
                          style: RavenoText.wordmark.copyWith(
                            fontSize: 15,
                            letterSpacing: 8,
                            color: RavenoColors.gold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
