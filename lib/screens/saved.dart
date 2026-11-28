import 'package:material_ui/material_ui.dart';

import '../state/app_state.dart';
import '../theme/raveno_theme.dart';
import '../widgets/common.dart';
import '../widgets/vehicle_card.dart';
import 'shell.dart';

class SavedScreen extends StatelessWidget {
  const SavedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final saved = AppScope.of(context).savedVehicles;

    if (saved.isEmpty) return const _EmptyShortlist();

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
