import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';

import '../data/vehicle.dart';
import '../theme/raveno_theme.dart';
import '../widgets/common.dart';
import '../widgets/fluid_field.dart';
import 'forms.dart';
import 'vehicle_detail.dart';

const _ivory = Color(0xFFF1EDE4);
const _bronze = Color(0xFFC8B28B);

/// Four supplied clips play in order, then return to the first. The stills are
/// frames from the same clips and only bridge a decoder failure or a reload.
const _clips = [
  'assets/videos/Car_sideface.mp4',
  'assets/videos/Car_behindlightface.mp4',
  'assets/videos/Car_backface.mp4',
  'assets/videos/Car_highface.mp4',
];
const _posters = [
  'assets/images/hero_poster.png',
  'assets/images/hero_frame_rear_light.png',
  'assets/images/hero_frame_back.png',
  'assets/images/hero_frame_high.png',
];
const _logos = 'assets/logos';

/// House colours for each marque: a dark-dominant base and a quiet secondary
/// tone. They feed the Fluid Field behind each collection card; black stays
/// the ground so the cards never read as bright advertising tiles.
const _porscheBase = Color(0xFF8E1B2E);
const _porscheAccent = Color(0xFFC8B28B);
const _ferrariBase = Color(0xFFB00016);
const _ferrariAccent = Color(0xFFE0A83C);
const _lamborghiniBase = Color(0xFF005A34);
const _lamborghiniAccent = Color(0xFFC8B28B);
const _mclarenBase = Color(0xFFD26100);
const _mclarenAccent = Color(0xFFEADFCB);
const _astonBase = Color(0xFF004225);
const _astonAccent = Color(0xFFC8B28B);
const _maseratiBase = Color(0xFF003B71);
const _maseratiAccent = Color(0xFFC8B28B);
const _bugattiBase = Color(0xFF0033A0);
const _bugattiAccent = Color(0xFFB00020);
const _koenigseggBase = Color(0xFF6E1F2A);
const _koenigseggAccent = Color(0xFFC8B28B);
const _paganiBase = Color(0xFF7A0018);
const _paganiAccent = Color(0xFFC8B28B);
const _rimacBase = Color(0xFF0047AB);
const _rimacAccent = Color(0xFF00A8E8);
const _zenvoBase = Color(0xFF6B2B1A);
const _zenvoAccent = Color(0xFFD46A2B);
const _hennesseyBase = Color(0xFF74161C);
const _hennesseyAccent = Color(0xFFC8B28B);

const _monogramStyle = TextStyle(
  fontFamily: 'Cormorant',
  fontSize: 96,
  fontWeight: FontWeight.w500,
  height: 1,
);

/// The only dials needed to tune Home for a device family.
///
/// [useDeviceRatio] is on: the frame follows the ratio of the *visible* app
/// viewport — screen minus safe area and bottom navigation — so the monogram
/// never falls below the fold. Flip it to false, then set [ratio], for a fixed
/// 9:16 frame on every device.
abstract final class HomeFrameMetrics {
  static const double ratio = 9 / 16;
  static const bool useDeviceRatio = true;

  /// Fractions of the viewport the frame may occupy before the ratio is
  /// applied. 1 means edge-to-edge width and the tallest possible frame.
  static const double widthFill = 1.0;
  static const double heightFill = 1.0;

  /// One ground colour for the film's lower scrim, the frame surrounds and
  /// the collection fields. Three near-blacks produced a visible seam.
  static const ground = RavenoColors.ground;

  /// No empty runway between the film and the marque register: the collection
  /// starts on the exact pixel where the film ends.
  static const double chapterGap = 0.0;

  /// A short, unlit breath before the gallery. The last Fluid Field dissolves
  /// into this ground, then the first photograph rises out of the same colour.
  static const double galleryThreshold = Gap.xl;
}

class _Marque {
  const _Marque({
    required this.name,
    required this.logo,
    required this.base,
    required this.accent,
    this.preserveLogoColor = false,
    this.vehicle,
  });

  final String name;
  final String logo;
  final Color base;
  final Color accent;

  /// Coloured crests keep their supplied palette. Black wordmarks and dark
  /// monochrome marks are tinted ivory so they survive the dark field.
  final bool preserveLogoColor;
  final Vehicle? vehicle;
}

