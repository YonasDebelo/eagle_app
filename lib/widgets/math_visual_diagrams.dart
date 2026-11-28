import 'package:flutter/material.dart';
import '../main.dart' show EagleLang;
import '../theme/eagle_theme.dart';
import 'eagle_text_formatter.dart';

/// Interactive Reference Cards for Haramaya University MATH 1011: Mathematics for Natural Sciences.
class MathInteractiveReferenceCard extends StatefulWidget {
  final int chapterNumber;
  final int lessonIndex;
  final EagleLang lang;

  const MathInteractiveReferenceCard({
    super.key,
    required this.chapterNumber,
    required this.lessonIndex,
    required this.lang,
  });

  @override
  State<MathInteractiveReferenceCard> createState() => _MathInteractiveReferenceCardState();
}

class _MathInteractiveReferenceCardState extends State<MathInteractiveReferenceCard> {
  // Ch 1 Lesson 1 (Truth Tables)
  bool _mathP = true;
  bool _mathQ = true;

  // Ch 1 Lesson 2 (Conditional Forms & De Morgan)
  String _mathSelectedLawTab = 'FORMS'; // 'FORMS' or 'LAWS'

  // Ch 1 Lesson 3 (Inference Rules & Quantifiers)
  String _mathSelectedInferenceTab = 'RULES'; // 'RULES' or 'QUANT'
  String _mathSelectedRule = 'MP'; // MP, MT, HS, DS, SIMP, CONJ

  // Ch 1 Lesson 4 (Set Operations & Power Set)
  String _mathSelectedSetOp = 'UNION'; // UNION, INTERSECT, DIFF_AB, DIFF_BA, SYMDIFF, COMPLEMENT
  int _mathPowerSetN = 3;

  // Ch 2 Lesson 1 (Number Hierarchy & GCF/LCM)
  String _mathSelectedNumberSet = 'REAL'; // NAT, WHOLE, INT, RAT, IRRAT, REAL, COMPLEX

  // Ch 2 Lesson 2 (Repeating Decimals)
  String _mathSelectedDecimalExample = 'MIXED'; // PURE, MIXED, PERIODIC

  // Ch 2 Lesson 4 (Complex Numbers)
  String _mathSelectedComplexTopic = 'POLAR'; // ALGEBRA, POLAR, DEMOIVRE

  // Ch 3 (Functions: Rational Asymptotes & Cheat Sheet)
  String _mathSelectedCh3Tab = 'ASYMPTOTES'; // 'ASYMPTOTES' or 'CHEATSHEET'
  String _mathSelectedAsymptoteExample = 'HOLE'; // 'HOLE', 'EQUAL', 'SLANT', 'ZERO'
  String _mathSelectedCheatSheetSection = 'HYPERBOLIC'; // 'HYPERBOLIC', 'LOG_EXP', 'POLYNOMIAL'

  // Ch 4 (Analytic Geometry: Master Conics & Lines)
  String _mathSelectedCh4Tab = 'CONICS'; // 'CONICS' or 'LINES'

  String _tr(String en, String om, String am) {
    switch (widget.lang) {
      case EagleLang.om:
        return om;
      case EagleLang.am:
        return am;
      case EagleLang.en:
        return en;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.chapterNumber == 1) {
      switch (widget.lessonIndex) {
        case 0:
          return _buildCh1L1TruthTableCard();
        case 1:
          return _buildCh1L2ConditionalFormsCard();
        case 2:
          return _buildCh1L3InferenceRulesCard();
        case 3:
          return _buildCh1L4SetOperationsCard();
      }
    } else if (widget.chapterNumber == 2) {
      switch (widget.lessonIndex) {
        case 0:
          return _buildCh2L1NumberHierarchyCard();
        case 1:
          return _buildCh2L2IntegersAndDecimalsCard();
        case 2:
          return _buildCh2L3RealNumbersCompletenessCard();
        case 3:
          return _buildCh2L4ComplexNumbersCard();
      }
    } else if (widget.chapterNumber == 3 && widget.lessonIndex == 0) {
      return _buildCh3FunctionsMasterCard();
    } else if (widget.chapterNumber == 4 && widget.lessonIndex == 0) {
      return _buildCh4MasterConicComparisonCard();
    }
    return const SizedBox.shrink();
  }

