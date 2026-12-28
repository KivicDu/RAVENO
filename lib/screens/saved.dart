import 'package:material_ui/material_ui.dart';

import '../data/exhibition.dart';
import '../state/app_state.dart';
import '../theme/raveno_theme.dart';
import '../widgets/common.dart';
import '../widgets/icons.dart';
import '../widgets/vehicle_card.dart';
import 'shell.dart';
import 'wing.dart';

class SavedScreen extends StatelessWidget {
  const SavedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final works = state.savedWorks;
    final saved = state.savedVehicles;

    if (works.isEmpty && saved.isEmpty) return const _EmptyShortlist();

    return ListView(
      padding: const EdgeInsets.symmetric(vertical: Gap.xl),
      children: [
        const ScreenTitle(
          eyebrow: 'YOUR PRIVATE SHORTLIST',
          title: 'Saved vehicles',
        ),
        const SizedBox(height: Gap.l),
        Gutter(
          child: Text('Return to what moves you.', style: RavenoText.body),
        ),
        const SizedBox(height: Gap.xxl),
        for (final entry in works)
          _SavedWork(marque: entry.marque, work: entry.work, index: entry.index),
        if (works.isNotEmpty) const SizedBox(height: Gap.xl),
        for (final vehicle in saved) VehicleCard(vehicle, removable: true),
        const SizedBox(height: Gap.s),
        Gutter(
          child: SecondaryButton(
            'Continue Exploring',
            onPressed: () => goToTab(context, Tabs.collection),
          ),
        ),
      ],
    );
  }
}

class _EmptyShortlist extends StatelessWidget {
  const _EmptyShortlist();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.symmetric(vertical: Gap.xl),
      children: [
        Gutter(
          child: Text('Your private shortlist.', style: RavenoText.headline),
        ),
        const SizedBox(height: 88),
        const Gutter(
          child: SizedBox(
            width: 48,
            height: 2,
            child: ColoredBox(color: RavenoColors.gold),
          ),
        ),
        const SizedBox(height: Gap.xxxl),
        Gutter(
          child: Text(
            'Make room for\nsomething exceptional.',
            style: RavenoText.display,
          ),
        ),
        const SizedBox(height: Gap.xxl),
        Gutter(
          child: Text(
            'Save an automobile from the collection\nto return to it here.',
            style: RavenoText.body,
          ),
        ),
        const SizedBox(height: 56),
        Gutter(
          child: PrimaryButton(
            'Explore the Collection',
            onPressed: () => goToTab(context, Tabs.collection),
          ),
        ),
      ],
    );
  }
}

/// One saved automobile from the collection, hung like the shortlist's other
/// cards: the plate, the marque, the model and its year, and a quiet way to
/// take it off the list.
class _SavedWork extends StatelessWidget {
  const _SavedWork({
    required this.marque,
    required this.work,
    required this.index,
  });

  final Marque marque;
  final Work work;
  final int index;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(Gap.gutter, 0, Gap.gutter, Gap.xl),
      child: Stack(
        children: [
          Material(
            color: RavenoColors.graphite,
            child: InkWell(
              key: Key('saved-${work.slug}'),
              onTap: () => openRoom(
                context,
                ViewingRoom(marque: marque, initial: index),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AspectRatio(
                    aspectRatio: 342 / 206,
                    child: archiveImage(
                      work.cover,
                      fit: BoxFit.cover,
                      semanticLabel: work.label,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(Gap.l),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          marque.name.toUpperCase(),
                          style: RavenoText.eyebrow,
                        ),
                        const SizedBox(height: Gap.xs),
                        Text(work.model, style: RavenoText.title),
                        const SizedBox(height: Gap.s),
                        Text(work.year, style: RavenoText.caption),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            top: Gap.m,
            right: Gap.m,
            child: CircleIconButton(
              icon: RIconType.close,
              semanticLabel: 'Remove from saved',
              background: RavenoColors.midnight,
              color: RavenoColors.gold,
              onPressed: () => AppScope.read(context).toggleWorkSaved(work),
            ),
          ),
        ],
      ),
    );
  }
}