/// Only marques with an officially supplied logo are indexed. Marques without
/// prototype inventory lead to sourcing, never to another marque's car.
const _marques = <_Marque>[
  _Marque(
    name: 'Porsche',
    logo: '$_logos/SuperCar/Porsche/porsche-logo-2014-full.png',
    base: _porscheBase,
    accent: _porscheAccent,
    preserveLogoColor: true,
    vehicle: porsche,
  ),
  _Marque(
    name: 'Ferrari',
    logo: '$_logos/SuperCar/Ferrari/ferrari-logo-2002-wordmark.png',
    base: _ferrariBase,
    accent: _ferrariAccent,
    vehicle: ferrari,
  ),
  _Marque(
    name: 'Lamborghini',
    logo: '$_logos/SuperCar/Lamborghini/lamborghini-logo-1998-wordmark.png',
    base: _lamborghiniBase,
    accent: _lamborghiniAccent,
  ),
  _Marque(
    name: 'McLaren',
    logo: '$_logos/SuperCar/McLaren/mclaren-logo-2018.png',
    base: _mclarenBase,
    accent: _mclarenAccent,
  ),
  _Marque(
    name: 'Aston Martin',
    logo: '$_logos/SuperCar/Aston Martin/aston-martin-logo-2021.png',
    base: _astonBase,
    accent: _astonAccent,
  ),
  _Marque(
    name: 'Maserati',
    logo: '$_logos/SuperCar/Maserati/maserati-logo-2020.png',
    base: _maseratiBase,
    accent: _maseratiAccent,
  ),
  _Marque(
    name: 'Bugatti',
    logo: '$_logos/HyperCar/Bugatti/bugatti-logo-2022.png',
    base: _bugattiBase,
    accent: _bugattiAccent,
  ),
  _Marque(
    name: 'Koenigsegg',
    logo: '$_logos/HyperCar/Koenigsegg/koenigsegg-logo-2020.png',
    base: _koenigseggBase,
    accent: _koenigseggAccent,
  ),
  _Marque(
    name: 'Pagani',
    logo: '$_logos/HyperCar/Pagani/pagani-logo-2005.png',
    base: _paganiBase,
    accent: _paganiAccent,
  ),
  _Marque(
    name: 'Rimac',
    logo: '$_logos/HyperCar/Rimac/rimac-logo-2018.png',
    base: _rimacBase,
    accent: _rimacAccent,
  ),
  _Marque(
    name: 'Zenvo',
    logo: '$_logos/Boutique/Zenvo/zenvo-logo-2009.png',
    base: _zenvoBase,
    accent: _zenvoAccent,
    preserveLogoColor: true,
  ),
  _Marque(
    name: 'Hennessey',
    logo: '$_logos/Boutique/Hennessey/hennessey-logo-2021.png',
    base: _hennesseyBase,
    accent: _hennesseyAccent,
    preserveLogoColor: true,
  ),
];

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  final _scroll = ScrollController();
  final _scrollValue = ValueNotifier<double>(0);
  final _marquePages = PageController(viewportFraction: 1);

  late final AnimationController _breath = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 14),
  )..repeat(reverse: true);

  /// Wall-clock-like driver for the collection fields. Multiplying its value
  /// by 600 turns it into seconds, so the noise moves on its own instead of
  /// only changing when another card is selected.
  late final AnimationController _fieldClock = AnimationController(
    vsync: this,
    duration: const Duration(minutes: 10),
  )..repeat();

  VideoPlayerController? _video;
  VoidCallback? _videoListener;
  Timer? _fallbackTimer;
  int _clipIndex = 0;
  bool _videoReady = false;
  bool _advancing = false;
  bool _disposed = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _scroll.addListener(() => _scrollValue.value = _scroll.offset);
    // If the native player is unavailable, still let the four real frames
    // rotate so the entrance never freezes on one image.
    _fallbackTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (_disposed || !mounted || _videoReady) return;
      setState(() => _clipIndex = (_clipIndex + 1) % _clips.length);
    });
    _prepareVideo(_clipIndex);
  }

  Future<void> _prepareVideo(int index) async {
    final controller = VideoPlayerController.asset(_clips[index]);
    _video = controller;
    if (!mounted) return;
    setState(() => _videoReady = false);

    late final VoidCallback listener;
    listener = () => _videoTick(controller, listener);
    _videoListener = listener;
    controller.addListener(listener);

    try {
      await controller.initialize();
      if (_disposed || _video != controller || !mounted) return;
      // Show the decoded frame immediately; autoplay may still be blocked.
      setState(() => _videoReady = true);
      await controller.setLooping(false);
      await controller.play();
    } catch (_) {
      // No platform player in widget tests. The matching still remains.
    }
  }

  void _videoTick(VideoPlayerController controller, VoidCallback listener) {
    if (_disposed || !mounted || _video != controller) return;
    if (controller.value.hasError || controller.value.isCompleted) {
      _advance(controller, listener);
      return;
    }
    setState(() {});
  }

  void _advance(VideoPlayerController controller, VoidCallback listener) {
    if (_advancing) return;
    _advancing = true;
    Future<void>.microtask(() async {
      if (_disposed) return;
      controller.removeListener(listener);
      if (_videoListener == listener) _videoListener = null;
      await controller.pause();
      controller.dispose();
      if (_video == controller) _video = null;
      _clipIndex = (_clipIndex + 1) % _clips.length;
      if (mounted) setState(() => _videoReady = false);
      await _prepareVideo(_clipIndex);
      _advancing = false;
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final controller = _video;
    if (controller == null || !controller.value.isInitialized) return;
    if (state == AppLifecycleState.resumed) {
      controller.play();
    } else {
      controller.pause();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    WidgetsBinding.instance.removeObserver(this);
    _fallbackTimer?.cancel();
    final listener = _videoListener;
    if (listener != null) _video?.removeListener(listener);
    _video?.dispose();
    _scroll.dispose();
    _scrollValue.dispose();
    _marquePages.dispose();
    _breath.dispose();
    _fieldClock.dispose();
    super.dispose();
  }

  void _openMarque(_Marque marque) {
    final vehicle = marque.vehicle;
    if (vehicle != null) {
      openScreen(context, VehicleDetailScreen(vehicle));
      return;
    }
    openScreen(
      context,
      EnquiryFormScreen(kind: FormKind.sourcing, subject: marque.name),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: HomeFrameMetrics.ground,
      body: CustomScrollView(
        controller: _scroll,
        slivers: [
          SliverLayoutBuilder(
            builder: (context, sliver) {
              final viewport = sliver.viewportMainAxisExtent;
              return SliverToBoxAdapter(
                child: _RatioFrame(
                  frameKey: const Key('hero-frame'),
                  viewportHeight: viewport,
                  child: _Hero(
                    height: _frameHeight(context, viewport),
                    scroll: _scrollValue,
                    breath: _breath,
                    clipIndex: _clipIndex,
                    video: _videoReady ? _video : null,
                  ),
                ),
              );
            },
          ),
          SliverLayoutBuilder(
            builder: (context, sliver) {
              return SliverToBoxAdapter(
                child: _RatioFrame(
                  frameKey: const Key('collection-frame'),
                  viewportHeight: sliver.viewportMainAxisExtent,
                  child: _CollectionFrame(
                    controller: _marquePages,
                    clock: _fieldClock,
                    onOpen: _openMarque,
                  ),
                ),
              );
            },
          ),
          SliverToBoxAdapter(
            child: SizedBox(
              key: const Key('gallery-threshold'),
              height: HomeFrameMetrics.galleryThreshold,
              child: const ColoredBox(color: HomeFrameMetrics.ground),
            ),
          ),
          SliverLayoutBuilder(
            builder: (context, sliver) {
              return SliverToBoxAdapter(
                child: _Gallery(
                  scroll: _scrollValue,
                  viewportHeight: sliver.viewportMainAxisExtent,
                ),
              );
            },
          ),
          const SliverToBoxAdapter(child: SizedBox(height: Gap.xxxl)),
        ],
      ),
    );
  }
}

/// Frame height is derived from the visible scroll viewport, not the physical
/// screen. `Shell` already removes the safe area and the bottom navigation, so
/// using `MediaQuery.size.height` here pushed the monogram below the fold.
double _frameHeight(BuildContext context, double viewportHeight) {
  final view = MediaQuery.sizeOf(context);
  final ratio = HomeFrameMetrics.useDeviceRatio
      ? view.width / viewportHeight
      : HomeFrameMetrics.ratio;
  return math.min(
        view.width * HomeFrameMetrics.widthFill,
        viewportHeight * HomeFrameMetrics.heightFill * ratio,
      ) /
      ratio;
}

/// A strict ratio window. Everything inside it — film, monogram, collection
/// cards — is clipped to the same frame; the surrounding page stays on one
/// ground colour so there is no hard seam between chapters.
class _RatioFrame extends StatelessWidget {
  const _RatioFrame({
    this.frameKey,
    required this.viewportHeight,
    required this.child,
  });

  final Key? frameKey;
  final double viewportHeight;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth * HomeFrameMetrics.widthFill;
        final height = _frameHeight(context, viewportHeight);
        return SizedBox(
          key: frameKey,
          width: width,
          height: height,
          child: ClipRect(child: child),
        );
      },
    );
  }
}

