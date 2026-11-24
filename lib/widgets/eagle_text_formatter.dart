import 'package:flutter/material.dart';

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
  final regex = RegExp(r'(\*\*([^*]+)\*\*|\*([^*]+)\*)');
  int lastIndex = 0;

  for (final match in regex.allMatches(clean)) {
    if (match.start > lastIndex) {
      spans.add(TextSpan(
        text: clean.substring(lastIndex, match.start),
        style: baseStyle,
      ));
    }
    final boldText = match.group(2);
    final italicText = match.group(3);

    if (boldText != null) {
      spans.add(TextSpan(
        text: boldText,
        style: (baseStyle ?? const TextStyle()).copyWith(
          fontWeight: FontWeight.w900,
          color: boldColor ??
              (baseStyle?.color == const Color(0xFF6EE7B7)
                  ? const Color(0xFF34D399)
                  : (baseStyle?.color == const Color(0xFFFDE68A)
                      ? const Color(0xFFFBBF24)
                      : (baseStyle?.color ?? const Color(0xFF38BDF8)))),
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
