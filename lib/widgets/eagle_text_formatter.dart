import 'package:flutter/material.dart';
import '../theme/eagle_theme.dart';

/// Formats LaTeX mathematical notations and markup into clean, readable Unicode.
String formatEagleText(String raw) {
  if (raw.isEmpty) return raw;
  var s = raw;

  // 1. Strip $$ and $ delimiters
  s = s.replaceAll(r'$$', '');
  s = s.replaceAll(r'$', '');

  // 2. Logic arrows & implications
  s = s.replaceAll(r'\Leftrightarrow', '⇔');
  s = s.replaceAll(r'\iff', '⇔');
  s = s.replaceAll(r'\Leftarrow', '⇐');
  s = s.replaceAll(r'\Rightarrow', '⇒');
  s = s.replaceAll(r'\implies', '⇒');
  s = s.replaceAll(r'\rightarrow', '→');
  s = s.replaceAll(r'\to', '→');
  s = s.replaceAll(r'\leftarrow', '←');

  // 3. Logic connectives & proofs
  s = s.replaceAll(r'\equiv', '≡');
  s = s.replaceAll(r'\neg', '¬');
  s = s.replaceAll(r'\wedge', '∧');
  s = s.replaceAll(r'\vee', '∨');
  s = s.replaceAll(r'\vdash', '⊢');
  s = s.replaceAll(r'\models', '⊨');

  // 4. Quantifiers & Set Theory (order matters: longer tokens first!)
  s = s.replaceAll(r'\forall', '∀');
  s = s.replaceAll(r'\exists', '∃');
  s = s.replaceAll(r'\notin', '∉');
  s = s.replaceAll(r'\in', '∈');
  s = s.replaceAll(r'\subseteq', '⊆');
  s = s.replaceAll(r'\subset', '⊂');
  s = s.replaceAll(r'\setminus', r'\');
  s = s.replaceAll(r'\emptyset', '∅');
  s = s.replaceAll(r'\empty', '∅');
  s = s.replaceAll(r'\cup', '∪');
  s = s.replaceAll(r'\cap', '∩');
  s = s.replaceAll(r'\Delta', 'Δ');
  s = s.replaceAll(r'\triangle', 'Δ');

  // 5. Blackboard bold number sets
  s = s.replaceAll(r'\mathbb{R}', 'ℝ');
  s = s.replaceAll(r'\mathbb{N}', 'ℕ');
  s = s.replaceAll(r'\mathbb{Z}', 'ℤ');
  s = s.replaceAll(r'\mathbb{Q}', 'ℚ');
  s = s.replaceAll(r'\mathbb{C}', 'ℂ');
  s = s.replaceAll(r'\mathbb{W}', '𝕎');

  // 6. Inequalities, Operations, Greek & Geometry
  s = s.replaceAll(r'\approx', '≈');
  s = s.replaceAll(r'\leq', '≤');
  s = s.replaceAll(r'\le', '≤');
  s = s.replaceAll(r'\geq', '≥');
  s = s.replaceAll(r'\ge', '≥');
  s = s.replaceAll(r'\neq', '≠');
  s = s.replaceAll(r'\ne', '≠');
  s = s.replaceAll(r'\pm', '±');
  s = s.replaceAll(r'\times', '×');
  s = s.replaceAll(r'\div', '÷');
  s = s.replaceAll(r'\cdot', '·');
  s = s.replaceAll(r'\infty', '∞');
  s = s.replaceAll(r'\pi', 'π');
  s = s.replaceAll(r'\theta', 'θ');
  s = s.replaceAll(r'\alpha', 'α');
  s = s.replaceAll(r'\beta', 'β');
  s = s.replaceAll(r'^\circ', '°');
  s = s.replaceAll(r'\circ', '°');

  // 7. Math Functions & Special Wrappers
  s = s.replaceAllMapped(RegExp(r'\\sqrt\{([^{}]+)\}'), (m) => '√${m[1]}');
  s = s.replaceAll(r'\sqrt', '√');
  s = s.replaceAllMapped(RegExp(r'\\overline\{([^{}]+)\}'), (m) => '${m[1]}̄');
  s = s.replaceAll(r'\overline', '̄');
  s = s.replaceAll(r'\bar{z}', 'z̄');
  s = s.replaceAll(r'\text{lub}', 'lub');
  s = s.replaceAll(r'\text{glb}', 'glb');
  s = s.replaceAll(r'\text{GCF}', 'GCF');
  s = s.replaceAll(r'\text{LCM}', 'LCM');
  s = s.replaceAll(r'\text{Arg}', 'Arg');
  s = s.replaceAll(r'\text{Re}', 'Re');
  s = s.replaceAll(r'\text{Im}', 'Im');
  s = s.replaceAll(r'\arg', 'arg');
  s = s.replaceAll(r'\cos', 'cos');
  s = s.replaceAll(r'\sin', 'sin');
  s = s.replaceAll(r'\tan', 'tan');
  s = s.replaceAll(r'\ln', 'ln');
  s = s.replaceAll(r'\log', 'log');

  // 8. Fractions: \frac{a}{b} -> (a/b)
  final fracRegex = RegExp(r'\\frac\{([^{}]+)\}\{([^{}]+)\}');
  while (fracRegex.hasMatch(s)) {
    s = s.replaceAllMapped(fracRegex, (m) => '(${m[1]}/${m[2]})');
  }

  // 9. Clean formatting wrappers (\mathbf{...}, \text{...}, \mathrm{...}, \left, \right, \{, \})
  s = s.replaceAll(r'\left', '');
  s = s.replaceAll(r'\right', '');
  s = s.replaceAll(r'\{', '{');
  s = s.replaceAll(r'\}', '}');
  s = s.replaceAllMapped(RegExp(r'\\(?:mathbf|text|mathrm|textbf)\{([^{}]+)\}'), (m) => m[1] ?? '');

  // 10. Superscripts and Subscripts (with and without braces)
  s = s.replaceAll(r'^{-1}', '⁻¹');
  s = s.replaceAll(r'^{2}', '²');
  s = s.replaceAll(r'^{3}', '³');
  s = s.replaceAll(r'^{4}', '⁴');
  s = s.replaceAll(r'^{5}', '⁵');
  s = s.replaceAll(r'^{6}', '⁶');
  s = s.replaceAll(r'^{7}', '⁷');
  s = s.replaceAll(r'^{8}', '⁸');
  s = s.replaceAll(r'^{9}', '⁹');
  s = s.replaceAll(r'^{0}', '⁰');
  s = s.replaceAll(r'^{n}', 'ⁿ');
  s = s.replaceAll(r'^{k}', 'ᵏ');

  s = s.replaceAll(r'^2', '²');
  s = s.replaceAll(r'^3', '³');
  s = s.replaceAll(r'^4', '⁴');
  s = s.replaceAll(r'^5', '⁵');
  s = s.replaceAll(r'^6', '⁶');
  s = s.replaceAll(r'^7', '⁷');
  s = s.replaceAll(r'^8', '⁸');
  s = s.replaceAll(r'^9', '⁹');
  s = s.replaceAll(r'^0', '⁰');
  s = s.replaceAll(r'^n', 'ⁿ');
  s = s.replaceAll(r'^k', 'ᵏ');

  s = s.replaceAll(r'_{0}', '₀');
  s = s.replaceAll(r'_{1}', '₁');
  s = s.replaceAll(r'_{2}', '₂');
  s = s.replaceAll(r'_{3}', '₃');
  s = s.replaceAll(r'_{4}', '₄');
  s = s.replaceAll(r'_{k}', 'ₖ');
  s = s.replaceAll(r'_{n}', 'ₙ');
  s = s.replaceAll(r'_{i}', 'ᵢ');

  s = s.replaceAll(r'_0', '₀');
  s = s.replaceAll(r'_1', '₁');
  s = s.replaceAll(r'_2', '₂');
  s = s.replaceAll(r'_3', '₃');
  s = s.replaceAll(r'_4', '₄');
  s = s.replaceAll(r'_k', 'ₖ');
  s = s.replaceAll(r'_n', 'ₙ');
  s = s.replaceAll(r'_i', 'ᵢ');

  // 11. Clean latex whitespace macros and tidy spacing
  s = s.replaceAll(RegExp(r'\\[,;]'), ' ');
  s = s.replaceAll(r'\quad', ' ');
  s = s.replaceAll(r'\qquad', '  ');
  s = s.replaceAll(RegExp(r'¬\s+'), '¬');

  return s;
}

/// Parses bold (**text**) and italic (*text*) markdown into RichText InlineSpans.
List<InlineSpan> parseFormattedSpans(
  String raw, {
  TextStyle? baseStyle,
  Color? boldColor,
}) {
  final clean = formatEagleText(raw);
  final spans = <InlineSpan>[];
  final regex = RegExp(r'(\*\*\*([^*]+)\*\*\*|\*\*([^*]+)\*\*|\*([^*]+)\*)');
  int lastIndex = 0;

  for (final match in regex.allMatches(clean)) {
    if (match.start > lastIndex) {
      spans.add(TextSpan(
        text: clean.substring(lastIndex, match.start),
        style: baseStyle,
      ));
    }
    final boldItalicText = match.group(2);
    final boldText = match.group(3);
    final italicText = match.group(4);

    if (boldItalicText != null) {
      spans.add(TextSpan(
        text: boldItalicText,
        style: (baseStyle ?? const TextStyle()).copyWith(
          fontWeight: FontWeight.w900,
          fontStyle: FontStyle.italic,
          color: boldColor ?? _defaultBoldColor(baseStyle?.color),
        ),
      ));
    } else if (boldText != null) {
      spans.add(TextSpan(
        text: boldText,
        style: (baseStyle ?? const TextStyle()).copyWith(
          fontWeight: FontWeight.w900,
          color: boldColor ?? _defaultBoldColor(baseStyle?.color),
        ),
      ));
    } else if (italicText != null) {
      spans.add(TextSpan(
        text: italicText,
        style: (baseStyle ?? const TextStyle()).copyWith(
          fontStyle: FontStyle.italic,
        ),
      ));
    }
    lastIndex = match.end;
  }

  if (lastIndex < clean.length) {
    spans.add(TextSpan(
      text: clean.substring(lastIndex),
      style: baseStyle,
    ));
  }

  return spans;
}

Color _defaultBoldColor(Color? baseColor) {
  if (baseColor == const Color(0xFF6EE7B7)) return const Color(0xFF34D399);
  if (baseColor == const Color(0xFFFDE68A)) return const Color(0xFFFBBF24);
  if (baseColor == const Color(0xFF065F46)) return const Color(0xFF047857);
  if (baseColor == const Color(0xFF78350F)) return const Color(0xFFB45309);
  if (baseColor == const Color(0xFF0F172A)) return const Color(0xFF0284C7);
  return baseColor ?? const Color(0xFF38BDF8);
}

/// Builds a rich formatted text widget handling LaTeX conversion and Markdown spans.
Widget buildFormattedText(
  String raw, {
  TextStyle? style,
  Color? boldColor,
  TextAlign? textAlign,
  int? maxLines,
  TextOverflow? overflow,
}) {
  return Text.rich(
    TextSpan(children: parseFormattedSpans(raw, baseStyle: style, boldColor: boldColor)),
    style: style,
    textAlign: textAlign,
    maxLines: maxLines,
    overflow: overflow ?? TextOverflow.clip,
  );
}

// ---------------------------------------------------------------------------
// W3SCHOOLS-STYLE BLOCK-BY-BLOCK READING ENGINE
// ---------------------------------------------------------------------------

enum EagleBlockType {
  sectionHeading,
  numberedConcept,
  bulletItem,
  exampleCallout,
  paragraph,
}

class EagleSubBullet {
  final String text;
  final bool isExample;

  const EagleSubBullet({required this.text, required this.isExample});
}

class EagleContentBlock {
  final EagleBlockType type;
  final String text;
  final String? numberLabel;
  final List<EagleSubBullet> subBullets;

  const EagleContentBlock({
    required this.type,
    required this.text,
    this.numberLabel,
    this.subBullets = const [],
  });
}

bool _isExampleText(String text) {
  final stripped = text
      .replaceAll('**', '')
      .replaceAll('*', '')
      .trim()
      .toLowerCase();
  return stripped.startsWith('example') ||
      stripped.startsWith('e.g.') ||
      stripped.startsWith('fakkeenya') ||
      stripped.startsWith('fkn') ||
      stripped.startsWith('ለምሳሌ');
}

bool _endsWithColonIgnoringMarkup(String line) {
  var s = line.trim();
  while (s.endsWith('*') || s.endsWith(' ')) {
    s = s.substring(0, s.length - 1);
  }
  return s.endsWith(':') || s.endsWith('፦');
}

/// Splits long continuous prose (> 280 chars) into comfortable 2-3 sentence
/// paragraphs while respecting abbreviations and Ge'ez `።`.
List<String> splitLongProseParagraphs(String text, {int threshold = 280}) {
  final trimmed = text.trim();
  if (trimmed.length <= threshold) return [trimmed];

  const abbreviations = {
    'e.g.',
    'i.e.',
    'vs.',
    'dr.',
    'mr.',
    'mrs.',
    'ms.',
    'prof.',
    'ch.',
    'q.',
    'art.',
    'no.',
    'etc.',
    'fig.',
    'p.',
    'pp.',
    'e.c.',
    'al.',
  };

  final sentences = <String>[];
  int start = 0;

  for (int i = 0; i < trimmed.length; i++) {
    final ch = trimmed[i];
    final isGeezEnd = ch == '።';
    final isLatinEnd = ch == '.' || ch == '!' || ch == '?';
    if (!isGeezEnd && !isLatinEnd) continue;

    // Look ahead past optional closing quotes / parentheses
    int endIdx = i + 1;
    while (endIdx < trimmed.length &&
        (trimmed[endIdx] == '\'' ||
            trimmed[endIdx] == '"' ||
            trimmed[endIdx] == ')' ||
            trimmed[endIdx] == '*')) {
      endIdx++;
    }

    // Must be at end of text or followed by whitespace
    final atEnd = endIdx >= trimmed.length;
    final followedBySpace = !atEnd && trimmed[endIdx] == ' ';
    if (!atEnd && !followedBySpace) continue;

    if (ch == '.') {
      // Check decimal / section numbers like 1.5 or 1.3.1
      if (i > 0 && i + 1 < trimmed.length && RegExp(r'\d').hasMatch(trimmed[i + 1])) {
        continue;
      }
      // Check abbreviation before this dot
      int wordStart = i;
      while (wordStart > start && trimmed[wordStart - 1] != ' ' && trimmed[wordStart - 1] != '(') {
        wordStart--;
      }
      final token = trimmed.substring(wordStart, i + 1).toLowerCase();
      if (abbreviations.contains(token)) continue;
      // Single capital initial (e.g. "A. " or "W. ")
      if (i - wordStart == 1 && RegExp(r'[A-Z]').hasMatch(trimmed[wordStart])) {
        continue;
      }
    }

    final sentence = trimmed.substring(start, endIdx).trim();
    if (sentence.isNotEmpty) {
      sentences.add(sentence);
    }
    start = endIdx;
    while (start < trimmed.length && trimmed[start] == ' ') {
      start++;
    }
    i = start - 1;
  }

  if (start < trimmed.length) {
    final rem = trimmed.substring(start).trim();
    if (rem.isNotEmpty) sentences.add(rem);
  }

  if (sentences.length <= 2) return [trimmed];

  // Group into chunks of 2 sentences (or 3 if short)
  final paragraphs = <String>[];
  final buffer = <String>[];
  int charCount = 0;

  for (int i = 0; i < sentences.length; i++) {
    final sent = sentences[i];
    buffer.add(sent);
    charCount += sent.length;
    final remaining = sentences.length - 1 - i;
    if ((buffer.length >= 2 && (charCount >= 140 || buffer.length >= 3)) &&
        remaining >= 1) {
      paragraphs.add(buffer.join(' '));
      buffer.clear();
      charCount = 0;
    }
  }
  if (buffer.isNotEmpty) {
    paragraphs.add(buffer.join(' '));
  }
  return paragraphs;
}

/// Parses raw trilingual text into structured W3Schools-style blocks.
List<EagleContentBlock> parseEagleBlocks(String raw) {
  final formatted = formatEagleText(raw).replaceAll('\r\n', '\n').trim();
  if (formatted.isEmpty) return const [];

  final lines = formatted.split('\n');
  final blocks = <EagleContentBlock>[];

  final numberedRegex = RegExp(r'^(\d+)\.\s+(.+)$');
  final bulletRegex = RegExp(r'^•\s+(.+)$');
  final subBulletRegex = RegExp(r'^-\s+(.+)$');

  int i = 0;
  while (i < lines.length) {
    final rawLine = lines[i];
    final trimmed = rawLine.trim();
    if (trimmed.isEmpty) {
      i++;
      continue;
    }

    final leadingSpaces = rawLine.length - rawLine.trimLeft().length;

    // 1. Numbered Concept Block (e.g. "1. **Microeconomics...**" + following "- " sub-bullets)
    final numMatch = numberedRegex.firstMatch(trimmed);
    if (numMatch != null) {
      final numLabel = numMatch.group(1)!;
      final itemText = numMatch.group(2)!.trim();
      final subs = <EagleSubBullet>[];
      i++;

      while (i < lines.length) {
        final nextRaw = lines[i];
        final nextTrimmed = nextRaw.trim();
        if (nextTrimmed.isEmpty) {
          i++;
          continue;
        }
        final nextLeading = nextRaw.length - nextRaw.trimLeft().length;
        final subMatch = subBulletRegex.firstMatch(nextTrimmed);
        final nestedBulletMatch =
            nextLeading >= 2 ? bulletRegex.firstMatch(nextTrimmed) : null;

        if (subMatch != null) {
          final subText = subMatch.group(1)!.trim();
          subs.add(EagleSubBullet(text: subText, isExample: _isExampleText(subText)));
          i++;
        } else if (nestedBulletMatch != null) {
          final subText = nestedBulletMatch.group(1)!.trim();
          subs.add(EagleSubBullet(text: subText, isExample: _isExampleText(subText)));
          i++;
        } else {
          break;
        }
      }

      blocks.add(EagleContentBlock(
        type: EagleBlockType.numberedConcept,
        text: itemText,
        numberLabel: numLabel,
        subBullets: subs,
      ));
      continue;
    }

    // 2. Major Section Heading or Bullet Item ("• ...")
    final bulletMatch = bulletRegex.firstMatch(trimmed);
    if (bulletMatch != null) {
      final body = bulletMatch.group(1)!.trim();
      final nextIsList = _nextNonEmptyIsListItem(lines, i + 1);
      if (_endsWithColonIgnoringMarkup(body) || nextIsList && !body.contains('. ')) {
        blocks.add(EagleContentBlock(
          type: EagleBlockType.sectionHeading,
          text: body,
        ));
      } else {
        blocks.add(EagleContentBlock(
          type: EagleBlockType.bulletItem,
          text: body,
        ));
      }
      i++;
      continue;
    }

    // 3. Top-level "- ..." sub-bullet / example callout
    final topSubMatch = subBulletRegex.firstMatch(trimmed);
    if (topSubMatch != null) {
      final body = topSubMatch.group(1)!.trim();
      blocks.add(EagleContentBlock(
        type: _isExampleText(body)
            ? EagleBlockType.exampleCallout
            : EagleBlockType.bulletItem,
        text: body,
      ));
      i++;
      continue;
    }

    // 4. Plain line ending with ":" followed by a list -> Section Heading
    if (_endsWithColonIgnoringMarkup(trimmed) &&
        _nextNonEmptyIsListItem(lines, i + 1)) {
      blocks.add(EagleContentBlock(
        type: EagleBlockType.sectionHeading,
        text: trimmed,
      ));
      i++;
      continue;
    }

    // 5. Prose paragraph (auto-split if > 280 characters)
    final proseParts = splitLongProseParagraphs(trimmed);
    for (final part in proseParts) {
      if (_isExampleText(part) && leadingSpaces >= 2) {
        blocks.add(EagleContentBlock(
          type: EagleBlockType.exampleCallout,
          text: part,
        ));
      } else {
        blocks.add(EagleContentBlock(
          type: EagleBlockType.paragraph,
          text: part,
        ));
      }
    }
    i++;
  }

  return blocks;
}

bool _nextNonEmptyIsListItem(List<String> lines, int startIndex) {
  for (int j = startIndex; j < lines.length; j++) {
    final t = lines[j].trim();
    if (t.isEmpty) continue;
    return RegExp(r'^(\d+\.\s+|-\s+|•\s+)').hasMatch(t);
  }
  return false;
}

/// W3Schools-style structured block-by-block content renderer.
class EagleFormattedContent extends StatelessWidget {
  final String rawText;
  final TextStyle? style;
  final Color? boldColor;
  final Color? accentColor;
  final bool compact;

  const EagleFormattedContent({
    super.key,
    required this.rawText,
    this.style,
    this.boldColor,
    this.accentColor,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final blocks = parseEagleBlocks(rawText);
    if (blocks.isEmpty) return const SizedBox.shrink();

    final c = EagleColors.of(context);
    final effectiveAccent = accentColor ?? c.accentCyan;
    final baseFontSize = style?.fontSize ?? 15.0;
    final baseHeight = (style?.height ?? 1.55).clamp(1.5, 1.9);
    final baseColor = style?.color ?? c.textPrimary;
    final effectiveStyle = (style ?? const TextStyle()).copyWith(
      fontSize: baseFontSize,
      height: baseHeight,
      color: baseColor,
    );

    final children = <Widget>[];
    for (int idx = 0; idx < blocks.length; idx++) {
      final block = blocks[idx];
      final isFirst = idx == 0;

      switch (block.type) {
        case EagleBlockType.sectionHeading:
          children.add(_buildSectionHeading(
            context,
            c,
            block,
            effectiveStyle,
            effectiveAccent,
            isFirst: isFirst,
          ));
          break;
        case EagleBlockType.numberedConcept:
          children.add(_buildNumberedConceptBlock(
            context,
            c,
            block,
            effectiveStyle,
            effectiveAccent,
            isLast: idx == blocks.length - 1,
          ));
          break;
        case EagleBlockType.exampleCallout:
          children.add(_buildExampleCallout(
            c,
            block.text,
            effectiveStyle,
            effectiveAccent,
            bottomSpacing: idx == blocks.length - 1 ? 0 : 12,
          ));
          break;
        case EagleBlockType.bulletItem:
          children.add(_buildBulletRow(
            c,
            block.text,
            effectiveStyle,
            effectiveAccent,
            bottomSpacing: idx == blocks.length - 1 ? 0 : 10,
          ));
          break;
        case EagleBlockType.paragraph:
          children.add(
            Padding(
              padding: EdgeInsets.only(bottom: idx == blocks.length - 1 ? 0 : 12),
              child: buildFormattedText(
                block.text,
                style: effectiveStyle,
                boldColor: boldColor,
              ),
            ),
          );
          break;
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: children,
    );
  }

  Widget _buildSectionHeading(
    BuildContext context,
    EagleColors c,
    EagleContentBlock block,
    TextStyle baseStyle,
    Color accent, {
    required bool isFirst,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!isFirst) ...[
          const SizedBox(height: 6),
          Divider(color: c.divider, height: 1, thickness: 1),
        ],
        SizedBox(height: isFirst ? 2 : 18),
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 4,
              height: (baseStyle.fontSize ?? 15) + 4,
              decoration: BoxDecoration(
                color: accent,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: buildFormattedText(
                block.text,
                style: baseStyle.copyWith(
                  fontSize: (baseStyle.fontSize ?? 15) + 1.0,
                  fontWeight: FontWeight.w800,
                  height: 1.38,
                ),
                boldColor: boldColor ?? accent,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
      ],
    );
  }

  Widget _buildNumberedConceptBlock(
    BuildContext context,
    EagleColors c,
    EagleContentBlock block,
    TextStyle baseStyle,
    Color accent, {
    required bool isLast,
  }) {
    final conceptStyle = baseStyle.copyWith(
      height: (baseStyle.height ?? 1.55) < 1.55 ? 1.55 : baseStyle.height,
    );

    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(bottom: isLast ? 0 : 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c.conceptBlockBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: c.conceptBlockBorder, width: 1.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                constraints: const BoxConstraints(minWidth: 26, minHeight: 26),
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: c.isLight ? 0.14 : 0.22),
                  borderRadius: BorderRadius.circular(9),
                  border: Border.all(
                    color: accent.withValues(alpha: c.isLight ? 0.45 : 0.6),
                  ),
                ),
                child: Center(
                  child: Text(
                    block.numberLabel ?? '•',
                    style: TextStyle(
                      color: accent,
                      fontWeight: FontWeight.w900,
                      fontSize: 12.5,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: buildFormattedText(
                  block.text,
                  style: conceptStyle,
                  boldColor: boldColor ?? accent,
                ),
              ),
            ],
          ),
          if (block.subBullets.isNotEmpty) ...[
            const SizedBox(height: 10),
            ...block.subBullets.asMap().entries.map((entry) {
              final subIdx = entry.key;
              final sub = entry.value;
              final isLastSub = subIdx == block.subBullets.length - 1;
              if (sub.isExample) {
                return _buildExampleCallout(
                  c,
                  sub.text,
                  conceptStyle.copyWith(
                    fontSize: (conceptStyle.fontSize ?? 15) - 0.5,
                  ),
                  accent,
                  bottomSpacing: isLastSub ? 0 : 8,
                );
              }
              return _buildSubBulletRow(
                c,
                sub.text,
                conceptStyle.copyWith(
                  fontSize: (conceptStyle.fontSize ?? 15) - 0.5,
                ),
                accent,
                bottomSpacing: isLastSub ? 0 : 8,
              );
            }),
          ],
        ],
      ),
    );
  }

  Widget _buildSubBulletRow(
    EagleColors c,
    String text,
    TextStyle style,
    Color accent, {
    required double bottomSpacing,
  }) {
    final styledLead = _highlightLeadIn(text, style, accent);
    return Padding(
      padding: EdgeInsets.only(left: 8, bottom: bottomSpacing),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 7),
            child: Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: accent.withValues(alpha: 0.85),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(child: styledLead),
        ],
      ),
    );
  }

  Widget _buildBulletRow(
    EagleColors c,
    String text,
    TextStyle style,
    Color accent, {
    required double bottomSpacing,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: bottomSpacing),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: accent,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _highlightLeadIn(text, style, accent),
          ),
        ],
      ),
    );
  }

  Widget _buildExampleCallout(
    EagleColors c,
    String text,
    TextStyle style,
    Color accent, {
    required double bottomSpacing,
  }) {
    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(bottom: bottomSpacing),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: c.exampleBoxBg,
        borderRadius: const BorderRadius.only(
          topRight: Radius.circular(10),
          bottomRight: Radius.circular(10),
          topLeft: Radius.circular(4),
          bottomLeft: Radius.circular(4),
        ),
        border: Border(
          left: BorderSide(color: c.exampleBoxBorder, width: 3.5),
        ),
      ),
      child: _highlightLeadIn(text, style, c.exampleBoxBorder),
    );
  }

  /// Renders a lead-in label (e.g. `Central problem:` or `*Main tools:*`) in
  /// bold accent color while preserving inline bold/italic formatting.
  Widget _highlightLeadIn(String raw, TextStyle style, Color leadColor) {
    final clean = formatEagleText(raw);
    final colonMatch = RegExp(r'^([^*:\n]{2,42}[:፦])\s+(.+)$').firstMatch(clean);
    if (colonMatch != null) {
      final lead = colonMatch.group(1)!;
      final rest = colonMatch.group(2)!;
      return Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: '$lead ',
              style: style.copyWith(
                fontWeight: FontWeight.w900,
                color: boldColor ?? leadColor,
              ),
            ),
            ...parseFormattedSpans(rest, baseStyle: style, boldColor: boldColor),
          ],
        ),
        style: style,
      );
    }
    return buildFormattedText(
      raw,
      style: style,
      boldColor: boldColor ?? leadColor,
    );
  }
}
