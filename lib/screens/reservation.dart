import 'package:material_ui/material_ui.dart';

import '../data/vehicle.dart';
import '../theme/raveno_theme.dart';
import '../widgets/common.dart';

/// Reservation prototype. Appointment selection precedes the deposit choice.
class ReserveScreen extends StatefulWidget {
  const ReserveScreen({
    super.key,
    required this.vehicle,
    this.collector = false,
  });

  final Vehicle vehicle;
  final bool collector;

  @override
  State<ReserveScreen> createState() => _ReserveScreenState();
}

class _ReserveScreenState extends State<ReserveScreen> {
  @override
  Widget build(BuildContext context) {
    final detail = widget.collector
        ? 'One identified vehicle. A hold and a purchase are separate decisions.'
        : 'Review this exact vehicle in person before deciding what comes next.';

    return DetailScaffold(
      header: const BackHeader(label: 'PRIVATE VIEWING'),
      bottom: [
        PrimaryButton(
          'Choose a Viewing Time',
          onPressed: () =>
              openScreen(context, AppointmentScreen(vehicle: widget.vehicle)),
        ),
        const SizedBox(height: Gap.s),
        Text(
          'Choose a viewing time, then select your deposit option',
          style: RavenoText.caption,
        ),
      ],
      children: [
        const SizedBox(height: Gap.l),
        Gutter(child: Text('See it. Then decide.', style: RavenoText.headline)),
        const SizedBox(height: Gap.s),
        Gutter(
          child: Text(
            '${widget.vehicle.fullName} · $detail',
            style: RavenoText.body,
          ),
        ),
        const SizedBox(height: Gap.xxl),
        Gutter(
          child: Text('TWO DISTINCT COMMITMENTS', style: RavenoText.eyebrow),
        ),
        const SizedBox(height: Gap.m),
        const _CommitmentCard(
          title: 'Hold while you decide',
          amount: '30% of the agreed vehicle price',
          detail:
              'The vehicle is held for 15 days. This is a temporary reservation, '
              'not a purchase confirmation.',
        ),
        const SizedBox(height: Gap.s),
        const _CommitmentCard(
          title: 'Confirm your purchase',
          amount: '50–70% of the agreed vehicle price',
          detail:
              'For customers who have decided to proceed with a purchase. The '
              'exact amount and payment terms must be confirmed in writing.',
        ),
        const SizedBox(height: Gap.m),
        Gutter(
          child: Text(
            'Any refund or credit conditions must be stated in the written '
            'terms before a deposit is paid.',
            style: RavenoText.caption,
          ),
        ),
      ],
    );
  }
}

class _CommitmentCard extends StatelessWidget {
  const _CommitmentCard({
    required this.title,
    required this.amount,
    required this.detail,
  });

  final String title;
  final String amount;
  final String detail;

  @override
  Widget build(BuildContext context) {
    return Gutter(
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(Gap.l),
        decoration: BoxDecoration(
          color: RavenoColors.graphite,
          border: Border.all(color: RavenoColors.line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: RavenoText.label),
            const SizedBox(height: Gap.s),
            Text(
              amount,
              style: RavenoText.label.copyWith(color: RavenoColors.gold),
            ),
            const SizedBox(height: Gap.s),
            Text(detail, style: RavenoText.body),
          ],
        ),
      ),
    );
  }
}

class AppointmentScreen extends StatefulWidget {
  const AppointmentScreen({super.key, required this.vehicle});

  final Vehicle vehicle;

  @override
  State<AppointmentScreen> createState() => _AppointmentScreenState();
}

class _AppointmentScreenState extends State<AppointmentScreen> {
  // Sample slots from the design.
  static const _days = ['Tue 1', 'Wed 2', 'Thu 3', 'Fri 4'];
  static const _times = ['10:00', '14:00', '16:30'];
  static const _ways = ['Phone', 'WhatsApp', 'Email'];

