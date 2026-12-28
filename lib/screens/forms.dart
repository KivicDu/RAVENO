import 'package:material_ui/material_ui.dart';

import '../api/api_client.dart';
import '../state/app_state.dart';
import '../theme/raveno_theme.dart';
import '../widgets/common.dart';
import 'shell.dart';

enum FormKind {
  viewing(
    title: 'Request a private viewing',
    intro: 'Discuss the automobile in person.',
    action: 'Request Private Viewing',
    apiKind: 'private_viewing',
  ),
  enquiry(
    title: 'Enquire privately',
    intro: 'An informed conversation, on your terms.',
    action: 'Enquire Privately',
    apiKind: 'private_enquiry',
  ),
  sourcing(
    title: 'A particular vision.',
    intro: 'Tell us what you are looking for.',
    action: 'Request Bespoke Sourcing',
    apiKind: 'bespoke_sourcing',
  );

  const FormKind({
    required this.title,
    required this.intro,
    required this.action,
    required this.apiKind,
  });

  final String title;
  final String intro;
  final String action;

  /// `kind` in `POST /enquiries`.
  final String apiKind;
}

class EnquiryFormScreen extends StatefulWidget {
  const EnquiryFormScreen({
    super.key,
    required this.kind,
    this.subject,
    this.workId,
  });

  final FormKind kind;

  /// Name of the automobile, when the form is opened from one.
  final String? subject;

  /// The server's id for that automobile, when it came from the API.
  final String? workId;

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

  /// One key per form, so pressing send twice stores one request.
  final _idempotencyKey = newIdempotencyKey();
  bool _sending = false;
  String? _failure;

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

  /// The body of `POST /enquiries`: each form sends only what its fields
  /// hold (see `docs/API_CONTRACT.md`).
  Map<String, Object> _request() {
    String text(TextEditingController c) => c.text.trim();
    final workId = widget.workId;
    return {
      'kind': widget.kind.apiKind,
      'subject': text(_subject),
      'name': text(_name),
      'email': text(_email),
      'workId': ?workId,
      ...switch (widget.kind) {
        // The viewing form's last field is its preferred timing.
        FormKind.viewing => {
          if (text(_message).isNotEmpty) 'preferredTiming': text(_message),
        },
        FormKind.enquiry => {'message': text(_message)},
        // The sourcing form's preferences are its message.
        FormKind.sourcing => {'message': text(_preferences)},
      },
    };
  }

  Future<void> _submit() async {
    if (_sending) return;
    if (!_formKey.currentState!.validate()) return;
    final api = AppScope.maybeRead(context)?.auth.api;
    if (api == null) {
      openScreen(context, const ConfirmationScreen());
      return;
    }

    setState(() {
      _sending = true;
      _failure = null;
    });
    try {
      await api.post(
        '/enquiries',
        _request(),
        headers: {'Idempotency-Key': _idempotencyKey},
      );
      if (!mounted) return;
      // Only a receipt from the house leads to the confirmation.
      openScreen(context, const ConfirmationScreen(sent: true));
    } on ApiException catch (error) {
      if (!mounted) return;
      final label = _labelFor(error.field);
      setState(
        () => _failure = error.message.isEmpty
            ? 'Your request could not be sent. Try again.'
            : label == null
            ? error.message
            : '$label · ${error.message}',
      );
    } on ApiUnavailable {
      if (!mounted) return;
      setState(
        () => _failure = 'The house cannot be reached. Try again shortly.',
      );
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  /// The visible label of the field the server named, so a refusal points
  /// at something the visitor can see.
  String? _labelFor(String? field) => switch ((field, widget.kind)) {
    ('subject', FormKind.viewing) => 'Automobile',
    ('subject', FormKind.enquiry) => 'Enquiry about',
    ('subject', FormKind.sourcing) => 'Marque / model',
    ('message', FormKind.sourcing) => 'Your preferences',
    ('message', _) => 'Your message',
    ('preferredTiming', _) => 'Preferred timing',
    ('name', _) => 'Full name',
    ('email', _) => 'Email address',
    _ => null,
  };

  @override
  Widget build(BuildContext context) {
    final kind = widget.kind;
    final live = AppScope.maybeOf(context)?.auth.usesServer ?? false;
    final failure = _failure;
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
          PrimaryButton(
            _sending ? 'Sending…' : kind.action,
            onPressed: _sending ? null : _submit,
          ),
          if (failure != null) ...[
            const SizedBox(height: Gap.m),
            Text(
              failure,
              style: RavenoText.caption.copyWith(color: RavenoColors.error),
            ),
          ] else if (!live) ...[
            const SizedBox(height: Gap.m),
            Text(
              'Prototype only · no request will be sent',
              style: RavenoText.caption,
            ),
          ],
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
              if (!live) ...[
                Gutter(
                  child: Text(
                    'SAMPLE DETAILS / PROTOTYPE WALKTHROUGH',
                    style: RavenoText.eyebrow.copyWith(fontSize: 10),
                  ),
                ),
                const SizedBox(height: Gap.xl),
              ],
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
  const ConfirmationScreen({super.key, this.sent = false});

  /// True when the server returned a receipt; false for the local prototype.
  final bool sent;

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
            sent
                ? 'RAVENO will contact you\n'
                      'to discuss your requirements and agree\n'
                      'the next steps privately.'
                : 'In the live app, RAVENO would contact you\n'
                      'to discuss your requirements and agree\n'
                      'the next steps privately.',
            style: RavenoText.body,
          ),
        ),
        const SizedBox(height: Gap.xxxl),
        if (!sent) ...[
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
        ],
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
