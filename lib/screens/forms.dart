import 'package:material_ui/material_ui.dart';

import '../theme/raveno_theme.dart';
import '../widgets/common.dart';
import 'shell.dart';

enum FormKind {
  viewing(
    title: 'Request a private viewing',
    intro: 'Discuss the automobile in person.',
    action: 'Request Private Viewing',
  ),
  enquiry(
    title: 'Enquire privately',
    intro: 'An informed conversation, on your terms.',
    action: 'Enquire Privately',
  ),
  sourcing(
    title: 'A particular vision.',
    intro: 'Tell us what you are looking for.',
    action: 'Request Bespoke Sourcing',
  );

  const FormKind({
    required this.title,
    required this.intro,
    required this.action,
  });

  final String title;
  final String intro;
  final String action;
}

class EnquiryFormScreen extends StatefulWidget {
  const EnquiryFormScreen({super.key, required this.kind, this.subject});

  final FormKind kind;

  /// Name of the automobile, when the form is opened from one.
  final String? subject;

  @override
  State<EnquiryFormScreen> createState() => _EnquiryFormScreenState();
}

class _EnquiryFormScreenState extends State<EnquiryFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _subject = TextEditingController(text: widget.subject);
  final _preferences = TextEditingController();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _message = TextEditingController();

  @override
  void dispose() {
    for (final c in [_subject, _preferences, _name, _email, _message]) {
      c.dispose();
    }
    super.dispose();
  }

  String? _required(String? value) => (value == null || value.trim().isEmpty)
      ? 'This field is required.'
      : null;

  String? _validEmail(String? value) {
    final email = value?.trim() ?? '';
    return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)
        ? null
        : 'Enter a valid email address.';
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    // TODO: send the request to your backend here.
    openScreen(context, const ConfirmationScreen());
  }

  @override
  Widget build(BuildContext context) {
    final kind = widget.kind;
    final name = _Field(
      'Full name',
      _name,
      hint: 'Alex Morgan',
      validator: _required,
    );
    final email = _Field(
      'Email address',
      _email,
      hint: 'alex@example.com',
      validator: _validEmail,
      keyboard: TextInputType.emailAddress,
    );

    final fields = switch (kind) {
      FormKind.viewing => [
        _Field(
          'Automobile',
          _subject,
          hint: 'Marque and model',
          validator: _required,
        ),
        name,
        email,
        _Field(
          'Preferred timing',
          _message,
          hint: 'Please contact me to arrange',
        ),
      ],
      FormKind.enquiry => [
        _Field('Enquiry about', _subject, hint: 'A private consultation'),
        name,
        email,
        _Field(
          'Your message',
          _message,
          hint: 'I would like to discuss this automobile.',
        ),
      ],
      FormKind.sourcing => [
        _Field(
          'Marque / model',
          _subject,
          hint: 'Marque and model',
          validator: _required,
        ),
        _Field(
          'Your preferences',
          _preferences,
          hint: 'Manual · silver · exceptional condition',
        ),
        name,
        email,
      ],
    };

    // A Column (not a lazy list) keeps every field mounted for validation.
    return Form(
      key: _formKey,
      child: DetailScaffold(
        bottom: [
          PrimaryButton(kind.action, onPressed: _submit),
          const SizedBox(height: Gap.m),
          Text(
            'Prototype only · no request will be sent',
            style: RavenoText.caption,
          ),
        ],
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: Gap.l),
              Gutter(child: Text(kind.title, style: RavenoText.headline)),
              const SizedBox(height: Gap.xxxl),
              Gutter(child: Text(kind.intro, style: RavenoText.body)),
              const SizedBox(height: Gap.xl),
              Gutter(
                child: Text(
                  'SAMPLE DETAILS / PROTOTYPE WALKTHROUGH',
                  style: RavenoText.eyebrow.copyWith(fontSize: 10),
                ),
              ),
              const SizedBox(height: Gap.xl),
              ...fields,
            ],
          ),
        ],
      ),
    );
  }
}

class _Field extends StatelessWidget {
  const _Field(
    this.label,
    this.controller, {
    required this.hint,
    this.validator,
    this.keyboard,
  });

  final String label;
  final TextEditingController controller;
  final String hint;
  final FormFieldValidator<String>? validator;
  final TextInputType? keyboard;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(Gap.gutter, 0, Gap.gutter, Gap.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: RavenoText.caption),
          const SizedBox(height: Gap.s),
          TextFormField(
            controller: controller,
            validator: validator,
            keyboardType: keyboard,
            textInputAction: TextInputAction.next,
            style: RavenoText.body.copyWith(color: RavenoColors.ivory),
            decoration: InputDecoration(hintText: hint),
          ),
        ],
      ),
    );
  }
}

class ConfirmationScreen extends StatelessWidget {
  const ConfirmationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DetailScaffold(
      children: [
        const SizedBox(height: Gap.xxxl),
        Gutter(child: Text('RAVENO', style: RavenoText.wordmark)),
        const SizedBox(height: Gap.xxxl),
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
            'Your private\nconversation begins.',
            style: RavenoText.display,
          ),
        ),
        const SizedBox(height: Gap.xxxl),
        Gutter(
          child: Text(
            'Request received',
            style: RavenoText.label.copyWith(color: RavenoColors.gold),
          ),
        ),
        const SizedBox(height: Gap.l),
        Gutter(
          child: Text(
            'In the live app, RAVENO would contact you\n'
            'to discuss your requirements and agree\n'
            'the next steps privately.',
            style: RavenoText.body,
          ),
        ),
        const SizedBox(height: Gap.xxxl),
        Gutter(
          child: Container(
            width: double.infinity,
            color: RavenoColors.graphite,
            padding: const EdgeInsets.all(Gap.l),
            child: Text(
              'Prototype confirmation only.\nNo request has been sent.',
              style: RavenoText.body,
            ),
          ),
        ),
        const SizedBox(height: Gap.xxxl),
        Gutter(
          child: PrimaryButton(
            'Return to the Collection',
            onPressed: () => goToTab(context, Tabs.collection),
          ),
        ),
      ],
    );
  }
}
