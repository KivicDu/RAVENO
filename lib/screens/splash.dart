import 'package:material_ui/material_ui.dart';

import '../theme/raveno_theme.dart';

/// Length of the cinematic introduction. Exposed so tests can fast-forward.
const splashDuration = Duration(milliseconds: 4800);

/// Flutter-side continuation of the native launch screen.
///
/// Four beats, drawn from the RAVENO brand direction:
/// 1. an editorial automobile photograph emerges from midnight,
/// 2. a champagne-gold monogram is drawn and brushed by light,
/// 3. the serif wordmark settles with "FOR THOSE WHO KNOW.",
/// 4. the promise holds briefly before the membership gate takes over.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, required this.onDone});

  final VoidCallback onDone;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _backdrop;
  late final Animation<double> _kenBurns;
  late final Animation<double> _rule;
  late final Animation<double> _emblem;
  late final Animation<double> _shimmer;
  late final Animation<double> _wordmark;
  late final Animation<double> _tagline;
  late final Animation<double> _promise;
  late final Animation<double> _fadeOut;

  bool _done = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: splashDuration);

    Animation<double> beat(
      double start,
      double end, [
      Curve curve = Curves.easeOut,
    ]) => CurvedAnimation(
      parent: _controller,
      curve: Interval(start, end, curve: curve),
    );

    _backdrop = beat(0.0, 0.16);
    _kenBurns = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.9, curve: Curves.linear),
    );
    _rule = beat(0.12, 0.28);
    _emblem = beat(0.24, 0.42);
    _shimmer = beat(0.34, 0.56, Curves.linear);
    _wordmark = beat(0.46, 0.62);
    _tagline = beat(0.62, 0.72);
    _promise = beat(0.72, 0.82);
    _fadeOut = beat(0.9, 1.0, Curves.easeIn);

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) _complete();
    });
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _complete() {
    if (_done) return;
    _done = true;
    widget.onDone();
  }

  @override
  Widget build(BuildContext context) {
    const monogramStyle = TextStyle(
      fontFamily: 'Cormorant',
      fontSize: 96,
      fontWeight: FontWeight.w500,
      height: 1,
    );

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Editorial photograph, slowly pushed in like a film frame.
          Opacity(
            opacity: _backdrop.value,
            child: Transform.scale(
              scale: 1 + 0.08 * _kenBurns.value,
              child: Image.asset(
                'assets/images/porsche_exterior.jpg',
                fit: BoxFit.cover,
                semanticLabel: 'An exceptional automobile',
              ),
            ),
          ),
          // Midnight scrim keeps the image atmospheric, never a car advert.
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xE60B0E10),
                  Color(0x990B0E10),
                  Color(0xF20B0E10),
                ],
                stops: [0.0, 0.45, 1.0],
              ),
            ),
          ),
          // A discreet tap target: no visual clutter, but no forced waiting.
          Semantics(
            button: true,
            label: 'Skip introduction',
            onTap: _complete,
            child: GestureDetector(
              onTap: _complete,
              child: SafeArea(
                child: AnimatedBuilder(
                  animation: _controller,
                  builder: (context, _) {
                    return Opacity(
                      opacity: 1 - _fadeOut.value,
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _Hairline(value: _rule.value),
                            const SizedBox(height: Gap.l),
                            Stack(
                              alignment: Alignment.center,
                              children: [
                                Opacity(
                                  opacity: _emblem.value,
                                  child: Transform.scale(
                                    scale: 0.94 + 0.06 * _emblem.value,
                                    child: Text(
                                      'R',
                                      style: monogramStyle.copyWith(
                                        color: RavenoColors.gold,
                                      ),
                                    ),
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
                                      final center =
                                          -1.0 + _shimmer.value * 2.0;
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
                                      style: monogramStyle.copyWith(
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: Gap.l),
                            _Hairline(value: _rule.value),
                            const SizedBox(height: Gap.xxxl),
                            Opacity(
                              opacity: _wordmark.value,
                              child: Transform.translate(
                                offset: Offset(0, 10 * (1 - _wordmark.value)),
                                // Letter-spacing widens the intrinsic text
                                // width; FittedBox keeps the final "AVENO"
                                // inside narrow viewports instead of clipping.
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    'RAVENO',
                                    maxLines: 1,
                                    style: RavenoText.wordmark.copyWith(
                                      color: const Color(0xFFF1EDE4),
                                      fontSize: 24,
                                      letterSpacing: 7 - 3 * _wordmark.value,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: Gap.m),
                            Opacity(
                              opacity: _tagline.value,
                              child: Text(
                                'FOR THOSE WHO KNOW.',
                                style: RavenoText.eyebrow.copyWith(
                                  fontSize: 10,
                                  letterSpacing: 3,
                                ),
                              ),
                            ),
                            const SizedBox(height: Gap.xxxl),
                            Opacity(
                              opacity: _promise.value,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: Gap.xxl,
                                ),
                                child: Text(
                                  'A Private World of Exceptional Automobiles.',
                                  textAlign: TextAlign.center,
                                  style: RavenoText.title.copyWith(
                                    fontSize: 15,
                                    color: RavenoColors.muted,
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
            ),
          ),
        ],
      ),
    );
  }
}

/// Fine champagne-gold rule that draws outward from the centre.
class _Hairline extends StatelessWidget {
  const _Hairline({required this.value});

  final double value;

  @override
  Widget build(BuildContext context) {
    return Container(width: 120 * value, height: 1, color: RavenoColors.gold);
  }
}
