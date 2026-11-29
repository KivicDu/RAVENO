import 'dart:async';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';

import '../data/vehicle.dart';
import '../theme/raveno_theme.dart';
import '../widgets/common.dart';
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
const _showroom = 'assets/images/on_boarding-bg.jpg';
const _logos = 'assets/logos';

const _monogramStyle = TextStyle(
  fontFamily: 'Cormorant',
  fontSize: 96,
  fontWeight: FontWeight.w500,
  height: 1,
);

class _Marque {
  const _Marque({
    required this.name,
    required this.logo,
    this.vehicle,
  });

  final String name;
  final String logo;
  final Vehicle? vehicle;
}

/// Only marques with an officially supplied logo are indexed. Marques without
/// prototype inventory lead to sourcing, never to another marque's car.
const _marques = <_Marque>[
  _Marque(
    name: 'Porsche',
    logo: '$_logos/SuperCar/Porsche/porsche-logo-2014-full.png',
    vehicle: porsche,
  ),
  _Marque(
    name: 'Ferrari',
    logo: '$_logos/SuperCar/Ferrari/ferrari-logo-2002-wordmark.png',
    vehicle: ferrari,
  ),
  _Marque(
    name: 'Lamborghini',
    logo: '$_logos/SuperCar/Lamborghini/lamborghini-logo-1998-wordmark.png',
  ),
  _Marque(
    name: 'McLaren',
    logo: '$_logos/SuperCar/McLaren/mclaren-logo-2018.png',
  ),
  _Marque(
    name: 'Aston Martin',
    logo: '$_logos/SuperCar/Aston Martin/aston-martin-logo-2021.png',
  ),
  _Marque(
    name: 'Maserati',
    logo: '$_logos/SuperCar/Maserati/maserati-logo-2020.png',
  ),
  _Marque(
    name: 'Bugatti',
    logo: '$_logos/HyperCar/Bugatti/bugatti-logo-2022.png',
  ),
  _Marque(
    name: 'Koenigsegg',
    logo: '$_logos/HyperCar/Koenigsegg/koenigsegg-logo-2020.png',
  ),
  _Marque(
    name: 'Pagani',
    logo: '$_logos/HyperCar/Pagani/pagani-logo-2005.png',
  ),
  _Marque(
    name: 'Rimac',
    logo: '$_logos/HyperCar/Rimac/rimac-logo-2018.png',
  ),
  _Marque(
    name: 'Zenvo',
    logo: '$_logos/Boutique/Zenvo/zenvo-logo-2009.png',
  ),
  _Marque(
    name: 'Hennessey',
    logo: '$_logos/Boutique/Hennessey/hennessey-logo-2021.png',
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
    final heroHeight = MediaQuery.sizeOf(context).height;

    return Scaffold(
      body: CustomScrollView(
        controller: _scroll,
        slivers: [
          SliverToBoxAdapter(
            child: _Hero(
              height: heroHeight,
              scroll: _scrollValue,
              intro: _intro,
              breath: _breath,
              clipIndex: _clipIndex,
              video: _videoReady ? _video : null,
            ),
          ),
          SliverToBoxAdapter(
            child: _MarqueRail(
              controller: _marquePages,
              onOpen: _openMarque,
            ),
          ),
          SliverToBoxAdapter(child: _Magazine(scroll: _scrollValue)),
          const SliverToBoxAdapter(child: SizedBox(height: Gap.xxxl)),
        ],
      ),
    );
  }
}

/// One moving frame and one mark. No caption, no action, no chrome.
class _Hero extends StatelessWidget {
  const _Hero({
    required this.height,
    required this.scroll,
    required this.intro,
    required this.breath,
    required this.clipIndex,
    required this.video,
  });

  final double height;
  final ValueNotifier<double> scroll;
  final Animation<double> intro;
  final Animation<double> breath;
  final int clipIndex;
  final VideoPlayerController? video;

