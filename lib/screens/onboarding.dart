import 'package:material_ui/material_ui.dart';

import '../state/app_state.dart';
import '../theme/raveno_theme.dart';
import '../widgets/common.dart';
import '../widgets/fluid_field.dart';
import 'shell.dart';

/// A brand story in three movements: how the house began, what it is made of,
/// and whom it is for. No counters, dots, eyebrows or instructional chrome.
typedef _ChapterData = ({String title, String body});

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with SingleTickerProviderStateMixin {
  static const slides = <_ChapterData>[
    (
      title: 'Every house begins with an obsession.',
      body: 'Ours started long before RAVENO had a name — with the cars we could never quite leave behind.',
    ),
    (
      title: 'A car remembers.',
      body: 'The hands that made it. The roads it has known. The people who cared for it. RAVENO is shaped by those histories.',
    ),
    (
      title: 'FOR THOSE WHO KNOW.',
      body: 'A Private World of Exceptional Automobiles.',
    ),
  ];

  final _controller = PageController();

  /// A slow, continuous breath underneath the field. It is merged with the
  /// live PageController, so the background never waits for a page change.
  late final AnimationController _drift = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 18),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    _drift.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    await AppScope.read(context).auth.completeOnboarding();
    if (!mounted) return;
    replaceScreen(context, const Shell());
  }

  @override
  Widget build(BuildContext context) {
    final fieldAnimation = Listenable.merge([_controller, _drift]);

    return Scaffold(
      backgroundColor: RavenoColors.midnight,
      body: Stack(
        fit: StackFit.expand,
        children: [
          AnimatedBuilder(
            animation: fieldAnimation,
            builder: (context, _) {
              final page = _controller.hasClients
                  ? (_controller.page ?? 0).toDouble()
                  : 0.0;
              // The controller is 0 → 1; scaling it makes the field breathe
              // visibly instead of sitting almost still.
              return FluidField(page: page, time: _drift.value * 40);
            },
          ),
          // The words sit in a low pool of midnight; the centre stays open for
          // the monogram and the moving light behind it.
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0x0D050607),
                  Color(0x66050607),
                  Color(0xF0050607),
                ],
                stops: [0.0, 0.48, 1.0],
              ),
            ),
          ),
          SafeArea(
            child: Stack(
              fit: StackFit.expand,
              children: [
                PageView(
                  controller: _controller,
                  children: [
                    for (final entry in slides.asMap().entries)
                      _Chapter(
                        chapter: entry.value,
                        isLast: entry.key == slides.length - 1,
                        onEnter: _finish,
                      ),
                  ],
                ),
                IgnorePointer(
                  child: AnimatedBuilder(
                    animation: fieldAnimation,
                    builder: (context, _) {
                      final page = _controller.hasClients
                          ? (_controller.page ?? 0).toDouble()
                          : 0.0;
                      return _Monogram(page: page);
                    },
                  ),
                ),
                Align(
                  alignment: Alignment.topRight,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      Gap.gutter,
                      Gap.s,
                      Gap.gutter,
                      0,
                    ),
                    // Plain text, deliberately not a Material button:
                    // no ripple, no hover state, no visible frame.
                    child: Semantics(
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
                              color: RavenoColors.ivory.withValues(alpha: 0.65),
                            ),
                          ),
                        ),
                      ),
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

/// The one sharp mark in the field. It stays centred and breathes slightly
/// with the same live page value that drives the background.
class _Monogram extends StatelessWidget {
  const _Monogram({required this.page});

  final double page;

  @override
  Widget build(BuildContext context) {
    final progress = (page / 2).clamp(0.0, 1.0);
    return Center(
      child: Transform.scale(
        scale: 0.98 + progress * 0.04,
        child: Text(
          'R',
          style: const TextStyle(
            fontFamily: 'Cormorant',
            fontSize: 122,
            fontWeight: FontWeight.w500,
            height: 1,
            color: Color(0xF0C8B28B),
            shadows: [Shadow(color: Color(0x803A1114), blurRadius: 32)],
          ),
        ),
      ),
    );
  }
}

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
        Gap.xxxl + Gap.l,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            chapter.title,
            style: RavenoText.display.copyWith(
              fontSize: 32,
              height: 1.1,
              color: RavenoColors.ivory,
            ),
          ),
          const SizedBox(height: Gap.l),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Text(
              chapter.body,
              style: RavenoText.body.copyWith(
                fontSize: 14,
                height: 1.55,
                color: RavenoColors.ivory.withValues(alpha: 0.72),
              ),
            ),
          ),
          if (isLast) ...[
            const SizedBox(height: Gap.xl),
            Semantics(
              button: true,
              label: 'Enter RAVENO',
              onTap: onEnter,
              child: GestureDetector(
                onTap: onEnter,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: Gap.s),
                  child: Text(
                    'Enter RAVENO',
                    style: RavenoText.label.copyWith(
                      color: RavenoColors.gold,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