/// One moving film frame with one still mark in its bottom-left corner. The R
/// has no reveal, no parallax and no fade — it leaves only when its frame does.
class _Hero extends StatelessWidget {
  const _Hero({
    required this.height,
    required this.scroll,
    required this.breath,
    required this.clipIndex,
    required this.video,
  });

  final double height;
  final ValueNotifier<double> scroll;
  final Animation<double> breath;
  final int clipIndex;
  final VideoPlayerController? video;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<double>(
      valueListenable: scroll,
      builder: (context, offset, _) {
        final progress = (offset / height).clamp(0.0, 1.0).toDouble();
        return SizedBox(
          height: height,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Transform.translate(
                offset: Offset(0, -offset * 0.2),
                child: Opacity(
                  opacity: 1 - progress * 0.35,
                  child: AnimatedBuilder(
                    animation: breath,
                    builder: (context, _) => Transform.scale(
                      scale: 1.02 + breath.value * 0.04,
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 600),
                        switchInCurve: Curves.easeOut,
                        switchOutCurve: Curves.easeIn,
                        child: _HeroVisual(
                          key: ValueKey<int>(clipIndex),
                          video: video,
                          poster: _posters[clipIndex],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              // The film dissolves completely into the shared ground at its
              // last pixel; the collection opens from that exact same colour.
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0x3D050607),
                      Colors.transparent,
                      Color(0xFF050607),
                    ],
                    stops: [0.0, 0.38, 1.0],
                  ),
                ),
              ),
              // The mark belongs to the film. It sits still, with no reveal,
              // no parallax and no fade; it simply travels with its frame.
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  Gap.gutter,
                  0,
                  Gap.gutter,
                  Gap.xl,
                ),
                child: Align(
                  alignment: Alignment.bottomLeft,
                  child: Text(
                    'R',
                    style: _monogramStyle.copyWith(color: _bronze),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _HeroVisual extends StatelessWidget {
  const _HeroVisual({super.key, required this.video, required this.poster});

  final VideoPlayerController? video;
  final String poster;

  @override
  Widget build(BuildContext context) {
    final controller = video;
    if (controller == null || !controller.value.isInitialized) {
      return Image.asset(
        poster,
        fit: BoxFit.cover,
        semanticLabel: 'An automobile in motion',
      );
    }
    return SizedBox.expand(
      child: FittedBox(
        fit: BoxFit.cover,
        alignment: Alignment.center,
        clipBehavior: Clip.antiAlias,
        child: SizedBox(
          width: controller.value.size.width,
          height: controller.value.size.height,
          child: VideoPlayer(controller),
        ),
      ),
    );
  }
}

/// The register: a long horizontal run of marque cards on the same page as the
/// film. Each card carries only its Fluid Field and the supplied logo — no car,
/// no badge, no model, no counter. The film dissolves into the same ground and
/// the fixed R carries the eye across the boundary.
class _CollectionFrame extends StatelessWidget {
  const _CollectionFrame({
    required this.controller,
    required this.clock,
    required this.onOpen,
  });

  final PageController controller;
  final Animation<double> clock;
  final ValueChanged<_Marque> onOpen;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Stack(
          fit: StackFit.expand,
          children: [
            AnimatedBuilder(
              animation: Listenable.merge([controller, clock]),
              builder: (context, _) {
                final current = controller.hasClients
                    ? (controller.page ?? 0.0).toDouble()
                    : 0.0;
                return PageView.builder(
                  controller: controller,
                  itemCount: _marques.length,
                  itemBuilder: (context, index) {
                    final marque = _marques[index];
                    return _MarqueCard(
                      marque: marque,
                      page: (current - index).abs().clamp(0.0, 2.0),
                      // The clock value runs 0 → 1 over ten minutes; ×600
                      // gives seconds, so the field drifts without a swipe.
                      time: clock.value * 600,
                      onTap: () => onOpen(marque),
                    );
                  },
                );
              },
            ),
            // The register opens from the film's fully-grounded last pixel.
            // This scrim makes the colour handover gradual, not a hard cut.
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: constraints.maxHeight * 0.32,
              child: const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFF050607), Color(0x00050607)],
                  ),
                ),
              ),
            ),
            // The register closes the same way: the field dissolves into the
            // shared ground before the gallery threshold, so leaving the
            // marques never feels like cutting to a different surface.
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              height: constraints.maxHeight * 0.28,
              child: const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0x00050607), Color(0xFF050607)],
                  ),
                ),
              ),
            ),
            // No masthead at all. In a private room the badge is enough;
            // any caption turns the marque into an inventory item.
          ],
        );
      },
    );
  }
}