  // ===========================================================================
  // CHAPTER 1 LESSON 1: TRUTH TABLES & 5 LOGICAL CONNECTIVES
  // ===========================================================================
  Widget _buildCh1L1TruthTableCard() {
    final notP = !_mathP;
    final pAndQ = _mathP && _mathQ;
    final pOrQ = _mathP || _mathQ;
    final pImpliesQ = !_mathP || _mathQ;
    final pIffQ = _mathP == _mathQ;

    final rows = [
      {'p': true, 'q': true},
      {'p': true, 'q': false},
      {'p': false, 'q': true},
      {'p': false, 'q': false},
    ];

    final c = EagleColors.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: c.diagramCardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: c.accentCyan.withValues(alpha: 0.45), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: c.accentCyan.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: c.accentCyan),
                  ),
                  child: Text(
                    '📐 MATH 1011 • CH 1 LESSON 1',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: c.accentCyan, fontSize: 10, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _tr('Interactive Truth Table Matrix', 'Miriitii Gabatee Dhugaa Interaktivi', 'ተስተጋባሪ የእውነት ሠንጠረዥ ማትሪክስ'),
                  style: TextStyle(color: c.textPrimary, fontSize: 13.5, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            _tr(
              'Toggle P & Q below to see live truth values calculated across all 5 logical connectives in real time:',
              'P fi Q jijjiiruudhaan bu\'aa walqabsiiftota 5n kallattiin daawwadhu:',
              'P እና Qን በመቀያየር የ5ቱን አመክንዮአዊ አያያዦች ውጤት በቀጥታ ይመልከቱ፦',
            ),
            style: TextStyle(color: c.textSecondary, fontSize: 12),
          ),
          const SizedBox(height: 14),

          // P & Q Toggle Buttons
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: c.diagramInnerBg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: c.accentCyan.withValues(alpha: 0.5)),
                  ),
                  child: Column(
                    children: [
                      Text('Proposition P', style: TextStyle(color: c.accentCyan, fontSize: 12, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: _mathP ? c.accentSuccess : c.diagramHeaderBg,
                                foregroundColor: _mathP ? (c.isLight ? Colors.white : Colors.black) : c.textPrimary,
                                padding: const EdgeInsets.symmetric(vertical: 6),
                              ),
                              onPressed: () => setState(() => _mathP = true),
                              child: const Text('True (T)', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: !_mathP ? c.accentDanger : c.diagramHeaderBg,
                                foregroundColor: !_mathP ? Colors.white : c.textSecondary,
                                padding: const EdgeInsets.symmetric(vertical: 6),
                              ),
                              onPressed: () => setState(() => _mathP = false),
                              child: const Text('False (F)', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: c.diagramInnerBg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: c.accentPurple.withValues(alpha: 0.5)),
                  ),
                  child: Column(
                    children: [
                      Text('Proposition Q', style: TextStyle(color: c.accentPurple, fontSize: 12, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: _mathQ ? c.accentSuccess : c.diagramHeaderBg,
                                foregroundColor: _mathQ ? (c.isLight ? Colors.white : Colors.black) : c.textPrimary,
                                padding: const EdgeInsets.symmetric(vertical: 6),
                              ),
                              onPressed: () => setState(() => _mathQ = true),
                              child: const Text('True (T)', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: !_mathQ ? c.accentDanger : c.diagramHeaderBg,
                                foregroundColor: !_mathQ ? Colors.white : c.textSecondary,
                                padding: const EdgeInsets.symmetric(vertical: 6),
                              ),
                              onPressed: () => setState(() => _mathQ = false),
                              child: const Text('False (F)', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // 5 Connective Result Tiles
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _buildConnectiveChip('¬p', 'Negation', notP, 'Opposite of p'),
              _buildConnectiveChip('p ∧ q', 'Conjunction', pAndQ, 'T iff BOTH True'),
              _buildConnectiveChip('p ∨ q', 'Disjunction', pOrQ, 'F iff BOTH False'),
              _buildConnectiveChip('p ⇒ q', 'Conditional', pImpliesQ, 'F ONLY when T ⇒ F'),
              _buildConnectiveChip('p ⇔ q', 'Biconditional', pIffQ, 'T iff SAME value'),
            ],
          ),
          const SizedBox(height: 14),

          // 4-Row Truth Table with highlight
          Text(
            _tr('Full 4-Row Truth Table (Active Row Highlighted):', 'Gabatee Dhugaa Guutuu (Tariin Ammaa Calaqqisa):', 'ሙሉ ባለ 4 ረድፍ የእውነት ሠንጠረዥ (ወቅታዊው ረድፍ አብርቷል)፦'),
            style: TextStyle(color: c.accentCyan, fontSize: 11.5, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Table(
              defaultColumnWidth: const FixedColumnWidth(55),
              border: TableBorder.all(color: c.borderSubtle, width: 0.8),
              children: [
                TableRow(
                  decoration: BoxDecoration(color: c.diagramInnerBg),
                  children: const [
                    _TableHead('p'),
                    _TableHead('q'),
                    _TableHead('¬p'),
                    _TableHead('p ∧ q'),
                    _TableHead('p ∨ q'),
                    _TableHead('p ⇒ q'),
                    _TableHead('p ⇔ q'),
                  ],
                ),
                ...rows.map((r) {
                  final rp = r['p'] as bool;
                  final rq = r['q'] as bool;
                  final isActive = rp == _mathP && rq == _mathQ;
                  final rNotP = !rp;
                  final rAnd = rp && rq;
                  final rOr = rp || rq;
                  final rImp = !rp || rq;
                  final rIff = rp == rq;

                  return TableRow(
                    decoration: BoxDecoration(
                      color: isActive ? c.accentCyan.withValues(alpha: 0.2) : Colors.transparent,
                    ),
                    children: [
                      _TableCell(rp ? 'T' : 'F', isHighlight: isActive, isT: rp),
                      _TableCell(rq ? 'T' : 'F', isHighlight: isActive, isT: rq),
                      _TableCell(rNotP ? 'T' : 'F', isHighlight: isActive, isT: rNotP),
                      _TableCell(rAnd ? 'T' : 'F', isHighlight: isActive, isT: rAnd),
                      _TableCell(rOr ? 'T' : 'F', isHighlight: isActive, isT: rOr),
                      _TableCell(rImp ? 'T' : 'F', isHighlight: isActive, isT: rImp),
                      _TableCell(rIff ? 'T' : 'F', isHighlight: isActive, isT: rIff),
                    ],
                  );
                }),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // HU Exam Trap Banner
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: c.accentGold.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: c.accentGold),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.warning_amber_rounded, color: c.accentGoldText, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: buildFormattedText(
                    _tr(
                      '**HU Exam Trap:** `p ⇒ q` is **False ONLY** when `p = T` and `q = F` ("Broken Promise"). When `p = F`, the conditional is **Vacuously True** regardless of `q`!',
                      '**Kiyyoo Qormaata HU:** `p ⇒ q` **Soba kan ta\'u qofa** yoo `p = T` fi `q = F` ta\'e ("Waadaa Cabuu"). Yoo `p = F` ta\'e garuu dhugaa (Vacuously True) dha!',
                      '**የHU ፈተና ወጥመድ፦** `p ⇒ q` **ውሸት የሚሆነው** `p = T` እና `q = F` ሲሆን ብቻ ነው ("የተጣሰ ቃልኪዳን")። `p = F` ሲሆን ግን ያለምንም ቅድመ-ሁኔታ **ሁልጊዜ እውነት (Vacuously True)** ነው!',
                    ),
                    style: TextStyle(color: c.textPrimary, fontSize: 11.5, height: 1.4),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConnectiveChip(String symbol, String name, bool value, String rule) {
    final c = EagleColors.of(context);
    return Container(
      width: 145,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: c.diagramInnerBg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: value ? c.accentSuccess : c.accentDanger,
          width: 1.2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(symbol, style: TextStyle(color: c.accentCyan, fontSize: 13, fontWeight: FontWeight.w900)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: (value ? c.accentSuccess : c.accentDanger).withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  value ? 'T' : 'F',
                  style: TextStyle(
                    color: value ? c.accentSuccess : c.accentDanger,
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(name, style: TextStyle(color: c.textSecondary, fontSize: 10.5, fontWeight: FontWeight.bold)),
          Text(rule, style: TextStyle(color: c.textMuted, fontSize: 9.5)),
        ],
      ),
    );
  }

  // ===========================================================================
  // CHAPTER 1 LESSON 2: CONDITIONAL VARIATIONS & DE MORGAN
  // ===========================================================================
  Widget _buildCh1L2ConditionalFormsCard() {
    final c = EagleColors.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: c.diagramCardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: c.accentCyan.withValues(alpha: 0.45), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: c.accentCyan.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: c.accentCyan),
                ),
                child: Text('📐 MATH 1011 • CH 1 LESSON 2', style: TextStyle(color: c.accentCyan, fontSize: 10, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _tr('Conditional Variations & De Morgan', 'Bocawwan Qabiyyee fi Seerota De Morgan', 'የሁኔታዊ አረፍተ-ነገሮች አይነቶች እና የዴ ሞርጋን ህጎች'),
                  style: TextStyle(color: c.textPrimary, fontSize: 13.5, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Tab Toggle
          Row(
            children: [
              Expanded(
                child: ChoiceChip(
                  label: Center(child: Text(_tr('🏛️ 4 Conditional Forms', '🏛️ Bocawwan Qabiyyee 4', '🏛️ 4ቱ የሁኔታ አረፍተ-ነገሮች'))),
                  selected: _mathSelectedLawTab == 'FORMS',
                  selectedColor: c.accentCyan,
                  backgroundColor: c.diagramInnerBg,
                  labelStyle: TextStyle(
                    color: _mathSelectedLawTab == 'FORMS' ? (c.isLight ? Colors.white : Colors.black) : c.textPrimary,
                    fontWeight: FontWeight.bold,
                    fontSize: 11.5,
                  ),
                  onSelected: (_) => setState(() => _mathSelectedLawTab = 'FORMS'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ChoiceChip(
                  label: Center(child: Text(_tr('⚡ De Morgan & Laws', '⚡ Seerota De Morgan', '⚡ የዴ ሞርጋን ህጎች'))),
                  selected: _mathSelectedLawTab == 'LAWS',
                  selectedColor: c.accentPurple,
                  backgroundColor: c.diagramInnerBg,
                  labelStyle: TextStyle(
                    color: _mathSelectedLawTab == 'LAWS' ? Colors.white : c.textPrimary,
                    fontWeight: FontWeight.bold,
                    fontSize: 11.5,
                  ),
                  onSelected: (_) => setState(() => _mathSelectedLawTab = 'LAWS'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          if (_mathSelectedLawTab == 'FORMS') ...[
            _buildFormCard('1. Conditional (Given)', 'p ⇒ q', 'If it rains, then the ground is wet.', c.accentCyan),
            const SizedBox(height: 8),
            _buildFormCard('2. Converse (Swap)', 'q ⇒ p', 'If the ground is wet, then it rains. (NOT logically equivalent!)', c.accentGoldText),
            const SizedBox(height: 8),
            _buildFormCard('3. Inverse (Negate Both)', '¬p ⇒ ¬q', 'If it does not rain, the ground is not wet. (Equivalent to Converse!)', c.accentDanger),
            const SizedBox(height: 8),
            _buildFormCard('4. Contrapositive (Negate & Swap)', '¬q ⇒ ¬p', 'If the ground is not wet, then it did not rain. (EQUIVALENT to Conditional!)', c.accentSuccess),
            const SizedBox(height: 12),

            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: c.accentSuccess.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: c.accentSuccess),
              ),
              child: buildFormattedText(
                _tr(
                  '**Equivalences to Memorize for Midterm:**\n• `p ⇒ q ≡ ¬q ⇒ ¬p` (Conditional ≡ Contrapositive)\n• `q ⇒ p ≡ ¬p ⇒ ¬q` (Converse ≡ Inverse)\n• HU Trap: The contrapositive of "If not raining and not windy, then I run" is: **"If I do not run, then it is raining OR windy!"**',
                  '**Qormaataaf Kan Qabamuu Qabu:**\n• `p ⇒ q ≡ ¬q ⇒ ¬p` (Conditional ≡ Contrapositive)\n• `q ⇒ p ≡ ¬p ⇒ ¬q` (Converse ≡ Inverse)\n• Contrapositive kan "(¬p ∧ ¬q) ⇒ r" = **"¬r ⇒ (p ∨ q)"** dha!',
                  '**ለፈተና መያዝ ያለባቸው አቻዎች፦**\n• `p ⇒ q ≡ ¬q ⇒ ¬p` (ኮንዲሽናል እና ኮንትራፖዚቲቭ አቻ ናቸው)\n• `q ⇒ p ≡ ¬p ⇒ ¬q` (ኮንቨርስ እና ኢንቨርስ አቻ ናቸው)\n• የ"(¬p ∧ ¬q) ⇒ r" ኮንትራፖዚቲቭ **"¬r ⇒ (p ∨ q)"** ነው (በዴ ሞርጋን ህግ)!',
                ),
                style: TextStyle(color: c.textPrimary, fontSize: 11.5, height: 1.4),
              ),
            ),
          ] else ...[
            _buildLawRow('De Morgan (Conjunction)', '¬(p ∧ q) ≡ ¬p ∨ ¬q', 'Negation of AND turns into OR with both negated.'),
            _buildLawRow('De Morgan (Disjunction)', '¬(p ∨ q) ≡ ¬p ∧ ¬q', 'Negation of OR turns into AND with both negated.'),
            _buildLawRow('Material Implication', 'p ⇒ q ≡ ¬p ∨ q', 'Conditional is equivalent to ¬p OR q.'),
            _buildLawRow('Negation of Conditional', '¬(p ⇒ q) ≡ p ∧ ¬q', 'HU Favorite: Negation is NOT an implication! It is p AND NOT q.'),
            _buildLawRow('Biconditional Law', 'p ⇔ q ≡ (p ⇒ q) ∧ (q ⇒ p)', 'Two-way implication.'),
            _buildLawRow('Double Negation & Tautology', '¬(¬p) ≡ p  |  p ∨ ¬p ≡ T', 'Negation cancels out; Law of Excluded Middle.'),
          ],
        ],
      ),
    );
  }

  Widget _buildFormCard(String title, String formula, String example, Color color) {
    final c = EagleColors.of(context);
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: c.diagramInnerBg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.6)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(formula, style: TextStyle(color: color, fontSize: 13, fontWeight: FontWeight.w900)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(color: c.textPrimary, fontSize: 12, fontWeight: FontWeight.bold)),
                const SizedBox(height: 2),
                Text(example, style: TextStyle(color: c.textSecondary, fontSize: 11)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLawRow(String title, String formula, String explanation) {
    final c = EagleColors.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: c.diagramInnerBg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: c.borderSubtle),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(child: Text(title, style: TextStyle(color: c.accentCyan, fontSize: 11.5, fontWeight: FontWeight.bold))),
                const SizedBox(width: 8),
                Text(formula, style: TextStyle(color: c.accentSuccess, fontSize: 13, fontWeight: FontWeight.w900)),
              ],
            ),
            const SizedBox(height: 3),
            Text(explanation, style: TextStyle(color: c.textSecondary, fontSize: 10.5)),
          ],
        ),
      ),
    );
  }

  // ===========================================================================
  // CHAPTER 1 LESSON 3: QUANTIFIERS & RULES OF INFERENCE
  // ===========================================================================
  Widget _buildCh1L3InferenceRulesCard() {
    final rules = {
      'MP': {
        'name': 'Modus Ponens (Law of Detachment)',
        'p1': 'p ⇒ q',
        'p2': 'p',
        'c': '∴ q',
        'exp': 'If conditional is true and antecedent is true, consequent MUST follow.',
        'fallacy': 'Affirming the Consequent (p ⇒ q, q ∴ p is INVALID!)',
      },
      'MT': {
        'name': 'Modus Tollens (Denying the Consequent)',
        'p1': 'p ⇒ q',
        'p2': '¬q',
        'c': '∴ ¬p',
        'exp': 'If consequent is false, antecedent MUST have been false.',
        'fallacy': 'Denying the Antecedent (p ⇒ q, ¬p ∴ ¬q is INVALID!)',
      },
      'HS': {
        'name': 'Hypothetical Syllogism (Chain Rule)',
        'p1': 'p ⇒ q',
        'p2': 'q ⇒ r',
        'c': '∴ p ⇒ r',
        'exp': 'Transitive property of conditional statements.',
        'fallacy': 'Reversing the chain direction is invalid.',
      },
      'DS': {
        'name': 'Disjunctive Syllogism',
        'p1': 'p ∨ q',
        'p2': '¬p',
        'c': '∴ q',
        'exp': 'One of the disjuncts must be true; eliminating one proves the other.',
        'fallacy': 'Asserting an alternative (p ∨ q, p ∴ ¬q is invalid for inclusive OR).',
      },
      'SIMP': {
        'name': 'Simplification',
        'p1': 'p ∧ q',
        'p2': '—',
        'c': '∴ p',
        'exp': 'If conjunction is true, each conjunct is individually true.',
        'fallacy': 'Cannot simplify from Disjunction (p ∨ q does not imply p).',
      },
      'CONJ': {
        'name': 'Conjunction',
        'p1': 'p',
        'p2': 'q',
        'c': '∴ p ∧ q',
        'exp': 'Two separate true statements can be combined with AND.',
        'fallacy': 'Both premises must be independently established.',
      },
    };

    final c = EagleColors.of(context);
    final cur = rules[_mathSelectedRule]!;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: c.diagramCardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: c.accentPurple.withValues(alpha: 0.45), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: c.accentPurple.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: c.accentPurple),
                ),
                child: Text('📐 MATH 1011 • CH 1 LESSON 3', style: TextStyle(color: c.accentPurple, fontSize: 10, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _tr('Inference Rules & Quantifiers', 'Seerota Murtii fi Lakkoofsistoota', 'የውሳኔ ህጎች እና መለኪያዎች (∀, ∃)'),
                  style: TextStyle(color: c.textPrimary, fontSize: 13.5, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: ChoiceChip(
                  label: Center(child: Text(_tr('🏛️ 6 Rules of Inference', '🏛️ Seerota Murtii 6', '🏛️ 6ቱ የውሳኔ ህጎች'))),
                  selected: _mathSelectedInferenceTab == 'RULES',
                  selectedColor: c.accentPurple,
                  backgroundColor: c.diagramInnerBg,
                  labelStyle: TextStyle(
                    color: _mathSelectedInferenceTab == 'RULES' ? Colors.white : c.textPrimary,
                    fontWeight: FontWeight.bold,
                    fontSize: 11.5,
                  ),
                  onSelected: (_) => setState(() => _mathSelectedInferenceTab = 'RULES'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ChoiceChip(
                  label: Center(child: Text(_tr('🌌 Quantifiers (∀, ∃)', '🌌 Lakkoofsistoota (∀, ∃)', '🌌 ኳንቲፋየሮች (∀, ∃)'))),
                  selected: _mathSelectedInferenceTab == 'QUANT',
                  selectedColor: c.accentCyan,
                  backgroundColor: c.diagramInnerBg,
                  labelStyle: TextStyle(
                    color: _mathSelectedInferenceTab == 'QUANT' ? (c.isLight ? Colors.white : Colors.black) : c.textPrimary,
                    fontWeight: FontWeight.bold,
                    fontSize: 11.5,
                  ),
                  onSelected: (_) => setState(() => _mathSelectedInferenceTab = 'QUANT'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          if (_mathSelectedInferenceTab == 'RULES') ...[
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: rules.keys.map((k) {
                  final isSel = _mathSelectedRule == k;
                  return Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ChoiceChip(
                      label: Text(k, style: TextStyle(color: isSel ? (c.isLight ? Colors.white : Colors.black) : c.textPrimary, fontWeight: FontWeight.bold)),
                      selected: isSel,
                      selectedColor: c.accentCyan,
                      backgroundColor: c.diagramInnerBg,
                      onSelected: (_) => setState(() => _mathSelectedRule = k),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 12),

            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: c.diagramInnerBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: c.accentCyan.withValues(alpha: 0.5)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(cur['name']!, style: TextStyle(color: c.accentCyan, fontSize: 13.5, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: c.diagramCardBg,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: c.borderSubtle),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(cur['p1']!, style: TextStyle(color: c.textPrimary, fontSize: 14, fontWeight: FontWeight.bold)),
                            if (cur['p2'] != '—')
                              Text(cur['p2']!, style: TextStyle(color: c.textPrimary, fontSize: 14, fontWeight: FontWeight.bold)),
                            Container(width: 80, height: 1.5, color: c.textMuted, margin: const EdgeInsets.symmetric(vertical: 4)),
                            Text(cur['c']!, style: TextStyle(color: c.accentSuccess, fontSize: 15, fontWeight: FontWeight.w900)),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(cur['exp']!, style: TextStyle(color: c.textSecondary, fontSize: 11.5)),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: c.accentDanger.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: c.accentDanger),
                    ),
                    child: Text('⚠️ Fallacy Trap: ${cur['fallacy']}', style: TextStyle(color: c.accentDanger, fontSize: 11, fontWeight: FontWeight.w600)),
                  ),
                ],
              ),
            ),
          ] else ...[
            _buildQuantCard(
              'Universal Quantifier Negation',
              '¬(∀x P(x)) ≡ ∃x ¬P(x)',
              'Negating "All students are smart" becomes "There exists at least one student who is NOT smart".',
            ),
            const SizedBox(height: 8),
            _buildQuantCard(
              'Existential Quantifier Negation',
              '¬(∃x P(x)) ≡ ∀x ¬P(x)',
              'Negating "There exists a square with 5 sides" becomes "Every square does not have 5 sides".',
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: c.accentGold.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: c.accentGold),
              ),
              child: Text(
                '⚠️ Order Trap: ∀x ∃y P(x, y) is NOT equivalent to ∃y ∀x P(x, y)!\nExample: "Everyone loves someone" ≠ "There is someone whom everyone loves".',
                style: TextStyle(color: c.accentGoldText, fontSize: 11.5, height: 1.4, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildQuantCard(String title, String formula, String example) {
    final c = EagleColors.of(context);
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: c.diagramInnerBg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: c.accentCyan.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(child: Text(title, style: TextStyle(color: c.textPrimary, fontSize: 12, fontWeight: FontWeight.bold))),
              const SizedBox(width: 8),
              Text(formula, style: TextStyle(color: c.accentCyan, fontSize: 13, fontWeight: FontWeight.w900)),
            ],
          ),
          const SizedBox(height: 4),
          Text(example, style: TextStyle(color: c.textSecondary, fontSize: 11)),
        ],
      ),
    );
  }

  // ===========================================================================
  // CHAPTER 1 LESSON 4: SET OPERATIONS & POWER SET (2^n)
  // ===========================================================================
  Widget _buildCh1L4SetOperationsCard() {
    final ops = {
      'UNION': {'name': 'A ∪ B (Union)', 'result': '{1, 2, 3, 4, 5, 6}', 'desc': 'Elements in A OR B (or both).'},
      'INTERSECT': {'name': 'A ∩ B (Intersection)', 'result': '{3, 4}', 'desc': 'Elements in BOTH A and B.'},
      'DIFF_AB': {'name': 'A \\ B (Difference A - B)', 'result': '{1, 2}', 'desc': 'Elements in A that are NOT in B.'},
      'DIFF_BA': {'name': 'B \\ A (Difference B - A)', 'result': '{5, 6}', 'desc': 'Elements in B that are NOT in A.'},
      'SYMDIFF': {'name': 'A Δ B (Symmetric Difference)', 'result': '{1, 2, 5, 6}', 'desc': '(A \\ B) ∪ (B \\ A). Elements in A or B, but NOT both!'},
      'COMPLEMENT': {'name': 'A\' (Complement in U)', 'result': '{5, 6, 7, 8}', 'desc': 'Elements in universe U that are NOT in A.'},
    };

    final c = EagleColors.of(context);
    final cur = ops[_mathSelectedSetOp]!;
    final totalSubsets = 1 << _mathPowerSetN; // 2^n
    final properSubsets = totalSubsets - 1;
    final nonEmptyProper = totalSubsets - 2;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: c.diagramCardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: c.accentSuccess.withValues(alpha: 0.45), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: c.accentSuccess.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: c.accentSuccess),
                ),
                child: Text('📐 MATH 1011 • CH 1 LESSON 4', style: TextStyle(color: c.accentSuccess, fontSize: 10, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _tr('Set Operations & Power Set 2ⁿ', 'Hojiiwwan Tuutaa fi Tuuta Aangoo 2ⁿ', 'የሴት ስሌቶች እና ፓወር ሴት 2ⁿ'),
                  style: TextStyle(color: c.textPrimary, fontSize: 13.5, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: c.diagramInnerBg,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              'Universe U = {1, 2, 3, 4, 5, 6, 7, 8}  |  A = {1, 2, 3, 4}  |  B = {3, 4, 5, 6}',
              style: TextStyle(color: c.accentCyan, fontSize: 11, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 10),

          // Operation Buttons
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: ops.keys.map((k) {
                final isSel = _mathSelectedSetOp == k;
                return Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ChoiceChip(
                    label: Text(ops[k]!['name']!.split(' ')[0], style: TextStyle(color: isSel ? (c.isLight ? Colors.white : Colors.black) : c.textPrimary, fontWeight: FontWeight.bold)),
                    selected: isSel,
                    selectedColor: c.accentSuccess,
                    backgroundColor: c.diagramInnerBg,
                    onSelected: (_) => setState(() => _mathSelectedSetOp = k),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 10),

          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: c.diagramInnerBg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: c.accentSuccess.withValues(alpha: 0.5)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(cur['name']!, style: TextStyle(color: c.accentSuccess, fontSize: 13, fontWeight: FontWeight.bold)),
                    Text(cur['result']!, style: TextStyle(color: c.accentCyan, fontSize: 14, fontWeight: FontWeight.w900)),
                  ],
                ),
                const SizedBox(height: 4),
                Text(cur['desc']!, style: TextStyle(color: c.textSecondary, fontSize: 11)),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Power Set 2^n Calculator
          Text(_tr('Power Set Formula Calculator:', 'Herreega Tuuta Aangoo (Power Set):', 'የፓወር ሴት ቀመር አስሊ፦'), style: TextStyle(color: c.accentGoldText, fontSize: 12, fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Row(
            children: [
              Text('Number of elements n: $_mathPowerSetN', style: TextStyle(color: c.textPrimary, fontSize: 12)),
              const Spacer(),
              ...[1, 2, 3, 4, 5].map((n) {
                final isSel = _mathPowerSetN == n;
                return Padding(
                  padding: const EdgeInsets.only(left: 4),
                  child: InkWell(
                    onTap: () => setState(() => _mathPowerSetN = n),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: isSel ? c.accentGold : c.diagramInnerBg,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: isSel ? c.accentGold : c.borderSubtle),
                      ),
                      child: Text('$n', style: TextStyle(color: isSel ? (c.isLight ? Colors.white : Colors.black) : c.textPrimary, fontWeight: FontWeight.bold, fontSize: 11)),
                    ),
                  ),
                );
              }),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: c.diagramInnerBg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildPowerStat('Total Subsets 2ⁿ', '$totalSubsets', c.accentCyan),
                _buildPowerStat('Proper (2ⁿ - 1)', '$properSubsets', c.accentSuccess),
                _buildPowerStat('Non-Empty (2ⁿ - 2)', '$nonEmptyProper', c.accentGoldText),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPowerStat(String label, String value, Color color) {
    final c = EagleColors.of(context);
    return Column(
      children: [
        Text(value, style: TextStyle(color: color, fontSize: 16, fontWeight: FontWeight.w900)),
        const SizedBox(height: 2),
        Text(label, style: TextStyle(color: c.textSecondary, fontSize: 10)),
      ],
    );
  }

  // ===========================================================================
  // CHAPTER 2 LESSON 1: NUMBER HIERARCHY & GCF / LCM
  // ===========================================================================
  Widget _buildCh2L1NumberHierarchyCard() {
    final sets = {
      'NAT': {'sym': 'ℕ', 'name': 'Natural Numbers', 'ex': '{1, 2, 3, 4, ...}', 'desc': 'Counting numbers. Well-Ordered (every non-empty subset has a least element).'},
      'WHOLE': {'sym': '𝕎', 'name': 'Whole Numbers', 'ex': '{0, 1, 2, 3, ...} = ℕ ∪ {0}', 'desc': 'Natural numbers including zero.'},
      'INT': {'sym': 'ℤ', 'name': 'Integers', 'ex': '{..., -2, -1, 0, 1, 2, ...}', 'desc': 'Closed under addition, subtraction, and multiplication.'},
      'RAT': {'sym': 'ℚ', 'name': 'Rational Numbers', 'ex': '{p/q : p, q ∈ ℤ, q ≠ 0}', 'desc': 'Terminating or repeating decimals. Dense in ℝ.'},
      'IRRAT': {'sym': 'ℚ\'', 'name': 'Irrational Numbers', 'ex': '{√2, √3, π, e, ...}', 'desc': 'Non-terminating and non-repeating decimals.'},
      'REAL': {'sym': 'ℝ', 'name': 'Real Numbers', 'ex': 'ℚ ∪ ℚ\'', 'desc': 'Continuous number line with the Completeness Property (lub/glb).'},
      'COMPLEX': {'sym': 'ℂ', 'name': 'Complex Numbers', 'ex': '{a + bi : a, b ∈ ℝ, i² = -1}', 'desc': 'Algebraically closed field.'},
    };

    final c = EagleColors.of(context);
    final cur = sets[_mathSelectedNumberSet]!;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: c.diagramCardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: c.accentCyan.withValues(alpha: 0.45), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: c.accentCyan.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: c.accentCyan),
                  ),
                  child: Text(
                    '📐 MATH 1011 • CH 2 LESSON 1',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: c.accentCyan, fontSize: 10, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _tr('Real Number Hierarchy & GCF / LCM', 'Sadarkaa Lakkoofsotaa fi GCF / LCM', 'የቁጥሮች ደረጃ እና GCF / LCM ቀመር'),
                  style: TextStyle(color: c.textPrimary, fontSize: 13.5, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Containment Strip
          Container(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
            decoration: BoxDecoration(
              color: c.diagramInnerBg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
              child: Text(
                'ℕ ⊂ 𝕎 ⊂ ℤ ⊂ ℚ ⊂ ℝ ⊂ ℂ',
                style: TextStyle(color: c.accentCyan, fontSize: 16, fontWeight: FontWeight.w900, letterSpacing: 2),
              ),
            ),
          ),
          const SizedBox(height: 10),

          // Set Chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: sets.keys.map((k) {
                final isSel = _mathSelectedNumberSet == k;
                return Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ChoiceChip(
                    label: Text(sets[k]!['sym']!, style: TextStyle(color: isSel ? (c.isLight ? Colors.white : Colors.black) : c.textPrimary, fontWeight: FontWeight.w900)),
                    selected: isSel,
                    selectedColor: c.accentCyan,
                    backgroundColor: c.diagramInnerBg,
                    onSelected: (_) => setState(() => _mathSelectedNumberSet = k),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 10),

          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: c.diagramInnerBg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: c.accentCyan.withValues(alpha: 0.5)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${cur['sym']} — ${cur['name']}',
                        style: TextStyle(color: c.accentCyan, fontSize: 13, fontWeight: FontWeight.bold),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        cur['ex']!,
                        textAlign: TextAlign.end,
                        style: TextStyle(color: c.accentSuccess, fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(cur['desc']!, style: TextStyle(color: c.textSecondary, fontSize: 11)),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Master GCF / LCM Box
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: c.accentGold.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: c.accentGold),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.stars_rounded, color: c.accentGoldText, size: 16),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'GCF & LCM Master Relationship:',
                        style: TextStyle(color: c.accentGoldText, fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                buildFormattedText(
                  '**GCF(a, b) × LCM(a, b) = a × b**\nExample: for `a = 12` and `b = 18`:\n`GCF(12, 18) = 6` and `LCM(12, 18) = 36`\nCheck: `6 × 36 = 216 = 12 × 18`!',
                  style: TextStyle(color: c.textPrimary, fontSize: 11, height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // CHAPTER 2 LESSON 2: REPEATING DECIMALS TO FRACTIONS
  // ===========================================================================
  Widget _buildCh2L2IntegersAndDecimalsCard() {
    final c = EagleColors.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: c.diagramCardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: c.accentCyan.withValues(alpha: 0.45), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: c.accentCyan.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: c.accentCyan),
                ),
                child: Text('📐 MATH 1011 • CH 2 LESSON 2', style: TextStyle(color: c.accentCyan, fontSize: 10, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _tr('Repeating Decimals to Fractions', 'Dasmoolii Irra-deddeebi\'aa gara Firaakshiniitti', 'ተደጋጋሚ አስርዮሾችን ወደ ክፍልፋይ መቀየር'),
                  style: TextStyle(color: c.textPrimary, fontSize: 13.5, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: ChoiceChip(
                  label: const Center(child: Text('0.7̄ (Pure)')),
                  selected: _mathSelectedDecimalExample == 'PURE',
                  selectedColor: c.accentCyan,
                  backgroundColor: c.diagramInnerBg,
                  labelStyle: TextStyle(
                    color: _mathSelectedDecimalExample == 'PURE' ? (c.isLight ? Colors.white : Colors.black) : c.textPrimary,
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                  ),
                  onSelected: (_) => setState(() => _mathSelectedDecimalExample = 'PURE'),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: ChoiceChip(
                  label: const Center(child: Text('0.23̄ (Mixed)')),
                  selected: _mathSelectedDecimalExample == 'MIXED',
                  selectedColor: c.accentSuccess,
                  backgroundColor: c.diagramInnerBg,
                  labelStyle: TextStyle(
                    color: _mathSelectedDecimalExample == 'MIXED' ? (c.isLight ? Colors.white : Colors.black) : c.textPrimary,
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                  ),
                  onSelected: (_) => setState(() => _mathSelectedDecimalExample = 'MIXED'),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: ChoiceChip(
                  label: const Center(child: Text('0.25̄ (Two Digits)')),
                  selected: _mathSelectedDecimalExample == 'PERIODIC',
                  selectedColor: c.accentPurple,
                  backgroundColor: c.diagramInnerBg,
                  labelStyle: TextStyle(
                    color: _mathSelectedDecimalExample == 'PERIODIC' ? Colors.white : c.textPrimary,
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                  ),
                  onSelected: (_) => setState(() => _mathSelectedDecimalExample = 'PERIODIC'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          if (_mathSelectedDecimalExample == 'PURE')
            _buildDecimalDerivation(
              'Convert 0.7̄ to Fraction',
              'Let x = 0.777...',
              '10x = 7.777...',
              '10x - x = 9x = 7',
              'x = 7/9',
              'Pure single repeating digit -> always divided by 9!',
            )
          else if (_mathSelectedDecimalExample == 'MIXED')
            _buildDecimalDerivation(
              'Convert 0.23̄ to Fraction (HU Midterm Favorite)',
              'Let x = 0.2333...',
              '10x = 2.333... and 100x = 23.333...',
              '100x - 10x = 90x = 21',
              'x = 21/90 = 7/30',
              'Shortcut: (Full Number - Non-repeating) / 90 = (23 - 2)/90 = 21/90 = 7/30!',
            )
          else
            _buildDecimalDerivation(
              'Convert 0.25̄ to Fraction',
              'Let x = 0.252525...',
              '100x = 25.252525...',
              '100x - x = 99x = 25',
              'x = 25/99',
              'Two repeating digits -> divided by 99!',
            ),

          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: c.accentSuccess.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: c.accentSuccess),
            ),
            child: Text(
              '💡 HU Golden Rule: Every terminating decimal (0.25 = 1/4) and every repeating decimal (0.3̄ = 1/3) is ALWAYS RATIONAL (ℚ). Non-terminating, non-repeating decimals (√2, π) are IRRATIONAL (ℚ\').',
              style: TextStyle(color: c.accentSuccess, fontSize: 11, height: 1.4, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDecimalDerivation(String title, String s1, String s2, String s3, String res, String tip) {
    final c = EagleColors.of(context);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: c.diagramInnerBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: c.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(color: c.accentCyan, fontSize: 13, fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Text('• Step 1: $s1', style: TextStyle(color: c.textPrimary, fontSize: 11.5)),
          Text('• Step 2: $s2', style: TextStyle(color: c.textPrimary, fontSize: 11.5)),
          Text('• Step 3: $s3', style: TextStyle(color: c.textPrimary, fontSize: 11.5)),
          const SizedBox(height: 4),
          Row(
            children: [
              Text('• Result: ', style: TextStyle(color: c.textPrimary, fontSize: 12, fontWeight: FontWeight.bold)),
              Text(res, style: TextStyle(color: c.accentSuccess, fontSize: 15, fontWeight: FontWeight.w900)),
            ],
          ),
          const SizedBox(height: 6),
          Text('📌 $tip', style: TextStyle(color: c.accentGoldText, fontSize: 11, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  // ===========================================================================
  // CHAPTER 2 LESSON 3: REAL COMPLETENESS, lub & glb
  // ===========================================================================
  Widget _buildCh2L3RealNumbersCompletenessCard() {
    final c = EagleColors.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: c.diagramCardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: c.accentPurple.withValues(alpha: 0.45), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: c.accentPurple.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: c.accentPurple),
                ),
                child: Text('📐 MATH 1011 • CH 2 LESSON 3', style: TextStyle(color: c.accentPurple, fontSize: 10, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _tr('Completeness: lub (Sup) & glb (Inf)', 'Guutummaa ℝ: lub fi glb', 'የℝ ሙሉነት፦ lub እና glb'),
                  style: TextStyle(color: c.textPrimary, fontSize: 13.5, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: c.diagramInnerBg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: c.accentPurple.withValues(alpha: 0.5)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('The Completeness Axiom of ℝ:', style: TextStyle(color: c.accentCyan, fontSize: 12.5, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(
                  'Every non-empty subset S of ℝ that is bounded above has a LEAST UPPER BOUND (lub / Sup) in ℝ. Every non-empty subset bounded below has a GREATEST LOWER BOUND (glb / Inf) in ℝ.',
                  style: TextStyle(color: c.textSecondary, fontSize: 11.5, height: 1.4),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // Example Box
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: c.diagramInnerBg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Concrete Example: Set S = (0, 1]', style: TextStyle(color: c.accentSuccess, fontSize: 13, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text('• Upper bounds: [1, ∞)  ⇒  lub(S) = 1 (1 ∈ S, so Maximum is 1)', style: TextStyle(color: c.textPrimary, fontSize: 11.5)),
                Text('• Lower bounds: (-∞, 0] ⇒  glb(S) = 0 (0 ∉ S, so S has NO Minimum!)', style: TextStyle(color: c.textPrimary, fontSize: 11.5)),
              ],
            ),
          ),
          const SizedBox(height: 12),

          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: c.accentDanger.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: c.accentDanger),
            ),
            child: Text(
              '⚠️ Critical HU Midterm Trap:\n1. Does lub(S) have to be an element of S? NO! For (0, 1), lub is 1, which is NOT in S.\n2. Do rational numbers ℚ have Completeness? NO! S = {x ∈ ℚ : x² < 2} is bounded in ℚ, but has NO lub in ℚ because √2 is irrational!',
              style: TextStyle(color: c.accentDanger, fontSize: 11, height: 1.4, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // CHAPTER 2 LESSON 4: COMPLEX NUMBERS, POLAR FORM & DE MOIVRE
  // ===========================================================================
  Widget _buildCh2L4ComplexNumbersCard() {
    final c = EagleColors.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: c.diagramCardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: c.accentSuccess.withValues(alpha: 0.45), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: c.accentSuccess.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: c.accentSuccess),
                ),
                child: Text('📐 MATH 1011 • CH 2 LESSON 4', style: TextStyle(color: c.accentSuccess, fontSize: 10, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _tr('Complex Numbers (ℂ) & De Moivre', 'Lakkoofsota Wal-xaxaa (ℂ) fi De Moivre', 'የኮምፕሌክስ ቁጥሮች እና የዴ ሞአቭር ቀመር'),
                  style: TextStyle(color: c.textPrimary, fontSize: 13.5, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: ChoiceChip(
                  label: const Center(child: Text('Algebraic Form')),
                  selected: _mathSelectedComplexTopic == 'ALGEBRA',
                  selectedColor: c.accentCyan,
                  backgroundColor: c.diagramInnerBg,
                  labelStyle: TextStyle(
                    color: _mathSelectedComplexTopic == 'ALGEBRA' ? (c.isLight ? Colors.white : Colors.black) : c.textPrimary,
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                  ),
                  onSelected: (_) => setState(() => _mathSelectedComplexTopic = 'ALGEBRA'),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: ChoiceChip(
                  label: const Center(child: Text('Polar Form (r, θ)')),
                  selected: _mathSelectedComplexTopic == 'POLAR',
                  selectedColor: c.accentSuccess,
                  backgroundColor: c.diagramInnerBg,
                  labelStyle: TextStyle(
                    color: _mathSelectedComplexTopic == 'POLAR' ? (c.isLight ? Colors.white : Colors.black) : c.textPrimary,
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                  ),
                  onSelected: (_) => setState(() => _mathSelectedComplexTopic = 'POLAR'),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: ChoiceChip(
                  label: const Center(child: Text('De Moivre / Roots')),
                  selected: _mathSelectedComplexTopic == 'DEMOIVRE',
                  selectedColor: c.accentPurple,
                  backgroundColor: c.diagramInnerBg,
                  labelStyle: TextStyle(
                    color: _mathSelectedComplexTopic == 'DEMOIVRE' ? Colors.white : c.textPrimary,
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                  ),
                  onSelected: (_) => setState(() => _mathSelectedComplexTopic = 'DEMOIVRE'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          if (_mathSelectedComplexTopic == 'ALGEBRA') ...[
            _buildComplexFact('Standard Form', 'z = x + iy = a + bi', 'i = √(-1) and i² = -1. x = Re(z), y = Im(z).'),
            _buildComplexFact('Complex Conjugate', 'z̄ = x - iy', 'z · z̄ = x² + y² = |z|² (always a non-negative real number!).'),
            _buildComplexFact('Modulus (Absolute Value)', '|z| = √(x² + y²)', 'Distance from origin in complex plane. |z| ≥ 0.'),
            _buildComplexFact('Division Algorithm', 'z₁ / z₂ = (z₁ · z̄₂) / |z₂|²', 'Multiply numerator and denominator by conjugate of denominator!'),
          ] else if (_mathSelectedComplexTopic == 'POLAR') ...[
            _buildComplexFact('Polar & Euler Form', 'z = r(cos θ + i sin θ) = r e^(iθ)', 'r = |z| = √(x² + y²), θ = Arg(z).'),
            _buildComplexFact('Principal Argument Arg(z)', 'θ ∈ (-π, π]', 'HU Convention: must be strictly greater than -π and ≤ π.'),
            _buildComplexFact('Quadrant Argument Rules', 'Q1: arctan(y/x)\nQ2: arctan(y/x) + π\nQ3: arctan(y/x) - π\nQ4: arctan(y/x)', 'Always sketch quadrant before taking arctan!'),
          ] else ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: c.diagramInnerBg,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: c.accentPurple),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('De Moivre\'s Theorem for Powers:', style: TextStyle(color: c.accentCyan, fontSize: 13, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text('[r(cos θ + i sin θ)]ⁿ = rⁿ [cos(nθ) + i sin(nθ)]', style: TextStyle(color: c.accentSuccess, fontSize: 14, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 8),
                  Text('HU Exam Problem: Calculate (1 + i)⁸:', style: TextStyle(color: c.textPrimary, fontSize: 12, fontWeight: FontWeight.bold)),
                  Text('• r = √(1² + 1²) = √2, θ = π/4\n• (1 + i)⁸ = (√2)⁸ [cos(8 · π/4) + i sin(8 · π/4)]\n• = 16 [cos(2π) + i sin(2π)] = 16(1 + 0) = 16!', style: TextStyle(color: c.accentGoldText, fontSize: 11.5, height: 1.4, fontWeight: FontWeight.w600)),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: c.diagramCardBg,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: c.borderSubtle),
              ),
              child: Text(
                'nth Roots of z Formula:\nwₖ = r^(1/n) [cos((θ + 2kπ)/n) + i sin((θ + 2kπ)/n)]\nfor k = 0, 1, 2, ..., n-1 (yields exactly n distinct roots).',
                style: TextStyle(color: c.textSecondary, fontSize: 11, height: 1.4),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildComplexFact(String title, String formula, String desc) {
    final c = EagleColors.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: c.diagramInnerBg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: c.borderSubtle),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(title, style: TextStyle(color: c.accentCyan, fontSize: 12, fontWeight: FontWeight.bold)),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    formula,
                    textAlign: TextAlign.end,
                    style: TextStyle(color: c.accentSuccess, fontSize: 13, fontWeight: FontWeight.w900),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(desc, style: TextStyle(color: c.textSecondary, fontSize: 11)),
          ],
        ),
      ),
    );
  }

  // ===========================================================================
  // CHAPTER 3: FUNCTIONS — RATIONAL ASYMPTOTES & CHEAT SHEET
  // ===========================================================================
  Widget _buildCh3FunctionsMasterCard() {
    final c = EagleColors.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: c.diagramCardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: c.accentCyan.withValues(alpha: 0.45), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: c.accentCyan.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: c.accentCyan),
                  ),
                  child: Text(
                    '📐 MATH 1011 • CH 3: FUNCTIONS',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: c.accentCyan, fontSize: 10, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _tr('Rational Asymptotes & Cheat Sheet', 'Asimptootota Raashinaalii fi Qabxiiwwan', 'የራሽናል አሲምፕቶቶች እና የማጠቃለያ ሠንጠረዥ'),
                  style: TextStyle(color: c.textPrimary, fontSize: 13.5, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Main Tab Selector
          Row(
            children: [
              Expanded(
                child: ChoiceChip(
                  label: Center(child: Text(_tr('📊 Asymptotes & Holes', '📊 Asimptootota & Boolla', '📊 አሲምፕቶቶች እና ቀዳዳዎች'))),
                  selected: _mathSelectedCh3Tab == 'ASYMPTOTES',
                  selectedColor: c.accentCyan,
                  backgroundColor: c.diagramInnerBg,
                  labelStyle: TextStyle(
                    color: _mathSelectedCh3Tab == 'ASYMPTOTES' ? (c.isLight ? Colors.white : Colors.black) : c.textPrimary,
                    fontWeight: FontWeight.bold,
                    fontSize: 11.5,
                  ),
                  onSelected: (_) => setState(() => _mathSelectedCh3Tab = 'ASYMPTOTES'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ChoiceChip(
                  label: Center(child: Text(_tr('⚡ Hyperbolic & Log Sheet', '⚡ Waraqaa Qabxii', '⚡ የሃይፐርቦሊክ እና ሎግ ማጠቃለያ'))),
                  selected: _mathSelectedCh3Tab == 'CHEATSHEET',
                  selectedColor: c.accentPurple,
                  backgroundColor: c.diagramInnerBg,
                  labelStyle: TextStyle(
                    color: _mathSelectedCh3Tab == 'CHEATSHEET' ? Colors.white : c.textPrimary,
                    fontWeight: FontWeight.bold,
                    fontSize: 11.5,
                  ),
                  onSelected: (_) => setState(() => _mathSelectedCh3Tab = 'CHEATSHEET'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          if (_mathSelectedCh3Tab == 'ASYMPTOTES') ...[
            Text(_tr('Select a Function to Analyze:', 'Faankishinii Qoramu Filadhu:', 'የሚተነተነውን ፈንክሽን ይምረጡ፦'), style: TextStyle(color: c.accentCyan, fontSize: 11.5, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildExampleChip('HOLE', 'g(x) = (x²+3x+2)/(x²-1) [Hole Trap]'),
                  _buildExampleChip('EQUAL', 'f(x) = (2x²-5x+2)/(3x²-5) [Equal Deg]'),
                  _buildExampleChip('SLANT', 'h(x) = (x²+1)/(x-1) [Slant Asymptote]'),
                  _buildExampleChip('ZERO', 'k(x) = (x+3)/(x²-4) [HA y = 0]'),
                ],
              ),
            ),
            const SizedBox(height: 12),

            _buildAsymptoteAnalysisCard(),
            const SizedBox(height: 12),

            // Asymptotes Master Rules Table
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: c.diagramInnerBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: c.borderSubtle),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Master Asymptote Determination Rules for f(x) = P(x) / Q(x):', style: TextStyle(color: c.accentGoldText, fontSize: 12, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  _buildRuleLine('Vertical Asymptotes (VA)', 'Zeros of Q(x) after cancelling common factors with P(x).'),
                  _buildRuleLine('Holes (Removable)', 'Common zeros of both P(x) and Q(x) that cancel out.'),
                  _buildRuleLine('deg(P) < deg(Q)', 'Horizontal Asymptote is y = 0 (the x-axis).'),
                  _buildRuleLine('deg(P) == deg(Q)', 'Horizontal Asymptote is y = an / bm (ratio of leading coefficients).'),
                  _buildRuleLine('deg(P) == deg(Q) + 1', 'Oblique/Slant Asymptote y = mx + c found via long division.'),
                  _buildRuleLine('deg(P) > deg(Q) + 1', 'No horizontal and no oblique asymptote.'),
                ],
              ),
            ),
          ] else ...[
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  ChoiceChip(
                    label: const Text('Hyperbolic Functions'),
                    selected: _mathSelectedCheatSheetSection == 'HYPERBOLIC',
                    selectedColor: c.accentPurple,
                    backgroundColor: c.diagramInnerBg,
                    labelStyle: TextStyle(
                      color: _mathSelectedCheatSheetSection == 'HYPERBOLIC' ? Colors.white : c.textPrimary,
                      fontWeight: FontWeight.bold,
                      fontSize: 11.5,
                    ),
                    onSelected: (_) => setState(() => _mathSelectedCheatSheetSection = 'HYPERBOLIC'),
                  ),
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: const Text('Logarithms & Exponentials'),
                    selected: _mathSelectedCheatSheetSection == 'LOG_EXP',
                    selectedColor: c.accentCyan,
                    backgroundColor: c.diagramInnerBg,
                    labelStyle: TextStyle(
                      color: _mathSelectedCheatSheetSection == 'LOG_EXP' ? (c.isLight ? Colors.white : Colors.black) : c.textPrimary,
                      fontWeight: FontWeight.bold,
                      fontSize: 11.5,
                    ),
                    onSelected: (_) => setState(() => _mathSelectedCheatSheetSection = 'LOG_EXP'),
                  ),
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: const Text('Polynomial Theorems'),
                    selected: _mathSelectedCheatSheetSection == 'POLYNOMIAL',
                    selectedColor: c.accentSuccess,
                    backgroundColor: c.diagramInnerBg,
                    labelStyle: TextStyle(
                      color: _mathSelectedCheatSheetSection == 'POLYNOMIAL' ? (c.isLight ? Colors.white : Colors.black) : c.textPrimary,
                      fontWeight: FontWeight.bold,
                      fontSize: 11.5,
                    ),
                    onSelected: (_) => setState(() => _mathSelectedCheatSheetSection = 'POLYNOMIAL'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            if (_mathSelectedCheatSheetSection == 'HYPERBOLIC') ...[
              _buildFactTile('cosh x (Hyperbolic Cosine)', 'cosh x = (eˣ + e⁻ˣ) / 2', 'Even function: cosh(-x) = cosh x. Domain: ℝ. Range: [1, ∞). y-intercept: (0, 1).'),
              _buildFactTile('sinh x (Hyperbolic Sine)', 'sinh x = (eˣ - e⁻ˣ) / 2', 'Odd function: sinh(-x) = -sinh x. Domain: ℝ. Range: ℝ. Passes through origin (0, 0).'),
              _buildFactTile('tanh x (Hyperbolic Tangent)', 'tanh x = (eˣ - e⁻ˣ) / (eˣ + e⁻ˣ)', 'Odd function. Range: (-1, 1). Horizontal asymptotes: y = 1 and y = -1.'),
              _buildFactTile('Fundamental Hyperbolic Identity', 'cosh²x - sinh²x = 1', 'Notice the minus sign! Compare with trig cos²x + sin²x = 1. Also 1 - tanh²x = sech²x.'),
              _buildFactTile('HU Exam Value: sinh(ln 2)', 'sinh(ln 2) = 3/4', '(e^(ln 2) - e^(-ln 2)) / 2 = (2 - 1/2) / 2 = (3/2) / 2 = 3/4.'),
              _buildFactTile('HU Exam Value: cosh(-ln 3)', 'cosh(-ln 3) = 5/3', 'cosh(-ln 3) = cosh(ln 3) = (3 + 1/3) / 2 = (10/3) / 2 = 5/3.'),
            ] else if (_mathSelectedCheatSheetSection == 'LOG_EXP') ...[
              _buildFactTile('Product & Quotient Rules', 'log_b(xy) = log_b x + log_b y\nlog_b(x/y) = log_b x - log_b y', 'Transforms multiplication into addition, division into subtraction.'),
              _buildFactTile('Power & Change of Base', 'log_b(xᵏ) = k · log_b x\nlog_b x = ln x / ln b', 'Brings exponents to the front. Base change converts to natural log.'),
              _buildFactTile('Inverse Relationship', 'b^(log_b x) = x and log_b(bˣ) = x', 'Exponential y = bˣ and logarithmic y = log_b x are reflections across y = x.'),
              _buildFactTile('HU Exam Nested Log Value', 'log₅(log₃ 243) = 1', 'Since 243 = 3⁵, log₃ 243 = 5. Then log₅(5) = 1.'),
              _buildFactTile('Exponential Range & Asymptote', 'y = -9⁻ˣ + 3 ⇒ Range = (-∞, 3)', 'HA is y = 3. Setting y = 0 ⇒ 9⁻ˣ = 3 ⇒ 3⁻²ˣ = 3¹ ⇒ x-intercept is -1/2.'),
              _buildFactTile('Log Domain & Vertical Asymptote', 'f(x) = 1 + log₃(x - 2) ⇒ Dom = (2, ∞)', 'VA is x = 2. Setting f(x) = 0 ⇒ log₃(x - 2) = -1 ⇒ x - 2 = 1/3 ⇒ x = 7/3.'),
            ] else ...[
              _buildFactTile('Remainder Theorem', 'P(x) ÷ (x - c) ⇒ Remainder R = P(c)', 'Example: P(x) = x³ - x² + 3x - 1 divided by (x - 2) gives R = P(2) = 8 - 4 + 6 - 1 = 9.'),
              _buildFactTile('Factor Theorem', '(x - c) is a factor ⇔ P(c) = 0', 'A linear binomial (x - c) evenly divides P(x) if and only if c is a zero of P(x).'),
              _buildFactTile('Conjugate Roots Theorem', 'If a + bi is a zero ⇒ a - bi is a zero', 'For real polynomials, complex zeros always occur in conjugate pairs. Factor = x² - 2ax + (a² + b²).'),
              _buildFactTile('Rational Root Theorem', 'Potential zeros: p / q', 'p divides constant term a₀; q divides leading coefficient aₙ. Tests p(x) = 2x³ + 3x² - 23x - 12.'),
            ],
          ],
        ],
      ),
    );
  }

  Widget _buildExampleChip(String key, String label) {
    final c = EagleColors.of(context);
    final isSel = _mathSelectedAsymptoteExample == key;
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: ChoiceChip(
        label: Text(label, style: TextStyle(color: isSel ? (c.isLight ? Colors.white : Colors.black) : c.textPrimary, fontWeight: FontWeight.bold, fontSize: 11)),
        selected: isSel,
        selectedColor: c.accentCyan,
        backgroundColor: c.diagramInnerBg,
        onSelected: (_) => setState(() => _mathSelectedAsymptoteExample = key),
      ),
    );
  }

  Widget _buildAsymptoteAnalysisCard() {
    final c = EagleColors.of(context);
    String fn, dom, va, ha, hole, tip;
    if (_mathSelectedAsymptoteExample == 'HOLE') {
      fn = 'g(x) = (x² + 3x + 2) / (x² - 1) = [(x + 2)(x + 1)] / [(x - 1)(x + 1)]';
      dom = 'ℝ \\ {1, -1}';
      va = 'x = 1 (ONLY)';
      ha = 'y = 1 (since deg(P) = deg(Q) = 2, 1/1 = 1)';
      hole = 'Hole at x = -1: coordinates (-1, (-1 + 2)/(-1 - 1)) = (-1, -1/2)';
      tip = '⚠️ HU Trap: (x + 1) cancels out! So x = -1 is a HOLE, NOT a vertical asymptote!';
    } else if (_mathSelectedAsymptoteExample == 'EQUAL') {
      fn = 'f(x) = (2x² - 5x + 2) / (3x² - 5)';
      dom = 'ℝ \\ {±√(5/3)}';
      va = 'x = √(5/3) and x = -√(5/3)';
      ha = 'y = 2/3 (ratio of leading coefficients)';
      hole = 'None (no common factors between numerator and denominator)';
      tip = 'When numerator and denominator degrees are equal, HA is always an / bm.';
    } else if (_mathSelectedAsymptoteExample == 'SLANT') {
      fn = 'h(x) = (x² + 1) / (x - 1) = x + 1 + 2/(x - 1)';
      dom = 'ℝ \\ {1}';
      va = 'x = 1';
      ha = 'None (deg(P) = 2 > deg(Q) = 1)';
      hole = 'None';
      tip = 'Slant Asymptote is y = x + 1 (the polynomial quotient from polynomial long division)!';
    } else {
      fn = 'k(x) = (x + 3) / (x² - 4) = (x + 3) / [(x - 2)(x + 2)]';
      dom = 'ℝ \\ {2, -2}';
      va = 'x = 2 and x = -2';
      ha = 'y = 0 (the x-axis, since deg(P) = 1 < deg(Q) = 2)';
      hole = 'None';
      tip = 'Whenever degree of numerator is strictly less than denominator, HA is ALWAYS y = 0.';
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: c.diagramInnerBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: c.accentCyan.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(fn, style: TextStyle(color: c.accentCyan, fontSize: 13, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          _buildDetailRow('Domain', dom, c.accentCyan),
          _buildDetailRow('Vertical Asymptote (VA)', va, c.accentSuccess),
          _buildDetailRow('Horizontal / Slant Asymptote', ha, c.accentPurple),
          _buildDetailRow('Removable Discontinuity', hole, c.accentGoldText),
          const SizedBox(height: 6),
          Text(tip, style: TextStyle(color: c.accentGoldText, fontSize: 11, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, Color color) {
    final c = EagleColors.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 150,
            child: Text('$label:', style: TextStyle(color: c.textSecondary, fontSize: 11, fontWeight: FontWeight.bold)),
          ),
          Expanded(
            child: Text(value, style: TextStyle(color: color, fontSize: 11.5, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }

  Widget _buildFactTile(String title, String formula, String desc) {
    final c = EagleColors.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: c.diagramInnerBg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: c.borderSubtle),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(child: Text(title, style: TextStyle(color: c.accentCyan, fontSize: 12, fontWeight: FontWeight.bold))),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    formula,
                    textAlign: TextAlign.end,
                    style: TextStyle(color: c.accentSuccess, fontSize: 12.5, fontWeight: FontWeight.w900),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(desc, style: TextStyle(color: c.textSecondary, fontSize: 11)),
          ],
        ),
      ),
    );
  }

  Widget _buildRuleLine(String title, String rule) {
    final c = EagleColors.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text('• $title: ', style: TextStyle(color: c.accentCyan, fontSize: 11, fontWeight: FontWeight.bold)),
          ),
          Expanded(
            flex: 3,
            child: Text(rule, style: TextStyle(color: c.textSecondary, fontSize: 11)),
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // CHAPTER 4: ANALYTIC GEOMETRY — MASTER CONIC SECTIONS COMPARISON
  // ===========================================================================
  Widget _buildCh4MasterConicComparisonCard() {
    final c = EagleColors.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: c.diagramCardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: c.accentSuccess.withValues(alpha: 0.45), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: c.accentSuccess.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: c.accentSuccess),
                  ),
                  child: Text(
                    '📐 MATH 1011 • CH 4: ANALYTIC GEOMETRY',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: c.accentSuccess, fontSize: 10, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _tr('Master Conic Sections Comparison', 'Gabatee Wal-bira-qabaa Qabiyyee Geometrii', 'የኮኒክ ክፍሎች ዋና የማነፃፀሪያ ሠንጠረዥ'),
                  style: TextStyle(color: c.textPrimary, fontSize: 13.5, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: ChoiceChip(
                  label: Center(child: Text(_tr('🏛️ Master Conics Table', '🏛️ Gabatee Conics', '🏛️ የኮኒክስ ሠንጠረዥ'))),
                  selected: _mathSelectedCh4Tab == 'CONICS',
                  selectedColor: c.accentSuccess,
                  backgroundColor: c.diagramInnerBg,
                  labelStyle: TextStyle(
                    color: _mathSelectedCh4Tab == 'CONICS' ? (c.isLight ? Colors.white : Colors.black) : c.textPrimary,
                    fontWeight: FontWeight.bold,
                    fontSize: 11.5,
                  ),
                  onSelected: (_) => setState(() => _mathSelectedCh4Tab = 'CONICS'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ChoiceChip(
                  label: Center(child: Text(_tr('📏 Lines & Distances', '📏 Sararoota & Fageenya', '📏 መስመሮች እና ርቀት'))),
                  selected: _mathSelectedCh4Tab == 'LINES',
                  selectedColor: c.accentCyan,
                  backgroundColor: c.diagramInnerBg,
                  labelStyle: TextStyle(
                    color: _mathSelectedCh4Tab == 'LINES' ? (c.isLight ? Colors.white : Colors.black) : c.textPrimary,
                    fontWeight: FontWeight.bold,
                    fontSize: 11.5,
                  ),
                  onSelected: (_) => setState(() => _mathSelectedCh4Tab = 'LINES'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          if (_mathSelectedCh4Tab == 'CONICS') ...[
            Text(_tr('All 4 Conic Sections Comparison Table (Scroll Horizontally):', 'Gabatee Wal-bira-qabaa Conics 4n (Gara Mirgaatti Siqsi):', 'የ4ቱ ኮኒክ ሴክሽኖች ማነፃፀሪያ ሠንጠረዥ (ወደ ጎን ያንሸራትቱ)፦'), style: TextStyle(color: c.accentCyan, fontSize: 11.5, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),

            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Table(
                defaultColumnWidth: const FixedColumnWidth(110),
                border: TableBorder.all(color: c.borderSubtle, width: 0.8),
                children: [
                  TableRow(
                    decoration: BoxDecoration(color: c.diagramInnerBg),
                    children: const [
                      _TableHead('Conic Section'),
                      _TableHead('Standard Equation'),
                      _TableHead('Eccentricity (e)'),
                      _TableHead('Center / Vertex'),
                      _TableHead('Foci / Relationship'),
                      _TableHead('Directrix / Asymptotes'),
                    ],
                  ),
                  const TableRow(
                    children: [
                      _ConicTableCell('Circle', isHeader: true, col: Color(0xFF00F0FF)),
                      _ConicTableCell('(x - h)² + (y - k)² = r²'),
                      _ConicTableCell('e = 0', col: Color(0xFF4ADE80)),
                      _ConicTableCell('Center (h, k)'),
                      _ConicTableCell('Foci coincide at center'),
                      _ConicTableCell('D² + E² - 4F > 0 test'),
                    ],
                  ),
                  const TableRow(
                    children: [
                      _ConicTableCell('Parabola (Vertical)', isHeader: true, col: Color(0xFF38BDF8)),
                      _ConicTableCell('(x - h)² = 4p(y - k)'),
                      _ConicTableCell('e = 1', col: Color(0xFF4ADE80)),
                      _ConicTableCell('Vertex (h, k)'),
                      _ConicTableCell('Focus (h, k + p)'),
                      _ConicTableCell('Directrix y = k - p; Latus = 4|p|'),
                    ],
                  ),
                  const TableRow(
                    children: [
                      _ConicTableCell('Parabola (Horizontal)', isHeader: true, col: Color(0xFF38BDF8)),
                      _ConicTableCell('(y - k)² = 4p(x - h)'),
                      _ConicTableCell('e = 1', col: Color(0xFF4ADE80)),
                      _ConicTableCell('Vertex (h, k)'),
                      _ConicTableCell('Focus (h + p, k)'),
                      _ConicTableCell('Directrix x = h - p; Latus = 4|p|'),
                    ],
                  ),
                  const TableRow(
                    children: [
                      _ConicTableCell('Ellipse (Horizontal)', isHeader: true, col: Color(0xFFFBBF24)),
                      _ConicTableCell('(x - h)²/a² + (y - k)²/b² = 1'),
                      _ConicTableCell('0 < e < 1 (e = c/a)', col: Color(0xFF4ADE80)),
                      _ConicTableCell('Center (h, k)'),
                      _ConicTableCell('Foci (h ± c, k); c² = a² - b²'),
                      _ConicTableCell('Major axis along y = k; a > b'),
                    ],
                  ),
                  const TableRow(
                    children: [
                      _ConicTableCell('Ellipse (Vertical)', isHeader: true, col: Color(0xFFFBBF24)),
                      _ConicTableCell('(x - h)²/b² + (y - k)²/a² = 1'),
                      _ConicTableCell('0 < e < 1 (e = c/a)', col: Color(0xFF4ADE80)),
                      _ConicTableCell('Center (h, k)'),
                      _ConicTableCell('Foci (h, k ± c); c² = a² - b²'),
                      _ConicTableCell('Major axis along x = h; a > b'),
                    ],
                  ),
                  const TableRow(
                    children: [
                      _ConicTableCell('Hyperbola (Horizontal)', isHeader: true, col: Color(0xFFA855F7)),
                      _ConicTableCell('(x - h)²/a² - (y - k)²/b² = 1'),
                      _ConicTableCell('e > 1 (e = c/a)', col: Color(0xFF4ADE80)),
                      _ConicTableCell('Center (h, k)'),
                      _ConicTableCell('Foci (h ± c, k); c² = a² + b²'),
                      _ConicTableCell('Asymptotes y - k = ±(b/a)(x - h)'),
                    ],
                  ),
                  const TableRow(
                    children: [
                      _ConicTableCell('Hyperbola (Vertical)', isHeader: true, col: Color(0xFFA855F7)),
                      _ConicTableCell('(y - k)²/a² - (x - h)²/b² = 1'),
                      _ConicTableCell('e > 1 (e = c/a)', col: Color(0xFF4ADE80)),
                      _ConicTableCell('Center (h, k)'),
                      _ConicTableCell('Foci (h, k ± c); c² = a² + b²'),
                      _ConicTableCell('Asymptotes y - k = ±(a/b)(x - h)'),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: c.accentGold.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: c.accentGold),
              ),
              child: Text(
                '💡 Master Eccentricity Rule (HU Exam Favorite):\n• e = 0 ⇒ Circle\n• e = 1 ⇒ Parabola\n• 0 < e < 1 ⇒ Ellipse\n• e > 1 ⇒ Hyperbola\nIn Ellipse: c² = a² - b². In Hyperbola: c² = a² + b²!',
                style: TextStyle(color: c.accentGoldText, fontSize: 11.5, height: 1.4, fontWeight: FontWeight.w600),
              ),
            ),
          ] else ...[
            _buildFactTile(
              'Perpendicular Distance from Point to Line',
              'd = |Ax₀ + By₀ + C| / √(A² + B²)',
              'Example: P(6, 4) to 3x + 2y - 13 = 0 ⇒ d = |3(6) + 2(4) - 13| / √(9 + 4) = 13 / √13 = √13 units!',
            ),
            _buildFactTile(
              'Division Point of a Segment in Ratio m : n',
              'x₀ = (n·x₁ + m·x₂) / (m + n)\ny₀ = (n·y₁ + m·y₂) / (m + n)',
              'Example: P(-3, 3) to Q(7, 8) with ratio 2:3 ⇒ x = (3(-3) + 2(7))/5 = 1, y = (3(3) + 2(8))/5 = 5 ⇒ R(1, 5).',
            ),
            _buildFactTile(
              'Angle of Inclination and Slope',
              'm = tan θ (where 0° ≤ θ < 180°)',
              'Example: θ = 135° ⇒ m = tan(135°) = -1. Line through (3, -2) is y - (-2) = -1(x - 3) ⇒ y = -x + 1.',
            ),
            _buildFactTile(
              'Parallel & Perpendicular Lines',
              'Parallel: m₁ = m₂\nPerpendicular: m₁ · m₂ = -1',
              'Line parallel to 2x + 3y + 5 = 0 through (3, 2): 2x + 3y = 2(3) + 3(2) = 12.',
            ),
            _buildFactTile(
              'General Circle Equation Test',
              'D² + E² - 4F > 0 ⇒ Circle (radius r = (1/2)√(D² + E² - 4F))\nD² + E² - 4F = 0 ⇒ Point-Circle (-D/2, -E/2)\nD² + E² - 4F < 0 ⇒ Empty locus (no real points)',
              'Tested in HU Final Exams for x² + y² + 2x - 6y + F = 0 (Center (-1, 3)).',
            ),
          ],
        ],
      ),
    );
  }
}

class _TableHead extends StatelessWidget {
  final String text;
  const _TableHead(this.text);
  @override
  Widget build(BuildContext context) {
    final c = EagleColors.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Text(text, textAlign: TextAlign.center, style: TextStyle(color: c.accentCyan, fontSize: 11, fontWeight: FontWeight.bold)),
    );
  }
}

class _TableCell extends StatelessWidget {
  final String text;
  final bool isHighlight;
  final bool isT;
  const _TableCell(this.text, {required this.isHighlight, required this.isT});
  @override
  Widget build(BuildContext context) {
    final c = EagleColors.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(
          color: isHighlight
              ? (isT ? c.accentSuccess : c.accentDanger)
              : (isT ? c.textPrimary : c.textMuted),
          fontSize: 12,
          fontWeight: isHighlight ? FontWeight.w900 : FontWeight.w600,
        ),
      ),
    );
  }
}

class _ConicTableCell extends StatelessWidget {
  final String text;
  final bool isHeader;
  final Color? col;
  const _ConicTableCell(this.text, {this.isHeader = false, this.col});

  @override
  Widget build(BuildContext context) {
    final c = EagleColors.of(context);
    final resolvedColor = col != null
        ? c.adaptAccent(col!)
        : (isHeader ? c.accentCyan : c.textPrimary);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
      child: Text(
        text,
        textAlign: isHeader ? TextAlign.center : TextAlign.left,
        style: TextStyle(
          color: resolvedColor,
          fontSize: 10.5,
          fontWeight: isHeader ? FontWeight.w900 : FontWeight.w600,
        ),
      ),
    );
  }
}
