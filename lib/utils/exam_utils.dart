import 'dart:math' as math;
import '../widgets/eagle_text_formatter.dart';

/// Pure FNV-1a 32-bit hash for deterministic cross-run/cross-language seeds.
int stableExamSeed(String input) {
  int hash = 0x811c9dc5;
  for (int i = 0; i < input.length; i++) {
    hash ^= input.codeUnitAt(i);
    hash = (hash * 0x01000193) & 0x7fffffff;
  }
  return hash;
}

/// Strips a leading choice prefix like "A. ", "B) ", etc.
String stripOptionPrefix(String option) {
  return option.replaceFirst(RegExp(r'^\s*[A-Ea-e][\.\)]\s*'), '').trim();
}

/// Returns true for binary True/False questions (<= 2 options) so they are
/// excluded from MCQ option shuffling.
bool isBinaryTrueFalseQuestion(Map<String, dynamic> q) {
  final options = (q['options'] as List?) ?? const [];
  if (options.length <= 2) return true;
  return false;
}

/// Prepares an exam question for display:
/// - Sanitizes source badge and text fields
/// - Deterministically shuffles options for every MCQ (3+ options) using a
///   stable seed derived from `id` + `q`
/// - Re-prefixes options cleanly as `A. `, `B. `, `C. `, `D. `, `E. `
/// - Remaps `ans` (`correctIndex`) accurately
Map<String, dynamic> prepareExamQuestion(Map<String, dynamic> rawQ) {
  if (rawQ['__prepared'] == true) return rawQ;

  final copy = Map<String, dynamic>.from(rawQ);
  final rawOptions = ((rawQ['options'] as List?) ?? const [])
      .map((e) => e.toString())
      .toList();
  final origAns = (rawQ['ans'] as num?)?.toInt() ?? 0;

  if (copy['source'] is String) {
    copy['source'] = sanitizeEagleText(copy['source'] as String);
  }
  if (copy['q'] is String) {
    copy['q'] = sanitizeEagleText(copy['q'] as String);
  }

  if (rawOptions.isEmpty) {
    copy['__prepared'] = true;
    return copy;
  }

  final safeOrigAns = origAns.clamp(0, rawOptions.length - 1);

  if (isBinaryTrueFalseQuestion(rawQ)) {
    final cleaned = <String>[];
    for (int i = 0; i < rawOptions.length; i++) {
      final letter = String.fromCharCode(65 + i);
      final body = stripOptionPrefix(rawOptions[i]);
      cleaned.add('$letter. $body');
    }
    copy['options'] = cleaned;
    copy['ans'] = safeOrigAns;
    copy['__prepared'] = true;
    return copy;
  }

  // Indexed pairs for deterministic Fisher-Yates shuffle
  final indexed = List.generate(
    rawOptions.length,
    (i) => MapEntry<int, String>(i, stripOptionPrefix(rawOptions[i])),
  );

  final seedInput = '${rawQ['id'] ?? ''}|${rawQ['q'] ?? ''}';
  final rng = math.Random(stableExamSeed(seedInput));

  for (int i = indexed.length - 1; i > 0; i--) {
    final j = rng.nextInt(i + 1);
    final tmp = indexed[i];
    indexed[i] = indexed[j];
    indexed[j] = tmp;
  }

  final shuffledOptions = <String>[];
  int newAns = 0;
  for (int i = 0; i < indexed.length; i++) {
    final letter = String.fromCharCode(65 + i);
    shuffledOptions.add('$letter. ${indexed[i].value}');
    if (indexed[i].key == safeOrigAns) {
      newAns = i;
    }
  }

  copy['options'] = shuffledOptions;
  copy['ans'] = newAns;
  copy['__prepared'] = true;
  return copy;
}
