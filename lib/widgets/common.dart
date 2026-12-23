import 'package:material_ui/material_ui.dart';

import '../theme/raveno_theme.dart';
import 'icons.dart';

void openScreen(BuildContext context, Widget screen) {
  Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));
}

/// Replaces the current route, leaving no way back to the previous gate.
void replaceScreen(BuildContext context, Widget screen) {
  Navigator.of(context)
      .pushReplacement(MaterialPageRoute<void>(builder: (_) => screen));
}

/// Clears the whole stack — used after sign out.
void resetToScreen(BuildContext context, Widget screen) {
  Navigator.of(context).pushAndRemoveUntil(
    MaterialPageRoute<void>(builder: (_) => screen),
    (route) => false,
  );
}

/// A photograph or crest from the archive: a bundled asset path, or an
/// absolute URL the API returned. A URL that fails leaves the space empty
/// rather than showing a broken-image glyph.
Image archiveImage(
  String source, {
  double? width,
  double? height,
  BoxFit? fit,
  String? semanticLabel,
  bool excludeFromSemantics = false,
  Color? color,
  BlendMode? colorBlendMode,
  int? cacheWidth,
}) {
  if (source.startsWith('http://') || source.startsWith('https://')) {
    return Image.network(
      source,
      width: width,
      height: height,
      fit: fit,
      semanticLabel: semanticLabel,
      excludeFromSemantics: excludeFromSemantics,
      color: color,
      colorBlendMode: colorBlendMode,
      cacheWidth: cacheWidth,
      errorBuilder: (context, error, stackTrace) =>
          SizedBox(width: width, height: height),
    );
  }
  return Image.asset(
    source,
    width: width,
    height: height,
    fit: fit,
    semanticLabel: semanticLabel,
    excludeFromSemantics: excludeFromSemantics,
    color: color,
    colorBlendMode: colorBlendMode,
    cacheWidth: cacheWidth,
  );
}

const _radius = BorderRadius.all(Radius.circular(2));

/// Gold primary action, 52 points high.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton(this.label, {super.key, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(52),
        backgroundColor: RavenoColors.gold,
        foregroundColor: RavenoColors.ink,
        disabledBackgroundColor: RavenoColors.elevated,
        disabledForegroundColor: RavenoColors.muted,
        shape: const RoundedRectangleBorder(borderRadius: _radius),
        textStyle: RavenoText.label,
      ),
      child: Text(label, textAlign: TextAlign.center),
    );
  }
}

/// Graphite action with a hairline border.
class SecondaryButton extends StatelessWidget {
  const SecondaryButton(this.label, {super.key, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(52),
        backgroundColor: RavenoColors.graphite,
        foregroundColor: RavenoColors.ivory,
        side: const BorderSide(color: RavenoColors.line),
        shape: const RoundedRectangleBorder(borderRadius: _radius),
        textStyle: RavenoText.label,
      ),
      child: Text(label, textAlign: TextAlign.center),
    );
  }
}

class LinkButton extends StatelessWidget {
  const LinkButton(this.label, {super.key, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        minimumSize: const Size.fromHeight(44),
        foregroundColor: RavenoColors.gold,
        shape: const RoundedRectangleBorder(borderRadius: _radius),
        textStyle: RavenoText.label.copyWith(fontWeight: FontWeight.w600),
      ),
      child: Text(label),
    );
  }
}

/// 44 point round button used for back, save and chevrons.
class CircleIconButton extends StatelessWidget {
  const CircleIconButton({
    super.key,
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
    this.color = RavenoColors.ivory,
    this.background = RavenoColors.graphite,
    this.filled = false,
  });

  final RIconType icon;
  final String semanticLabel;
  final VoidCallback onPressed;
  final Color color;
  final Color background;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semanticLabel,
      child: Material(
        color: background,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onPressed,
          child: SizedBox.square(
            dimension: 44,
            child: Center(
              child: RIcon(icon, color: color, filled: filled),
            ),
          ),
        ),
      ),
    );
  }
}

/// Back button and gold section name shown on pushed screens.
class BackHeader extends StatelessWidget {
  const BackHeader({super.key, this.label = 'RAVENO / PRIVATE', this.trailing});

  final String label;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(Gap.l, Gap.s, Gap.l, Gap.s),
      child: Row(
        children: [
          CircleIconButton(
            icon: RIconType.back,
            semanticLabel: 'Back',
            onPressed: () => Navigator.of(context).maybePop(),
          ),
          const SizedBox(width: Gap.l),
          Expanded(child: Text(label, style: RavenoText.eyebrow)),
          ?trailing,
        ],
      ),
    );
  }
}

