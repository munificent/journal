import 'package:betwixt/betwixt.dart';
import 'package:percolator/percolator.dart';

import '../model/tag_set.dart';
import '../model/template.dart';

// TODO: Something more data-driven? How about a tag map asset file?
const _customTagTitles = {
  'ai': 'AI',
  'blog': 'This Blog',
  'book': 'Books',
  'c-sharp': 'C#',
  'code': 'Coding',
  'cpp': 'C++',
  'f-sharp': 'F#',
  'game-dev': 'Game Development',
  'js': 'JavaScript',
  'language': 'Programming Languages',
  'macos': 'MacOS',
  'oop': 'OOP',
  'oscon': 'OSCON',
  'personal': 'Myself',
  'procedural-generation': 'Procedural Generation',
  'roguelike': 'Roguelikes',
  'typescript': 'TypeScript',
};

/// Generates the HTML page for a single tag.
class TagPageBuilder extends Builder<Tag> {
  @override
  Future<void> build(BuildContext context, Key key, Tag tag) async {
    var template = context.input<Template>(
      Key('betwixt/asset/template/tag.html'),
    );

    var tagName = _customTagTitles[tag.name];
    // If there's no custom name, default to title-casing the tag.
    tagName ??= tag.name
        .split('-')
        .map((word) => word[0].toUpperCase() + word.substring(1))
        .join(' ');

    var html = await renderTemplate(
      template,
      context,
      tag: tag,
      data: {'tag_title': tagName},
    );
    // TODO: Also output at "tag" path. (Keep "category" for backwards
    // compatibility.)
    var pageKey = Key.join('build', 'category', key.basename, 'index.html');
    context.output(pageKey, html);
  }
}
