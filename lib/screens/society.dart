import 'package:material_ui/material_ui.dart';

import '../data/vehicle.dart';
import '../theme/raveno_theme.dart';
import '../widgets/common.dart';
import 'forms.dart';
import 'shell.dart';

class SocietyScreen extends StatelessWidget {
  const SocietyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.symmetric(vertical: Gap.xl),
          children: [
            const ScreenTitle(
              eyebrow: 'RAVENO / PRIVATE SOCIETY',
              title: 'For those who know.',
            ),
            const SizedBox(height: Gap.xxl),
            Photo(porsche.heroImage, ratio: 390 / 294, label: porsche.fullName),
            const SizedBox(height: Gap.xxl),
            Gutter(
              child: Text(
                'A shared appreciation.\nAn uncommon world.',
                style: RavenoText.headline,
              ),
            ),
            const SizedBox(height: Gap.l),
            Gutter(
              child: Text(
                'Engineering. Design. Heritage.\nThe enduring art of the automobile.',
                style: RavenoText.body,
              ),
            ),
            const SizedBox(height: Gap.xxl),
            const Gutter(child: Divider()),
            const SizedBox(height: Gap.xxl),
            Gutter(
              child: Text('Begin with a conversation', style: RavenoText.title),
            ),
            const SizedBox(height: Gap.l),
            Gutter(
              // The design cuts this paragraph off; confirm the final wording.
              child: Text(
                'Discover RAVENO through a private conversation.',
                style: RavenoText.body,
              ),
            ),
            const SizedBox(height: Gap.xl),
            Gutter(
              child: PrimaryButton(
                'Enquire Privately',
                onPressed: () => openScreen(
                  context,
                  const EnquiryFormScreen(kind: FormKind.enquiry),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: RavenoNavBar(
        selected: -1,
        onSelect: (tab) => goToTab(context, tab),
      ),
    );
  }
}
