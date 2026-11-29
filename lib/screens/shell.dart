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

/// A catalogue colophon, not app chrome. The rooms are named once, no icons
/// translate them, and the current room is marked by one hairline rather than
/// a bright tab. It sits on the same ground as the gallery and dissolves into
/// it, so the bottom of the screen belongs to the exhibition too.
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
    ('I', 'Entrance'),
    ('II', 'Register'),
    ('III', 'Kept'),
    ('IV', 'Concierge'),
    ('V', 'Member'),
  ];

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(color: RavenoColors.ground),
      child: Stack(
        children: [
          // No border: the bar fades up from the same ground the wall ends on.
          const Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 12,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x00050607), Color(0xFF050607)],
                ),
              ),
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(0, Gap.m, 0, Gap.s),
              child: Row(
                children: [
                  for (final (index, room) in _items.indexed)
                    Expanded(
                      child: Semantics(
                        button: true,
                        selected: index == selected,
                        child: InkResponse(
                          onTap: () => onSelect(index),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                room.$1,
                                style: TextStyle(
                                  fontFamily: 'Cormorant',
                                  fontSize: 13,
                                  height: 1,
                                  letterSpacing: 1,
                                  color: index == selected
                                      ? RavenoColors.gold
                                      : const Color(0x4DF1EDE4),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                room.$2,
                                maxLines: 1,
                                overflow: TextOverflow.fade,
                                softWrap: false,
                                style: TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 11,
                                  height: 14 / 11,
                                  color: index == selected
                                      ? RavenoColors.ivory
                                      : const Color(0x66F1EDE4),
                                ),
                              ),
                              const SizedBox(height: Gap.xs),
                              Container(
                                width: index == selected ? 18 : 0,
                                height: 1,
                                color: RavenoColors.gold,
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
        ],
      ),
    );
  }
}
