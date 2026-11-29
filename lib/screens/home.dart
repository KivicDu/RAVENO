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
  static const ground = Color(0xFF050607);

  /// No empty runway between chapters: the next frame starts on the exact
  /// pixel where the previous one ends.
  static const double chapterGap = 0.0;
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

  late final AnimationController _intro = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  )..forward();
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
    _intro.dispose();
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
      body: LayoutBuilder(
        builder: (context, constraints) {
          final viewport = constraints.maxHeight;
          return Stack(
            children: [
              CustomScrollView(
                controller: _scroll,
                slivers: [
                  SliverLayoutBuilder(
                    builder: (context, sliver) {
                      final frameViewport = sliver.viewportMainAxisExtent;
                      return SliverToBoxAdapter(
                        child: _RatioFrame(
                          frameKey: const Key('hero-frame'),
                          viewportHeight: frameViewport,
                          child: _Hero(
                            height: _frameHeight(context, frameViewport),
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
                  SliverToBoxAdapter(child: _Magazine(scroll: _scrollValue)),
                  const SliverToBoxAdapter(child: SizedBox(height: Gap.xxxl)),
                ],
              ),
              // The mark rides the scroll at a slower rate: it lifts out of
              // the film, settles over the collection and stops there. On the
              // way back it reverses to its exact starting point. No fade.
              ValueListenableBuilder<double>(
                valueListenable: _scrollValue,
                builder: (context, offset, _) {
                  final lift = math.min(offset, viewport) * 0.18;
                  return Positioned(
                    left: Gap.gutter,
                    bottom: Gap.xl,
                    child: IgnorePointer(
                      child: Transform.translate(
                        offset: Offset(0, -lift),
                        child: _MastheadMark(reveal: _intro),
                      ),
                    ),
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }
}

/// The RAVENO mark. Revealed once on entry, then carried by the scroll until
/// it settles in the collection — never faded, never restarted.
class _MastheadMark extends StatelessWidget {
  const _MastheadMark({required this.reveal});

  final Animation<double> reveal;

  @override
  Widget build(BuildContext context) {
    final entrance = CurvedAnimation(
      parent: reveal,
      curve: const Interval(0.15, 0.7, curve: Curves.easeOutCubic),
    );
    return AnimatedBuilder(
      animation: entrance,
      builder: (context, _) => Opacity(
        opacity: entrance.value,
        child: Transform.scale(
          scale: 0.94 + entrance.value * 0.06,
          child: Text('R', style: _monogramStyle.copyWith(color: _bronze)),
        ),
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

/// One moving film frame. The mark is a page-level overlay so it survives the
/// scroll into the register; nothing here fades or chrome-clutters it.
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
              // last pixel; the register opens from that exact same colour.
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
            // One word, set like a masthead. The cards carry the rest of the
            // story; no rules, no access line, no stacked filler.
            const IgnorePointer(
              child: Align(
                alignment: Alignment.topLeft,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    Gap.gutter,
                    Gap.l,
                    Gap.gutter,
                    0,
                  ),
                  child: Text(
                    'COLLECTOR',
                    style: TextStyle(
                      fontFamily: 'Cormorant',
                      fontSize: 28,
                      letterSpacing: 4,
                      color: Color(0xE6F1EDE4),
                    ),
                  ),
                ),
              ),
            ),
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

/// The collector's cars: the houses in the register, made tangible. Same masthead
/// scale, same ground colour, and each spread names its marque so the story
/// continues from the collection instead of starting a new pitch.
class _Magazine extends StatelessWidget {
  const _Magazine({required this.scroll});

  final ValueNotifier<double> scroll;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(Gap.gutter, Gap.xxl, Gap.gutter, Gap.xl),
          child: Text(
            'THE COLLECTION',
            style: TextStyle(
              fontFamily: 'Cormorant',
              fontSize: 28,
              letterSpacing: 4,
              color: Color(0xE6F1EDE4),
            ),
          ),
        ),
        _Spread(
          scroll: scroll,
          image: porsche.gallery.last.image,
          title: porsche.model,
          detail: '${porsche.marque.toUpperCase()} · 2023 · GT SILVER METALLIC',
          vehicle: porsche,
          alignRight: false,
        ),
        const SizedBox(height: Gap.s),
        _Spread(
          scroll: scroll,
          image: ferrari.threeDImage,
          title: ferrari.model,
          detail: '${ferrari.marque.toUpperCase()} · 2001 · BURGUNDY',
          vehicle: ferrari,
          alignRight: true,
        ),
      ],
    );
  }
}

class _Spread extends StatefulWidget {
  const _Spread({
    required this.scroll,
    required this.image,
    required this.title,
    required this.detail,
    required this.vehicle,
    required this.alignRight,
  });

  final ValueNotifier<double> scroll;
  final String image;
  final String title;
  final String detail;
  final Vehicle vehicle;
  final bool alignRight;

  @override
  State<_Spread> createState() => _SpreadState();
}

class _SpreadState extends State<_Spread> {
  final _key = GlobalKey();

  double _progress(BuildContext context) {
    final object = _key.currentContext?.findRenderObject();
    if (object is! RenderBox) return 0;
    final top = object.localToGlobal(Offset.zero).dy;
    final screen = MediaQuery.sizeOf(context).height;
    return ((screen - top) / (screen * 0.72)).clamp(0.0, 1.0).toDouble();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<double>(
      valueListenable: widget.scroll,
      builder: (context, _, _) {
        final value = Curves.easeOutCubic.transform(_progress(context));
        final cross = widget.alignRight
            ? CrossAxisAlignment.end
            : CrossAxisAlignment.start;
        final from = widget.alignRight
            ? Alignment.centerRight
            : Alignment.centerLeft;

        return SizedBox(
          key: _key,
          height: 520,
          child: Opacity(
            opacity: value,
            child: Transform.translate(
              offset: Offset(0, 40 * (1 - value)),
              child: GestureDetector(
                onTap: () =>
                    openScreen(context, VehicleDetailScreen(widget.vehicle)),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Transform.scale(
                      scale: 1.06 - 0.06 * value,
                      child: Image.asset(
                        widget.image,
                        fit: BoxFit.cover,
                        semanticLabel: widget.title,
                      ),
                    ),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: from,
                          end: widget.alignRight
                              ? Alignment.centerLeft
                              : Alignment.centerRight,
                          colors: [
                            const Color(0xE6050607),
                            const Color(0x1A050607),
                            const Color(0x00050607),
                          ],
                          stops: const [0.0, 0.5, 1.0],
                        ),
                      ),
                    ),
                    Positioned(
                      left: widget.alignRight ? null : Gap.gutter,
                      right: widget.alignRight ? Gap.gutter : null,
                      bottom: Gap.xxl,
                      child: Column(
                        crossAxisAlignment: cross,
                        children: [
                          Text(
                            widget.title,
                            style: RavenoText.title.copyWith(
                              fontSize: 40,
                              color: _ivory,
                            ),
                          ),
                          const SizedBox(height: Gap.s),
                          Text(
                            widget.detail,
                            style: RavenoText.caption.copyWith(
                              color: _bronze.withValues(alpha: 0.8),
                            ),
                            textAlign: widget.alignRight
                                ? TextAlign.right
                                : TextAlign.left,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
