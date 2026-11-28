import 'package:material_ui/material_ui.dart';

import '../data/vehicle.dart';
import '../screens/vehicle_detail.dart';
import '../state/app_state.dart';
import '../theme/raveno_theme.dart';
import 'common.dart';
import 'icons.dart';

class VehicleCard extends StatelessWidget {
  const VehicleCard(this.vehicle, {super.key, this.removable = false});

  final Vehicle vehicle;

  /// Shows a remove button instead of the bookmark (Saved screen).
  final bool removable;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final saved = state.isSaved(vehicle);

    return Padding(
      padding: const EdgeInsets.fromLTRB(Gap.gutter, 0, Gap.gutter, Gap.xl),
      child: Stack(
        children: [
          Material(
            color: RavenoColors.graphite,
            child: InkWell(
              onTap: () => openScreen(context, VehicleDetailScreen(vehicle)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Photo(
                    vehicle.heroImage,
                    ratio: 342 / 206,
                    label: vehicle.fullName,
                  ),
                  Padding(
                    padding: const EdgeInsets.all(Gap.l),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          vehicle.marque.toUpperCase(),
                          style: RavenoText.eyebrow,
                        ),
                        const SizedBox(height: Gap.xs),
                        Text(vehicle.model, style: RavenoText.title),
                        const SizedBox(height: Gap.s),
                        Text(vehicle.summary, style: RavenoText.caption),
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
              icon: removable ? RIconType.close : RIconType.bookmark,
              semanticLabel: removable || saved
                  ? 'Remove from saved'
                  : 'Save vehicle',
              background: RavenoColors.midnight,
              color: removable || saved
                  ? RavenoColors.gold
                  : RavenoColors.ivory,
              filled: saved && !removable,
              onPressed: () => state.toggleSaved(vehicle),
            ),
          ),
        ],
      ),
    );
  }
}
