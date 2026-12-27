import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';

import '../data/exhibition.dart';
import '../state/app_state.dart';
import '../theme/raveno_theme.dart';
import '../widgets/common.dart';
import '../widgets/icons.dart';
import '../widgets/ornament.dart';
import 'index_room.dart';
import 'wing.dart';

const _quiet = Color(0xA6F1EDE4);
const _hairline = Color(0x1FF1EDE4);
const _glassEdge = Color(0x2EF1EDE4);
const _glassTop = Color(0x5CF1EDE4);
const _radius = BorderRadius.all(Radius.circular(10));
const _nameStyle = TextStyle(
  fontFamily: 'Inter',
  fontSize: 15,
  height: 20 / 15,
  fontWeight: FontWeight.w500,
  color: Color(0xFFF1EDE4),
);

const _fieldStyle = TextStyle(
  fontFamily: 'Inter',
  fontSize: 13,
  height: 18 / 13,
  fontWeight: FontWeight.w400,
  color: _quiet,
);

enum _CollectionView { door, grid }

/// The vestibule: the open collection alphabetically, then the private landing
/// for an invited account. No title, no inventory language — you see where you
/// can go before you choose a room. A public account does not see the private
/// landing at all.
class CollectionScreen extends StatefulWidget {
  const CollectionScreen({super.key});

  @override
  State<CollectionScreen> createState() => _CollectionScreenState();
}

class _CollectionScreenState extends State<CollectionScreen> {
  _CollectionView _view = _CollectionView.door;

  void _openIndex() {
    FocusManager.instance.primaryFocus?.unfocus();
    openRoom(context, const IndexRoom());
  }

  void _toggleView() {
    setState(() {
      _view = _view == _CollectionView.door
          ? _CollectionView.grid
          : _CollectionView.door;
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final open = state.openMarques;
    final boutique = state.privateMarques;
    final status = state.collectionStatus;

    return ColoredBox(
      color: RavenoColors.ground,
      child: ListView(
        key: const Key('vestibule'),
        padding: const EdgeInsets.only(bottom: Gap.xl),
        children: [
          _CollectionBar(
            view: _view,
            onSearch: _openIndex,
            onToggle: _toggleView,
          ),
          if (status != CollectionStatus.ready && open.isEmpty)
            _CollectionNotice(
              failed: status == CollectionStatus.failed,
              onRetry: state.ensureSession,
            )
          else if (_view == _CollectionView.door)
            _MarqueStack(marques: open)
          else
            _GridSection(marques: open),
          if (boutique.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(Gap.l, Gap.xxl, Gap.l, 0),
              child: _BoutiqueSection(marques: boutique, view: _view),
            ),
        ],
      ),
    );
  }
}

/// Shown only while the server's collection is on its way, or when it could
/// not be fetched. One quiet sentence, and a way to try again.
class _CollectionNotice extends StatelessWidget {
  const _CollectionNotice({required this.failed, required this.onRetry});

  final bool failed;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      key: const Key('collection-notice'),
      padding: const EdgeInsets.fromLTRB(Gap.l, Gap.xl, Gap.l, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            failed
                ? 'The collection could not be reached.'
                : 'Opening the collection…',
            style: _fieldStyle,
          ),
          if (failed) ...[
            const SizedBox(height: Gap.s),
            TextButton(
              onPressed: onRetry,
              style: TextButton.styleFrom(
                minimumSize: const Size(44, 44),
                padding: EdgeInsets.zero,
                foregroundColor: RavenoColors.gold,
                textStyle: _fieldStyle.copyWith(color: RavenoColors.gold),
              ),
              child: const Text('Try again'),
            ),
          ],
        ],
      ),
    );
  }
}

/// One search bar runs the width of the landing and carries its magnifier at
/// the far right; tapping anywhere on it opens the Index. The view control sits
/// beside it, like the controls on a vitrine.
class _CollectionBar extends StatelessWidget {
  const _CollectionBar({
    required this.view,
    required this.onSearch,
    required this.onToggle,
  });

  final _CollectionView view;
  final VoidCallback onSearch;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final grid = view == _CollectionView.grid;

