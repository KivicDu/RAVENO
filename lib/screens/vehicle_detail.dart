import 'package:material_ui/material_ui.dart';

import '../data/vehicle.dart';
import '../state/app_state.dart';
import '../theme/raveno_theme.dart';
import '../widgets/common.dart';
import '../widgets/icons.dart';
import 'collector.dart';
import 'experience_3d.dart';
import 'forms.dart';

class VehicleDetailScreen extends StatelessWidget {
  const VehicleDetailScreen(this.vehicle, {super.key});

  final Vehicle vehicle;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final saved = state.isSaved(vehicle);

    return DetailScaffold(
      header: BackHeader(
        label: 'THE COLLECTION',
        trailing: CircleIconButton(
          icon: RIconType.bookmark,
          semanticLabel: saved ? 'Remove from saved' : 'Save vehicle',
          color: saved ? RavenoColors.gold : RavenoColors.ivory,
          filled: saved,
          onPressed: () => state.toggleSaved(vehicle),
        ),
      ),
      bottom: [
        PrimaryButton(
          'Request Private Viewing',
          onPressed: () => openScreen(
            context,
            EnquiryFormScreen(
              kind: FormKind.viewing,
              subject: vehicle.fullName,
            ),
          ),
        ),
        const SizedBox(height: Gap.s),
        LinkButton(
          'Enquire Privately',
          onPressed: () => openScreen(
            context,
            EnquiryFormScreen(
              kind: FormKind.enquiry,
              subject: vehicle.fullName,
            ),
          ),
        ),
      ],
      children: [
        GestureDetector(
          onTap: () => openScreen(context, GalleryScreen(vehicle)),
          child: Stack(
            children: [
              Photo(
                vehicle.heroImage,
                ratio: 390 / 294,
                label: vehicle.fullName,
              ),
              Positioned(
                right: Gap.xl,
                bottom: Gap.l,
                child: Container(
                  color: RavenoColors.midnight,
                  padding: const EdgeInsets.symmetric(
                    horizontal: Gap.m,
                    vertical: Gap.m,
                  ),
                  child: Text(
                    '1 / ${vehicle.gallery.length}  ·  Gallery',
                    style: RavenoText.caption.copyWith(
                      color: RavenoColors.ivory,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: Gap.xl),
        Gutter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(vehicle.marque.toUpperCase(), style: RavenoText.eyebrow),
              const SizedBox(height: Gap.s),
              Text(vehicle.model, style: RavenoText.headline),
              const SizedBox(height: Gap.s),
              Text(
                '${vehicle.year} · ${vehicle.colour}',
                style: RavenoText.body,
              ),
              const SizedBox(height: Gap.m),
              Text(
                'Illustrative vehicle · not live inventory',
                style: RavenoText.eyebrow,
              ),
              const SizedBox(height: Gap.xxl),
              Row(
                spacing: Gap.l,
                children: [
                  Expanded(child: _Spec(vehicle.mileageLabel, vehicle.mileage)),
                  Expanded(child: _Spec('Transmission', vehicle.transmission)),
                ],
              ),
              const SizedBox(height: Gap.l),
              // Unverified information stays unconfirmed (design content rule).
              const Row(
                spacing: Gap.l,
                children: [
                  Expanded(child: _Spec('Engine', 'To be confirmed')),
                  Expanded(child: _Spec('Condition', 'To be confirmed')),
                ],
              ),
              const SizedBox(height: Gap.xl),
              SecondaryButton(
                'View in 3D',
                onPressed: () => openScreen(
                  context,
                  vehicle.id == ferrari.id
                      ? const CollectorScreen()
                      : const View3DScreen(),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Spec extends StatelessWidget {
  const _Spec(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 76),
      color: RavenoColors.graphite,
      padding: const EdgeInsets.all(Gap.l),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: RavenoText.caption),
          const SizedBox(height: Gap.s),
          Text(value, style: RavenoText.label),
        ],
      ),
    );
  }
}

class GalleryScreen extends StatefulWidget {
  const GalleryScreen(this.vehicle, {super.key});

  final Vehicle vehicle;

  @override
  State<GalleryScreen> createState() => _GalleryScreenState();
}

class _GalleryScreenState extends State<GalleryScreen> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final shots = widget.vehicle.gallery;
    final shot = shots[_index];
    String two(int n) => n.toString().padLeft(2, '0');

    return DetailScaffold(
      children: [
        const SizedBox(height: Gap.l),
        Gutter(child: Text(widget.vehicle.model, style: RavenoText.title)),
        const SizedBox(height: Gap.m),
        Gutter(
          child: Text(
            '${shot.view.toUpperCase()} / ${two(_index + 1)} OF ${two(shots.length)}',
            style: RavenoText.eyebrow,
          ),
        ),
        const SizedBox(height: Gap.xxxl),
        // Swipe horizontally to change photograph.
        GestureDetector(
          onHorizontalDragEnd: (details) {
            final velocity = details.primaryVelocity ?? 0;
            if (velocity == 0) return;
            final next = _index + (velocity < 0 ? 1 : -1);
            if (next >= 0 && next < shots.length) setState(() => _index = next);
          },
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: KeyedSubtree(
              key: ValueKey(_index),
              child: Photo(
                shot.image,
                ratio: 390 / 328,
                label: '${widget.vehicle.fullName}, ${shot.view}',
              ),
            ),
          ),
        ),
        const SizedBox(height: Gap.xxxl),
        Gutter(child: Text(shot.caption, style: RavenoText.title)),
        const SizedBox(height: Gap.m),
        Gutter(
          child: Text(
            'Concept photography · illustrative vehicle',
            style: RavenoText.caption,
          ),
        ),
        const SizedBox(height: Gap.xxl),
        if (shots.length > 1)
          Gutter(
            child: ChevronRow(
              title:
                  'View ${shots[(_index + 1) % shots.length].view.toLowerCase()}',
              onTap: () => setState(() => _index = (_index + 1) % shots.length),
            ),
          ),
      ],
    );
  }
}
