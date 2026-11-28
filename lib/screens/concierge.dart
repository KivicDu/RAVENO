import 'package:material_ui/material_ui.dart';

import '../theme/raveno_theme.dart';
import '../widgets/common.dart';
import 'forms.dart';

class ConciergeScreen extends StatelessWidget {
  const ConciergeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.symmetric(vertical: Gap.xl),
      children: [
        const ScreenTitle(
          eyebrow: 'PRIVATE CONCIERGE',
          title: 'A personal pursuit.',
        ),
        const SizedBox(height: Gap.l),
        Gutter(
          child: Text(
            'For the automobile you have in mind.\nFor the details that matter to you.',
            style: RavenoText.body,
          ),
        ),
        const SizedBox(height: Gap.xxl),
        const Gutter(
          child: Photo(
            'assets/images/porsche_interior.jpg',
            ratio: 342 / 230,
            label: 'Sports car interior',
          ),
        ),
        const SizedBox(height: Gap.xxxl),
        Gutter(
          child: Text(
            'Your next exceptional\nautomobile.',
            style: RavenoText.headline,
          ),
        ),
        const SizedBox(height: Gap.l),
        Gutter(
          child: Text(
            'Share your preferences with RAVENO.\n'
            'Begin a private conversation about sourcing\n'
            'or an automobile in the collection.',
            style: RavenoText.body,
          ),
        ),
        const SizedBox(height: Gap.xxl),
        Gutter(
          child: PrimaryButton(
            'Request Bespoke Sourcing',
            onPressed: () => openScreen(
              context,
              const EnquiryFormScreen(kind: FormKind.sourcing),
            ),
          ),
        ),
        const SizedBox(height: Gap.l),
        Gutter(
          child: SecondaryButton(
            'Enquire Privately',
            onPressed: () => openScreen(
              context,
              const EnquiryFormScreen(kind: FormKind.enquiry),
            ),
          ),
        ),
      ],
    );
  }
}