  int _day = 1;
  int _time = 0;
  int _way = 0;
  final _contact = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _contact.dispose();
    super.dispose();
  }

  void _continue() {
    if (_contact.text.trim().isEmpty) {
      setState(() => _error = 'Enter a phone number or email.');
      return;
    }
    openScreen(
      context,
      DepositChoiceScreen(
        vehicle: widget.vehicle,
        requestedDate: '${_days[_day]} December 2026',
        requestedTime: _times[_time],
      ),
    );
  }

  Widget _choices(List<String> labels, int selected, ValueChanged<int> onPick) {
    return Gutter(
      child: Row(
        spacing: Gap.s,
        children: [
          for (final (index, label) in labels.indexed)
            Expanded(
              child: ChoiceBox(
                selected: index == selected,
                onTap: () => setState(() => onPick(index)),
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.fade,
                  softWrap: false,
                  style: RavenoText.caption.copyWith(color: RavenoColors.ivory),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _heading(String text) => Padding(
    padding: const EdgeInsets.only(top: Gap.xl, bottom: Gap.s),
    child: Gutter(child: Text(text, style: RavenoText.caption)),
  );

  @override
  Widget build(BuildContext context) {
    return DetailScaffold(
      header: const BackHeader(label: 'PRIVATE VIEWING'),
      bottom: [
        PrimaryButton('Continue to Deposit Options', onPressed: _continue),
      ],
      children: [
        const SizedBox(height: Gap.m),
        Gutter(child: Text('STEP 1 OF 3 · VIEWING', style: RavenoText.eyebrow)),
        const SizedBox(height: Gap.s),
        Gutter(child: Text('Choose your viewing.', style: RavenoText.headline)),
        const SizedBox(height: Gap.s),
        Gutter(
          child: Text(
            'Showroom details will be shared after your viewing is confirmed.',
            style: RavenoText.body,
          ),
        ),
        const SizedBox(height: Gap.s),
        Gutter(
          child: Text(
            'After choosing a time, select whether to hold the vehicle or '
            'proceed with a purchase deposit.',
            style: RavenoText.caption,
          ),
        ),
        _heading('Date · December 2026'),
        _choices(_days, _day, (i) => _day = i),
        _heading('Time · showroom local time'),
        _choices(_times, _time, (i) => _time = i),
        _heading('How should your advisor reach you?'),
        _choices(_ways, _way, (i) => _way = i),
        _heading('Phone number or email'),
        Gutter(
          child: TextField(
            controller: _contact,
            style: RavenoText.body.copyWith(color: RavenoColors.ivory),
            onChanged: (_) {
              if (_error != null) setState(() => _error = null);
            },
            decoration: InputDecoration(
              hintText: 'Your contact detail',
              errorText: _error,
            ),
          ),
        ),
      ],
    );
  }
}

enum DepositPurpose { holding, purchase }

class DepositChoiceScreen extends StatefulWidget {
  const DepositChoiceScreen({
    super.key,
    required this.vehicle,
    required this.requestedDate,
    required this.requestedTime,
  });

  final Vehicle vehicle;
  final String requestedDate;
  final String requestedTime;

  @override
  State<DepositChoiceScreen> createState() => _DepositChoiceScreenState();
}

class _DepositChoiceScreenState extends State<DepositChoiceScreen> {
  DepositPurpose? _selected;

  void _continue() {
    final purpose = _selected;
    if (purpose == null) return;

    openScreen(
      context,
      PaymentScreen(
        vehicle: widget.vehicle,
        requestedDate: widget.requestedDate,
        requestedTime: widget.requestedTime,
        purpose: purpose,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DetailScaffold(
      header: const BackHeader(label: 'CHOOSE YOUR NEXT STEP'),
      bottom: [
        PrimaryButton(
          _selected == null
              ? 'Select an Option to Continue'
              : 'Continue to Payment',
          onPressed: _selected == null ? null : _continue,
        ),
      ],
      children: [
        const SizedBox(height: Gap.l),
        Gutter(
          child: Text('STEP 2 OF 3 · DEPOSIT TYPE', style: RavenoText.eyebrow),
        ),
        const SizedBox(height: Gap.s),
        Gutter(
          child: Text(
            'How would you like to proceed?',
            style: RavenoText.headline,
          ),
        ),
        const SizedBox(height: Gap.s),
        Gutter(
          child: Text(
            'Your selected viewing time comes first. Choose the deposit that '
            'matches your decision.',
            style: RavenoText.body,
          ),
        ),
        const SizedBox(height: Gap.xl),
        _AppointmentSummary(
          vehicle: widget.vehicle,
          requestedDate: widget.requestedDate,
          requestedTime: widget.requestedTime,
        ),
        const SizedBox(height: Gap.xxl),
        Gutter(child: Text('SELECT ONE OPTION', style: RavenoText.eyebrow)),
        const SizedBox(height: Gap.m),
        _DepositPurposeCard(
          title: 'Hold while I decide',
          amount: '30% of the agreed vehicle price',
          detail:
              'The vehicle is held for 15 days. Choose this if you want time '
              'to consider before committing to buy.',
          selected: _selected == DepositPurpose.holding,
          onTap: () => setState(() => _selected = DepositPurpose.holding),
        ),
        const SizedBox(height: Gap.s),
        _DepositPurposeCard(
          title: 'I have decided to buy',
          amount: '50–70% of the agreed vehicle price',
          detail:
              'Choose this only when ready to proceed with a purchase. The '
              'exact percentage and amount are set out in the written offer.',
          selected: _selected == DepositPurpose.purchase,
          onTap: () => setState(() => _selected = DepositPurpose.purchase),
        ),
        const SizedBox(height: Gap.m),
        Gutter(
          child: Text(
            'Refund or credit conditions must be shown in the written terms '
            'before payment.',
            style: RavenoText.caption,
          ),
        ),
      ],
    );
  }
}

class _DepositPurposeCard extends StatelessWidget {
  const _DepositPurposeCard({
    required this.title,
    required this.amount,
    required this.detail,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String amount;
  final String detail;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Gap.gutter),
      child: ChoiceBox(
        alignment: Alignment.centerLeft,
        selected: selected,
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: RavenoText.label),
            const SizedBox(height: Gap.s),
            Text(
              amount,
              style: RavenoText.label.copyWith(color: RavenoColors.gold),
            ),
            const SizedBox(height: Gap.s),
            Text(detail, style: RavenoText.body),
          ],
        ),
      ),
    );
  }
}

class _AppointmentSummary extends StatelessWidget {
  const _AppointmentSummary({
    required this.vehicle,
    required this.requestedDate,
    required this.requestedTime,
  });

  final Vehicle vehicle;
  final String requestedDate;
  final String requestedTime;

  @override
  Widget build(BuildContext context) {
    return Gutter(
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(Gap.l),
        decoration: BoxDecoration(
          color: RavenoColors.graphite,
          border: Border.all(color: RavenoColors.line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(vehicle.fullName, style: RavenoText.label),
            const SizedBox(height: Gap.s),
            Text('$requestedDate · $requestedTime', style: RavenoText.body),
            const SizedBox(height: Gap.s),
            Text(
              'Requested slot · showroom confirmation pending',
              style: RavenoText.caption,
            ),
          ],
        ),
      ),
    );
  }
}

class PaymentScreen extends StatelessWidget {
  const PaymentScreen({
    super.key,
    required this.vehicle,
    required this.requestedDate,
    required this.requestedTime,
    required this.purpose,
  });

  final Vehicle vehicle;
  final String requestedDate;
  final String requestedTime;
  final DepositPurpose purpose;

  String get _depositRate => switch (purpose) {
    DepositPurpose.holding => '30% of the agreed vehicle price',
    DepositPurpose.purchase => '50–70% of the agreed vehicle price',
  };

  String get _depositDescription => switch (purpose) {
    DepositPurpose.holding =>
      'A 15-day vehicle hold. This does not confirm a purchase.',
    DepositPurpose.purchase =>
      'For a confirmed decision to buy. The exact percentage is defined in '
          'your written offer.',
  };

  @override
  Widget build(BuildContext context) {
    return DetailScaffold(
      header: const BackHeader(label: 'PAYMENT'),
      bottom: [
        const PrimaryButton('Continue to Secure Payment', onPressed: null),
        const SizedBox(height: Gap.s),
        Text(
          'Prototype only · payment is not available yet',
          textAlign: TextAlign.center,
          style: RavenoText.caption,
        ),
      ],
      children: [
        const SizedBox(height: Gap.l),
        Gutter(child: Text('STEP 3 OF 3 · PAYMENT', style: RavenoText.eyebrow)),
        const SizedBox(height: Gap.s),
        Gutter(child: Text('Review your deposit.', style: RavenoText.headline)),
        const SizedBox(height: Gap.s),
        Gutter(
          child: Text(
            'Confirm the amount and written terms before making any payment.',
            style: RavenoText.body,
          ),
        ),
        const SizedBox(height: Gap.xl),
        _AppointmentSummary(
          vehicle: vehicle,
          requestedDate: requestedDate,
          requestedTime: requestedTime,
        ),
        const SizedBox(height: Gap.xl),
        Gutter(
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(Gap.l),
            decoration: BoxDecoration(
              color: RavenoColors.graphite,
              border: Border.all(color: RavenoColors.gold),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  purpose == DepositPurpose.holding
                      ? 'VEHICLE HOLD'
                      : 'PURCHASE DEPOSIT',
                  style: RavenoText.eyebrow,
                ),
                const SizedBox(height: Gap.m),
                Text(_depositRate, style: RavenoText.label),
                const SizedBox(height: Gap.s),
                Text(_depositDescription, style: RavenoText.body),
                const SizedBox(height: Gap.l),
                const DetailRow('Vehicle price', 'Confirmed in written offer'),
                const DetailRow('Amount due', 'Calculated from final price'),
              ],
            ),
          ),
        ),
        const SizedBox(height: Gap.l),
        Gutter(
          child: Text(
            'The payment step will be enabled once RAVENO can show the exact '
            'deposit, payment method and applicable refund or credit terms.',
            style: RavenoText.caption,
          ),
        ),
      ],
    );
  }
}