    return Padding(
      padding: const EdgeInsets.fromLTRB(Gap.l, Gap.m, Gap.l, Gap.l),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              button: true,
              label: 'Search the collection',
              excludeSemantics: true,
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  key: const Key('index-open'),
                  onTap: onSearch,
                  borderRadius: _radius,
                  splashFactory: NoSplash.splashFactory,
                  highlightColor: const Color(0x0AFFFFFF),
                  child: Container(
                    height: 44,
                    padding: const EdgeInsets.only(left: Gap.m, right: Gap.m),
                    decoration: BoxDecoration(
                      borderRadius: _radius,
                      border: Border.all(color: _hairline),
                      color: const Color(0x0AF1EDE4),
                    ),
                    child: Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Search the collection',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: _fieldStyle,
                          ),
                        ),
                        const SizedBox(width: Gap.s),
                        const RIcon(RIconType.search, size: 17, color: _quiet),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: Gap.s),
          _BarButton(
            key: const Key('collection-view-toggle'),
            label: grid
                ? 'Two-column grid view. Switch to large doors.'
                : 'Large door view. Switch to a two-column grid.',
            icon: grid ? RIconType.grid : RIconType.rows,
            active: grid,
            onTap: onToggle,
          ),
        ],
      ),
    );
  }
}

class _BarButton extends StatelessWidget {
  const _BarButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onTap,
    this.active = false,
  });

  final String label;
  final RIconType icon;
  final VoidCallback onTap;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: Material(
        color: Colors.transparent,
        child: InkResponse(
          onTap: onTap,
          radius: 22,
          child: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              borderRadius: _radius,
              border: Border.all(
                color: active ? const Color(0x59C8B28B) : _hairline,
              ),
              color: active ? const Color(0x12C8B28B) : const Color(0x08050607),
            ),
            child: Center(
              child: RIcon(
                icon,
                size: 17,
                color: active ? RavenoColors.gold : _quiet,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The private landing is a quiet, unboxed section of the vestibule: one R
/// monogram, the word `PRIVATE`, then the six doors. No frame, glow, corner
/// ticks or closing label. A public account never reaches this widget.
class _BoutiqueSection extends StatelessWidget {
  const _BoutiqueSection({required this.marques, required this.view});

  final List<Marque> marques;
  final _CollectionView view;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const Key('boutique-section'),
      padding: const EdgeInsets.only(top: Gap.xl),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: _hairline)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Center(child: RavenoMonogram(size: 44)),
          const SizedBox(height: Gap.m),
          Semantics(
            header: true,
            child: const Text(
              'PRIVATE',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Cormorant',
                fontSize: 34,
                height: 1,
                fontWeight: FontWeight.w500,
                letterSpacing: 5,
                color: RavenoColors.ivory,
              ),
            ),
          ),
          const SizedBox(height: Gap.xl),
          if (view == _CollectionView.door)
            _MarqueStack(marques: marques, inset: 0)
          else
            _GridSection(marques: marques, inset: 0),
        ],
      ),
    );
  }
}

/// One way in, in large-door mode. Photography softens behind the mark; a
/// single sheet of glass covers the whole frame rather than sitting inside it.
class _Door extends StatelessWidget {
  const _Door({required this.marque});

  final Marque marque;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Enter ${marque.name}',
      excludeSemantics: true,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          key: Key('door-${marque.name}'),
          onTap: () => openRoom(context, MarqueScreen(marque: marque)),
          splashFactory: NoSplash.splashFactory,
          highlightColor: const Color(0x0AFFFFFF),
          child: _DoorFrame(marque: marque, image: marque.doorImage),
        ),
      ),
    );
  }
}

class _DoorFrame extends StatelessWidget {
  const _DoorFrame({required this.marque, this.image});

  final Marque marque;
  final String? image;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 180,
      child: ClipRRect(
        borderRadius: _radius,
        child: Stack(
          fit: StackFit.expand,
          children: [
            _DoorImage(image: image, blur: 6, cacheWidth: 1080),
            const ColoredBox(color: Color(0x80050607)),
            _GlassSheet(
              sigma: 12,
              child: Center(child: _DoorMark(marque: marque)),
            ),
          ],
        ),
      ),
    );
  }
}

