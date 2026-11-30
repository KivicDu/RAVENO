import 'package:material_ui/material_ui.dart';

import '../state/app_state.dart';
import '../theme/raveno_theme.dart';
import '../widgets/icons.dart';
import 'collection.dart';
import 'concierge.dart';
import 'home.dart';
import 'profile.dart';
import 'saved.dart';

/// Index of each bottom navigation tab.
abstract final class Tabs {
  static const home = 0;
  static const collection = 1;
  static const saved = 2;
  static const concierge = 3;
  static const profile = 4;
}

/// Returns to the tab shell and selects [tab].
void goToTab(BuildContext context, int tab) {
  AppScope.read(context).selectTab(tab);
  Navigator.of(context).popUntil((route) => route.isFirst);
}

class Shell extends StatelessWidget {
  const Shell({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: IndexedStack(
          index: state.tab,
          children: const [
            HomeScreen(),
            CollectionScreen(),
            SavedScreen(),
            ConciergeScreen(),
            ProfileScreen(),
          ],
        ),
      ),
      bottomNavigationBar: RavenoNavBar(
        selected: state.tab,
        onSelect: state.selectTab,
      ),
    );
  }
}

/// A quiet tab index.
///
/// Standard mobile nouns, one thin line icon each, and no numbers or invented
/// room names. Familiarity is the point: the visitor should never decode the
/// navigation. The museum feeling comes from the material instead — a single
/// ground, hairline-thin icons, sentence-case labels, and one continuous rule
/// that lets the bar dissolve into the wall. No gold, no pill, no badge.
class RavenoNavBar extends StatelessWidget {
  const RavenoNavBar({
    super.key,
    required this.selected,
    required this.onSelect,
  });

  /// Pass -1 when no tab is highlighted.
  final int selected;
  final ValueChanged<int> onSelect;

  static const _items = [
    (RIconType.home, 'Home'),
    (RIconType.collection, 'Collection'),
    (RIconType.bookmark, 'Saved'),
    (RIconType.concierge, 'Concierge'),
    (RIconType.profile, 'Profile'),
  ];

  static const _idle = Color(0x6BF1EDE4);
  static const _rule = Color(0x1FF1EDE4);

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(color: RavenoColors.ground),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // One continuous line, the same weight as the gallery's hairlines.
            Container(key: const Key('nav-rule'), height: 1, color: _rule),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                Gap.s,
                Gap.s + 1,
                Gap.s,
                Gap.s,
              ),
              child: Row(
                children: [
                  for (final (index, item) in _items.indexed)
                    Expanded(
                      child: Semantics(
                        button: true,
                        selected: index == selected,
                        child: InkResponse(
                          onTap: () => onSelect(index),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              RIcon(
                                item.$1,
                                size: 18,
                                color: index == selected
                                    ? RavenoColors.ivory
                                    : _idle,
                              ),
                              const SizedBox(height: 3),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  item.$2,
                                  maxLines: 1,
                                  softWrap: false,
                                  style: TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: 10,
                                    height: 1.2,
                                    letterSpacing: 0.1,
                                    fontWeight: index == selected
                                        ? FontWeight.w500
                                        : FontWeight.w400,
                                    color: index == selected
                                        ? RavenoColors.ivory
                                        : _idle,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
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
