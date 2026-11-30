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

/// A small plaque, not a tab bar.
///
/// Five thin icons sit on one dark plate with a bronze hairline, floating a
/// little above the floor. Only the room you are in is named; the rest stay
/// silent. The plate reserves its own space so the gallery above never loses a
/// pixel, and it uses the same black as the wall so it reads as an object in
/// the room rather than app chrome.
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
    (RIconType.home, 'Home'),
    (RIconType.collection, 'Collection'),
    (RIconType.bookmark, 'Saved'),
    (RIconType.concierge, 'Concierge'),
    (RIconType.profile, 'Profile'),
  ];

  static const _idle = Color(0x61F1EDE4);
  static const _plate = Color(0xF20A0C0D);
  static const _edge = Color(0x2EC8B28B);

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: RavenoColors.ground,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(Gap.xl, Gap.s, Gap.xl, Gap.s),
          child: DecoratedBox(
            key: const Key('nav-plate'),
            decoration: BoxDecoration(
              color: _plate,
              border: Border.all(color: _edge),
              borderRadius: BorderRadius.circular(2),
            ),
            child: SizedBox(
              height: 52,
              child: Row(
                children: [
                  for (final (index, item) in _items.indexed)
                    Expanded(
                      child: Semantics(
                        button: true,
                        selected: index == selected,
                        label: item.$2,
                        excludeSemantics: true,
                        child: InkResponse(
                          onTap: () => onSelect(index),
                          splashColor: const Color(0x14C8B28B),
                          highlightColor: Colors.transparent,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              RIcon(
                                item.$1,
                                size: 18,
                                color: index == selected
                                    ? RavenoColors.gold
                                    : _idle,
                              ),
                              const SizedBox(height: 3),
                              // One word at a time. The empty slot keeps every
                              // icon on the same line when the label changes.
                              SizedBox(
                                height: 11,
                                child: index == selected
                                    ? FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: Text(
                                          item.$2,
                                          maxLines: 1,
                                          softWrap: false,
                                          style: const TextStyle(
                                            fontFamily: 'Inter',
                                            fontSize: 9.5,
                                            height: 1.1,
                                            letterSpacing: 0.3,
                                            fontWeight: FontWeight.w500,
                                            color: RavenoColors.ivory,
                                          ),
                                        ),
                                      )
                                    : null,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
