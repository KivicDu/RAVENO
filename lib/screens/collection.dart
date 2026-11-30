import 'package:material_ui/material_ui.dart';

import '../data/exhibition.dart';
import '../theme/raveno_theme.dart';
import '../widgets/icons.dart';
import 'index_room.dart';
import 'wing.dart';

const _quiet = Color(0xA6F1EDE4);
const _hairline = Color(0x14F1EDE4);

/// The vestibule: three doors, one house. No title, no search field, no
/// inventory language — you see where you can go before you choose a room.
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
          for (final wing in wings) _Door(wing: wing),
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

/// One way in. The photograph is cropped by the doorway, not by a card; the
/// name and a single sentence sit at the bottom of the slit.
class _Door extends StatelessWidget {
  const _Door({required this.wing});

  final Wing wing;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Enter ${wing.name}',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          key: Key('door-${wing.name}'),
          onTap: () => openRoom(context, WingScreen(wing: wing)),
          splashFactory: NoSplash.splashFactory,
          highlightColor: const Color(0x0AFFFFFF),
          child: Container(
            height: 180,
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: _hairline)),
            ),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  wing.doorImage,
                  fit: BoxFit.cover,
                  semanticLabel: wing.name,
                ),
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
                  padding: const EdgeInsets.fromLTRB(
                    Gap.gutter,
                    0,
                    Gap.gutter,
                    18,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Image.asset(
                            wing.logo,
                            width: 18,
                            height: 18,
                            fit: BoxFit.contain,
                            excludeFromSemantics: true,
                            color: wing.preserveLogoColor
                                ? null
                                : RavenoColors.ivory,
                            colorBlendMode: wing.preserveLogoColor
                                ? null
                                : BlendMode.srcIn,
                          ),
                          const SizedBox(width: 10),
                          Text(
                            wing.name,
                            style: const TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 15,
                              height: 20 / 15,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFFF1EDE4),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        wing.line,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 12,
                          height: 17 / 12,
                          fontWeight: FontWeight.w400,
                          color: _quiet,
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
