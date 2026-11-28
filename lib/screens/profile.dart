import 'package:material_ui/material_ui.dart';

import '../theme/raveno_theme.dart';
import '../widgets/common.dart';
import 'forms.dart';
import 'login.dart';
import 'shell.dart';
import 'society.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.symmetric(vertical: Gap.xl),
      children: [
        const ScreenTitle(eyebrow: 'YOUR RAVENO', title: 'A personal space.'),
        const SizedBox(height: Gap.l),
        Gutter(
          child: Text(
            'Your interests. Your conversations.\nYour next exceptional automobile.',
            style: RavenoText.body,
          ),
        ),
        const SizedBox(height: Gap.xxxl),
        Gutter(
          child: Container(
            width: double.infinity,
            color: RavenoColors.graphite,
            padding: const EdgeInsets.fromLTRB(20, 20, 20, Gap.xxxl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Welcome to RAVENO', style: RavenoText.title),
                const SizedBox(height: Gap.l),
                Text(
                  'Your private account. Your interests and conversations remain yours.',
                  style: RavenoText.body,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: Gap.xxl),
        Gutter(
          child: ChevronRow(
            title: 'Saved vehicles',
            subtitle: 'Your private shortlist',
            onTap: () => goToTab(context, Tabs.saved),
          ),
        ),
        Gutter(
          child: ChevronRow(
            title: 'Private concierge',
            subtitle: 'Discuss your requirements',
            onTap: () => goToTab(context, Tabs.concierge),
          ),
        ),
        Gutter(
          child: ChevronRow(
            title: 'Private society',
            subtitle: 'The world of RAVENO',
            onTap: () => openScreen(context, const SocietyScreen()),
          ),
        ),
        Gutter(
          child: ChevronRow(
            title: 'Enquire Privately',
            subtitle: 'Begin a private conversation',
            onTap: () => openScreen(
              context,
              const EnquiryFormScreen(kind: FormKind.enquiry),
            ),
          ),
        ),
        const SizedBox(height: Gap.xxl),
        Gutter(
          child: ChevronRow(
            title: 'Sign out',
            subtitle: 'Leave your private account',
            onTap: () => signOutAndGoToLogin(context),
          ),
        ),
      ],
    );
  }
}