  @override
  Widget build(BuildContext context) {
    final reveal = CurvedAnimation(
      parent: intro,
      curve: const Interval(0.15, 0.7, curve: Curves.easeOutCubic),
    );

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
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0x3D08090A),
                        Color(0x00000000),
                        Color(0xE608090A),
                      ],
                      stops: [0.0, 0.42, 1.0],
                    ),
                  ),
                ),
                Transform.translate(
                  offset: Offset(0, progress * 60),
                  child: Opacity(
                    opacity: 1 - progress,
                    child: SafeArea(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(
                          Gap.gutter,
                          0,
                          Gap.gutter,
                          Gap.xxxl,
                        ),
                        child: Align(
                          alignment: Alignment.bottomLeft,
                          child: AnimatedBuilder(
                            animation: reveal,
                            builder: (context, _) => Opacity(
                              opacity: reveal.value,
                              child: Transform.scale(
                                scale: 0.94 + reveal.value * 0.06,
                                child: Text(
                                  'R',
                                  style: _monogramStyle.copyWith(
                                    color: _bronze,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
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
  const _HeroVisual({
    super.key,
    required this.video,
    required this.poster,
  });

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

/// A closed chapter: one marque fills the frame. The car behind is blurred;
/// the supplied logo is the only sharp thing on the page.
class _MarqueRail extends StatelessWidget {
  const _MarqueRail({
    required this.controller,
    required this.onOpen,
  });

  final PageController controller;
  final ValueChanged<_Marque> onOpen;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(
            Gap.gutter,
            Gap.xxxl + Gap.l,
            Gap.gutter,
            Gap.xl,
          ),
          child: Text(
            'The collection',
            style: TextStyle(
              fontFamily: 'Cormorant',
              fontSize: 46,
              color: _ivory,
            ),
          ),
        ),
        AnimatedBuilder(
          animation: controller,
          builder: (context, _) {
            final current = controller.hasClients
                ? (controller.page ?? 0.0).toDouble()
                : 0.0;
            return SizedBox(
              height: 520,
              child: PageView.builder(
                controller: controller,
                itemCount: _marques.length,
                itemBuilder: (context, index) {
                  final side = (index - current).clamp(-1.0, 1.0).toDouble();
                  final marque = _marques[index];
                  return _MarquePage(
                    marque: marque,
                    shift: side,
                    onTap: () => onOpen(marque),
                  );
                },
              ),
            );
          },
        ),
        const SizedBox(height: Gap.xxl),
      ],
    );
  }
}

class _MarquePage extends StatelessWidget {
  const _MarquePage({
    required this.marque,
    required this.shift,
    required this.onTap,
  });

  final _Marque marque;
  final double shift;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final background = marque.vehicle?.heroImage ?? _showroom;
    return Semantics(
      button: true,
      label: marque.name,
      onTap: onTap,
      child: GestureDetector(
        onTap: onTap,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ImageFiltered(
              imageFilter: ui.ImageFilter.blur(sigmaX: 22, sigmaY: 22),
              child: Transform.scale(
                scale: 1.16,
                child: Transform.translate(
                  offset: Offset(shift * 26, 0),
                  child: Image.asset(
                    background,
                    fit: BoxFit.cover,
                    semanticLabel: marque.vehicle?.fullName,
                  ),
                ),
              ),
            ),
            const DecoratedBox(
              decoration: BoxDecoration(color: Color(0xB308090A)),
            ),
            Center(
              child: Transform.translate(
                offset: Offset(shift * -14, 0),
                child: Image.asset(
                  marque.logo,
                  width: 240,
                  fit: BoxFit.contain,
                  semanticLabel: marque.name,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Editorial spreads: edge-to-edge photographs, type set into the image, no
/// cards, no labels, no counters. Everything is deliberate and enclosed.
class _Magazine extends StatelessWidget {
  const _Magazine({required this.scroll});

  final ValueNotifier<double> scroll;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(
            Gap.gutter,
            Gap.xxl,
            Gap.gutter,
            Gap.xl,
          ),
          child: Text(
            'The automobiles',
            style: TextStyle(
              fontFamily: 'Cormorant',
              fontSize: 46,
              color: _ivory,
            ),
          ),
        ),
        _Spread(
          scroll: scroll,
          image: porsche.gallery.last.image,
          title: porsche.model,
          detail: '2023 · GT Silver Metallic',
          vehicle: porsche,
          alignRight: false,
        ),
        const SizedBox(height: Gap.s),
        _Spread(
          scroll: scroll,
          image: ferrari.threeDImage,
          title: ferrari.model,
          detail: '2001 · Burgundy',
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
                onTap: () => openScreen(
                  context,
                  VehicleDetailScreen(widget.vehicle),
                ),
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
                            const Color(0xE608090A),
                            const Color(0x1A08090A),
                            const Color(0x00000000),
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
