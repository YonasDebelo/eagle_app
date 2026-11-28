import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../main.dart' show EagleLang, EagleStateController;
import '../theme/eagle_theme.dart';
import '../widgets/eagle_glass.dart';
import '../widgets/eagle_painters.dart';

class OnboardingScreen extends StatefulWidget {
  final EagleLang initialLang;
  final String initialStream;
  final String initialDreamDept;
  final void Function(EagleLang lang, String stream, String dreamDept) onComplete;

  const OnboardingScreen({
    super.key,
    this.initialLang = EagleLang.om,
    this.initialStream = 'Natural Science',
    this.initialDreamDept = 'Software Engineering',
    required this.onComplete,
  });

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with SingleTickerProviderStateMixin {
  int _currentStep = 0;
  late EagleLang _lang;
  late String _stream;
  late String _dreamDept;
  String _university = 'Haramaya University';

  // Revealed states for Step 2 cards
  final Set<int> _revealedCards = {0}; // First card open by default

  late AnimationController _floatController;

  List<String> get _departments =>
      EagleStateController.departmentsForStream(_stream);

  final List<String> _universities = [
    'Haramaya University',
    'Addis Ababa University',
    'Jimma University',
    'Hawassa University',
    'Bahir Dar University',
  ];

  @override
  void initState() {
    super.initState();
    _lang = widget.initialLang;
    _stream = widget.initialStream;
    final allowed = EagleStateController.departmentsForStream(_stream);
    _dreamDept = allowed.contains(widget.initialDreamDept)
        ? widget.initialDreamDept
        : EagleStateController.defaultDepartmentForStream(_stream);

    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _floatController.dispose();
    super.dispose();
  }

  void _nextStep() {
    if (_currentStep < 2) {
      setState(() => _currentStep++);
    } else {
      widget.onComplete(_lang, _stream, _dreamDept);
    }
  }

  void _prevStep() {
    if (_currentStep > 0) {
      setState(() => _currentStep--);
    }
  }

  @override
  Widget build(BuildContext context) {
    return EagleAmbientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 860),
              child: Column(
                children: [
                  _buildHeaderProgressBar(),
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 350),
                      transitionBuilder: (child, animation) {
                        return FadeTransition(
                          opacity: animation,
                          child: SlideTransition(
                            position: Tween<Offset>(
                              begin: const Offset(0.04, 0),
                              end: Offset.zero,
                            ).animate(animation),
                            child: child,
                          ),
                        );
                      },
                      child: _buildCurrentStepView(),
                    ),
                  ),
                  _buildBottomNavControls(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderProgressBar() {
    final c = EagleColors.of(context);
    final progress = (_currentStep + 1) / 3.0;
    final stepTitles = ['Language & Vision', 'The Truth', 'Academic GPS'];

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: c.appBarBg,
        border: Border(
          bottom: BorderSide(
            color: c.accentCyan.withValues(alpha: 0.22),
          ),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: c.accentCyan.withValues(alpha: 0.15),
                  border: Border.all(
                    color: c.accentCyan.withValues(alpha: 0.4),
                  ),
                ),
                child: const Text('🦅', style: TextStyle(fontSize: 16)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'EAGLE ORIENTATION',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.2,
                        color: c.accentCyan,
                      ),
                    ),
                    Text(
                      'Step ${_currentStep + 1} of 3: ${stepTitles[_currentStep]}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: c.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              // Language badge chip
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: c.chipBg,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: c.borderSubtle),
                ),
                child: Text(
                  _lang == EagleLang.om
                      ? '🌳 AO'
                      : _lang == EagleLang.am
                          ? '🇪🇹 AM'
                          : '🇬🇧 EN',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: c.accentCyan,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 5,
              backgroundColor: c.divider,
              valueColor: AlwaysStoppedAnimation<Color>(c.accentCyan),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentStepView() {
    switch (_currentStep) {
      case 0:
        return _buildStep1WelcomeAndLanguage();
      case 1:
        return _buildStep2TruthScreen();
      case 2:
        return _buildStep3AcademicGPS();
      default:
        return const SizedBox.shrink();
    }
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // STEP 1 — Language & Welcome Hook
  // ═══════════════════════════════════════════════════════════════════════════
  Widget _buildStep1WelcomeAndLanguage() {
    final c = EagleColors.of(context);
    return SingleChildScrollView(
      key: const ValueKey('step1'),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Animated Soaring Eagle Header
          AnimatedBuilder(
            animation: _floatController,
            builder: (_, child) {
              final dy = math.sin(_floatController.value * math.pi * 2) * 6;
              return Transform.translate(
                offset: Offset(0, dy),
                child: child,
              );
            },
            child: Container(
              width: 170,
              height: 125,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: c.accentGold.withValues(alpha: 0.22),
                    blurRadius: 36,
                    spreadRadius: 8,
                  ),
                  BoxShadow(
                    color: c.accentCyan.withValues(alpha: 0.20),
                    blurRadius: 28,
                  ),
                ],
              ),
              child: RepaintBoundary(
                child: CustomPaint(painter: SoaringEaglePainter()),
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Hook Tag
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  c.accentGold.withValues(alpha: 0.2),
                  c.accentPink.withValues(alpha: 0.2),
                ],
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: c.accentGold.withValues(alpha: 0.55),
              ),
            ),
            child: Text(
              '⚡ THE TRANSFORMATION ENGINE',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.1,
                color: c.accentGoldText,
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Main Headline
          Text(
            'You were taught WHAT to learn.\nNow learn HOW to learn.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w900,
              color: c.textPrimary,
              height: 1.25,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 10),

          // Subtitle (trilingual)
          Text(
            _lang == EagleLang.om
                ? 'Sirna barumsaa olaanaa barattoota yunivarsiitii Itoophiyaa. Hubannoo qulqulluu fi dandeettii addaa gabbifadhu.'
                : _lang == EagleLang.am
                    ? 'ለኢትዮጵያ ዩኒቨርሲቲ ተማሪዎች የተዘጋጀ የላቀ የጥናት ሥርዓት። በሸምደዳ ፈንታ በጥልቅ ግንዛቤ ውጤታማ ሁን።'
                    : 'The elite operating system for Ethiopian university students. Transform from passive memorizer to master.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13.5,
              color: c.textSecondary,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 24),

          // Language Cards Title
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Select Your Study Language (Change anytime):',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: c.accentCyan,
              ),
            ),
          ),
          const SizedBox(height: 10),

          // Language Selection Cards
          _buildLanguageOptionCard(
            lang: EagleLang.en,
            flag: '🇬🇧',
            title: 'English Only',
            subtitle: 'University standard exams, lecture notes & exercises',
          ),
          const SizedBox(height: 10),
          _buildLanguageOptionCard(
            lang: EagleLang.om,
            flag: '🌳',
            title: 'EN+AO (English + Afaan Oromoo)',
            subtitle: 'English lecture notes paired with clear Afaan Oromoo breakdowns',
          ),
          const SizedBox(height: 10),
          _buildLanguageOptionCard(
            lang: EagleLang.am,
            flag: '🇪🇹',
            title: 'EN+AM (English + Amharic)',
            subtitle: 'English lecture notes paired with insightful Amharic explanations',
          ),
        ],
      ),
    );
  }

  Widget _buildLanguageOptionCard({
    required EagleLang lang,
    required String flag,
    required String title,
    required String subtitle,
    String? badge,
  }) {
    final c = EagleColors.of(context);
    final isSelected = _lang == lang;

    return InkWell(
      onTap: () => setState(() => _lang = lang),
      borderRadius: BorderRadius.circular(18),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          gradient: isSelected
              ? LinearGradient(
                  colors: c.isLight
                      ? [
                          c.accentCyan.withValues(alpha: 0.14),
                          c.accentPurple.withValues(alpha: 0.12),
                        ]
                      : [const Color(0xFF16255E), const Color(0xFF24164E)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : LinearGradient(
                  colors: [c.glassTop, c.glassBottom],
                ),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isSelected ? c.accentCyan : c.borderSubtle,
            width: isSelected ? 1.8 : 1.0,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: c.accentCyan.withValues(alpha: c.isLight ? 0.18 : 0.28),
                    blurRadius: 16,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected
                    ? c.accentCyan.withValues(alpha: 0.2)
                    : c.divider.withValues(alpha: 0.25),
                border: Border.all(
                  color: isSelected ? c.accentCyan : Colors.transparent,
                ),
              ),
              child: Center(
                child: Text(flag, style: const TextStyle(fontSize: 22)),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          title,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: isSelected ? c.textPrimary : c.textSecondary,
                          ),
                        ),
                      ),
                      if (badge != null) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                          decoration: BoxDecoration(
                            color: c.accentGold.withValues(alpha: 0.22),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: c.accentGold,
                              width: 0.8,
                            ),
                          ),
                          child: Text(
                            badge,
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w900,
                              color: c.accentGoldText,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 11.5,
                      color: c.textMuted,
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected ? c.accentCyan : Colors.transparent,
                border: Border.all(
                  color: isSelected ? c.accentCyan : c.borderSubtle,
                  width: 1.6,
                ),
              ),
              child: isSelected
                  ? Icon(Icons.check, size: 16, color: c.isLight ? Colors.white : Colors.black)
                  : null,
            ),
          ],
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // STEP 2 — "Why Smart Students Fail" (The Truth Screen)
  // ═══════════════════════════════════════════════════════════════════════════
  Widget _buildStep2TruthScreen() {
    final c = EagleColors.of(context);
    return SingleChildScrollView(
      key: const ValueKey('step2'),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: c.accentDanger.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: const Text('⚠️', style: TextStyle(fontSize: 18)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Why Smart Students Fail',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        color: c.textPrimary,
                      ),
                    ),
                    Text(
                      'Tap each card to unveil the reality behind campus exams.',
                      style: TextStyle(fontSize: 12, color: c.textSecondary),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // 3 Truth Reveal Cards
          _buildTruthRevealCard(
            index: 0,
            mythLabel: '❌ The Myth',
            mythEn: 'Students who score 550+ are just naturally gifted.',
            mythLocal: _lang == EagleLang.om
                ? 'Barattoonni 550+ galmeessan uumamaan dandeettii addaa qabu jedhama.'
                : _lang == EagleLang.am
                    ? '550+ የሚያመጡ ተማሪዎች በተፈጥሮ የተለየ አእምሮ ያላቸው ናቸው ተብሎ ይታሰባል።'
                    : null,
            truthLabel: '✅ The Truth',
            truthEn:
                'It is strategy, not IQ. Staying up until 3:00 AM rereading notes only creates the Illusion of Competence.',
            truthLocal: _lang == EagleLang.om
                ? 'Dandeettii uumamaa osoo hin taane tarsiimoodha. Halkan guutuu dubbisuun dandeettii sobaa (Illusion of Competence) uuma.'
                : _lang == EagleLang.am
                    ? 'ስልት እንጂ የተፈጥሮ ችሎታ አይደለም። ሌሊቱን ሙሉ ማስታወሻ ደጋግሞ ማንበብ የማወቅ የውሸት ስሜት ይፈጥራል።'
                    : null,
            principle: 'Re-reading ≠ Learning. Retrieval = Mastery.',
            accentColor: const Color(0xFF38BDF8),
          ),
          const SizedBox(height: 14),

          _buildTruthRevealCard(
            index: 1,
            mythLabel: '❌ The Trap',
            mythEn: 'Reading and highlighting = Studying.',
            mythLocal: _lang == EagleLang.om
                ? 'Dubbisuu fi qalama halluun sararuu = Qayyabachuu.'
                : _lang == EagleLang.am
                    ? 'ማንበብ እና በከለር ማስመር = ማጥናት።'
                    : null,
            truthLabel: '✅ The EAGLE Method',
            truthEn:
                'Root-First Understanding + Active Retrieval + Forensic Teacher Trap Analysis.',
            truthLocal: _lang == EagleLang.om
                ? 'Hundee dursee hubachuu + Of-gaafachuu (Active Retrieval) + Kiyyoo barsiisotaa qorachuu.'
                : _lang == EagleLang.am
                    ? 'የስረ-መሰረት ግንዛቤ + ራስን መጠየቅ (Active Retrieval) + የአስተማሪዎችን የወጥመድ ጥያቄዎች መለየት።'
                    : null,
            principle: 'Understand the Root before memorizing the Leaves.',
            accentColor: const Color(0xFFA855F7),
          ),
          const SizedBox(height: 14),

          _buildTruthRevealCard(
            index: 2,
            mythLabel: '🎯 The Promise',
            mythEn:
                'Every chapter in EAGLE shows you WHY it exists, connects it to campus life, and exposes how Haramaya examiners design traps.',
            mythLocal: _lang == EagleLang.om
                ? 'Boqqonni EAGLE hundi maaliif akka jiru ibsa, jireenya kaampaasii waliin wal-qabsiisa, fi kiyyoo qormaata HU ifa baasa.'
                : _lang == EagleLang.am
                    ? 'በEAGLE ውስጥ እያንዳንዱ ምዕራፍ ለምን እንደሚያስፈልግ ያስረዳል፣ ከግቢ ሕይወት ጋር ያገናኛል፣ እንዲሁም የሐረማያ ፈታኞች የሚያዘጋጇቸውን ወጥመዶች ያጋልጣል።'
                : null,
            truthLabel: '🦅 The Advantage',
            truthEn:
                'You never walk into a midterm or final blind. You see the questions through the eyes of the professor who wrote them.',
            truthLocal: _lang == EagleLang.om
                ? 'Qormaataaf tasa hin qophooftu. Ija barsiisaa qormaata baaseen ilaaltee deebista.'
                : _lang == EagleLang.am
                    ? 'ፈተና ውስጥ ያለምንም ፍርሃት ትገባለህ። ጥያቄዎችን ፈተናውን ባዘጋጀው ፕሮፌሰር እይታ ትረዳቸዋለህ።'
                : null,
            principle: 'See What Other Students Miss.',
            accentColor: const Color(0xFFF59E0B),
          ),
        ],
      ),
    );
  }

  Widget _buildTruthRevealCard({
    required int index,
    required String mythLabel,
    required String mythEn,
    String? mythLocal,
    required String truthLabel,
    required String truthEn,
    String? truthLocal,
    required String principle,
    required Color accentColor,
  }) {
    final c = EagleColors.of(context);
    final isRevealed = _revealedCards.contains(index);

    return InkWell(
      onTap: () {
        setState(() {
          if (isRevealed) {
            _revealedCards.remove(index);
          } else {
            _revealedCards.add(index);
          }
        });
      },
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 260),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [c.glassTop, c.glassBottom],
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isRevealed
                ? accentColor.withValues(alpha: 0.6)
                : c.borderSubtle,
            width: 1.3,
          ),
          boxShadow: isRevealed
              ? [
                  BoxShadow(
                    color: accentColor.withValues(alpha: c.isLight ? 0.14 : 0.22),
                    blurRadius: 18,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top tag & reveal toggle
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: isRevealed
                          ? c.accentSuccess.withValues(alpha: 0.18)
                          : c.accentDanger.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: isRevealed
                            ? c.accentSuccess
                            : c.accentDanger.withValues(alpha: 0.6),
                      ),
                    ),
                    child: Text(
                      isRevealed ? truthLabel : mythLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: isRevealed ? c.accentSuccess : c.accentDanger,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      isRevealed ? 'Hide Truth' : 'Tap to Reveal',
                      style: TextStyle(
                        fontSize: 11,
                        color: isRevealed ? c.textSecondary : c.accentCyan,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      isRevealed
                          ? Icons.keyboard_arrow_up_rounded
                          : Icons.keyboard_arrow_down_rounded,
                      color: isRevealed ? c.textSecondary : c.accentCyan,
                      size: 18,
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Myth Text
            Text(
              mythEn,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: isRevealed ? c.textMuted : c.textPrimary,
                decoration: isRevealed ? TextDecoration.lineThrough : null,
                decorationColor: c.accentDanger,
                decorationThickness: 2,
              ),
            ),
            if (mythLocal != null && !isRevealed) ...[
              const SizedBox(height: 4),
              Text(
                mythLocal,
                style: TextStyle(
                  fontSize: 12.5,
                  color: _lang == EagleLang.om ? c.aoText : c.amText,
                  height: 1.35,
                ),
              ),
            ],

            // Truth Section (revealed)
            if (isRevealed) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: c.optionBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: accentColor.withValues(alpha: 0.45),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      truthEn,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.bold,
                        color: c.textPrimary,
                        height: 1.4,
                      ),
                    ),
                    if (truthLocal != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        truthLocal,
                        style: TextStyle(
                          fontSize: 12.5,
                          color: _lang == EagleLang.om ? c.aoText : c.amText,
                          height: 1.35,
                        ),
                      ),
                    ],
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: c.accentGold.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        '⚡ $principle',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: c.accentGoldText,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // STEP 3 — Academic GPS Setup (University, Stream & Dream Department)
  // ═══════════════════════════════════════════════════════════════════════════
  Widget _buildStep3AcademicGPS() {
    final c = EagleColors.of(context);
    return SingleChildScrollView(
      key: const ValueKey('step3'),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: c.accentCyan.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: const Text('🧭', style: TextStyle(fontSize: 18)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Academic GPS Setup',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        color: c.textPrimary,
                      ),
                    ),
                    Text(
                      'Lock in your campus destination for targeted exam intelligence.',
                      style: TextStyle(fontSize: 12, color: c.textSecondary),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          // 1. University Selector
          Text(
            'Target University:',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: c.accentCyan,
            ),
          ),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            decoration: BoxDecoration(
              color: c.chipBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: c.accentCyan.withValues(alpha: 0.4)),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _university,
                isExpanded: true,
                dropdownColor: c.isLight ? Colors.white : const Color(0xFF14183E),
                icon: Icon(Icons.arrow_drop_down, color: c.accentCyan),
                items: _universities.map((u) {
                  return DropdownMenuItem(
                    value: u,
                    child: Row(
                      children: [
                        const Text('🏛️ ', style: TextStyle(fontSize: 16)),
                        Expanded(
                          child: Text(
                            u,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: c.textPrimary,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _university = val);
                },
              ),
            ),
          ),
          const SizedBox(height: 6),
          // University Policy Note
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: c.optionBg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: c.borderSubtle),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline_rounded, size: 14, color: c.textMuted),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    '1 free change allowed; afterwards verified via EAGLE Telegram Support.',
                    style: TextStyle(fontSize: 11, color: c.textMuted),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // 2. Stream Toggle
          Text(
            'Freshman Stream:',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: c.accentCyan,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _buildStreamToggleOption(
                  title: '🔬 Natural Science',
                  value: 'Natural Science',
                  subtitle: 'Pre-Engineering, Medicine, Computing, Agriculture',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildStreamToggleOption(
                  title: '⚖️ Social Science',
                  value: 'Social Science',
                  subtitle: 'Law, Economics, Business, Social Studies',
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // 3. Dream Department Chips
          Text(
            'Dream Department Target (Sets your competitive bar):',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: c.accentCyan,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 10,
            children: _departments.map((dept) {
              final isSelected = _dreamDept == dept;
              final emoji = _emojiForDepartment(dept);

              return ChoiceChip(
                selected: isSelected,
                showCheckmark: isSelected,
                checkmarkColor: c.isLight ? Colors.white : Colors.black,
                backgroundColor: c.chipBg,
                selectedColor: c.accentCyan,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(
                    color: isSelected ? c.accentCyan : c.borderSubtle,
                    width: 1.2,
                  ),
                ),
                labelPadding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                label: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(emoji, style: const TextStyle(fontSize: 14)),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        dept,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.bold,
                          color: isSelected
                              ? (c.isLight ? Colors.white : Colors.black)
                              : c.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
                onSelected: (selected) {
                  if (selected) setState(() => _dreamDept = dept);
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 22),

          // Setup Summary Card
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [c.glassTop, c.glassBottom],
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: c.accentCyan.withValues(alpha: 0.4),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [c.accentCyan, c.accentPurple],
                    ),
                  ),
                  child: const Center(
                    child: Text('🎯', style: TextStyle(fontSize: 20)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Target: $_dreamDept',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: c.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '$_university • $_stream',
                        style: TextStyle(
                          fontSize: 12,
                          color: c.accentCyan,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _emojiForDepartment(String dept) {
    if (dept.contains('Medicine')) return '🩺';
    if (dept.contains('Pharmacy')) return '💊';
    if (dept.contains('Public Health')) return '🏥';
    if (dept.contains('Nursing')) return '👩‍⚕️';
    if (dept.contains('Health')) return '🧬';
    if (dept.contains('Software')) return '💻';
    if (dept.contains('Computer Science')) return '🖥️';
    if (dept.contains('Information Technology')) return '🌐';
    if (dept.contains('Information Systems')) return '🗄️';
    if (dept.contains('Civil')) return '🏗️';
    if (dept.contains('Law')) return '⚖️';
    if (dept.contains('Economics')) return '📈';
    if (dept.contains('Accounting')) return '💰';
    if (dept.contains('Management')) return '📋';
    return '🎓';
  }

  Widget _buildStreamToggleOption({
    required String title,
    required String value,
    required String subtitle,
  }) {
    final c = EagleColors.of(context);
    final isSelected = _stream == value;

    return InkWell(
      onTap: () => setState(() {
        _stream = value;
        final allowed = EagleStateController.departmentsForStream(value);
        if (!allowed.contains(_dreamDept)) {
          _dreamDept = EagleStateController.defaultDepartmentForStream(value);
        }
      }),
      borderRadius: BorderRadius.circular(16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected
              ? c.accentCyan.withValues(alpha: c.isLight ? 0.14 : 0.22)
              : c.chipBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? c.accentCyan : c.borderSubtle,
            width: isSelected ? 1.6 : 1.0,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.bold,
                color: isSelected ? c.textPrimary : c.textSecondary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 10.5,
                color: c.textMuted,
                height: 1.25,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // BOTTOM NAVIGATION CONTROLS
  // ═══════════════════════════════════════════════════════════════════════════
  Widget _buildBottomNavControls() {
    final c = EagleColors.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: BoxDecoration(
        color: c.navBottom,
        border: Border(
          top: BorderSide(
            color: c.borderSubtle,
          ),
        ),
      ),
      child: Row(
        children: [
          if (_currentStep > 0) ...[
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: c.textSecondary,
                side: BorderSide(color: c.borderSubtle),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
              onPressed: _prevStep,
              icon: const Icon(Icons.arrow_back_rounded, size: 16),
              label: const Text('Back'),
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: GestureDetector(
              onTap: _nextStep,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                decoration: BoxDecoration(
                  gradient: _currentStep == 2
                      ? const LinearGradient(
                          colors: [Color(0xFF00F0FF), Color(0xFF7C3AED)],
                        )
                      : const LinearGradient(
                          colors: [Color(0xFF2563EB), Color(0xFF00C6FF)],
                        ),
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: [
                    BoxShadow(
                      color: _currentStep == 2
                          ? const Color(0xFF7C3AED).withValues(alpha: 0.45)
                          : const Color(0xFF00F0FF).withValues(alpha: 0.35),
                      blurRadius: 18,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      _currentStep == 0
                          ? 'Next: Discover The Truth →'
                          : _currentStep == 1
                              ? 'Next: Academic GPS Setup →'
                              : 'Enter EAGLE (+50 EIS)',
                      maxLines: 1,
                      softWrap: false,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
