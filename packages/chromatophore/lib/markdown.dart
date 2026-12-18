import 'dart:convert';

import 'package:markdown/markdown.dart';

import 'chromatophore.dart';

/// Custom code block formatter that chromatophone for syntax highlighting.
class HighlightedCodeBlockSyntax extends BlockSyntax {
  static final _codeFencePattern = RegExp(r'^(\s*)```(.*)$');

  final LanguageProvider _languages;
  final HtmlFormatter _formatter;

  @override
  RegExp get pattern => _codeFencePattern;

  HighlightedCodeBlockSyntax(
      {LanguageProvider languages = const LanguageProvider(),
      Map<Category, String>? cssClasses})
      : _languages = languages,
        _formatter =
            cssClasses == null ? HtmlFormatter() : HtmlFormatter(cssClasses);

  @override
  bool canParse(BlockParser parser) =>
      pattern.firstMatch(parser.current.content) != null;

  @override
  List<Line> parseChildLines(BlockParser parser) {
    var childLines = <String>[];
    parser.advance();

    while (!parser.isDone) {
      var match = pattern.firstMatch(parser.current.content);
      if (match == null) {
        childLines.add(parser.current.content);
        parser.advance();
      } else {
        parser.advance();
        break;
      }
    }

    return childLines.map((line) => Line(line)).toList();
  }

  @override
  Node parse(BlockParser parser) {
    // Get the syntax identifier, if there is one.
    var match = pattern.firstMatch(parser.current.content)!;
    var indent = match[1]!.length;
    var languageName = match[2]!;
    if (languageName == '') languageName = 'text';

    var childLines = parseChildLines(parser);

    Language? language;

    // Don't syntax highlight text.
    if (languageName != 'text') {
      language = _languages.find(languageName);
    }

    String code;
    if (language == null) {
      var buffer = StringBuffer();

      for (var line in childLines) {
        var content = line.content;
        if (buffer.isNotEmpty) buffer.writeln();

        // Strip off any leading indentation.
        if (content.length > indent) content = content.substring(indent);

        buffer.write(const HtmlEscape().convert(content));
      }

      code = buffer.toString();
    } else {
      // TODO: Is there something faster than joining the lines?
      code = highlight(language,
          childLines.map((line) => line.content).join('\n'), _formatter);
    }

    var element = Element.text('pre', code);
    element.attributes['class'] = 'highlight language-$languageName';
    return element;
  }
}
