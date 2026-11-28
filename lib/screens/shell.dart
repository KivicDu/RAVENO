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

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: RavenoColors.midnight,
        border: Border(top: BorderSide(color: RavenoColors.line)),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            for (final (index, item) in _items.indexed)
              Expanded(
                child: Semantics(
                  button: true,
                  selected: index == selected,
                  child: InkResponse(
                    onTap: () => onSelect(index),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: Gap.s),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          RIcon(
                            item.$1,
                            color: index == selected
                                ? RavenoColors.gold
                                : RavenoColors.muted,
                          ),
                          const SizedBox(height: Gap.xs),
                          Text(
                            item.$2,
                            maxLines: 1,
                            overflow: TextOverflow.fade,
                            softWrap: false,
                            style: RavenoText.caption.copyWith(
                              fontSize: 10,
                              color: index == selected
                                  ? RavenoColors.gold
                                  : RavenoColors.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
