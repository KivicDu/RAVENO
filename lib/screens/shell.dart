import 'package:material_ui/material_ui.dart';

import '../state/app_state.dart';
import '../theme/raveno_theme.dart';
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

/// Exhibition wayfinding, not app chrome.
///
/// The museum reference here is modern, not classical: flush-left sans-serif
/// labels, uppercase at a small optical size, two-digit room numbers, and one
/// hard hairline band. No icons, no serif, no gold, no pill. The current room
/// is marked only by turning its segment of the hairline to full ivory; the
/// rest of the line stays at a hair above the ground. It sits on the same
/// black as the gallery so the wall and its index read as one surface.
class RavenoNavBar extends StatelessWidget {
  const RavenoNavBar({
    super.key,
    required this.selected,
    required this.onSelect,
  });

  /// Pass -1 when no room is highlighted.
  final int selected;
  final ValueChanged<int> onSelect;

  static const _items = [
    ('01', 'ENTRANCE'),
    ('02', 'REGISTER'),
    ('03', 'KEPT'),
    ('04', 'CONCIERGE'),
    ('05', 'MEMBER'),
  ];

  static const _idleLabel = Color(0x73F1EDE4);
  static const _idleNumber = Color(0x40F1EDE4);
  static const _idleRule = Color(0x26F1EDE4);

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(color: RavenoColors.ground),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // One continuous line across the whole width. The active room owns
            // its segment at full strength; the others barely register.
            Row(
              children: [
                for (var index = 0; index < _items.length; index++)
                  Expanded(
                    child: Container(
                      key: Key('nav-rule-$index'),
                      height: 1,
                      color: index == selected ? RavenoColors.ivory : _idleRule,
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                Gap.gutter,
                Gap.m,
                Gap.gutter,
                Gap.m,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final (index, room) in _items.indexed)
                    Expanded(
                      child: Semantics(
                        button: true,
                        selected: index == selected,
                        child: InkResponse(
                          onTap: () => onSelect(index),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                room.$1,
                                style: TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 9,
                                  height: 1,
                                  letterSpacing: 0.6,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                  color: index == selected
                                      ? RavenoColors.ivory
                                      : _idleNumber,
                                ),
                              ),
                              const SizedBox(height: Gap.xs),
                              // Flush left, never centered: the tab bar habit
                              // of centering every label is the thing to lose.
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  room.$2,
                                  maxLines: 1,
                                  softWrap: false,
                                  style: TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: 10,
                                    height: 1.2,
                                    letterSpacing: 1.2,
                                    fontWeight: index == selected
                                        ? FontWeight.w500
                                        : FontWeight.w400,
                                    color: index == selected
                                        ? RavenoColors.ivory
                                        : _idleLabel,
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
