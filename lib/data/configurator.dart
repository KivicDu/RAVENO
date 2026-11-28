import 'dart:ui';

class ConfigOption {
  const ConfigOption(this.name, this.note, {this.locked = false});

  final String name;
  final String note;
  final bool locked;
}

class ConfigGroup {
  const ConfigGroup(this.label, this.marker, this.options);

  final String label;

  /// Marker position on the preview, in the design's 390 x 267 frame.
  final Offset marker;
  final List<ConfigOption> options;
}

/// Sample options from the design. Confirm fitment before going live.
const configGroups = [
  ConfigGroup('Wheels', Offset(192, 189), [
    ConfigOption('As fitted', 'Currently on this automobile'),
    ConfigOption(
      'Satin black finish',
      'Approved for this model · fitted before handover',
    ),
    ConfigOption(
      'Forged wheel set',
      'Unavailable · compatibility not yet confirmed',
      locked: true,
    ),
  ]),
  ConfigGroup('Protection', Offset(140, 170), [
    ConfigOption('As presented', 'No added film'),
    ConfigOption('Front-end film', 'Clear film · bumper, bonnet, mirrors'),
    ConfigOption('Full-body film', 'Clear film · all painted panels'),
  ]),
  ConfigGroup('Exhaust', Offset(335, 178), [
    ConfigOption('As fitted', 'Currently on this automobile'),
    ConfigOption('Approved sport exhaust', 'Subject to local road regulations'),
    ConfigOption('Non-approved systems', 'Not offered by RAVENO', locked: true),
  ]),
  ConfigGroup('Interior', Offset(255, 125), [
    ConfigOption('As presented', 'No additions'),
    ConfigOption('Tailored floor mats', 'Matched to this model'),
    ConfigOption('Fitted luggage set', 'Matched to this model'),
  ]),
];
