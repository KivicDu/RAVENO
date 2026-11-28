import 'package:material_ui/material_ui.dart';

import '../data/vehicle.dart';
import '../theme/raveno_theme.dart';
import '../widgets/common.dart';
import '../widgets/icons.dart';
import 'forms.dart';
import 'shell.dart';
import 'vehicle_detail.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.only(bottom: Gap.xl),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(Gap.gutter, Gap.s, Gap.l, Gap.l),
          child: Row(
            children: [
              Expanded(child: Text('RAVENO', style: RavenoText.wordmark)),
              CircleIconButton(
                icon: RIconType.profile,
                semanticLabel: 'Profile',
                background: Colors.transparent,
                onPressed: () => goToTab(context, Tabs.profile),
              ),
            ],
          ),
        ),
        const ScreenTitle(
          eyebrow: 'A PRIVATE AUTOMOTIVE SOCIETY',
          title: 'A private world of\nexceptional automobiles.',
        ),
        const SizedBox(height: Gap.xl),
        GestureDetector(
          onTap: () => openScreen(context, const VehicleDetailScreen(porsche)),
          child: Photo(
            porsche.heroImage,
            ratio: 390 / 268,
            label: porsche.fullName,
          ),
        ),
        const SizedBox(height: Gap.xl),
        Gutter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('THE CURATOR’S SELECTION', style: RavenoText.eyebrow),
              const SizedBox(height: Gap.s),
              Text(porsche.fullName, style: RavenoText.title),
              const SizedBox(height: Gap.s),
              Text(
                'A purist’s expression of performance.',
                style: RavenoText.body,
              ),
              const SizedBox(height: Gap.xl),
              PrimaryButton(
                'Request Private Viewing',
                onPressed: () => openScreen(
                  context,
                  EnquiryFormScreen(
                    kind: FormKind.viewing,
                    subject: porsche.fullName,
                  ),
                ),
              ),
              const SizedBox(height: Gap.m),
              Text(
                'Design preview · illustrative inventory',
                style: RavenoText.caption,
              ),
              const SizedBox(height: Gap.xl),
              const Divider(),
            ],
          ),
        ),
      ],
    );
  }
}