class _MarqueCard extends StatelessWidget {
  const _MarqueCard({
    required this.marque,
    required this.page,
    required this.time,
    required this.onTap,
  });

  final _Marque marque;
  final double page;
  final double time;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: marque.name,
      onTap: onTap,
      child: GestureDetector(
        onTap: onTap,
        child: Stack(
          fit: StackFit.expand,
          children: [
            FluidField(
              page: page,
              time: time,
              background: const Color(0xFF050607),
              base: marque.base,
              accent: marque.accent,
              // Matte edges: no blurred overscan, no glowing card border.
              blur: 0,
            ),
            // A quiet vignette keeps the logo legible without turning the
            // card into a labelled catalogue tile.
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment.center,
                  radius: 0.78,
                  colors: [Color(0x00000000), Color(0xB3000000)],
                ),
              ),
            ),
            Center(
              child: Image.asset(
                marque.logo,
                width: 220,
                fit: BoxFit.contain,
                semanticLabel: marque.name,
                // Coloured crests keep their supplied palette. Only black or
                // near-black marks are tinted ivory for the dark field.
                color: marque.preserveLogoColor ? null : _ivory,
                colorBlendMode: marque.preserveLogoColor
                    ? null
                    : BlendMode.srcIn,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// How one photograph is hung on the wall. The label never moves; only the
/// mounting does, so the room reads as an exhibition rather than four copies
/// of the same full-screen card.
enum _Presentation { matted, full, band, offset }

/// One still from the supplied Ferrari archive. No invented specification —
/// only the model, the year and the exact image the owner collected.
class _GalleryPiece {
  const _GalleryPiece({
    required this.model,
    required this.year,
    required this.image,
    required this.presentation,
  });

  final String model;
  final String year;
  final String image;
  final _Presentation presentation;
}

const _ferrariGallery = <_GalleryPiece>[
  _GalleryPiece(
    model: '12Cilindri',
    year: '2024',
    image: 'assets/cars/Ferrari/Ferrari 12cilindri/imgs/ferrari-12cilindri-interior-cockpit-desk.png',
    presentation: _Presentation.matted,
  ),
  _GalleryPiece(
    model: '296 GTS',
    year: '2022',
    image: 'assets/cars/Ferrari/Ferrari 296 GTS/imgs/ferrari-296-gts-intro-mob.jpeg',
    presentation: _Presentation.full,
  ),
  _GalleryPiece(
    model: 'Daytona SP3',
    year: '2022',
    image: 'assets/cars/Ferrari/Ferrari Daytona SP3/imgs/ferrari-daytona-sp3-design-focus-1.jpeg',
    presentation: _Presentation.band,
  ),
  _GalleryPiece(
    model: 'SF90 Stradale',
    year: '2019',
    image: 'assets/cars/Ferrari/Ferrari SF90 Stradale/imgs/5ceb99a880b248729778dd84-m-01-intro.jpeg',
    presentation: _Presentation.offset,
  ),
];

/// A gallery, not a market: full-bleed photographs with only the model and its
/// year left on the wall. No marque, no price, no condition, no call to action —
/// the object is expected to justify itself.
///
/// The label follows museum wall-card conventions: one neutral sans-serif, a
/// quiet title, the year beneath it, flush left in a fixed invisible column,
/// always at the lower right of the work. Cormorant is too curvy at this scale,
/// so Inter carries the label instead.
class _Gallery extends StatelessWidget {
  const _Gallery({required this.scroll, required this.viewportHeight});

  final ValueNotifier<double> scroll;
  final double viewportHeight;

  @override
  Widget build(BuildContext context) {
    // No heading. A gallery does not announce itself; the objects do.
    final walls = <Widget>[];
    for (final piece in _ferrariGallery) {
      if (walls.isNotEmpty) {
        walls.add(
          SizedBox(key: Key('exhibit-gap-${walls.length}'), height: Gap.m),
        );
      }
      walls.add(
        _Exhibit(
          scroll: scroll,
          viewportHeight: viewportHeight,
          image: piece.image,
          title: piece.model,
          detail: piece.year,
          presentation: piece.presentation,
          onOpen: () => openScreen(context, _PrototypeViewer(piece: piece)),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: walls,
    );
  }
}

/// A quiet place to step closer to one photograph. Tapping anywhere returns
/// to the wall; no specifications are invented for this prototype.
class _PrototypeViewer extends StatelessWidget {
  const _PrototypeViewer({required this.piece});

  final _GalleryPiece piece;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: HomeFrameMetrics.ground,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => Navigator.of(context).pop(),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              piece.image,
              fit: BoxFit.contain,
              semanticLabel: piece.model,
            ),
          ],
        ),
      ),
    );
  }
}

