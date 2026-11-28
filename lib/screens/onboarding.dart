import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../state/app_state.dart';
import '../theme/raveno_theme.dart';
import '../widgets/common.dart';
import 'shell.dart';

/// Warm tones borrowed from the brand's champagne/bronze palette, used to
/// keep the introduction from reading as a flat black template.
const _warmIvory = Color(0xFFEADFCB);
const _bronze = Color(0xFFC8B28B);

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  /// One story, told in three sentences. The recurring adverb is the only
  /// device carried across all three pages — no labels, rules or counters.
  static const slides = [
    (
      adverb: 'Deliberately.',
      title: 'A private society, not a marketplace.',
      body: 'RAVENO brings together people for whom an automobile is never simply a way to get from one place to another.',
    ),
    (
      adverb: 'Carefully.',
      title: 'Every car has a history. We know it.',
      body: 'Provenance verified, condition assessed, character understood. Nothing reaches the collection without reason.',
    ),
    (
      adverb: 'Quietly.',
      title: 'FOR THOSE WHO KNOW.',
      body: 'A private world of exceptional automobiles — and the people who belong with them.',
    ),
  ];

  final _controller = PageController();
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    await AppScope.read(context).auth.completeOnboarding();
    if (!mounted) return;
    replaceScreen(context, const Shell());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // One 16:9 frame, drifting from its left third to its right third.
          _SubmergedPhotograph(page: _page),
          // Midnight falls only where the words sit; the top stays photographic.
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0x660B0E10),
                  Color(0x8F0D0B09),
                  Color(0xF20A0908),
                ],
                stops: [0.0, 0.42, 1.0],
              ),
            ),
          ),
          // A low, warm light keeps the palette human rather than monochrome.
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(-0.55, -0.35),
                radius: 0.85,
                colors: [Color(0x1FC8B28B), Color(0x00000000)],
              ),
            ),
          ),
          SafeArea(
            child: Stack(
              fit: StackFit.expand,
              children: [
                PageView(
                  controller: _controller,
                  onPageChanged: (page) => setState(() => _page = page),
                  children: [
                    for (final entry in slides.asMap().entries)
                      _Chapter(
                        chapter: entry.value,
                        isLast: entry.key == slides.length - 1,
                        onEnter: _finish,
                      ),
                  ],
                ),
                Align(
                  alignment: Alignment.topCenter,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      Gap.gutter,
                      Gap.m,
                      Gap.gutter,
                      0,
                    ),
                    child: Row(
                      children: [
                        Text(
                          'RAVENO',
                          style: RavenoText.wordmark.copyWith(
                            fontSize: 15,
                            letterSpacing: 4,
                            color: _warmIvory.withValues(alpha: 0.75),
                          ),
                        ),
                        const Spacer(),
                        // Plain text, deliberately not a Material button:
                        // no ripple, no hover state, no visible frame.
                        Semantics(
                          button: true,
                          label: 'Skip introduction',
                          onTap: _finish,
                          child: GestureDetector(
                            onTap: _finish,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: Gap.s,
                                vertical: Gap.s,
                              ),
                              child: Text(
                                'Skip',
                                style: RavenoText.body.copyWith(
                                  fontSize: 13,
                                  color: _warmIvory.withValues(alpha: 0.65),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

typedef _ChapterData = ({
  String adverb,
  String title,
  String body,
});

/// The same editorial structure on every page; only the photograph and the
/// sentence change. Text sits low so the image above has room to breathe.
class _Chapter extends StatelessWidget {
  const _Chapter({
    required this.chapter,
    required this.isLast,
    required this.onEnter,
  });

  final _ChapterData chapter;
  final bool isLast;
  final VoidCallback onEnter;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        Gap.gutter,
        0,
        Gap.gutter,
        Gap.xxl,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            chapter.adverb,
            style: TextStyle(
              fontFamily: 'Cormorant',
              fontSize: 19,
              color: _bronze,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: Gap.m),
          Text(
            chapter.title,
            style: RavenoText.display.copyWith(
              fontSize: 34,
              height: 1.08,
              color: _warmIvory,
            ),
          ),
          const SizedBox(height: Gap.l),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Text(
              chapter.body,
              style: RavenoText.body.copyWith(
                fontSize: 14,
                height: 1.55,
                color: _warmIvory.withValues(alpha: 0.72),
              ),
            ),
          ),
          const SizedBox(height: Gap.xxl),
          Align(
            alignment: Alignment.centerRight,
            child: isLast
                ? PrimaryButton('Enter RAVENO', onPressed: onEnter)
                : Text(
                    'swipe →',
                    style: RavenoText.caption.copyWith(
                      fontSize: 12,
                      color: _warmIvory.withValues(alpha: 0.45),
                      letterSpacing: 1,
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

/// One 16:9 photograph filling the screen. Its alignment glides from the
/// left third, through the centre, to the right third across the chapters.
class _SubmergedPhotograph extends StatefulWidget {
  const _SubmergedPhotograph({required this.page});

  final int page;

  static Alignment alignmentFor(int page) => Alignment(-1.0 + page, 0);

  @override
  State<_SubmergedPhotograph> createState() => _SubmergedPhotographState();
}

class _SubmergedPhotographState extends State<_SubmergedPhotograph>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );
  late Alignment _from = _SubmergedPhotograph.alignmentFor(widget.page);
  late Alignment _to = _from;

  @override
  void initState() {
    super.initState();
    _controller.value = 1;
  }

  @override
  void didUpdateWidget(covariant _SubmergedPhotograph oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.page != widget.page) {
      _from = _to;
      _to = _SubmergedPhotograph.alignmentFor(widget.page);
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final alignment = Alignment.lerp(_from, _to, _controller.value)!;
        return SizedBox.expand(
          child: Opacity(
            opacity: 0.78,
            child: ImageFiltered(
              imageFilter: ui.ImageFilter.blur(sigmaX: 5.5, sigmaY: 5.5),
              child: Image.asset(
                'assets/images/on_boarding-bg.jpg',
                fit: BoxFit.cover,
                alignment: alignment,
                semanticLabel: 'An exceptional automobile',
              ),
            ),
          ),
        );
      },
    );
  }
}
