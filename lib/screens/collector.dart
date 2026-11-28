import 'package:material_ui/material_ui.dart';

import '../data/vehicle.dart';
import '../theme/raveno_theme.dart';
import '../widgets/common.dart';
import 'reservation.dart';

/// Sample condition findings from the design.
class ConditionMark {
  const ConditionMark(this.title, this.position);

  final String title;

  /// Pin position in the design's 390 x 326 frame.
  final Offset position;
}

const conditionMarks = [
  ConditionMark('Stone chips, front bumper', Offset(48, 222)),
  ConditionMark('Kerb mark, front wheel', Offset(194, 212)),
  ConditionMark('Fine scratch, left door', Offset(262, 176)),
];

class CollectorScreen extends StatefulWidget {
  const CollectorScreen({super.key});

  @override
  State<CollectorScreen> createState() => _CollectorScreenState();
}

class _CollectorScreenState extends State<CollectorScreen> {
  bool _showMarks = true;
  int _active = 0;

  void _pick(int index) => setState(() {
    _active = index;
    _showMarks = true;
  });

  @override
  Widget build(BuildContext context) {
    return DetailScaffold(
      bottom: [
        LinkButton(
          'View close-up of mark ${_active + 1}',
          onPressed: () => openScreen(context, FindingScreen(_active)),
        ),
        const SizedBox(height: Gap.xs),
        PrimaryButton(
          'Reserve This Automobile',
          onPressed: () => openScreen(
            context,
            const ReserveScreen(vehicle: ferrari, collector: true),
          ),
        ),
      ],
      children: [
        Gutter(
          child: Text(
            'ONE AVAILABLE · IN OUR SHOWROOM',
            style: RavenoText.eyebrow,
          ),
        ),
        const SizedBox(height: Gap.s),
        Gutter(child: Text(ferrari.fullName, style: RavenoText.headline)),
        const SizedBox(height: Gap.m),
        AspectRatio(
          aspectRatio: 390 / 326,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final scale = constraints.maxWidth / 390;
              return Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(ferrari.threeDImage, fit: BoxFit.cover),
                  if (_showMarks)
                    for (final (index, mark) in conditionMarks.indexed)
                      Positioned(
                        left: mark.position.dx * scale - 22,
                        top: mark.position.dy * scale - 22,
                        child: _Pin(
                          number: index + 1,
                          label: mark.title,
                          active: index == _active,
                          onTap: () => _pick(index),
                        ),
                      ),
                ],
              );
            },
          ),
        ),
        const SizedBox(height: Gap.s),
        Gutter(
          child: Row(
            children: [
              // The prototype uses a still photograph; rotation needs a 3D model.
              Expanded(
                child: Text(
                  '3D preview · still photograph',
                  style: RavenoText.caption,
                ),
              ),
              ChoiceBox(
                height: 44,
                selected: false,
                onTap: () => setState(() => _showMarks = !_showMarks),
                child: Text(
                  _showMarks ? 'Hide marks' : 'Show marks',
                  style: RavenoText.caption.copyWith(color: RavenoColors.ivory),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: Gap.m),
        Gutter(
          child: Text(
            'Condition marks · sample findings',
            style: RavenoText.caption,
          ),
        ),
        const SizedBox(height: Gap.s),
        for (final (index, mark) in conditionMarks.indexed)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Gap.gutter),
            child: Material(
              color: index == _active
                  ? RavenoColors.elevated
                  : Colors.transparent,
              child: InkWell(
                onTap: () => _pick(index),
                child: Container(
                  height: 48,
                  padding: const EdgeInsets.symmetric(horizontal: Gap.m),
                  alignment: Alignment.centerLeft,
                  decoration: const BoxDecoration(
                    border: Border(
                      bottom: BorderSide(color: RavenoColors.line),
                    ),
                  ),
                  child: Text(
                    '${index + 1} · ${mark.title}',
                    style: RavenoText.caption.copyWith(
                      color: RavenoColors.ivory,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _Pin extends StatelessWidget {
  const _Pin({
    required this.number,
    required this.label,
    required this.active,
    required this.onTap,
  });

  final int number;
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: active,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox.square(
          dimension: 44,
          child: Center(
            child: Container(
              width: 26,
              height: 26,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: active ? RavenoColors.gold : RavenoColors.midnight,
                border: Border.all(color: RavenoColors.gold, width: 2),
              ),
              child: Text(
                '$number',
                style: RavenoText.caption.copyWith(
                  height: 1,
                  fontWeight: FontWeight.w600,
                  color: active ? RavenoColors.ink : RavenoColors.ivory,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class FindingScreen extends StatelessWidget {
  const FindingScreen(this.index, {super.key});

  final int index;

  @override
  Widget build(BuildContext context) {
    return DetailScaffold(
      header: BackHeader(
        label: 'MARK ${index + 1} OF ${conditionMarks.length} · SAMPLE',
      ),
      bottom: [
        SecondaryButton(
          'Return to 3D View',
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
      children: [
        const SizedBox(height: Gap.l),
        Gutter(
          child: Text(conditionMarks[index].title, style: RavenoText.headline),
        ),
        const SizedBox(height: Gap.l),
        Gutter(
          child: Container(
            height: 270,
            width: double.infinity,
            alignment: Alignment.center,
            padding: const EdgeInsets.all(Gap.xl),
            decoration: BoxDecoration(
              color: RavenoColors.graphite,
              border: Border.all(color: RavenoColors.lineStrong),
            ),
            child: Text(
              'Close-up photograph of the actual mark\nwith a scale reference, unretouched',
              textAlign: TextAlign.center,
              style: RavenoText.body,
            ),
          ),
        ),
        const SizedBox(height: Gap.m),
        // Fill these placeholders from a real inspection report.
        for (final (label, value) in const [
          ('Size', '[Measured size]'),
          ('Severity', 'Cosmetic (example)'),
          ('Recorded', '[Inspection date]'),
          ('Inspector', '[Name]'),
          ('Remedy', 'Optional, on quotation'),
        ])
          Gutter(child: DetailRow(label, value)),
      ],
    );
  }
}
