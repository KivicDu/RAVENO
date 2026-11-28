import 'dart:math' as math;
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

const _ivory = Color(0xFFEADFCB);
const _bronze = Color(0xFFC8B28B);
const _heroVideo = 'assets/videos/Car_behindlightface.mp4';
const _heroPoster = 'assets/images/ferrari_exterior.jpg';
const _logos = 'assets/logos';

class _Marque {
  const _Marque({
    required this.name,
    required this.tier,
    required this.logo,
    this.vehicle,
  });

  final String name;
  final String tier;
  final String logo;
  final Vehicle? vehicle;
}

/// Only marques with a supplied official logo appear in the index. Marques
/// without prototype inventory lead to sourcing, never to a borrowed car
/// photograph. Tiers are taken from the folders the logos were supplied in.
const _marques = <_Marque>[
  _Marque(
    name: 'Porsche',
    tier: 'SUPERCAR',
    logo: '$_logos/SuperCar/Porsche/porsche-logo-2014-full.png',
    vehicle: porsche,
  ),
  _Marque(
    name: 'Ferrari',
    tier: 'SUPERCAR',
    logo: '$_logos/SuperCar/Ferrari/ferrari-logo-2002-wordmark.png',
    vehicle: ferrari,
  ),
  _Marque(
    name: 'Lamborghini',
    tier: 'SUPERCAR',
    logo: '$_logos/SuperCar/Lamborghini/lamborghini-logo-1998-wordmark.png',
  ),
  _Marque(
    name: 'McLaren',
    tier: 'SUPERCAR',
    logo: '$_logos/SuperCar/McLaren/mclaren-logo-2018.png',
  ),
  _Marque(
    name: 'Aston Martin',
    tier: 'SUPERCAR',
    logo: '$_logos/SuperCar/Aston Martin/aston-martin-logo-2021.png',
  ),
  _Marque(
    name: 'Maserati',
    tier: 'SUPERCAR',
    logo: '$_logos/SuperCar/Maserati/maserati-logo-2020.png',
  ),
  _Marque(
    name: 'Bugatti',
    tier: 'HYPERCAR',
    logo: '$_logos/HyperCar/Bugatti/bugatti-logo-2022.png',
  ),
  _Marque(
    name: 'Koenigsegg',
    tier: 'HYPERCAR',
    logo: '$_logos/HyperCar/Koenigsegg/koenigsegg-logo-2020.png',
  ),
  _Marque(
    name: 'Pagani',
    tier: 'HYPERCAR',
    logo: '$_logos/HyperCar/Pagani/pagani-logo-2005.png',
  ),
  _Marque(
    name: 'Rimac',
    tier: 'HYPERCAR',
    logo: '$_logos/HyperCar/Rimac/rimac-logo-2018.png',
  ),
  _Marque(
    name: 'Zenvo',
    tier: 'BOUTIQUE',
    logo: '$_logos/Boutique/Zenvo/zenvo-logo-2009.png',
  ),
  _Marque(
    name: 'Hennessey',
    tier: 'BOUTIQUE',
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
  final _marquePages = PageController(viewportFraction: 0.82);

  late final AnimationController _intro = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
  )..forward();
  late final AnimationController _breath = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 13),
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
      if (_disposed) return;
      await controller.setLooping(true);
      await controller.play();
      if (!mounted) return;
      setState(() => _videoReady = true);
    } catch (_) {
      // Platform channels are unavailable in widget tests. The poster stays.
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
    final heroHeight = MediaQuery.sizeOf(context).height * 0.88;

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

/// A full-bleed frame that moves rather than sits: the footage breathes, a
/// light sweeps across it, film grain holds and the caption drifts against the
/// scroll. No explanatory copy — just the marque, the car and an exit.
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
    final wordmark = _reveal(0.05, 0.42);
    final details = _reveal(0.26, 0.62);
    final action = _reveal(0.46, 0.82);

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
                offset: Offset(0, -offset * 0.24),
                child: Opacity(
                  opacity: 1 - progress * 0.45,
                  child: AnimatedBuilder(
                    animation: breath,
                    builder: (context, _) => Transform.scale(
                      scale: 1.03 + breath.value * 0.05,
                      child: _HeroVisual(video: video),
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
                      Color(0x66080A0B),
                      Color(0x2B080A0B),
                      Color(0xF0080908),
                    ],
                    stops: [0.0, 0.42, 1.0],
                  ),
                ),
              ),
              AnimatedBuilder(
                animation: breath,
                builder: (context, _) => Transform.translate(
                  offset: Offset((breath.value - 0.5) * 260, 0),
                  child: const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Color(0x00000000),
                          Color(0x1AC8B28B),
                          Color(0x00000000),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const CustomPaint(painter: _VignettePainter()),
              const CustomPaint(painter: _FilmGrain()),
              Transform.translate(
                offset: Offset(0, progress * 70),
                child: Opacity(
                  opacity: 1 - progress,
                  child: SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                        Gap.gutter,
                        0,
                        Gap.gutter,
                        Gap.xxl,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AnimatedBuilder(
                            animation: wordmark,
                            builder: (context, _) => Opacity(
                              opacity: wordmark.value,
                              child: Transform.translate(
                                offset: Offset(0, 18 * (1 - wordmark.value)),
                                child: Text(
                                  'RAVENO',
                                  style: RavenoText.wordmark.copyWith(
                                    fontSize: 42,
                                    letterSpacing: 16 - wordmark.value * 6,
                                    color: _ivory,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: Gap.m),
                          AnimatedBuilder(
                            animation: details,
                            builder: (context, _) => Opacity(
                              opacity: details.value * 0.9,
                              child: Transform.translate(
                                offset: Offset(0, 14 * (1 - details.value)),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Porsche 911 GT3 Touring',
                                      style: TextStyle(
                                        fontFamily: 'Cormorant',
                                        fontSize: 25,
                                        color: _ivory,
                                      ),
                                    ),
                                    SizedBox(height: Gap.xs),
                                    Text(
                                      '2023 · GT Silver Metallic · 6-speed manual',
                                      style: RavenoText.caption,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: Gap.xl),
                          AnimatedBuilder(
                            animation: action,
                            builder: (context, _) => Opacity(
                              opacity: action.value,
                              child: Transform.translate(
                                offset: Offset(0, 12 * (1 - action.value)),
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
      return Image.asset(
        _heroPoster,
        fit: BoxFit.cover,
        semanticLabel: 'Porsche 911 GT3 Touring',
      );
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

/// A horizontal marque index. Cards turn and dim away from centre; marques
/// without inventory open a sourcing enquiry instead of showing another
/// marque's car.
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
              height: 440,
              child: PageView.builder(
                controller: controller,
                itemCount: _marques.length,
                itemBuilder: (context, index) {
                  final side = (index - current).clamp(-1.0, 1.0).toDouble();
                  final amount = side.abs();
                  final marque = _marques[index];
                  return Transform(
                    transform: Matrix4.identity()
                      ..setEntry(3, 2, 0.0013)
                      ..rotateY(side * -0.07)
                      ..multiply(
                        Matrix4.diagonal3Values(
                          1 - amount * 0.04,
                          1 - amount * 0.04,
                          1,
                        ),
                      ),
                    alignment: Alignment.center,
                    child: Opacity(
                      opacity: 1 - amount * 0.3,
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
    final vehicle = marque.vehicle;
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
                if (vehicle != null)
                  Transform.translate(
                    offset: Offset(shift * 28, 0),
                    child: Image.asset(
                      vehicle.heroImage,
                      fit: BoxFit.cover,
                      semanticLabel: vehicle.fullName,
                    ),
                  )
                else
                  CustomPaint(painter: _ShowroomBackdrop(shift: shift)),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0x99080A0B),
                        Color(0x33080A0B),
                        Color(0xF0080908),
                      ],
                      stops: [0.0, 0.45, 1.0],
                    ),
                  ),
                ),
                Center(
                  child: Transform.translate(
                    offset: Offset(shift * -12, 0),
                    child: ImageFiltered(
                      imageFilter: ui.ImageFilter.blur(
                        sigmaX: amount * 2.5,
                        sigmaY: amount * 2.5,
                      ),
                      child: Image.asset(
                        marque.logo,
                        width: 190,
                        fit: BoxFit.contain,
                        semanticLabel: marque.name,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: Gap.l,
                  right: Gap.l,
                  bottom: Gap.l,
                  child: Row(
                    children: [
                      Text(
                        marque.tier,
                        style: RavenoText.eyebrow.copyWith(
                          fontSize: 9,
                          letterSpacing: 2,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        vehicle?.model ?? 'By request',
                        style: RavenoText.caption.copyWith(
                          color: _ivory.withValues(alpha: 0.8),
                        ),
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
  }
}

/// Editorial spreads. The photograph and its caption enter at different
/// speeds, and the second spread is mirrored so the page reads like a spread
/// rather than a list.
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
          detail: '2023 · GT Silver Metallic · 3,200 km · 6-speed manual',
          vehicle: porsche,
          alignRight: false,
        ),
        _Spread(
          scroll: scroll,
          image: ferrari.threeDImage,
          title: ferrari.model,
          detail: '2001 · Burgundy · 6-speed manual',
          vehicle: ferrari,
          alignRight: true,
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            Gap.gutter,
            Gap.xxl,
            Gap.gutter,
            0,
          ),
          child: Semantics(
            button: true,
            label: 'View the full collection',
            onTap: () => goToTab(context, Tabs.collection),
            child: GestureDetector(
              onTap: () => goToTab(context, Tabs.collection),
              child: const Text(
                'View the full collection',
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
        return Padding(
          key: _key,
          padding: const EdgeInsets.fromLTRB(
            Gap.gutter,
            Gap.xxl,
            Gap.gutter,
            0,
          ),
          child: Opacity(
            opacity: value,
            child: Transform.translate(
              offset: Offset(0, 42 * (1 - value)),
              child: GestureDetector(
                onTap: () => openScreen(
                  context,
                  VehicleDetailScreen(widget.vehicle),
                ),
                child: Column(
                  crossAxisAlignment: widget.alignRight
                      ? CrossAxisAlignment.end
                      : CrossAxisAlignment.start,
                  children: [
                    Transform.scale(
                      scale: 1.07 - 0.07 * value,
                      child: ClipRRect(
                        borderRadius: const BorderRadius.all(Radius.circular(2)),
                        child: Image.asset(
                          widget.image,
                          fit: BoxFit.cover,
                          semanticLabel: widget.title,
                        ),
                      ),
                    ),
                    const SizedBox(height: Gap.l),
                    Transform.translate(
                      offset: Offset(0, 18 * (1 - value)),
                      child: Column(
                        crossAxisAlignment: widget.alignRight
                            ? CrossAxisAlignment.end
                            : CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.title,
                            style: RavenoText.title.copyWith(color: _ivory),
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
          center: const Alignment(0.5, 0.42),
          radius: 0.95,
          colors: [
            const Color(0x00000000),
            Color(0x2B050607),
            const Color(0x99050707),
          ],
          stops: const [0.34, 0.72, 1.0],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(covariant _VignettePainter oldDelegate) => false;
}

class _GrainDot {
  const _GrainDot(this.x, this.y, this.size, this.alpha);

  final double x;
  final double y;
  final double size;
  final double alpha;
}

final _grainRandom = math.Random(29);
final List<_GrainDot> _grainDots = List.generate(220, (_) {
  return _GrainDot(
    _grainRandom.nextDouble(),
    _grainRandom.nextDouble(),
    0.5 + _grainRandom.nextDouble(),
    0.012 + _grainRandom.nextDouble() * 0.02,
  );
});

class _FilmGrain extends CustomPainter {
  const _FilmGrain();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    for (final dot in _grainDots) {
      paint.color = Color.fromARGB(
        (dot.alpha * 255).round(),
        255,
        246,
        224,
      );
      canvas.drawRect(
        Rect.fromLTWH(dot.x * size.width, dot.y * size.height, dot.size, dot.size),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _FilmGrain oldDelegate) => false;
}

class _ShowroomBackdrop extends CustomPainter {
  const _ShowroomBackdrop({required this.shift});

  final double shift;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            const Color(0xFF101416),
            const Color(0xFF0B0E10),
            const Color(0xFF191B1B),
          ],
        ).createShader(rect),
    );
    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          center: Alignment(0.5 + shift * 0.08, -0.16),
          radius: 0.85,
          colors: [
            const Color(0x2AC8B28B),
            const Color(0x080B0E10),
            const Color(0x000B0E10),
          ],
          stops: const [0.0, 0.55, 1.0],
        ).createShader(rect),
    );

    final horizon = size.height * 0.58;
    final linePaint = Paint()
      ..color = const Color(0x12C8B28B)
      ..strokeWidth = 1;
    canvas.drawLine(
      Offset(0, horizon),
      Offset(size.width, horizon),
      linePaint,
    );
    for (var i = -3; i <= 3; i++) {
      canvas.drawLine(
        Offset(size.width / 2 + i * size.width * 0.07, horizon),
        Offset(size.width / 2 + i * size.width * 0.28, size.height),
        linePaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _ShowroomBackdrop oldDelegate) =>
      oldDelegate.shift != shift;
}
