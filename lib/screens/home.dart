import 'dart:async';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';

import '../data/vehicle.dart';
import '../theme/raveno_theme.dart';
import '../widgets/common.dart';
import '../widgets/icons.dart';
import 'forms.dart';
import 'shell.dart';
import 'vehicle_detail.dart';

const _ivory = Color(0xFFF1EDE4);
const _bronze = Color(0xFFC8B28B);
const _heroVideo = 'assets/videos/Car_sideface.mp4';
const _heroPoster = 'assets/images/hero_poster.png';
const _showroom = 'assets/images/on_boarding-bg.jpg';
const _logos = 'assets/logos';

/// Frames taken from the supplied clips. Used only when the native player is
/// unavailable, so the entry still moves instead of freezing on one still.
const _heroFrames = [
  _heroPoster,
  'assets/images/hero_frame_rear_light.png',
  'assets/images/hero_frame_back.png',
  'assets/images/hero_frame_high.png',
];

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
  final _marquePages = PageController(viewportFraction: 0.86);

  late final AnimationController _intro = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..forward();
  late final AnimationController _breath = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 12),
  )..repeat(reverse: true);

  VideoPlayerController? _video;
  bool _videoReady = false;
  bool _disposed = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _scroll.addListener(() => _scrollValue.value = _scroll.offset);
    _prepareVideo();
  }

  Future<void> _prepareVideo() async {
    final controller = VideoPlayerController.asset(_heroVideo);
    _video = controller;
    controller.addListener(_videoTick);
    try {
      await controller.initialize();
      if (_disposed || !mounted) return;
      // Show the decoded frame as soon as it exists. If autoplay is blocked,
      // the frame still reads as the hero rather than falling back to a poster.
      setState(() => _videoReady = true);
      await controller.setLooping(true);
      await controller.play();
    } catch (_) {
      // No platform player in widget tests; the poster remains.
    }
  }

  void _videoTick() {
    if (!_disposed && mounted) setState(() {});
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
    _video?.removeListener(_videoTick);
    _video?.dispose();
    _scroll.dispose();
    _scrollValue.dispose();
    _marquePages.dispose();
    _intro.dispose();
    _breath.dispose();
    super.dispose();
  }

  void _scrollToCollection(double heroHeight) {
    _scroll.animateTo(
      heroHeight,
      duration: const Duration(milliseconds: 800),
      curve: Curves.easeOutCubic,
    );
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
    final heroHeight = MediaQuery.sizeOf(context).height * 0.94;

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          CustomScrollView(
            controller: _scroll,
            slivers: [
              SliverToBoxAdapter(
                child: _Hero(
                  height: heroHeight,
                  scroll: _scrollValue,
                  intro: _intro,
                  breath: _breath,
                  video: _videoReady ? _video : null,
                  onCollection: () => _scrollToCollection(heroHeight),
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
          SafeArea(
            child: Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: const EdgeInsets.only(right: Gap.gutter - 8),
                child: CircleIconButton(
                  icon: RIconType.profile,
                  semanticLabel: 'Profile',
                  background: Colors.transparent,
                  onPressed: () => goToTab(context, Tabs.profile),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The moving car is the only statement here. Everything else is reduced to
/// one line of identity and one way forward.
class _Hero extends StatelessWidget {
  const _Hero({
    required this.height,
    required this.scroll,
    required this.intro,
    required this.breath,
    required this.video,
    required this.onCollection,
  });

  final double height;
  final ValueNotifier<double> scroll;
  final Animation<double> intro;
  final Animation<double> breath;
  final VideoPlayerController? video;
  final VoidCallback onCollection;

  Animation<double> _reveal(double start, double end) => CurvedAnimation(
    parent: intro,
    curve: Interval(start, end, curve: Curves.easeOutCubic),
  );

  @override
  Widget build(BuildContext context) {
    const wordmark = 'RAVENO';
    const automobile = '911 GT3 Touring · 2023';
    final first = _reveal(0.05, 0.42);
    final second = _reveal(0.24, 0.62);
    final third = _reveal(0.44, 0.82);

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
                offset: Offset(0, -offset * 0.22),
                child: Opacity(
                  opacity: 1 - progress * 0.4,
                  child: AnimatedBuilder(
                    animation: breath,
                    builder: (context, _) => Transform.scale(
                      scale: 1.02 + breath.value * 0.04,
                      child: _HeroVisual(video: video),
                    ),
                  ),
                ),
              ),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [
                      Color(0xA6080908),
                      Color(0x2B080908),
                      Color(0x00000000),
                    ],
                    stops: [0.0, 0.42, 1.0],
                  ),
                ),
              ),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0x2B080908),
                      Color(0x00000000),
                      Color(0xE6080908),
                    ],
                    stops: [0.0, 0.44, 1.0],
                  ),
                ),
              ),
              const CustomPaint(painter: _VignettePainter()),
              Transform.translate(
                offset: Offset(0, progress * 64),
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
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AnimatedBuilder(
                            animation: first,
                            builder: (context, _) => Opacity(
                              opacity: first.value,
                              child: Transform.translate(
                                offset: Offset(0, 16 * (1 - first.value)),
                                child: Text(
                                  wordmark,
                                  style: RavenoText.wordmark.copyWith(
                                    fontSize: 40,
                                    letterSpacing: 14 - first.value * 4,
                                    color: _ivory,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: Gap.s),
                          AnimatedBuilder(
                            animation: second,
                            builder: (context, _) => Opacity(
                              opacity: second.value * 0.92,
                              child: Transform.translate(
                                offset: Offset(0, 12 * (1 - second.value)),
                                child: const Text(
                                  automobile,
                                  style: TextStyle(
                                    fontFamily: 'Cormorant',
                                    fontSize: 25,
                                    color: _ivory,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: Gap.xxl),
                          AnimatedBuilder(
                            animation: third,
                            builder: (context, _) => Opacity(
                              opacity: third.value,
                              child: Transform.translate(
                                offset: Offset(0, 10 * (1 - third.value)),
                                child: Semantics(
                                  button: true,
                                  label: 'View the collection',
                                  onTap: onCollection,
                                  child: GestureDetector(
                                    onTap: onCollection,
                                    child: const Padding(
                                      padding: EdgeInsets.symmetric(
                                        vertical: Gap.s,
                                      ),
                                      child: Text(
                                        'View the collection',
                                        style: TextStyle(
                                          fontFamily: 'Inter',
                                          fontSize: 14,
                                          fontWeight: FontWeight.w500,
                                          letterSpacing: 1.1,
                                          color: _bronze,
                                          decoration: TextDecoration.underline,
                                          decorationColor: Color(0x66C8B28B),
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
  const _HeroVisual({required this.video});

  final VideoPlayerController? video;

  @override
  Widget build(BuildContext context) {
    final controller = video;
    if (controller == null || !controller.value.isInitialized) {
      return const _MotionStills();
    }
    return FittedBox(
      fit: BoxFit.cover,
      clipBehavior: Clip.antiAlias,
      child: SizedBox(
        width: controller.value.size.width,
        height: controller.value.size.height,
        child: VideoPlayer(controller),
      ),
    );
  }
}

class _MotionStills extends StatefulWidget {
  const _MotionStills();

  @override
  State<_MotionStills> createState() => _MotionStillsState();
}

class _MotionStillsState extends State<_MotionStills> {
  final _pages = PageController();
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!_pages.hasClients) return;
      final page = (_pages.page?.round() ?? 0) + 1;
      _pages.animateTo(
        (page % _heroFrames.length).toDouble(),
        duration: const Duration(milliseconds: 1400),
        curve: Curves.easeInOutCubic,
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PageView.builder(
      controller: _pages,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _heroFrames.length,
      itemBuilder: (context, index) => Image.asset(
        _heroFrames[index],
        fit: BoxFit.cover,
        semanticLabel: 'An automobile in motion',
      ),
    );
  }
}

/// The logo is the subject; the automobile is only atmosphere behind it.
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
            Gap.xxxl,
            Gap.gutter,
            Gap.l,
          ),
          child: Text(
            'The collection',
            style: TextStyle(
              fontFamily: 'Cormorant',
              fontSize: 34,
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
              height: 460,
              child: PageView.builder(
                controller: controller,
                itemCount: _marques.length,
                itemBuilder: (context, index) {
                  final side = (index - current).clamp(-1.0, 1.0).toDouble();
                  final amount = side.abs();
                  final marque = _marques[index];
                  return Transform(
                    transform: Matrix4.identity()
                      ..setEntry(3, 2, 0.0014)
                      ..rotateY(side * -0.05)
                      ..multiply(
                        Matrix4.diagonal3Values(
                          1 - amount * 0.03,
                          1 - amount * 0.03,
                          1,
                        ),
                      ),
                    alignment: Alignment.center,
                    child: Opacity(
                      opacity: 1 - amount * 0.22,
                      child: _MarqueCard(
                        marque: marque,
                        shift: side,
                        amount: amount,
                        onTap: () => onOpen(marque),
                      ),
                    ),
                  );
                },
              ),
            );
          },
        ),
      ],
    );
  }
}

class _MarqueCard extends StatelessWidget {
  const _MarqueCard({
    required this.marque,
    required this.shift,
    required this.amount,
    required this.onTap,
  });

  final _Marque marque;
  final double shift;
  final double amount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final background = marque.vehicle?.heroImage ?? _showroom;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Gap.s),
      child: Semantics(
        button: true,
        label: marque.name,
        onTap: onTap,
        child: GestureDetector(
          onTap: onTap,
          child: ClipRRect(
            borderRadius: const BorderRadius.all(Radius.circular(2)),
            child: Stack(
              fit: StackFit.expand,
              children: [
                ImageFiltered(
                  imageFilter: ui.ImageFilter.blur(
                    sigmaX: 17 + amount * 5,
                    sigmaY: 17 + amount * 5,
                  ),
                  child: Transform.scale(
                    scale: 1.12,
                    child: Transform.translate(
                      offset: Offset(shift * 20, 0),
                      child: Image.asset(
                        background,
                        fit: BoxFit.cover,
                        semanticLabel: marque.vehicle?.fullName,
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
                        Color(0x66080908),
                        Color(0x1F080908),
                        Color(0xCC080908),
                      ],
                      stops: [0.0, 0.48, 1.0],
                    ),
                  ),
                ),
                Center(
                  child: Transform.translate(
                    offset: Offset(shift * -10, 0),
                    child: Image.asset(
                      marque.logo,
                      width: 220,
                      fit: BoxFit.contain,
                      semanticLabel: marque.name,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Two spreads, built as photographs with type sitting on them rather than
/// cards with captions underneath. The type reveals as the spread enters.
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
            Gap.xxxl,
            Gap.gutter,
            Gap.l,
          ),
          child: Text(
            'The automobiles',
            style: TextStyle(
              fontFamily: 'Cormorant',
              fontSize: 34,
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
    return ((screen - top) / (screen * 0.7)).clamp(0.0, 1.0).toDouble();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<double>(
      valueListenable: widget.scroll,
      builder: (context, _, _) {
        final value = Curves.easeOutCubic.transform(_progress(context));
        final cross = widget.alignRight ? CrossAxisAlignment.end : CrossAxisAlignment.start;
        final aligned = widget.alignRight ? Alignment.centerRight : Alignment.centerLeft;

        return Padding(
          key: _key,
          padding: const EdgeInsets.fromLTRB(
            Gap.gutter,
            Gap.xl,
            Gap.gutter,
            0,
          ),
          child: Opacity(
            opacity: value,
            child: Transform.translate(
              offset: Offset(0, 38 * (1 - value)),
              child: GestureDetector(
                onTap: () => openScreen(
                  context,
                  VehicleDetailScreen(widget.vehicle),
                ),
                child: ClipRRect(
                  borderRadius: const BorderRadius.all(Radius.circular(2)),
                  child: SizedBox(
                    height: 400,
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
                              begin: aligned,
                              end: widget.alignRight
                                  ? Alignment.centerLeft
                                  : Alignment.centerRight,
                              colors: [
                                const Color(0xD9080908),
                                const Color(0x1A080908),
                                const Color(0x00000000),
                              ],
                              stops: const [0.0, 0.55, 1.0],
                            ),
                          ),
                        ),
                        Positioned(
                          left: widget.alignRight ? null : Gap.l,
                          right: widget.alignRight ? Gap.l : null,
                          bottom: Gap.l,
                          child: Column(
                            crossAxisAlignment: cross,
                            children: [
                              Text(
                                widget.title,
                                style: RavenoText.title.copyWith(
                                  color: _ivory,
                                ),
                              ),
                              const SizedBox(height: Gap.xs),
                              Text(
                                widget.detail,
                                style: RavenoText.caption,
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
            ),
          ),
        );
      },
    );
  }
}

class _VignettePainter extends CustomPainter {
  const _VignettePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(0.5, 0.44),
          radius: 0.95,
          colors: [
            const Color(0x00000000),
            const Color(0x1A050607),
            const Color(0x73050707),
          ],
          stops: const [0.42, 0.76, 1.0],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(covariant _VignettePainter oldDelegate) => false;
}
