import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../state/app_state.dart';
import '../theme/raveno_theme.dart';
import '../widgets/common.dart';
import 'shell.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  /// Three chapters of the RAVENO story, not three car listings.
  static const slides = [
    (
      eyebrow: 'WHAT WE ARE',
      title: 'A private automotive society.',
      body: 'RAVENO is not a marketplace. We connect people with exceptional automobiles.',
      caption: 'PRIVATE AUTOMOTIVE SOCIETY',
    ),
    (
      eyebrow: 'WHAT WE DO',
      title: 'Curated. Verified. Discreet.',
      body: 'Every automobile is selected for desirability, authenticity, provenance and condition.',
      caption: 'QUALITY OVER QUANTITY',
    ),
    (
      eyebrow: 'THE STORY',
      title: 'FOR THOSE WHO KNOW.',
      body: 'Where performance meets heritage, and extraordinary automobiles find their rightful owners.',
      caption: 'A PRIVATE WORLD OF EXCEPTIONAL AUTOMOBILES',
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

  void _next() {
    if (_page < slides.length - 1) {
      _controller.nextPage(
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeOut,
      );
    } else {
      _finish();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // One photograph, blurred and sunk into the background. Each page
          // reveals a different part of it as the image glides sideways.
          _SubmergedPhotograph(page: _page),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xCC0B0E10),
                  Color(0xA60B0E10),
                  Color(0xF20B0E10),
                ],
                stops: [0.0, 0.45, 1.0],
              ),
            ),
          ),
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  height: 56,
                  child: Stack(
                    children: [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Padding(
                          padding: const EdgeInsets.only(left: Gap.gutter),
                          child: Text(
                            'RAVENO',
                            style: RavenoText.wordmark.copyWith(
                              fontSize: 16,
                              letterSpacing: 4,
                            ),
                          ),
                        ),
                      ),
                      Align(
                        alignment: Alignment.centerRight,
                        child: Padding(
                          padding: const EdgeInsets.only(right: Gap.gutter - 8),
                          child: LinkButton('Skip', onPressed: _finish),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: PageView(
                    controller: _controller,
                    onPageChanged: (page) => setState(() => _page = page),
                    children: [
                      for (final slide in slides)
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: Gap.gutter,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                slide.eyebrow,
                                style: RavenoText.eyebrow.copyWith(
                                  fontSize: 10,
                                  letterSpacing: 2.5,
                                ),
                              ),
                              const SizedBox(height: Gap.l),
                              Container(
                                width: 64,
                                height: 1,
                                color: RavenoColors.gold,
                              ),
                              const SizedBox(height: Gap.l),
                              Text(slide.title, style: RavenoText.display),
                              const SizedBox(height: Gap.l),
                              Text(
                                slide.body,
                                style: RavenoText.body.copyWith(
                                  color: RavenoColors.ivory.withValues(
                                    alpha: 0.8,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    Gap.gutter,
                    Gap.m,
                    Gap.gutter,
                    Gap.xl,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        slides[_page].caption,
                        style: RavenoText.caption.copyWith(
                          fontSize: 9,
                          letterSpacing: 2,
                        ),
                      ),
                      const SizedBox(height: Gap.l),
                      Row(
                        children: [
                          for (var i = 0; i < slides.length; i++)
                            Container(
                              width: i == _page ? 24 : 6,
                              height: 2,
                              margin: const EdgeInsets.symmetric(
                                horizontal: Gap.xs,
                              ),
                              color: i == _page
                                  ? RavenoColors.gold
                                  : RavenoColors.line,
                            ),
                          const Spacer(),
                          Text(
                            '0${_page + 1} / 0${slides.length}',
                            style: RavenoText.caption.copyWith(fontSize: 11),
                          ),
                        ],
                      ),
                      const SizedBox(height: Gap.xl),
                      PrimaryButton(
                        _page == slides.length - 1
                            ? 'Enter RAVENO'
                            : 'Continue',
                        onPressed: _next,
                      ),
                    ],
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

/// A single editorial photograph, heavily blurred and panned across chapters.
class _SubmergedPhotograph extends StatelessWidget {
  const _SubmergedPhotograph({required this.page});

  final int page;

  static const parts = 3;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // The source image is 16:9. Lay it out at its natural ratio as one
        // wide strip, then show exactly one third per slide — no zoom, no crop.
        final byWidth = constraints.maxWidth * parts;
        final byHeight = constraints.maxHeight * 16 / 9;
        final bandWidth = byWidth > byHeight ? byHeight : byWidth;
        final bandHeight = bandWidth * 9 / 16;
        final windowWidth = bandWidth / parts;

        return Center(
          child: SizedBox(
            width: windowWidth,
            height: bandHeight,
            child: ClipRect(
              child: AnimatedSlide(
                offset: Offset(-page / parts, 0),
                duration: const Duration(milliseconds: 900),
                curve: Curves.easeOut,
                child: Opacity(
                  opacity: 0.7,
                  child: ImageFiltered(
                    imageFilter: ui.ImageFilter.blur(sigmaX: 6, sigmaY: 6),
                    child: Image.asset(
                      'assets/images/on_boarding-bg.jpg',
                      width: bandWidth,
                      height: bandHeight,
                      fit: BoxFit.cover,
                      semanticLabel: 'An exceptional automobile',
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
