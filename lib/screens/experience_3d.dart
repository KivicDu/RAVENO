import 'package:material_ui/material_ui.dart';

import '../data/configurator.dart';
import '../data/vehicle.dart';
import '../state/app_state.dart';
import '../theme/raveno_theme.dart';
import '../widgets/common.dart';
import '../widgets/icons.dart';
import 'reservation.dart';

/// 3D viewer prototype: a photograph stands in for the real 3D model.
class View3DScreen extends StatefulWidget {
  const View3DScreen({super.key});

  @override
  State<View3DScreen> createState() => _View3DScreenState();
}

class _View3DScreenState extends State<View3DScreen> {
  double _azimuth = 32;
  double _tilt = 8;
  bool _exterior = true;

  void _rotate(DragUpdateDetails details) {
    setState(() {
      _azimuth = (_azimuth + details.delta.dx) % 360;
      _tilt = (_tilt + details.delta.dy / 2).clamp(0.0, 60.0);
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final saved = state.isSaved(porsche);

    return DetailScaffold(
      header: BackHeader(
        label: 'VIEW IN 3D',
        trailing: CircleIconButton(
          icon: RIconType.bookmark,
          semanticLabel: saved ? 'Remove from saved' : 'Save vehicle',
          color: RavenoColors.gold,
          filled: saved,
          onPressed: () => state.toggleSaved(porsche),
        ),
      ),
      bottom: [
        PrimaryButton(
          'Personalise This Automobile',
          onPressed: () => openScreen(context, const ConfigureScreen()),
        ),
        const SizedBox(height: Gap.s),
        LinkButton(
          'Reserve as presented',
          onPressed: () =>
              openScreen(context, const ReserveScreen(vehicle: porsche)),
        ),
      ],
      children: [
        // Separate axis handlers so a vertical drag here tilts the car
        // instead of scrolling the list.
        GestureDetector(
          onHorizontalDragUpdate: _rotate,
          onVerticalDragUpdate: _rotate,
          child: Container(
            height: 390,
            color: const Color(0xFF050708),
            child: Stack(
              alignment: Alignment.center,
              children: [
                if (_exterior)
                  Photo(
                    porsche.threeDImage,
                    ratio: 390 / 267,
                    label: porsche.fullName,
                  )
                else
                  Padding(
                    padding: const EdgeInsets.all(Gap.xl),
                    child: Text(
                      '360° interior\nAwaiting a scan of this exact model year',
                      textAlign: TextAlign.center,
                      style: RavenoText.body,
                    ),
                  ),
                Positioned(
                  top: Gap.m,
                  left: Gap.xl,
                  child: Text(
                    'Rotate ${_azimuth.round() % 360}° · Tilt ${_tilt.round()}°',
                    style: RavenoText.caption,
                  ),
                ),
                Positioned(
                  bottom: Gap.l,
                  child: Text(
                    'Drag sideways to rotate · up or down to tilt',
                    style: RavenoText.caption,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: Gap.m),
        Gutter(
          child: Row(
            spacing: Gap.s,
            children: [
              for (final (label, exterior) in [
                ('Exterior', true),
                ('Interior', false),
              ])
                Expanded(
                  child: ChoiceBox(
                    height: 44,
                    idleBorder: RavenoColors.line,
                    selected: _exterior == exterior,
                    onTap: () => setState(() => _exterior = exterior),
                    child: Text(label, style: RavenoText.label),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: Gap.l),
        Gutter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(porsche.model, style: RavenoText.headline),
              const SizedBox(height: Gap.s),
              Text(
                '${porsche.marque} · ${porsche.year} · ${porsche.mileage} · '
                '${porsche.transmission}',
                style: RavenoText.caption,
              ),
              const SizedBox(height: Gap.s),
              const DetailRow('Provenance and condition', 'In review'),
            ],
          ),
        ),
      ],
    );
  }
}

class ConfigureScreen extends StatefulWidget {
  const ConfigureScreen({super.key});

  @override
  State<ConfigureScreen> createState() => _ConfigureScreenState();
}

class _ConfigureScreenState extends State<ConfigureScreen> {
  int _group = 0;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final group = configGroups[_group];
    final selected = state.configuration[_group];
    final additions = state.configuration.where((i) => i > 0).length;

    return DetailScaffold(
      header: const BackHeader(label: 'PERSONALISE YOUR 911'),
      bottom: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Additions: $additions', style: RavenoText.caption),
            Text('Price on quotation', style: RavenoText.caption),
          ],
        ),
        const SizedBox(height: Gap.m),
        PrimaryButton(
          'Review Your Selection',
          onPressed: () => openScreen(context, const ReviewScreen()),
        ),
      ],
      children: [
        AspectRatio(
          aspectRatio: 390 / 267,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final scale = constraints.maxWidth / 390;
              return Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(porsche.threeDImage, fit: BoxFit.cover),
                  AnimatedPositioned(
                    duration: const Duration(milliseconds: 250),
                    left: group.marker.dx * scale - 18,
                    top: group.marker.dy * scale - 18,
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: RavenoColors.gold, width: 2),
                        color: RavenoColors.gold.withValues(alpha: 0.15),
                      ),
                    ),
                  ),
                  Positioned(
                    left: Gap.xl,
                    right: Gap.xl,
                    bottom: Gap.s,
                    child: Container(
                      color: RavenoColors.midnight,
                      padding: const EdgeInsets.symmetric(
                        horizontal: Gap.m,
                        vertical: Gap.s,
                      ),
                      child: Text(
                        'Selected: ${group.options[selected].name}',
                        style: RavenoText.caption.copyWith(
                          color: RavenoColors.ivory,
                        ),
                      ),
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
              for (final (index, item) in configGroups.indexed)
                Expanded(
                  child: InkWell(
                    onTap: () => setState(() => _group = index),
                    child: Container(
                      height: 44,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            width: 2,
                            color: index == _group
                                ? RavenoColors.gold
                                : RavenoColors.line,
                          ),
                        ),
                      ),
                      child: Text(
                        item.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: RavenoText.caption.copyWith(
                          color: index == _group
                              ? RavenoColors.ivory
                              : RavenoColors.muted,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: Gap.m),
        for (final (index, option) in group.options.indexed)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              Gap.gutter,
              0,
              Gap.gutter,
              Gap.s,
            ),
            child: ChoiceBox(
              height: 68,
              idleBorder: RavenoColors.line,
              alignment: Alignment.centerLeft,
              selected: index == selected,
              onTap: option.locked
                  ? null
                  : () => state.selectOption(_group, index),
              child: SizedBox(
                width: double.infinity,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      option.name,
                      style: RavenoText.label.copyWith(
                        color: option.locked
                            ? RavenoColors.muted
                            : RavenoColors.ivory,
                      ),
                    ),
                    const SizedBox(height: Gap.xs),
                    Text(option.note, style: RavenoText.caption),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class ReviewScreen extends StatelessWidget {
  const ReviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final configuration = AppScope.of(context).configuration;

    return DetailScaffold(
      header: const BackHeader(label: 'YOUR SELECTION'),
      bottom: [
        PrimaryButton(
          'Continue to Reservation',
          onPressed: () =>
              openScreen(context, const ReserveScreen(vehicle: porsche)),
        ),
      ],
      children: [
        const SizedBox(height: Gap.l),
        Gutter(child: Text('Composed for you.', style: RavenoText.headline)),
        const SizedBox(height: Gap.l),
        Photo(porsche.threeDImage, ratio: 390 / 230, label: porsche.fullName),
        const SizedBox(height: Gap.s),
        for (final (index, group) in configGroups.indexed)
          Gutter(
            child: DetailRow(
              group.label,
              group.options[configuration[index]].name,
            ),
          ),
        const SizedBox(height: Gap.l),
        Gutter(
          child: Text(
            'Your advisor confirms fitment, price and timing in writing before any '
            'work begins.',
            style: RavenoText.body,
          ),
        ),
      ],
    );
  }
}