class _MarqueStack extends StatelessWidget {
  const _MarqueStack({required this.marques, this.inset = Gap.l});

  final List<Marque> marques;
  final double inset;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final marque in marques)
          Padding(
            padding: EdgeInsets.fromLTRB(inset, 0, inset, Gap.m),
            child: _Door(marque: marque),
          ),
      ],
    );
  }
}

/// One square pane in the two-column landing. No name, no line: only the
/// marque mark on a blurred photograph under glass.
class _GridSection extends StatelessWidget {
  const _GridSection({required this.marques, this.inset = Gap.l});

  final List<Marque> marques;
  final double inset;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final inner = constraints.maxWidth - inset * 2;
        final cell = (inner - Gap.m) / 2;

        return Padding(
          padding: EdgeInsets.fromLTRB(inset, 0, inset, Gap.m),
          child: Wrap(
            spacing: Gap.m,
            runSpacing: Gap.m,
            children: [
              for (final marque in marques)
                SizedBox(
                  width: cell,
                  height: cell,
                  child: _GridDoor(marque: marque),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _GridDoor extends StatelessWidget {
  const _GridDoor({required this.marque});

  final Marque marque;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Enter ${marque.name}',
      excludeSemantics: true,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          key: Key('door-${marque.name}'),
          onTap: () => openRoom(context, MarqueScreen(marque: marque)),
          splashFactory: NoSplash.splashFactory,
          highlightColor: const Color(0x0AFFFFFF),
          child: ClipRRect(
            borderRadius: _radius,
            child: Stack(
              fit: StackFit.expand,
              children: [
                _DoorImage(image: marque.doorImage, blur: 8, cacheWidth: 720),
                const ColoredBox(color: Color(0x80050607)),
                _GlassSheet(
                  sigma: 14,
                  child: Center(child: _GridMark(marque: marque)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DoorImage extends StatelessWidget {
  const _DoorImage({
    required this.image,
    required this.blur,
    required this.cacheWidth,
  });

  final String? image;
  final double blur;
  final int cacheWidth;

  @override
  Widget build(BuildContext context) {
    final image = this.image;
    if (image == null) {
      return const ColoredBox(color: Color(0xFF0B0E10));
    }

    return ImageFiltered(
      imageFilter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
      child: archiveImage(
        image,
        fit: BoxFit.cover,
        excludeFromSemantics: true,
        cacheWidth: cacheWidth,
      ),
    );
  }
}

/// A full-frame pane: one lit top edge, a hairline border and the faintest
/// ivory wash. The photograph remains visible at the edges but is blurred a
/// second time behind the mark.
class _GlassSheet extends StatelessWidget {
  const _GlassSheet({required this.child, required this.sigma});

  final Widget child;
  final double sigma;

  @override
  Widget build(BuildContext context) {
    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: _radius,
          border: Border.all(color: _glassEdge),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0x1AF1EDE4), Color(0x08F1EDE4), Color(0x12F1EDE4)],
            stops: [0, 0.55, 1],
          ),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            child,
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: IgnorePointer(
                child: Container(height: 1, color: _glassTop),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DoorMark extends StatelessWidget {
  const _DoorMark({required this.marque});

  final Marque marque;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 170, maxHeight: 56),
          child: archiveImage(
            marque.logo,
            height: 56,
            fit: BoxFit.contain,
            excludeFromSemantics: true,
            color: marque.preserveLogoColor ? null : RavenoColors.ivory,
            colorBlendMode: marque.preserveLogoColor ? null : BlendMode.srcIn,
          ),
        ),
        const SizedBox(height: 12),
        Text(marque.name, textAlign: TextAlign.center, style: _nameStyle),
      ],
    );
  }
}

class _GridMark extends StatelessWidget {
  const _GridMark({required this.marque});

  final Marque marque;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 102, maxHeight: 46),
      child: archiveImage(
        marque.logo,
        height: 46,
        fit: BoxFit.contain,
        excludeFromSemantics: true,
        color: marque.preserveLogoColor ? null : RavenoColors.ivory,
        colorBlendMode: marque.preserveLogoColor ? null : BlendMode.srcIn,
      ),
    );
  }
}
