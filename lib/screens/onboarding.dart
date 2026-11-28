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
  static const slides = [
    (
      eyebrow: 'WELCOME TO RAVENO',
      title: 'A private world of exceptional automobiles.',
      body: 'Considered machines, gathered in one place.',
    ),
    (
      eyebrow: 'THE COLLECTION',
      title: 'A collection, curated.',
      body: 'Rare machines, considered and catalogued.',
    ),
    (
      eyebrow: 'YOUR CONCIERGE',
      title: 'Every conversation, on your terms.',
      body: 'Discuss an automobile privately, whenever you are ready.',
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
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOut,
      );
    } else {
      _finish();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: LinkButton('Skip', onPressed: _finish),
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
                          Text(slide.eyebrow, style: RavenoText.eyebrow),
                          const SizedBox(height: Gap.l),
                          Text(slide.title, style: RavenoText.display),
                          const SizedBox(height: Gap.l),
                          Text(slide.body, style: RavenoText.body),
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
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (var i = 0; i < slides.length; i++)
                        Container(
                          width: i == _page ? 24 : 6,
                          height: 2,
                          margin: const EdgeInsets.symmetric(horizontal: Gap.xs),
                          color: i == _page
                              ? RavenoColors.gold
                              : RavenoColors.line,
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
    );
  }
}