class _Exhibit extends StatefulWidget {
  const _Exhibit({
    required this.scroll,
    required this.viewportHeight,
    required this.image,
    required this.title,
    required this.detail,
    required this.presentation,
    required this.onOpen,
  });

  final ValueNotifier<double> scroll;
  final double viewportHeight;
  final String image;
  final String title;
  final String detail;
  final _Presentation presentation;
  final VoidCallback onOpen;

  @override
  State<_Exhibit> createState() => _ExhibitState();
}

class _ExhibitState extends State<_Exhibit> {
  final _key = GlobalKey();

  double _progress() {
    final object = _key.currentContext?.findRenderObject();
    if (object is! RenderBox) return 0;
    final top = object.localToGlobal(Offset.zero).dy;
    final view = widget.viewportHeight;
    return ((view - top) / (view * 0.72)).clamp(0.0, 1.0).toDouble();
  }

  /// Four hangings, one label coordinate. The ground is the mat: nothing is
  /// framed with a line or a card, the photograph simply sits differently.
  Widget _imageLayer() {
    final key = Key('exhibit-image-${widget.title}');
    final image = Image.asset(
      widget.image,
      fit: BoxFit.cover,
      alignment: widget.presentation == _Presentation.offset
          ? Alignment.centerLeft
          : Alignment.center,
      semanticLabel: widget.title,
    );

    switch (widget.presentation) {
      case _Presentation.full:
        return Positioned.fill(key: key, child: image);
      case _Presentation.matted:
        return Positioned(
          key: key,
          left: Gap.gutter,
          right: Gap.gutter,
          top: 56,
          bottom: 70,
          child: image,
        );
      case _Presentation.band:
        return Positioned(
          key: key,
          left: 0,
          right: 0,
          top: 100,
          bottom: 130,
          child: image,
        );
      case _Presentation.offset:
        return Positioned(
          key: key,
          left: 0,
          right: 70,
          top: Gap.xl,
          bottom: 56,
          child: image,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<double>(
      valueListenable: widget.scroll,
      builder: (context, _, _) {
        // A dissolve, not a slide: the photograph arrives out of the shared
        // ground and keeps still once it is on the wall.
        final value = Curves.easeInOutSine.transform(_progress());

        return SizedBox(
          key: _key,
          height: 520,
          child: Opacity(
            opacity: value,
            child: GestureDetector(
              onTap: widget.onOpen,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  _imageLayer(),
                  // The side falloff protects the label without a card.
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.centerRight,
                        end: Alignment.centerLeft,
                        colors: [
                          Color(0xE6050607),
                          Color(0x1A050607),
                          Color(0x00050607),
                        ],
                        stops: [0.0, 0.5, 1.0],
                      ),
                    ),
                  ),
                  // This edge is ground at alpha 1, so the photograph always
                  // begins on the exact colour left by the marque register.
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0xFF050607), Color(0x00050607)],
                        stops: [0.0, 0.42],
                      ),
                    ),
                  ),
                  Positioned(
                    right: Gap.gutter,
                    bottom: Gap.xxl,
                    child: SizedBox(
                      key: Key('exhibit-label-${widget.title}'),
                      width: 180,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.title,
                            style: const TextStyle(
                              fontFamily: 'Inter',
                              fontWeight: FontWeight.w500,
                              fontSize: 15,
                              height: 20 / 15,
                              color: Color(0xF2F1EDE4),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            widget.detail,
                            style: const TextStyle(
                              fontFamily: 'Inter',
                              fontWeight: FontWeight.w400,
                              fontSize: 12,
                              height: 16 / 12,
                              color: Color(0xA6F1EDE4),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
