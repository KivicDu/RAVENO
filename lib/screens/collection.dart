import 'package:material_ui/material_ui.dart';

import '../data/exhibition.dart';
import '../theme/raveno_theme.dart';
import '../widgets/icons.dart';
import 'index_room.dart';
import 'wing.dart';

const _quiet = Color(0xA6F1EDE4);
const _hairline = Color(0x14F1EDE4);
const _tierStyle = TextStyle(
  fontFamily: 'Inter',
  fontSize: 11,
  height: 16 / 11,
  fontWeight: FontWeight.w500,
  color: RavenoColors.gold,
);
const _noteStyle = TextStyle(
  fontFamily: 'Inter',
  fontSize: 12,
  height: 17 / 12,
  fontWeight: FontWeight.w400,
  color: _quiet,
);
const _nameStyle = TextStyle(
  fontFamily: 'Inter',
  fontSize: 15,
  height: 20 / 15,
  fontWeight: FontWeight.w500,
  color: Color(0xFFF1EDE4),
);
const _lineStyle = TextStyle(
  fontFamily: 'Inter',
  fontSize: 12,
  height: 17 / 12,
  fontWeight: FontWeight.w400,
  color: _quiet,
);

/// The vestibule: three landings, seventeen doors, one house. No title, no
/// search field, no inventory language — you see where you can go before you
/// choose a room.
class CollectionScreen extends StatelessWidget {
  const CollectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: RavenoColors.ground,
      child: ListView(
        key: const Key('vestibule'),
        padding: const EdgeInsets.only(bottom: Gap.xl),
        children: [
          const _IndexBar(),
          for (final tier in tiers) ...[
            _TierHeading(tier: tier),
            for (final marque in marquesIn(tier)) _Door(marque: marque),
          ],
        ],
      ),
    );
  }
}

class _IndexBar extends StatelessWidget {
  const _IndexBar();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: Align(
        alignment: Alignment.centerRight,
        child: Padding(
          padding: const EdgeInsets.only(right: Gap.m),
          child: Semantics(
            button: true,
            label: 'Index',
            child: Material(
              color: Colors.transparent,
              child: InkResponse(
                key: const Key('index-open'),
                onTap: () => openRoom(context, const IndexRoom()),
                radius: 22,
                child: const SizedBox(
                  width: 44,
                  height: 44,
                  child: Center(
                    child: RIcon(RIconType.search, size: 17, color: _quiet),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TierHeading extends StatelessWidget {
  const _TierHeading({required this.tier});

  final MarqueTier tier;

  @override
  Widget build(BuildContext context) {
    final count = marquesIn(tier).length.toString().padLeft(2, '0');
    final label = switch (tier) {
      MarqueTier.supercar => 'SUPERCARS',
      MarqueTier.hypercar => 'HYPERCARS',
      MarqueTier.boutique => 'BOUTIQUE',
    };
    final note = switch (tier) {
      MarqueTier.supercar => 'The road car, distilled.',
      MarqueTier.hypercar => 'Engineering as sculpture.',
      MarqueTier.boutique => 'Held for a small circle. Open on this device.',
    };

    return Container(
      decoration: const BoxDecoration(
        border: Border(
          top: BorderSide(color: _hairline),
          bottom: BorderSide(color: _hairline),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(Gap.gutter, 20, Gap.gutter, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(label, style: _tierStyle),
              const Spacer(),
              Text(count, style: _noteStyle),
            ],
          ),
          const SizedBox(height: 4),
          Text(note, style: _noteStyle),
        ],
      ),
    );
  }
}

/// One way in. When the archive holds a photograph, the doorway crops it and
/// the name sits on a scrim. When it holds only a crest, the crest itself is
/// the image — no car is borrowed from another marque to fill the gap.
class _Door extends StatelessWidget {
  const _Door({required this.marque});

  final Marque marque;

  @override
  Widget build(BuildContext context) {
    final image = marque.doorImage;
    return Semantics(
      button: true,
      label: 'Enter ${marque.name}',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          key: Key('door-${marque.name}'),
          onTap: () => openRoom(context, MarqueScreen(marque: marque)),
          splashFactory: NoSplash.splashFactory,
          highlightColor: const Color(0x0AFFFFFF),
          child: image != null
              ? _PhotoDoor(marque: marque, image: image)
              : _CrestDoor(marque: marque),
        ),
      ),
    );
  }
}

class _PhotoDoor extends StatelessWidget {
  const _PhotoDoor({required this.marque, required this.image});

  final Marque marque;
  final String image;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 180,
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: _hairline)),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(image, fit: BoxFit.cover, semanticLabel: marque.name),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0x00050607),
                  Color(0xB3050607),
                  Color(0xFF050607),
                ],
                stops: [0.12, 0.62, 1.0],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(Gap.gutter, 0, Gap.gutter, 18),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _Crest(marque: marque, size: 18),
                    const SizedBox(width: 10),
                    Text(marque.name, style: _nameStyle),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  marque.line,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: _lineStyle,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CrestDoor extends StatelessWidget {
  const _CrestDoor({required this.marque});

  final Marque marque;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 140,
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: _hairline)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: Gap.gutter),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Crest(marque: marque, size: 46),
          const SizedBox(height: 12),
          Text(marque.name, style: _nameStyle),
          if (marque.tier == MarqueTier.boutique) ...[
            const SizedBox(height: 4),
            const Text('BY INVITATION', style: _tierStyle),
          ],
        ],
      ),
    );
  }
}

class _Crest extends StatelessWidget {
  const _Crest({required this.marque, required this.size});

  final Marque marque;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      marque.logo,
      width: size,
      height: size,
      fit: BoxFit.contain,
      excludeFromSemantics: true,
      color: marque.preserveLogoColor ? null : RavenoColors.ivory,
      colorBlendMode: marque.preserveLogoColor ? null : BlendMode.srcIn,
    );
  }
}