/// Pushed screen: fixed header, scrolling content and an optional pinned bar.
class DetailScaffold extends StatelessWidget {
  const DetailScaffold({
    super.key,
    required this.children,
    this.header = const BackHeader(),
    this.bottom,
  });

  final Widget header;
  final List<Widget> children;
  final List<Widget>? bottom;

  @override
  Widget build(BuildContext context) {
    final bar = bottom;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            header,
            Expanded(
              child: ListView(
                padding: const EdgeInsets.only(bottom: Gap.xl),
                children: children,
              ),
            ),
            if (bar != null)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(
                  Gap.gutter,
                  Gap.l,
                  Gap.gutter,
                  Gap.m,
                ),
                decoration: const BoxDecoration(
                  border: Border(top: BorderSide(color: RavenoColors.line)),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: bar,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Applies the 24 point screen gutter and left alignment.
class Gutter extends StatelessWidget {
  const Gutter({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Gap.gutter),
      child: Align(alignment: Alignment.centerLeft, child: child),
    );
  }
}

/// Gold eyebrow followed by a serif headline.
class ScreenTitle extends StatelessWidget {
  const ScreenTitle({super.key, required this.eyebrow, required this.title});

  final String eyebrow;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Gutter(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(eyebrow, style: RavenoText.eyebrow),
          const SizedBox(height: Gap.m),
          Text(title, style: RavenoText.headline),
        ],
      ),
    );
  }
}

/// Photograph with a fixed width to height ratio.
class Photo extends StatelessWidget {
  const Photo(
    this.asset, {
    super.key,
    required this.ratio,
    required this.label,
  });

  final String asset;
  final double ratio;
  final String label;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: ratio,
      child: Image.asset(asset, fit: BoxFit.cover, semanticLabel: label),
    );
  }
}

/// List row with a title, optional subtitle and a chevron.
class ChevronRow extends StatelessWidget {
  const ChevronRow({
    super.key,
    required this.title,
    this.subtitle,
    required this.onTap,
  });

  final String title;
  final String? subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final sub = subtitle;
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: Gap.l),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: RavenoColors.line)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: RavenoText.label),
                  if (sub != null) ...[
                    const SizedBox(height: Gap.xs),
                    Text(sub, style: RavenoText.caption),
                  ],
                ],
              ),
            ),
            CircleIconButton(
              icon: RIconType.forward,
              semanticLabel: title,
              onPressed: onTap,
            ),
          ],
        ),
      ),
    );
  }
}

/// Selectable chip used for vehicle categories.
class CategoryChip extends StatelessWidget {
  const CategoryChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? RavenoColors.gold : RavenoColors.graphite,
        borderRadius: _radius,
        child: InkWell(
          onTap: onTap,
          child: Container(
            height: 44,
            padding: const EdgeInsets.symmetric(horizontal: Gap.m),
            alignment: Alignment.center,
            // Shrinks long names on narrow phones instead of cutting them off.
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                style: RavenoText.caption.copyWith(
                  color: selected ? RavenoColors.ink : RavenoColors.ivory,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Bordered choice used in the 3D, payment and appointment screens.
class ChoiceBox extends StatelessWidget {
  const ChoiceBox({
    super.key,
    required this.selected,
    required this.onTap,
    required this.child,
    this.height = 48,
    this.idleBorder = RavenoColors.lineStrong,
    this.alignment = Alignment.center,
  });

  final bool selected;
  final VoidCallback? onTap;
  final Widget child;
  final double height;
  final Color idleBorder;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      enabled: onTap != null,
      child: Material(
        color: RavenoColors.graphite,
        shape: RoundedRectangleBorder(
          borderRadius: _radius,
          side: BorderSide(color: selected ? RavenoColors.gold : idleBorder),
        ),
        child: InkWell(
          onTap: onTap,
          child: Container(
            constraints: BoxConstraints(minHeight: height),
            padding: const EdgeInsets.symmetric(
              horizontal: Gap.l,
              vertical: Gap.s,
            ),
            alignment: alignment,
            child: child,
          ),
        ),
      ),
    );
  }
}

/// A label and value separated by a hairline.
class DetailRow extends StatelessWidget {
  const DetailRow(this.label, this.value, {super.key});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: Gap.m),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: RavenoColors.line)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: RavenoText.caption),
          const SizedBox(width: Gap.l),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: RavenoText.caption.copyWith(color: RavenoColors.ivory),
            ),
          ),
        ],
      ),
    );
  }
}
