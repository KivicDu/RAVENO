import 'package:material_ui/material_ui.dart';

import '../data/news.dart';
import '../theme/raveno_theme.dart';

const _quiet = Color(0x99F1EDE4);
const _radius = BorderRadius.all(Radius.circular(10));

const _masthead = TextStyle(
  fontFamily: 'Cormorant',
  fontSize: 27,
  height: 31 / 27,
  fontWeight: FontWeight.w500,
  letterSpacing: 0.2,
  color: RavenoColors.ivory,
);

const _leadTitle = TextStyle(
  fontFamily: 'Cormorant',
  fontSize: 27,
  height: 31 / 27,
  fontWeight: FontWeight.w500,
  color: RavenoColors.ivory,
);

const _briefTitle = TextStyle(
  fontFamily: 'Cormorant',
  fontSize: 20,
  height: 23 / 20,
  fontWeight: FontWeight.w500,
  color: RavenoColors.ivory,
);

const _meta = TextStyle(
  fontFamily: 'Inter',
  fontSize: 11,
  height: 15 / 11,
  fontWeight: FontWeight.w400,
  color: _quiet,
);

/// The editorial desk that closes Home.
///
/// One photograph-led lead and three short briefs. A headline, a marque and a
/// date; no description, no taxonomy and no ornamental rules.
class NewsDesk extends StatelessWidget {
  const NewsDesk({super.key, this.stories = deskStories});

  final List<DeskStory> stories;

  @override
  Widget build(BuildContext context) {
    final lead = stories.isEmpty ? null : stories.first;
    final briefs = stories.length > 1
        ? stories.skip(1).take(3).toList(growable: false)
        : const <DeskStory>[];

    return Padding(
      key: const Key('home-desk'),
      padding: const EdgeInsets.fromLTRB(Gap.gutter, 40, Gap.gutter, Gap.xxxl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('The Raveno Desk', style: _masthead),
          const SizedBox(height: Gap.xl),
          if (lead == null)
            const _DeskEmpty()
          else ...[
            _LeadStory(story: lead),
            const SizedBox(height: Gap.xxl),
            for (var i = 0; i < briefs.length; i++) ...[
              if (i > 0) const SizedBox(height: Gap.xl),
              _BriefStory(index: i, story: briefs[i]),
            ],
          ],
        ],
      ),
    );
  }
}

class _DeskEmpty extends StatelessWidget {
  const _DeskEmpty();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: Gap.xl),
      child: Text('No dispatches this week.', style: _meta),
    );
  }
}

class _LeadStory extends StatelessWidget {
  const _LeadStory({required this.story});

  final DeskStory story;

  @override
  Widget build(BuildContext context) {
    return Column(
      key: const Key('desk-lead'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: _radius,
          child: AspectRatio(
            aspectRatio: 16 / 10,
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (story.image != null)
                  _StoryImage(image: story.image!, label: story.title)
                else
                  const ColoredBox(color: RavenoColors.graphite),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0x00050607),
                        Color(0x22050607),
                        Color(0xD9050607),
                      ],
                      stops: [0.0, 0.5, 1.0],
                    ),
                  ),
                ),
                Positioned(
                  left: Gap.l,
                  right: Gap.l,
                  bottom: Gap.l,
                  child: Text(
                    story.title,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: _leadTitle,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: Gap.s),
        _StoryMeta(story: story),
      ],
    );
  }
}

class _BriefStory extends StatelessWidget {
  const _BriefStory({required this.index, required this.story});

  final int index;
  final DeskStory story;

  @override
  Widget build(BuildContext context) {
    return Row(
      key: Key('desk-brief-$index'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (story.image != null) ...[
          ClipRRect(
            borderRadius: BorderRadius.circular(7),
            child: SizedBox(
              width: 96,
              height: 96,
              child: _StoryImage(image: story.image!, label: story.title),
            ),
          ),
          const SizedBox(width: Gap.m),
        ],
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  story.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: _briefTitle,
                ),
                const SizedBox(height: Gap.s),
                _StoryMeta(story: story),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// A single caption line: the marque in normal case, then the date. No eyebrow,
/// no tracking, no gold label above the headline.
class _StoryMeta extends StatelessWidget {
  const _StoryMeta({required this.story});

  final DeskStory story;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Flexible(
          child: Text(
            story.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: _meta.copyWith(
              color: RavenoColors.ivory.withValues(alpha: 0.82),
            ),
          ),
        ),
        if (story.date != null) ...[
          const SizedBox(width: Gap.s),
          const Text('·', style: _meta),
          const SizedBox(width: Gap.s),
          Flexible(
            child: Text(
              story.date!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: _meta,
            ),
          ),
        ],
      ],
    );
  }
}

class _StoryImage extends StatelessWidget {
  const _StoryImage({required this.image, required this.label});

  final String image;
  final String label;

  @override
  Widget build(BuildContext context) {
    final picture = image.startsWith('http')
        ? Image.network(image, fit: BoxFit.cover, semanticLabel: label)
        : Image.asset(image, fit: BoxFit.cover, semanticLabel: label);

    return picture;
  }
}
