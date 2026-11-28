import 'package:flutter/material.dart';
import '../main.dart' show EagleLang;
import '../theme/eagle_theme.dart';
import 'math_visual_diagrams.dart';
import 'physics_visual_diagrams.dart';

export 'physics_visual_diagrams.dart';

class LessonMultimediaSection extends StatefulWidget {
  final int chapterNumber;
  final int lessonIndex;
  final EagleLang lang;
  final String lessonTitle;
  final String courseCode;
  final String? videoUrl;
  final String? audioAsset;

  const LessonMultimediaSection({
    super.key,
    required this.chapterNumber,
    required this.lessonIndex,
    required this.lang,
    required this.lessonTitle,
    this.courseCode = 'PHIL 1011',
    this.videoUrl,
    this.audioAsset,
  });

  @override
  State<LessonMultimediaSection> createState() => _LessonMultimediaSectionState();
}

class _LessonMultimediaSectionState extends State<LessonMultimediaSection> {
  bool _isCachedOffline = false;
  bool _isDownloading = false;
  String? _selectedMatrixNode;
  String _selectedVennType = 'A'; // A, E, I, O for Chapter 6 Interactive Venn Diagram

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

  void _openVideoModal(BuildContext context) {
    final c = EagleColors.of(context);
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: c.diagramCardBg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: c.accentCyan, width: 1.5),
        ),
        title: Row(
          children: [
            Icon(Icons.play_circle_fill_rounded, color: c.accentCyan, size: 26),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                widget.lessonTitle,
                style: TextStyle(color: c.textPrimary, fontSize: 14, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: 170,
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: c.isLight
                      ? [const Color(0xFFE0F2FE), const Color(0xFFEDE9FE)]
                      : [const Color(0xFF1E1B4B), const Color(0xFF090D16)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: c.borderSubtle),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.ondemand_video_rounded, size: 48, color: c.accentCyan),
                      const SizedBox(height: 10),
                      Text(
                        _tr(
                          '🦅 EAGLE Concept Micro-Lecture (2:15)',
                          '🦅 Viidiyoo Gabaabaa Yaad-rimee EAGLE (2:15)',
                          '🦅 የEAGLE አጭር የቪዲዮ ትምህርት (2:15)',
                        ),
                        textAlign: TextAlign.center,
                        style: TextStyle(color: c.textPrimary, fontSize: 12, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _isCachedOffline
                            ? _tr('✅ Ready in Offline Dorm Cache (6.4 MB)', '✅ Offline\'dhaan Kuufameera (6.4 MB)', '✅ ያለ ኢንተርኔት ለመታየት ተቀምጧል (6.4 MB)')
                            : _tr('Streams in 480p Smart-Data Mode', 'Data xiqqoon (480p) kan hojjetu', 'በአነስተኛ ዳታ (480p) የሚሰራ'),
                        style: TextStyle(color: c.accentGoldText, fontSize: 11),
                      ),
                    ],
                  ),
                  Positioned(
                    bottom: 8,
                    left: 12,
                    right: 12,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: 0.35,
                        backgroundColor: c.divider,
                        valueColor: AlwaysStoppedAnimation<Color>(c.accentCyan),
                        minHeight: 4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              _tr(
                '💡 Tip: Connect your Cloud/Telegram CDN or local MP4 asset URL in JSON ("video_url") to stream directly here.',
                '💡 Hubachiisa: Liinkii viidiyoo Cloud/Telegram ykn MP4 JSON keessatti ("video_url") galchuun kallattiin asirratti taphachiisuu dandeessa.',
                '💡 ጠቃሚ ምክር፦ የቪዲዮ ሊንኩን በJSON ("video_url") ውስጥ በማስገባት በቀጥታ እዚህ ማጫወት ይቻላል።',
              ),
              style: TextStyle(color: c.textSecondary, fontSize: 11.5, height: 1.35),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(_tr('Close', 'Cufi', 'ዝጋ'), style: TextStyle(color: c.accentCyan)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = EagleColors.of(context);
    final diagramWidget = _buildInteractiveDiagram();
    final hasMedia = (widget.videoUrl != null && widget.videoUrl!.trim().isNotEmpty) ||
        (widget.audioAsset != null && widget.audioAsset!.trim().isNotEmpty);

    if (!hasMedia && diagramWidget == null) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 1. Lightweight On-Demand Video Micro-Lecture Banner (only when media is wired)
        if (hasMedia)
          Container(
          margin: const EdgeInsets.only(bottom: 14),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: c.isLight
                  ? [const Color(0xFFE0F2FE), const Color(0xFFF5F3FF)]
                  : [const Color(0xFF1E1B4B), const Color(0xFF172554)],
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: c.accentCyan.withValues(alpha: 0.4)),
          ),
          child: Row(
            children: [
              InkWell(
                onTap: () => _openVideoModal(context),
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: c.accentCyan.withValues(alpha: 0.15),
                    border: Border.all(color: c.accentCyan, width: 1.5),
                  ),
                  child: Icon(Icons.play_arrow_rounded, color: c.accentCyan, size: 28),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: InkWell(
                  onTap: () => _openVideoModal(context),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: c.accentPurple.withValues(alpha: 0.18),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                _tr('🎬 2-MIN VIDEO SUMMARY', '🎬 VIIDIYOO DAQIIQAA 2', '🎬 የ2 ደቂቃ ቪዲዮ ማጠቃለያ'),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(color: c.accentPurple, fontSize: 9.5, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              '• 6.4 MB',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(color: c.textMuted, fontSize: 10),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _tr(
                          'Watch visual concept breakdown (EN)',
                          'Ibsa viidiyoo gabaabaa daawwadhu (AO)',
                          'ምስላዊ የቪዲዮ ማብራሪያውን ይመልከቱ (AM)',
                        ),
                        style: TextStyle(color: c.textPrimary, fontSize: 12, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                tooltip: _tr('Save for Offline Dorm Study', 'Offline\'dhaaf Olkaa\'i', 'ያለ ኢንተርኔት ለማየት አስቀምጥ'),
                onPressed: _isCachedOffline || _isDownloading
                    ? null
                    : () async {
                        setState(() => _isDownloading = true);
                        await Future.delayed(const Duration(milliseconds: 900));
                        if (mounted) {
                          setState(() {
                            _isDownloading = false;
                            _isCachedOffline = true;
                          });
                        }
                      },
                icon: _isDownloading
                    ? SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2, color: c.accentCyan),
                      )
                    : Icon(
                        _isCachedOffline ? Icons.offline_pin_rounded : Icons.download_for_offline_outlined,
                        color: _isCachedOffline ? c.accentSuccess : c.textSecondary,
                        size: 24,
                      ),
              ),
            ],
          ),
        ),

        // 2. Zero-Lag Native Interactive Flowchart / Diagram (if applicable to this lesson)
        if (diagramWidget != null) ...[
          diagramWidget,
          const SizedBox(height: 16),
        ],
      ],
    );
  }

  Widget? _buildInteractiveDiagram() {
    final code = widget.courseCode.replaceAll('_', ' ').trim().toUpperCase();
    if (code == 'MATH 1011' || (code.contains('MATH') && !code.contains('SS'))) {
      if (widget.chapterNumber >= 3 && widget.lessonIndex != 0) return null;
      if (widget.lessonIndex > 3) return null;
      return MathInteractiveReferenceCard(
        chapterNumber: widget.chapterNumber,
        lessonIndex: widget.lessonIndex,
        lang: widget.lang,
      );
    } else if (code == 'PHYS 1011' || code.contains('PHYS')) {
      if (widget.lessonIndex != 0) return null;
      return PhysicsInteractiveReferenceCard(
        chapterNumber: widget.chapterNumber,
        lessonIndex: widget.lessonIndex,
        lang: widget.lang,
      );
    } else if (code == 'ECON 1011' || code.contains('ECON 1011') || code.startsWith('ECON')) {
      if (widget.lessonIndex != 0) return null;
      return EconInteractiveReferenceCard(
        chapterNumber: widget.chapterNumber,
        lessonIndex: widget.lessonIndex,
        lang: widget.lang,
      );
    } else if (code == 'FLEN 1011' || code.contains('FLEN 1011') || code.contains('ENGL')) {
      if (widget.lessonIndex != 0) return null;
      return EnglishInteractiveReferenceCard(
        chapterNumber: widget.chapterNumber,
        lessonIndex: widget.lessonIndex,
        lang: widget.lang,
      );
    } else if (code == 'MCED 1011' || code == 'MCIE 1012' || code.contains('MCED') || code.contains('MCIE') || code.contains('CIVI')) {
      if (widget.lessonIndex != 0) return null;
      return CivicsInteractiveReferenceCard(
        chapterNumber: widget.chapterNumber,
        lessonIndex: widget.lessonIndex,
        lang: widget.lang,
      );
    } else if (code == 'HIST 1012' || code.contains('HIST 1012') || code.contains('HIST')) {
      if (widget.lessonIndex != 0) return null;
      return HistoryInteractiveReferenceCard(
        chapterNumber: widget.chapterNumber,
        lessonIndex: widget.lessonIndex,
        lang: widget.lang,
      );
    } else if (code == 'ANTH 1012' || code == 'ANTH 101' || code.contains('ANTH 1012') || code.contains('ANTH')) {
      if (widget.lessonIndex != 0) return null;
      return AnthropologyInteractiveReferenceCard(
        chapterNumber: widget.chapterNumber,
        lessonIndex: widget.lessonIndex,
        lang: widget.lang,
      );
    } else if (code == 'SNIE 1012' || code == 'SNIE 101' || code.contains('SNIE') || code.contains('INCL')) {
      if (widget.lessonIndex != 0) return null;
      return InclusivenessInteractiveReferenceCard(
        chapterNumber: widget.chapterNumber,
        lessonIndex: widget.lessonIndex,
        lang: widget.lang,
      );
    } else if (code == 'GEES 1011' || code.contains('GEES')) {
      if (widget.lessonIndex != 0) return null;
      return GeographyInteractiveReferenceCard(
        chapterNumber: widget.chapterNumber,
        lessonIndex: widget.lessonIndex,
        lang: widget.lang,
      );
    } else if (code == 'PSYC 1011' || code.contains('PSYC')) {
      if (widget.lessonIndex != 0) return null;
      return PsychologyInteractiveReferenceCard(
        chapterNumber: widget.chapterNumber,
        lessonIndex: widget.lessonIndex,
        lang: widget.lang,
      );
    } else if (code == 'PHIL 1011') {
      if (widget.chapterNumber == 1) {
        if (widget.lessonIndex == 0) {
          return _buildChapter1PhilosophyBranchesDiagram();
        }
      } else if (widget.chapterNumber == 2) {
        switch (widget.lessonIndex) {
          case 0:
            return _buildArgumentAnatomyDiagram();
          case 1:
            return _buildArgVsExplanationDiagram();
          case 2:
            return _buildDeductiveVsInductiveFormsDiagram();
          case 3:
            return _buildHurleyMasterEvaluationTree();
        }
      } else if (widget.chapterNumber == 3) {
        switch (widget.lessonIndex) {
          case 0:
            return _buildCh3LanguageDefectsAndDisputesDiagram();
          case 1:
            return _buildCh3IntensionExtensionPyramid();
          case 2:
            return _buildCh3DefinitionsMasterMatrix();
        }
      } else if (widget.chapterNumber == 4) {
        switch (widget.lessonIndex) {
          case 0:
            return _buildCh4PhilosophersAndStandardsDiagram();
          case 1:
            return _buildCh4ConductPrinciplesMatrix();
          case 2:
            return _buildCh4BarriersTreeDiagram();
        }
      } else if (widget.chapterNumber == 5) {
        switch (widget.lessonIndex) {
          case 0:
            return _buildCh5RelevanceFallaciesDiagram();
          case 1:
            return _buildCh5WeakInductionFallaciesDiagram();
          case 2:
            return _buildCh5PresumptionAmbiguityGrammarDiagram();
        }
      } else if (widget.chapterNumber == 6) {
        switch (widget.lessonIndex) {
          case 0:
            return _buildCh6InteractiveVennAndDistribution();
          case 1:
            return _buildCh6SquareOfOppositionDiagram();
          case 2:
            return _buildCh6OperationsMatrixDiagram();
        }
      }
    }
    return null;
  }

  // ===========================================================================
  // CHAPTER 1 DIAGRAM: 4 CORE BRANCHES OF PHILOSOPHY
  // ===========================================================================
  Widget _buildChapter1PhilosophyBranchesDiagram() {
    final branches = [
      {
        'icon': '🌌',
        'title': _tr('1. Metaphysics', '1. Meetaafiiziksii', '1. ሜታፊዚክስ (Metaphysics)'),
        'focus': _tr('Ultimate Reality & Being', 'Dhugaa Dhumaa fi Jireenya', 'የመጨረሻው እውነታና ህልውና'),
        'sub': _tr('Ontology, Cosmology, Theology, Anthropology', 'Ontooloojii, Koosmooloojii, Ti\'ooloojii, Antirooppooloojii', 'ኦንቶሎጂ፣ ኮስሞሎጂ፣ ቲዎሎጂ፣ አንትሮፖሎጂ'),
        'color': const Color(0xFF38BDF8),
      },
      {
        'icon': '🧠',
        'title': _tr('2. Epistemology', '2. Ippisteemooloojii', '2. ኢፒስቴሞሎጂ (Epistemology)'),
        'focus': _tr('Knowledge, Truth & Justification', 'Beekumsa, Dhugaa fi Mirkaneessa', 'ዕውቀት፣ እውነትና ማረጋገጫ'),
        'sub': _tr('Empiricism (Senses) vs. Rationalism (Reason)', 'Impiiriizimii (Miira) vs. Raashinaaliizimii (Sababa)', 'ኢምፒሪሲዝም (ስሜት) እና ራሽናሊዝም (ምክንያት)'),
        'color': const Color(0xFFA855F7),
      },
      {
        'icon': '⚖️',
        'title': _tr('3. Axiology', '3. Aksi\'ooloojii', '3. አክሲዮሎጂ (Axiology)'),
        'focus': _tr('Theory of Value', 'Ti\'oorii Gatii (Value)', 'የእሴት ንድፈ-ሐሳብ'),
        'sub': _tr('Ethics (Moral), Aesthetics (Beauty), Social/Political', 'Naamusa (Ethics), Miidhagina (Aesthetics), Siyaasaa', 'ሥነ-ምግባር (Ethics)፣ ሥነ-ውበት (Aesthetics)፣ ፖለቲካ'),
        'color': const Color(0xFFFBBF24),
      },
      {
        'icon': '📐',
        'title': _tr('4. Logic', '4. Loojikii', '4. ሎጂክ (Logic)'),
        'focus': _tr('Rules of Correct Reasoning', 'Seerota Xiinxala Sirrii', 'የትክክለኛ አስተሳሰብ ሕጎች'),
        'sub': _tr('Evaluates Arguments (Deduction & Induction)', 'Falmiiwwan Madaala (Deduction & Induction)', 'ሙግቶችን ይመዝናል (Deduction & Induction)'),
        'color': const Color(0xFF4ADE80),
      },
    ];

    final c = EagleColors.of(context);
    return _diagramContainer(
      badge: _tr('📊 INTERACTIVE CONCEPT MAP', '📊 KAARTAA YAAD-RIMEE', '📊 ምስላዊ የጽንሰ-ሐሳብ ካርታ'),
      title: _tr('The 4 Pillars of Philosophy (Exam Blueprint)', 'Utubaalee Falaasamaa 4n', '4ቱ የፍልስፍና ምሶሶዎች'),
      child: Column(
        children: branches.map((b) {
          final color = c.adaptAccent(b['color'] as Color);
          return Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: c.isLight ? 0.08 : 0.15),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: color.withValues(alpha: 0.45)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(b['icon'] as String, style: const TextStyle(fontSize: 22)),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            b['title'] as String,
                            style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 13),
                          ),
                          Flexible(
                            child: Text(
                              b['focus'] as String,
                              style: TextStyle(color: c.textPrimary, fontSize: 11, fontWeight: FontWeight.w600),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        b['sub'] as String,
                        style: TextStyle(color: c.textSecondary, fontSize: 11),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  // ===========================================================================
  // CHAPTER 2, LESSON 1: ARGUMENT ANATOMY FLOWCHART
  // ===========================================================================
  Widget _buildArgumentAnatomyDiagram() {
    final c = EagleColors.of(context);
    return _diagramContainer(
      badge: _tr('🧱 VISUAL FLOWCHART', '🧱 CAASAA FALMII', '🧱 የሙግት መዋቅር ንድፍ'),
      title: _tr('How Premises Force a Conclusion', 'Ragaawwan Akkamiin Xumura Dirqisiisu?', 'መነሻዎች እንዴት መደምደሚያን ያስገኛሉ?'),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _flowBox(
                  title: _tr('PREMISE 1 (Evidence)', 'RAGAA 1 (Premise)', 'መነሻ 1 (Premise)'),
                  sub: _tr('"Since all humans are mortal..."', '"Ilmi namaa hundi ni du\'a..."', '"ሁሉም ሰው ሟች ስለሆነ..."'),
                  color: const Color(0xFF38BDF8),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Text('+', style: TextStyle(color: c.textPrimary, fontSize: 20, fontWeight: FontWeight.bold)),
              ),
              Expanded(
                child: _flowBox(
                  title: _tr('PREMISE 2 (Evidence)', 'RAGAA 2 (Premise)', 'መነሻ 2 (Premise)'),
                  sub: _tr('"...and Socrates is human"', '"...Sookiraates immoo nama"', '"...ሶቅራጥስ ደግሞ ሰው ነው"'),
                  color: const Color(0xFF38BDF8),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Icon(Icons.arrow_downward_rounded, color: c.accentGoldText, size: 24),
          ),
          _flowBox(
            title: _tr('🎯 CONCLUSION (Target Claim Supported by Evidence)', '🎯 XUMURA (Conclusion - Ragaawwaniin Kan Mirkanaa\'e)', '🎯 መደምደሚያ (Conclusion - በማስረጃ የተደገፈ)'),
            sub: _tr('"Therefore, Socrates is mortal."', '"Kanaafuu (Therefore), Sookiraates ni du\'a."', '"ስለዚህ (Therefore) ሶቅራጥስ ሟች ነው።"'),
            color: const Color(0xFF4ADE80),
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // CHAPTER 2, LESSON 2: ARGUMENT VS. EXPLANATION SPLIT MATRIX
  // ===========================================================================
  Widget _buildArgVsExplanationDiagram() {
    return _diagramContainer(
      badge: _tr('🔍 EXAM COMPARISON MATRIX', '🔍 WALBIRA QABUU QORMAATAA', '🔍 የፈተና ማነጻጸሪያ ሰንጠረዥ'),
      title: _tr('Argument vs. Explanation (The "Because" Trap)', 'Falmii vs. Ibsa (Kiyyoo Jecha "Because")', 'ሙግት እና ማብራሪያ (የ"Because" ወጥመድ)'),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: _flowBox(
              title: _tr('⚔️ ARGUMENT', '⚔️ FALMII (Argument)', '⚔️ ሙግት (Argument)'),
              sub: _tr(
                '• Goal: PROVE a disputed claim.\n• Premise = Evidence\n• Conclusion = Controversial (not yet accepted fact).',
                '• Kaayyoo: Hima falmisiisaa MIRKANEESSUU.\n• Premise = Ragaa\n• Conclusion = Dhugaa namuu duraan hin fudhanne.',
                '• ዓላማ፦ አከራካሪ ሐሳብን ማረጋገጥ።\n• Premise = ማስረጃ\n• Conclusion = ገና ያልተረጋገጠ ሐሳብ።',
              ),
              color: const Color(0xFF00F0FF),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _flowBox(
              title: _tr('💡 EXPLANATION', '💡 IBSA (Explanation)', '💡 ማብራሪያ (Explanation)'),
              sub: _tr(
                '• Goal: Show WHY an accepted fact happened.\n• Explanans = Cause\n• Explanandum = Already accepted fact!',
                '• Kaayyoo: Wanti beekamaan tokko MAALIIF akka uumame ibsuu.\n• Explanans = Sababa\n• Explanandum = Dhugaa beekamaa!',
                '• ዓላማ፦ የታወቀ ክስተት ለምን እንደተፈጠረ ማስረዳት።\n• Explanans = ምክንያት\n• Explanandum = የታወቀ እውነታ!',
              ),
              color: const Color(0xFFFBBF24),
            ),
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // CHAPTER 2, LESSON 3: DEDUCTIVE (M-D-C-H-D) VS INDUCTIVE (P-A-G-A-S-C)
  // ===========================================================================
  Widget _buildDeductiveVsInductiveFormsDiagram() {
    return _diagramContainer(
      badge: _tr('⚖️ MEMORY CHEAT-SHEET', '⚖️ GABATEE YAADANNOO', '⚖️ የማስታወሻ ሰንጠረዥ'),
      title: _tr('5 Deductive Forms vs. 6 Inductive Forms', 'Bocawwan Deductive 5n vs. Inductive 6n', '5ቱ የዲዳክቲቭ እና 6ቱ የኢንዳክቲቭ ዓይነቶች'),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: _flowBox(
              title: _tr('🔒 DEDUCTIVE (100% Necessary)', '🔒 DEDUCTIVE (Dirqama 100%)', '🔒 ዲዳክቲቭ (100% እርግጠኛ)'),
              sub: _tr(
                'Code: M-D-C-H-D\n1. Mathematics (Pure)\n2. Definition\n3. Categorical Syllogism\n4. Hypothetical Syllogism\n5. Disjunctive Syllogism',
                'Koodii: M-D-C-H-D\n1. Herrega Qulqulluu\n2. Hiika Jechaa (Definition)\n3. Categorical (All/No/Some)\n4. Hypothetical (If...then)\n5. Disjunctive (Either...or)',
                'ኮድ፦ M-D-C-H-D\n1. ንጹሕ ሒሳብ (Math)\n2. የቃል ትርጉም (Definition)\n3. ካቴጎሪካል ሲሎጂዝም\n4. ሃይፖቴቲካል ሲሎጂዝም\n5. ዲስጀንክቲቭ ሲሎጂዝም',
              ),
              color: const Color(0xFFA855F7),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _flowBox(
              title: _tr('🎲 INDUCTIVE (Probable)', '🎲 INDUCTIVE (Carraa)', '🎲 ኢንዳክቲቭ (በዕድል/ይሆናል)'),
              sub: _tr(
                'Code: P-A-G-A-S-C\n1. Prediction (Future)\n2. Analogy (Comparison)\n3. Generalization (Sample)\n4. Authority (Expert quote)\n5. Signs\n6. Causal Inference',
                'Koodii: P-A-G-A-S-C\n1. Prediction (Tilmaama)\n2. Analogy (Walbira qabuu)\n3. Generalization (Iddattoo)\n4. Authority (Ragaa ogeessaa)\n5. Signs (Mallattoo)\n6. Causal (Sababa & Bu\'aa)',
                'ኮድ፦ P-A-G-A-S-C\n1. ትንበያ (Prediction)\n2. ተመሳሳይነት (Analogy)\n3. ጀነራላይዜሽን (ናሙና)\n4. የባለሙያ ቃል (Authority)\n5. ምልክቶች (Signs)\n6. ምክንያትና ውጤት (Causal)',
              ),
              color: const Color(0xFF38BDF8),
            ),
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // CHAPTER 2, LESSONS 4 & 5: HURLEY MASTER EVALUATION TREE (INTERACTIVE!)
  // ===========================================================================
  Widget _buildHurleyMasterEvaluationTree() {
    final infoMap = {
      'SOUND': _tr(
        '💎 SOUND = Deductive + Valid Structure + ALL TRUE PREMISES. (The gold standard of deductive logic!)',
        '💎 SOUND = Deductive + Caasaa Valid + RAGAAWWAN HUNDI DHUGAA TA\'AN.',
        '💎 SOUND = ዲዳክቲቭ + Valid ቅርጽ + ሁሉም መነሻዎች እውነት የሆኑበት!',
      ),
      'UNSOUND': _tr(
        '⚠️ UNSOUND = Either the Deductive argument is INVALID, OR it has at least ONE FALSE PREMISE.',
        '⚠️ UNSOUND = Falmiin Deductive sun INVALID yoo ta\'e YKN ragaa SOBAA tokko illee yoo qabaate.',
        '⚠️ UNSOUND = ዲዳክቲቭ ሙግቱ INVALID ከሆነ ወይም ቢያንስ አንድ የሐሰት መነሻ ካለው።',
      ),
      'COGENT': _tr(
        '🏆 COGENT = Inductive + Strong (>50% probable) + ALL TRUE PREMISES (+ meets total evidence).',
        '🏆 COGENT = Inductive + Strong + RAGAAWWAN HUNDI DHUGAA TA\'AN.',
        '🏆 COGENT = ኢንዳክቲቭ + Strong + ሁሉም መነሻዎች እውነት የሆኑበት።',
      ),
      'UNCOGENT': _tr(
        '⚠️ UNCOGENT = Either the Inductive argument is WEAK, OR it has at least ONE FALSE PREMISE.',
        '⚠️ UNCOGENT = Falmiin Inductive sun WEAK yoo ta\'e YKN ragaa SOBAA tokko illee yoo qabaate.',
        '⚠️ UNCOGENT = ኢንዳክቲቭ ሙግቱ WEAK ከሆነ ወይም ቢያንስ አንድ የሐሰት መነሻ ካለው።',
      ),
    };

    final c = EagleColors.of(context);
    return _diagramContainer(
      badge: _tr('🌳 INTERACTIVE DECISION TREE (TAP ANY FINAL BOX)', '🌳 MUKA MURTII (SAANDUQA ISA DHUMAA TUQI)', '🌳 ተግባራዊ የውሳኔ ሰንጠረዥ (ሳጥኖቹን ይንኩ)'),
      title: _tr('Hurley Master Evaluation Flowchart', 'Caasaa Madaallii Falmii (Validity, Soundness, Strength, Cogency)', 'የሙግት ምዘና ዋና ንድፍ'),
      child: Column(
        children: [
          // DEDUCTIVE BRANCH
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: c.accentPurple.withValues(alpha: c.isLight ? 0.08 : 0.15),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: c.accentPurple.withValues(alpha: 0.45)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _tr('1. DEDUCTIVE BRANCH (Claims 100% Necessity)', '1. DAMEE DEDUCTIVE (Dirqama 100%)', '1. የዲዳክቲቭ ቅርንጫፍ (100% እርግጠኝነት)'),
                  style: TextStyle(color: c.accentPurple, fontWeight: FontWeight.bold, fontSize: 12),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: _interactiveNode(
                        keyName: 'SOUND',
                        label: _tr('✅ VALID\n+ All True Premises\n➔ SOUND', '✅ VALID\n+ Ragaa Dhugaa\n➔ SOUND', '✅ VALID\n+ እውነተኛ መነሻ\n➔ SOUND'),
                        color: const Color(0xFF4ADE80),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: _interactiveNode(
                        keyName: 'UNSOUND',
                        label: _tr('⚠️ VALID (False Premise)\nOR ❌ INVALID\n➔ UNSOUND', '⚠️ VALID (Ragaa Sobaa)\nykn ❌ INVALID\n➔ UNSOUND', '⚠️ VALID (ሐሰት መነሻ)\nወይም ❌ INVALID\n➔ UNSOUND'),
                        color: const Color(0xFFF87171),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          // INDUCTIVE BRANCH
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: c.accentCyan.withValues(alpha: c.isLight ? 0.08 : 0.15),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: c.accentCyan.withValues(alpha: 0.45)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _tr('2. INDUCTIVE BRANCH (Claims Probability)', '2. DAMEE INDUCTIVE (Carraa Olaanaa)', '2. የኢንዳክቲቭ ቅርንጫፍ (በዕድል/ይሆናል)'),
                  style: TextStyle(color: c.accentCyan, fontWeight: FontWeight.bold, fontSize: 12),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: _interactiveNode(
                        keyName: 'COGENT',
                        label: _tr('💪 STRONG\n+ All True Premises\n➔ COGENT', '💪 STRONG\n+ Ragaa Dhugaa\n➔ COGENT', '💪 STRONG\n+ እውነተኛ መነሻ\n➔ COGENT'),
                        color: const Color(0xFF00F0FF),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: _interactiveNode(
                        keyName: 'UNCOGENT',
                        label: _tr('⚠️ STRONG (False Premise)\nOR 📉 WEAK\n➔ UNCOGENT', '⚠️ STRONG (Ragaa Sobaa)\nykn 📉 WEAK\n➔ UNCOGENT', '⚠️ STRONG (ሐሰት መነሻ)\nወይም 📉 WEAK\n➔ UNCOGENT'),
                        color: const Color(0xFFFBBF24),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (_selectedMatrixNode != null) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: c.accentCyan.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: c.accentCyan),
              ),
              child: Text(
                infoMap[_selectedMatrixNode!] ?? '',
                style: TextStyle(color: c.textPrimary, fontSize: 11.5, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _interactiveNode({required String keyName, required String label, required Color color}) {
    final c = EagleColors.of(context);
    final adapted = c.adaptAccent(color);
    final isSelected = _selectedMatrixNode == keyName;
    return InkWell(
      onTap: () => setState(() => _selectedMatrixNode = keyName),
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: isSelected ? adapted.withValues(alpha: 0.22) : c.diagramInnerBg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: adapted, width: isSelected ? 2.0 : 1.0),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(color: c.textPrimary, fontSize: 10.5, fontWeight: FontWeight.bold, height: 1.3),
        ),
      ),
    );
  }

  Widget _diagramContainer({required String badge, required String title, required Widget child}) {
    final c = EagleColors.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c.diagramCardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: c.accentCyan.withValues(alpha: 0.45)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: c.accentCyan.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              badge,
              style: TextStyle(color: c.accentCyan, fontSize: 10, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            title,
            style: TextStyle(color: c.textPrimary, fontSize: 14, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  Widget _flowBox({required String title, required String sub, required Color color}) {
    final c = EagleColors.of(context);
    final adapted = c.adaptAccent(color);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: adapted.withValues(alpha: c.isLight ? 0.09 : 0.15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: adapted.withValues(alpha: 0.45)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(color: adapted, fontWeight: FontWeight.bold, fontSize: 11.5)),
          const SizedBox(height: 5),
          Text(sub, style: TextStyle(color: c.textPrimary, fontSize: 11, height: 1.35)),
        ],
      ),
    );
  }
// ===========================================================================
  // CHAPTER 3, LESSONS 1 & 2: COGNITIVE/EMOTIVE & VAGUE/AMBIGUOUS/DISPUTES
  // ===========================================================================
  Widget _buildCh3LanguageDefectsAndDisputesDiagram() {
    return _diagramContainer(
      badge: _tr('🗣️ LANGUAGE & DISPUTES MATRIX', '🗣️ GABATEE AFAANII FIiyyannoo', '🗣️ የቋንቋ እና የክርክር ሰንጠረዥ'),
      title: _tr('Meaning, Defects & Disputes (HU Midterm Core)', 'Hiika, Hanqinaalee fi Wal-dhabdee', 'ትርጉም፣ የቋንቋ ጉድለቶችና ክርክሮች'),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _flowBox(
                  title: _tr('🧠 COGNITIVE', '🧠 COGNITIVE (Beekumsa)', '🧠 ኮግኒቲቭ (መረጃ)'),
                  sub: _tr(
                    '• Conveys objective information.\n• Includes Value Claims.\n• Ex: "Humans", "36 states".',
                    '• Odeeffannoo dabarsa.\n• Value claim of keessatti qabata.',
                    '• ተጨባጭ መረጃን ያስተላልፋል።\n• ምሳሌ፦ "Humans"።',
                  ),
                  color: const Color(0xFF38BDF8),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _flowBox(
                  title: _tr('🔥 EMOTIVE', '🔥 EMOTIVE (Miira)', '🔥 ኢሞቲቭ (ስሜት)'),
                  sub: _tr(
                    '• Expresses/evokes feelings.\n• "Steamroller" effect.\n• Ex: "Cruel", "Horror", "Crazy".',
                    '• Miira ibsa ykn kakaasa.\n• Fkn: "Cruel", "Horror".',
                    '• ስሜትን ይገልጻል/ይቀሰቅሳል።\n• ምሳሌ፦ "Cruel"፣ "Horror"።',
                  ),
                  color: const Color(0xFFF87171),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _flowBox(
                  title: _tr('🌫️ VAGUE (Blur)', '🌫️ VAGUE (Daangaa Hin Qabne)', '🌫️ ቬግ (ድንበሩ ያልለየ)'),
                  sub: _tr(
                    '• Continuous range / borderline cases.\n• Ex: Rich, Poor, Fresh, Tall, Elderly.\n• Fixed by: PRÉCISING def.',
                    '• Daangaan isaa hin beekamu.\n• Fkn: Rich, Poor, Fresh.\n• Furmaata: Précising def.',
                    '• ድንበሩ የማይታወቅ (ብዥታ)።\n• ምሳሌ፦ ሀብታም፣ ድሀ፣ ትኩስ።\n• መፍትሔ፦ Précising def.',
                  ),
                  color: const Color(0xFFFBBF24),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _flowBox(
                  title: _tr('🔀 AMBIGUOUS (Mix-up)', '🔀 AMBIGUOUS (Hiika 2+)', '🔀 አምቢጊዩስ (2+ ትርጉም)'),
                  sub: _tr(
                    '• 2+ clearly distinct meanings in context.\n• Ex: Pride, Picture taking, Crazy, Bank.\n• Fixed by: LEXICAL def.',
                    '• Hiika adda addaa 2 fi isaa ol qaba.\n• Fkn: Pride, Picture taking.\n• Furmaata: Lexical def.',
                    '• ከ2 በላይ የተለያዩ ትርጉሞች ያሉት።\n• ምሳሌ፦ Pride, Picture taking.\n• መፍትሔ፦ Lexical def.',
                  ),
                  color: const Color(0xFFA855F7),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // CHAPTER 3, LESSON 2.2: INTENSION VS EXTENSION ORDERING PYRAMID
  // ===========================================================================
  Widget _buildCh3IntensionExtensionPyramid() {
    return _diagramContainer(
      badge: _tr('📐 HU MIDTERM ORDERING TRAP (2016 Q22)', '📐 KIYYOO TARTIIBAA QORMAATA HU (2016 Q22)', '📐 የሐረማያ ሚድ ፈተና ወጥመድ (2016 Q22)'),
      title: _tr('Intension vs. Extension (Inverse Relationship)', 'Intension vs. Extension (Hariiroo Faallaa)', 'ኢንቴንሽን እና ኤክስቴንሽን (ተቃራኒ ግንኙነት)'),
      child: Column(
        children: [
          _flowBox(
            title: _tr('🔑 GOLDEN RULE: Intension Determines Extension!', '🔑 SEERA WARQEE: Intension\'tu Extension Murteessa!', '🔑 ወርቃማው ሕግ፦ Intension የExtensionን ምንነት ይወስናል!'),
            sub: _tr(
              '• Intension (Connotation) = Qualities / attributes.\n• Extension (Denotation) = Class members (Empty extension = Unicorn, Dodo bird; NOT Red Fox!).',
              '• Intension = Amaloota (attributes).\n• Extension = Miseensota garee (Empty extension = Unicorn, Dodo bird; Red Fox MITI!).',
              '• Intension = ባህሪያት/መገለጫዎች።\n• Extension = የወገኑ አባላት (Empty extension = Unicorn፣ Dodo bird፤ Red Fox አይደለም!)።',
            ),
            color: const Color(0xFF00F0FF),
          ),
          const SizedBox(height: 8),
          _flowBox(
            title: _tr('📈 INCREASING INTENSION = 📉 DECREASING EXTENSION', '📈 INCREASING INTENSION = 📉 DECREASING EXTENSION', '📈 INCREASING INTENSION = 📉 DECREASING EXTENSION'),
            sub: _tr(
              '• Module Ex: Animal ➔ Mammal ➔ Feline ➔ Tiger\n• HU 2016 Exam Ex: African Students ➔ Sub-Saharan Students ➔ Ethiopian Students ➔ Haramaya Town Students\n(Gets MORE specific in attributes, SMALLER in group size!)',
              '• Fkn Moojulii: Animal ➔ Mammal ➔ Feline ➔ Tiger\n• Fkn Qormaata HU 2016: Barattoota Afrikaa ➔ Sub-Sahara ➔ Itoophiyaa ➔ Haramaayaa\n(Amalli dabalaa deema, baay\'inni miseensotaa XINNAA deema!)',
              '• የሞጁሉ ምሳሌ፦ Animal ➔ Mammal ➔ Feline ➔ Tiger\n• የ2016 ፈተና ምሳሌ፦ የአፍሪካ ተማሪዎች ➔ ከሰሃራ በታች ➔ የኢትዮጵያ ➔ የሐረማያ ከተማ ተማሪዎች\n(ባህሪያቱ እየጨመሩ፣ የአባላቱ ብዛት እየቀነሰ ይሄዳል!)',
            ),
            color: const Color(0xFF4ADE80),
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // CHAPTER 3, LESSONS 3–5: 5 TYPES & 7 TECHNIQUES OF DEFINITION
  // ===========================================================================
  Widget _buildCh3DefinitionsMasterMatrix() {
    return _diagramContainer(
      badge: _tr('🗂️ DEFINITIONS MASTER CHEAT-SHEET', '🗂️ GABATEE GOSAA FI MALA HIIKAA', '🗂️ የትርጉም ዓይነቶችና ዘዴዎች ሰንጠረዥ'),
      title: _tr('5 Types vs. Extensional & Intensional Techniques', 'Gosoota Hiikaa 5n fi Maloota 7n', '5ቱ የትርጉም ዓይነቶች እና 7ቱ ዘዴዎች'),
      child: Column(
        children: [
          _flowBox(
            title: _tr('🎯 5 TYPES OF DEFINITIONS (S-L-P-T-P)', '🎯 GOSOOTA HIIKAA 5N (S-L-P-T-P)', '🎯 5ቱ የትርጉም ዓይነቶች (S-L-P-T-P)'),
            sub: _tr(
              '1. Stipulative: Coins brand-new word ("Grellow", "Tigon").\n2. Lexical: Dictionary usage; eliminates ambiguity ("Immanent").\n3. Précising: Reduces vagueness ("Elderly = >92 yrs", "Velocity").\n4. Theoretical: Scientific/philosophical theory ("Gravity", "Heat").\n5. Persuasive: Emotionally charged ("Liberal", "Abortion").',
              '1. Stipulative: Jecha haaraa uumuu ("Grellow", "Tigon").\n2. Lexical: Hiika kuusaa jechootaa ("Immanent").\n3. Précising: Vagueness hir\'isuu ("Elderly = >92 yrs", "Velocity").\n4. Theoretical: Ti\'oorii saayinsii ("Gravity", "Heat").\n5. Persuasive: Miiraan amansiisuu ("Liberal").',
              '1. Stipulative፦ አዲስ ቃል መፍጠር ("Grellow", "Tigon")።\n2. Lexical፦ የመዝገበ-ቃላት ትርጉም ("Immanent")።\n3. Précising፦ ብዥታን (vagueness) መቀነስ ("Elderly", "Velocity")።\n4. Theoretical፦ ሳይንሳዊ ንድፈ-ሐሳብ ("Gravity")።\n5. Persuasive፦ በስሜት ማሳመን ("Liberal")።',
            ),
            color: const Color(0xFFA855F7),
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _flowBox(
                  title: _tr('📦 3 EXTENSIONAL (Members)', '📦 3 EXTENSIONAL (Miseensota)', '📦 3 ኤክስቴንሽናል (አባላት)'),
                  sub: _tr(
                    '1. Demonstrative (Ostensive): Pointing ("Chair means this").\n2. Enumerative: Individual names ("Planet = Mercury, Venus..."; "Regional state = Oromia, Afar...").\n3. Subclass: Group names ("Feline = tigers, lions..."; "Professional = doctors, engineers...").',
                    '1. Demonstrative: Qubaan akeekuu.\n2. Enumerative: Maqaa dhuunfaa tarreessuu ("Planet = Mercury, Venus...").\n3. Subclass: Garee/kutaa tarreessuu ("Feline = tigers, lions...").',
                    '1. Demonstrative፦ በጣት መጠቆም።\n2. Enumerative፦ የግል ስሞችን መዘርዘር ("Planet = Mercury...")።\n3. Subclass፦ ንዑስ ቡድኖችን መጥቀስ ("Feline = tigers, lions...")።',
                  ),
                  color: const Color(0xFF38BDF8),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _flowBox(
                  title: _tr('🧬 4 INTENSIONAL (Attributes)', '🧬 4 INTENSIONAL (Amaloota)', '🧬 4 ኢንቴንሽናል (ባህሪያት)'),
                  sub: _tr(
                    '1. Synonymous: 1-word synonym ("Demolish = destroy").\n2. Etymological: Word origin ("Angel < angelos", "Tale < talu").\n3. Operational: "If and only if" test ("Translucent", "Acid").\n4. Genus & Difference: Diff + Genus ("Puppy = young + dog").',
                    '1. Synonymous: Jecha tokko ("Demolish = destroy").\n2. Etymological: Madda jechaa ("Angel", "Tale").\n3. Operational: Yaalii "if and only if" ("Translucent").\n4. Genus & Difference: ("Puppy = young dog").',
                    '1. Synonymous፦ ተመሳሳይ ቃል ("Demolish = destroy")።\n2. Etymological፦ የቃል ምንጭ ("Angel", "Tale")።\n3. Operational፦ ተግባራዊ ሙከራ ("Translucent")።\n4. Genus & Difference፦ ("Puppy = young dog")።',
                  ),
                  color: const Color(0xFFFBBF24),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
  // ===========================================================================
  // CHAPTER 4, LESSONS 1 & 2: 5 PHILOSOPHERS & 8 INTELLECTUAL STANDARDS
  // ===========================================================================
  Widget _buildCh4PhilosophersAndStandardsDiagram() {
    return _diagramContainer(
      badge: _tr('🧠 DEFINITIONS & 8 STANDARDS MAP', '🧠 KAARTAA HIIKAA FI ULAAGAALEE 8N', '🧠 የፈላስፎች ትርጉምና 8ቱ መስፈርቶች'),
      title: _tr('5 Philosophers + 8 Standards of Critical Thinking', 'Hayyoota 5n fi Ulaagaalee 8n (HMU Core)', '5ቱ ፈላስፎች እና 8ቱ መስፈርቶች'),
      child: Column(
        children: [
          _flowBox(
            title: _tr('🏛️ 5 PHILOSOPHER KEYWORDS (EXAM MATCHING)', '🏛️ FURTUU HAYYOOTA 5N (QORMAATAAF)', '🏛️ የ5ቱ ፈላስፎች መለያ ቁልፍ ቃላት'),
            sub: _tr(
              '• John Dewey: "Active, persistent, careful consideration... grounds & conclusions" (2021 COC Q14).\n• Edward Glaser: "Attitude + Knowledge of methods + Skill".\n• Robert Ennis: "Reasonable, reflective thinking... DECIDING what to believe or DO".\n• Richard Paul: "Thinking about one\'s thinking (Meta-cognition)".\n• Michael Scriven: "Skilled and active INTERPRETATION & EVALUATION".',
              '• John Dewey: "Adeemsa dammaqaa (Active)... grounds & conclusions" (2021 COC Q14).\n• Edward Glaser: "Attitude + Knowledge + Skill".\n• Robert Ennis: "DECIDING what to believe or do (Murtoo)".\n• Richard Paul: "Meta-cognition (Waa\'ee yaada ofii yaaduu)".\n• Michael Scriven: "Interpretation & Evaluation".',
              '• John Dewey፦ "Active, persistent... grounds & conclusions" (2021 COC Q14)።\n• Edward Glaser፦ "Attitude + Knowledge + Skill"።\n• Robert Ennis፦ "DECIDING what to believe or do"።\n• Richard Paul፦ "Meta-cognition (ስለ አስተሳሰብ ማሰብ)"።\n• Michael Scriven፦ "Interpretation & Evaluation"።',
            ),
            color: const Color(0xFF00F0FF),
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _flowBox(
                  title: _tr('📏 STANDARDS 1–4', '📏 ULAAGAALEE 1–4', '📏 መስፈርቶች 1–4'),
                  sub: _tr(
                    '1. Clarity (Gateway!)\n2. Precision (Exact details)\n3. Accuracy (True info)\n4. Relevance (Connected)',
                    '1. Clarity (Balbala!)\n2. Precision (Sirrummaa)\n3. Accuracy (Dhugummaa)\n4. Relevance (Hidhata)',
                    '1. Clarity (መግቢያ በር!)\n2. Precision (ዝርዝርነት)\n3. Accuracy (እውነተኛነት)\n4. Relevance (ተዛማጅነት)',
                  ),
                  color: const Color(0xFF38BDF8),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _flowBox(
                  title: _tr('⚖️ STANDARDS 5–8', '⚖️ ULAAGAALEE 5–8', '⚖️ መስፈርቶች 5–8'),
                  sub: _tr(
                    '5. Consistency (Logical vs. Practical)\n6. Logical Correctness\n7. Completeness (Deep)\n8. Fairness (Impartial)',
                    '5. Consistency (Logical vs. Practical)\n6. Logical Correctness\n7. Completeness\n8. Fairness (Haqummaa)',
                    '5. Consistency (Logical vs. Practical)\n6. Logical Correctness\n7. Completeness\n8. Fairness (ፍትሐዊነት)',
                  ),
                  color: const Color(0xFF4ADE80),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // CHAPTER 4, LESSON 3: 5 GOOD ARGUMENT PRINCIPLES VS 7 CT PRINCIPLES
  // ===========================================================================
  Widget _buildCh4ConductPrinciplesMatrix() {
    return _diagramContainer(
      badge: _tr('⚖️ CODES OF INTELLECTUAL CONDUCT', '⚖️ QAJEELFAMOOTA MARII FI FALMII', '⚖️ የውይይትና የሙግት መርሆዎች'),
      title: _tr('5 Good Argument Principles vs. 7 CT Principles', 'Qajeelfamoota Falmii Gaarii 5n vs. CT 7n', '5ቱ የጥሩ ሙግት እና 7ቱ የCT መርሆዎች'),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: _flowBox(
              title: _tr('🏛️ 5 GOOD ARGUMENT (S-R-A-S-R)', '🏛️ 5 FALMII GAARII (S-R-A-S-R)', '🏛️ 5 የጥሩ ሙግት (S-R-A-S-R)'),
              sub: _tr(
                '1. Structural (Valid/non-contradictory)\n2. Relevance (Supports conclusion)\n3. Acceptability (Rational acceptance)\n4. Sufficiency (Enough weight)\n5. Rebuttal (Refutes criticisms)',
                '1. Structural (Caasaa sirrii)\n2. Relevance (Hidhata)\n3. Acceptability (Fudhatamummaa)\n4. Sufficiency (Ga\'umsa)\n5. Rebuttal (Qeeqa deebisuu)',
                '1. Structural (ቅርጽ)\n2. Relevance (ተዛማጅነት)\n3. Acceptability (ተቀባይነት)\n4. Sufficiency (በቂነት)\n5. Rebuttal (ተቃውሞን መመለስ)',
              ),
              color: const Color(0xFFA855F7),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _flowBox(
              title: _tr('🧭 7 CRITICAL THINKING (F-T-C-B-C-S-R)', '🧭 7 CRITICAL THINKING', '🧭 7 የሂሳዊ አስተሳሰብ'),
              sub: _tr(
                '1. Fallibility (I might be wrong)\n2. Truth Seeking\n3. Clarity\n4. Burden of Proof (On claimant!)\n5. Charity (Strongest opponent form)\n6. Suspension of Judgment\n7. Resolution',
                '1. Fallibility (Dogoggoruu danda\'a)\n2. Truth Seeking\n3. Clarity\n4. Burden of Proof\n5. Charity (Bifa cimaan ibsuu)\n6. Suspension of Judgment\n7. Resolution',
                '1. Fallibility (ልሳሳት እችላለሁ)\n2. Truth Seeking\n3. Clarity\n4. Burden of Proof\n5. Charity (በጠንካራው መረዳት)\n6. Suspension of Judgment\n7. Resolution',
              ),
              color: const Color(0xFFFBBF24),
            ),
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // CHAPTER 4, LESSONS 4–6: THE 5 MAJOR BARRIERS TO CRITICAL THINKING
  // ===========================================================================
  Widget _buildCh4BarriersTreeDiagram() {
    return _diagramContainer(
      badge: _tr('🚧 HU COC & FINAL EXAM FAVORITE (2022 Q29)', '🚧 KIYYOO QORMAATA COC FI FINAL HU (2022 Q29)', '🚧 የሐረማያ COC እና ፋይናል ፈተና ወጥመድ (2022 Q29)'),
      title: _tr('The 5 Major Barriers to Critical Thinking', 'Gufuuwwan Xiinxala Sammuu 5n', '5ቱ የሂሳዊ አስተሳሰብ እንቅፋቶች'),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _flowBox(
                  title: _tr('1. EGOCENTRISM (Self)', '1. EGOCENTRISM (Ofii)', '1. ኢጎሴንትሪዝም (ራስ-ተኮር)'),
                  sub: _tr(
                    '• Self-Interested Thinking ("It benefits me, so it\'s good")\n• Superiority Bias (Overrating oneself)',
                    '• Self-Interested Thinking (Faayidaa dhuunfaa)\n• Superiority Bias (Of-caalchisuu)',
                    '• Self-Interested Thinking (የግል ጥቅም)\n• Superiority Bias (ራስን ማብለጥ)',
                  ),
                  color: const Color(0xFFF87171),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _flowBox(
                  title: _tr('2. SOCIOCENTRISM (Group)', '2. SOCIOCENTRISM (Garee)', '2. ሶሺዮሴንትሪዝም (ቡድን-ተኮር)'),
                  sub: _tr(
                    '• Group Bias ("My tribe/group is better")\n• Conformism (Following the crowd/authority — 2022 COC Q29!)',
                    '• Group Bias (Garee ofii caalchisuu)\n• Conformism (Jamaa hordofuu — 2022 COC Q29!)',
                    '• Group Bias (የራስን ቡድን ማብለጥ)\n• Conformism (መንጋውን መከተል — 2022 COC Q29!)',
                  ),
                  color: const Color(0xFF38BDF8),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          _flowBox(
            title: _tr('3. UNWARRANTED ASSUMPTIONS • 4. RELATIVISM • 5. WISHFUL THINKING', '3. UNWARRANTED ASSUMPTIONS • 4. RELATIVISM • 5. WISHFUL THINKING', '3. UNWARRANTED ASSUMPTIONS • 4. RELATIVISM • 5. WISHFUL THINKING'),
            sub: _tr(
              '• Unwarranted Assumptions & Stereotypes (Driven by Hasty Generalization).\n• Relativistic Thinking: Subjectivism (Individual opinion) vs. Cultural Relativism (Society\'s opinion) & Moral Relativism.\n• Wishful Thinking: Believing something simply because you wish it were true without evidence.',
              '• Stereotype: Namoota garee tokkoo Hasty Generalization\'dhaan farrajuu.\n• Relativism: Subjectivism (Yaada dhuunfaa) vs. Cultural Relativism (Yaada aadaa).\n• Wishful Thinking: Ragaa malee waan hawwan dhugaa se\'uu.',
              '• Stereotype፦ በHasty Generalization ሰዎችን በጅምላ መፈረጅ።\n• Relativism፦ Subjectivism (የግለሰብ አስተያየት) እና Cultural Relativism (የባህል አስተያየት)።\n• Wishful Thinking፦ ያለ ማስረጃ የተመኙትን ብቻ እውነት ብሎ ማመን።',
            ),
            color: const Color(0xFFFBBF24),
          ),
        ],
      ),
    );
  }
  // ===========================================================================
  // CHAPTER 5, LESSONS 1 & 2: FORMAL VS INFORMAL & 8 FALLACIES OF RELEVANCE
  // ===========================================================================
  Widget _buildCh5RelevanceFallaciesDiagram() {
    return _diagramContainer(
      badge: _tr('🎯 8 FALLACIES OF RELEVANCE MATRIX', '🎯 GABATEE FALLACIES OF RELEVANCE 8N', '🎯 8ቱ የተዛማጅነት ግድፈቶች (Relevance)'),
      title: _tr('Premises Logically Irrelevant (Psychologically Persuasive)', 'Ragaan Hidhata Loojikii Hin Qabu (Miira Qofa Kakaasa)', 'መነሻዎቹ ሎጂካዊ ተዛማጅነት የሌላቸው'),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _flowBox(
                  title: _tr('🔥 4 EMOTIONAL / PERSONAL APPEALS', '🔥 4 MIIRAA FI NAMA RUKUTUU', '🔥 4 ስሜታዊና ግለሰባዊ ጥቃቶች'),
                  sub: _tr(
                    '1. Appeal to Force (Ad Baculum): Threat of harm.\n2. Appeal to Pity (Ad Misericordiam): Sympathy.\n3. Appeal to People (Ad Populum): Direct (Mob) vs. Indirect (Bandwagon [2021 COC Q15], Vanity, Snobbery).\n4. Ad Hominem: Abusive, Circumstantial, Tu Quoque ("You too!").',
                    '1. Force (Ad Baculum): Doorsisa.\n2. Pity: Gara-laafina.\n3. People (Ad Populum): Direct (Mob) vs. Indirect (Bandwagon [2021 COC Q15], Vanity, Snobbery).\n4. Ad Hominem: Abusive, Circumstantial, Tu Quoque.',
                    '1. Force፦ ማስፈራሪያ።\n2. Pity፦ ርኅራኄ።\n3. People፦ Direct (Mob) እና Indirect (Bandwagon [2021 COC Q15], Vanity, Snobbery)።\n4. Ad Hominem፦ Abusive, Circumstantial, Tu Quoque.',
                  ),
                  color: const Color(0xFFF87171),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _flowBox(
                  title: _tr('🎭 4 DISTORTION & DISTRACTION', '🎭 4 JAL\'ISUU FI XIYYEEFFANNOO HATUU', '🎭 4 ማዛባትና ትኩረት ማስቀየር'),
                  sub: _tr(
                    '5. Accident: General rule -> Atypical specific case.\n6. Straw Man (2022 COC Q30): Distorts opponent\'s view.\n7. Missing the Point (Ignoratio Elenchi): Good premises -> Wrong conclusion.\n8. Red Herring: Changes the topic/subject.',
                    '5. Accident: Seera waliigalaa -> Haala addaa.\n6. Straw Man (2022 COC Q30): Falmii morkataa jal\'isuu.\n7. Missing the Point: Xumura dogoggoraatti utaaluu.\n8. Red Herring: Mata-duree jijjiiruu.',
                    '5. Accident፦ አጠቃላይ ሕግ -> ልዩ ሁኔታ።\n6. Straw Man (2022 COC Q30)፦ የተቃዋሚን ሐሳብ ማዛባት።\n7. Missing the Point፦ የተሳሳተ መደምደሚያ።\n8. Red Herring፦ ርዕስ መቀየር።',
                  ),
                  color: const Color(0xFF00F0FF),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // CHAPTER 5, LESSON 3: 6 FALLACIES OF WEAK INDUCTION
  // ===========================================================================
  Widget _buildCh5WeakInductionFallaciesDiagram() {
    return _diagramContainer(
      badge: _tr('🎲 6 FALLACIES OF WEAK INDUCTION', '🎲 DOGOGGORA INDUCTION LAAFAA 6N', '🎲 6ቱ የደካማ ኢንዳክሽን ግድፈቶች'),
      title: _tr('Premises Relevant, But Probabilistic Link Is Too Weak', 'Ragaan Hidhata Xiqqoo Qabaatus Baay\'ee Laafaadha', 'መነሻዎቹ መደምደሚያውን ለመደገፍ በጣም ደካማ የሆኑ'),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _flowBox(
                  title: _tr('1. AUTHORITY • 2. IGNORANCE • 3. HASTY GEN.', '1. AUTHORITY • 2. IGNORANCE • 3. HASTY GEN.', '1. AUTHORITY • 2. IGNORANCE • 3. HASTY GEN.'),
                  sub: _tr(
                    '• Unqualified Authority (Ad Verecundiam): Wrong field or biased.\n• Appeal to Ignorance: "Not proven false = true" (Exceptions: Courtroom & Qualified Science!).\n• Hasty Generalization (Converse Accident): Tiny sample -> Whole group.',
                    '• Unqualified Authority: Nama ogummaa hin qabne.\n• Appeal to Ignorance: "Soba ta\'uun hin mirkanoofne = dhugaa".\n• Hasty Generalization (Converse Accident): Iddattoo xiqqoo -> Guutummaa.',
                    '• Unqualified Authority፦ የዘርፉ ባለሙያ ያልሆነ።\n• Appeal to Ignorance፦ "ሐሰት መሆኑ አልተረጋገጠም = እውነት ነው"።\n• Hasty Generalization፦ ከጥቂት ናሙና -> ወደ አጠቃላይ።',
                  ),
                  color: const Color(0xFF38BDF8),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _flowBox(
                  title: _tr('4. FALSE CAUSE • 5. SLIPPERY SLOPE • 6. ANALOGY', '4. FALSE CAUSE • 5. SLIPPERY SLOPE • 6. ANALOGY', '4. FALSE CAUSE • 5. SLIPPERY SLOPE • 6. ANALOGY'),
                  sub: _tr(
                    '• False Cause (3): Post hoc (A before B), Non causa (coincidence), Oversimplified cause.\n• Slippery Slope: Unproven chain reaction of disasters.\n• Weak Analogy: Comparing two things not relevantly similar.',
                    '• False Cause (3): Post hoc (A dura B booda), Non causa, Oversimplified cause.\n• Slippery Slope: Balaa wal-xaxaa ragaa hin qabne.\n• Weak Analogy: Wantoota wal-hin-fakkaanne walbira qabuu.',
                    '• False Cause (3)፦ Post hoc፣ Non causa፣ Oversimplified cause።\n• Slippery Slope፦ ያለ ማስረጃ ተከታታይ አደጋ ይመጣል ማለት።\n• Weak Analogy፦ የማይመሳሰሉ ነገሮችን ማነጻጸር።',
                  ),
                  color: const Color(0xFFFBBF24),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // CHAPTER 5, LESSONS 4 & 5: PRESUMPTION (4), AMBIGUITY (2) & GRAMMAR (2)
  // ===========================================================================
  Widget _buildCh5PresumptionAmbiguityGrammarDiagram() {
    return _diagramContainer(
      badge: _tr('🪤 PRESUMPTION (4) • AMBIGUITY (2) • GRAMMAR (2)', '🪤 PRESUMPTION (4) • AMBIGUITY (2) • GRAMMAR (2)', '🪤 ቅድመ-ግምት (4) • ድርብ ትርጉም (2) • ሰዋስው (2)'),
      title: _tr('The Final 8 Informal Fallacies (HMU Final Exam Core)', 'Informal Fallacies Kanneen Hafan 8n', 'የመጨረሻዎቹ 8 ኢንፎርማል ፋላሲዎች'),
      child: Column(
        children: [
          _flowBox(
            title: _tr('🪤 4 FALLACIES OF PRESUMPTION', '🪤 4 FALLACIES OF PRESUMPTION', '🪤 4ቱ የቅድመ-ግምት ግድፈቶች (Presumption)'),
            sub: _tr(
              '1. Begging the Question (Petitio Principii): Circular reasoning / restating conclusion.\n2. Complex Question: Trapping 2-in-1 question ("Have you stopped cheating?").\n3. False Dichotomy (Either-Or): Fake 2-choice trap when a 3rd middle option exists.\n4. Suppressed Evidence: Hiding crucial counter-evidence.',
              '1. Begging the Question: Xumuruma irra deebi\'uu (Circular reasoning).\n2. Complex Question: Gaaffii kiyyoo lama of keessaa qabu.\n3. False Dichotomy: Filannoo 3ffaan osoo jiruu 2 qofa dhiyeessuu.\n4. Suppressed Evidence: Ragaa murteessaa dhoksuu.',
              '1. Begging the Question፦ መደምደሚያውን መድገም (Circular reasoning)።\n2. Complex Question፦ ሁለት ጥያቄዎችን በአንድ አድርጎ ማጥመድ።\n3. False Dichotomy፦ 3ኛ አማራጭ እያለ 2 ብቻ ማቅረብ።\n4. Suppressed Evidence፦ ወሳኝ ማስረጃን መደበቅ።',
            ),
            color: const Color(0xFFA855F7),
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _flowBox(
                  title: _tr('🔀 2 AMBIGUITY', '🔀 2 AMBIGUITY', '🔀 2 የድርብ ትርጉም'),
                  sub: _tr(
                    '1. Equivocation: Single word shifts meaning ("pride", "crazy").\n2. Amphiboly: Clumsy sentence grammar misinterpreted.',
                    '1. Equivocation: Jechi tokko hiika 2n.\n2. Amphiboly: Caasluga himaa jal\'ate.',
                    '1. Equivocation፦ አንድ ቃል በ2 ትርጉም።\n2. Amphiboly፦ የዓረፍተ ነገር ሰዋስው መዛባት።',
                  ),
                  color: const Color(0xFF4ADE80),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _flowBox(
                  title: _tr('🧩 2 GRAMMATICAL ANALOGY', '🧩 2 GRAMMATICAL ANALOGY', '🧩 2 የሰዋስው ተመሳሳይነት'),
                  sub: _tr(
                    '1. Composition: Parts ➔ Whole (Atoms invisible -> Desk invisible).\n2. Division: Whole ➔ Parts (Water puts out fire -> O2 puts out fire).',
                    '1. Composition: Kutaalee (Parts) ➔ Guutummaa (Whole).\n2. Division: Guutummaa (Whole) ➔ Kutaalee (Parts).',
                    '1. Composition፦ ከክፍሎች (Parts) ➔ ወደ አጠቃላዩ (Whole)።\n2. Division፦ ከአጠቃላዩ (Whole) ➔ ወደ ክፍሎቹ (Parts)።',
                  ),
                  color: const Color(0xFF00F0FF),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
  // ===========================================================================
  // CHAPTER 6, LESSONS 1 & 2: INTERACTIVE VENN DIAGRAM & A-E-I-O DISTRIBUTION
  // ===========================================================================
  Widget _buildCh6InteractiveVennAndDistribution() {
    final vennDetails = {
      'A': {
        'title': _tr('A: "All S are P" (Universal Affirmative)', 'A: "All S are P" (Universal Affirmative)', 'A: "All S are P" (Universal Affirmative)'),
        'dist': _tr('📌 Distributed: SUBJECT (S) only!\n🎨 Venn Rule: Shade S outside P (Left crescent is empty = 0).', '📌 Distributed: SUBJECT (S) qofa!\n🎨 Venn: Kutaa S kan P\'n alaa gurraachessi (duwwaa = 0).', '📌 Distributed፦ SUBJECT (S) ብቻ!\n🎨 ቬን፦ ከP ውጭ ያለውን የS ክፍል አጥቁር (ባዶ = 0)።'),
      },
      'E': {
        'title': _tr('E: "No S are P" (Universal Negative)', 'E: "No S are P" (Universal Negative)', 'E: "No S are P" (Universal Negative)'),
        'dist': _tr('📌 Distributed: BOTH Subject (S) and Predicate (P)!\n🎨 Venn Rule: Shade the middle overlap S∩P (Intersection is empty = 0).', '📌 Distributed: LAMAANUU (S fi P)!\n🎨 Venn: Walakkaa S fi P wal-qaxxaamuru gurraachessi.', '📌 Distributed፦ ሁለቱም (S እና P)!\n🎨 ቬን፦ የመካከለኛውን መገናኛ (S∩P) አጥቁር።'),
      },
      'I': {
        'title': _tr('I: "Some S are P" (Particular Affirmative)', 'I: "Some S are P" (Particular Affirmative)', 'I: "Some S are P" (Particular Affirmative)'),
        'dist': _tr('📌 Distributed: NEITHER (None)!\n🎨 Venn Rule: Place an "X" in the middle overlap S∩P (At least one exists).', '📌 Distributed: HOMAA (Neither)!\n🎨 Venn: Walakkaa S fi P keessa mallattoo "X" kaa\'i.', '📌 Distributed፦ ምንም (Neither)!\n🎨 ቬን፦ መካከለኛው መገናኛ (S∩P) ውስጥ "X" አስቀምጥ።'),
      },
      'O': {
        'title': _tr('O: "Some S are not P" (Particular Negative)', 'O: "Some S are not P" (Particular Negative)', 'O: "Some S are not P" (Particular Negative)'),
        'dist': _tr('📌 Distributed: PREDICATE (P) only!\n🎨 Venn Rule: Place an "X" in S outside P (Left crescent has at least one member).', '📌 Distributed: PREDICATE (P) qofa!\n🎨 Venn: Kutaa S kan P\'n alaa keessa "X" kaa\'i.', '📌 Distributed፦ PREDICATE (P) ብቻ!\n🎨 ቬን፦ ከP ውጭ ባለው የS ክፍል ውስጥ "X" አስቀምጥ።'),
      },
    };

    final c = EagleColors.of(context);
    final current = vennDetails[_selectedVennType]!;

    return _diagramContainer(
      badge: _tr('⭕ INTERACTIVE VENN DIAGRAM (TAP A, E, I, O)', '⭕ FAKKII VENN (A, E, I, O TUQI)', '⭕ ተግባራዊ የቬን ዲያግራም (A, E, I, O ይንኩ)'),
      title: _tr('Standard-Form Venn Visualizer & S-B-N-P Distribution', 'Fakkii Venn fi Seera Distribution (S-B-N-P)', 'የቬን ዲያግራም እና የS-B-N-P ዲስትሪবিውሽን'),
      child: Column(
        children: [
          // Selector Pills for A, E, I, O
          Row(
            children: ['A', 'E', 'I', 'O'].map((type) {
              final isSelected = _selectedVennType == type;
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: InkWell(
                    onTap: () => setState(() => _selectedVennType = type),
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        color: isSelected ? c.accentCyan : c.diagramInnerBg,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: isSelected ? c.accentCyan : c.borderSubtle,
                          width: 1.5,
                        ),
                      ),
                      child: Text(
                        'Type $type',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: isSelected ? (c.isLight ? Colors.white : Colors.black) : c.textPrimary,
                          fontWeight: FontWeight.w900,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 12),

          // Custom-Painted 2-Circle Venn Diagram (100% Offline, 0 KB!)
          Container(
            height: 150,
            width: double.infinity,
            decoration: BoxDecoration(
              color: c.diagramInnerBg,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: c.borderSubtle),
            ),
            child: RepaintBoundary(
              child: CustomPaint(
                painter: _VennDiagramPainter(
                  propositionType: _selectedVennType,
                  isLight: c.isLight,
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),

          // Active Explanation Box
          _flowBox(
            title: current['title']!,
            sub: current['dist']!,
            color: const Color(0xFF00F0FF),
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // CHAPTER 6, LESSON 3: MODERN VS TRADITIONAL SQUARE OF OPPOSITION
  // ===========================================================================
  Widget _buildCh6SquareOfOppositionDiagram() {
    return _diagramContainer(
      badge: _tr('🔲 SQUARE OF OPPOSITION CHEAT-SHEET', '🔲 GABATEE SQUARE OF OPPOSITION', '🔲 የSquare of Opposition ሰንጠረዥ'),
      title: _tr('Traditional (Aristotelian) vs. Modern (Boolean) Square', 'Traditional vs. Modern Square of Opposition', 'ባህላዊ እና ዘመናዊ Square of Opposition'),
      child: Column(
        children: [
          _flowBox(
            title: _tr('⚡ MODERN SQUARE (Boolean — Universal has NO Existential Import)', '⚡ MODERN SQUARE (Boolean)', '⚡ ዘመናዊው Square (Boolean)'),
            sub: _tr(
              '• ONLY Contradictories (Diagonals A↔O and E↔I) hold! (Always opposite truth values).\n• Inferring I from A or O from E commits the EXISTENTIAL FALLACY!',
              '• CONTRADICTORIES (A↔O fi E↔I) QOFATU hojjeta!\n• A irraa gara I ykn E irraa gara O ce\'uun EXISTENTIAL FALLACY dha!',
              '• CONTRADICTORIES (A↔O እና E↔I) ብቻ ይሠራሉ!\n• ከA ወደ I ወይም ከE ወደ O መሸጋገር EXISTENTIAL FALLACY ነው!',
            ),
            color: const Color(0xFF00F0FF),
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _flowBox(
                  title: _tr('🔼 CONTRARIES (A ↔ E)', '🔼 CONTRARIES (A ↔ E)', '🔼 CONTRARIES (A ↔ E)'),
                  sub: _tr(
                    '• Top horizontal pair.\n• Cannot BOTH be TRUE!\n• If A is True ➔ E is False.\n• If A is False ➔ E is Undetermined.',
                    '• Altokkotti TRUE ta\'uu hin danda\'an!\n• A = True ➔ E = False.\n• A = False ➔ E = Undetermined.',
                    '• ሁለቱም በአንድ ጊዜ TRUE መሆን አይችሉም!\n• A = True ➔ E = False.',
                  ),
                  color: const Color(0xFFF87171),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _flowBox(
                  title: _tr('🔽 SUBCONTRARIES (I ↔ O)', '🔽 SUBCONTRARIES (I ↔ O)', '🔽 SUBCONTRARIES (I ↔ O)'),
                  sub: _tr(
                    '• Bottom horizontal pair.\n• Cannot BOTH be FALSE!\n• If I is False ➔ O is True.\n• If I is True ➔ O is Undetermined.',
                    '• Altokkotti FALSE ta\'uu hin danda\'an!\n• I = False ➔ O = True.\n• I = True ➔ O = Undetermined.',
                    '• ሁለቱም በአንድ ጊዜ FALSE መሆን አይችሉም!\n• I = False ➔ O = True.',
                  ),
                  color: const Color(0xFF4ADE80),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          _flowBox(
            title: _tr('↕️ SUBALTERNATION (A ↕ I and E ↕ O on Traditional Square)', '↕️ SUBALTERNATION (A ↕ I fi E ↕ O)', '↕️ SUBALTERNATION (A ↕ I እና E ↕ O)'),
            sub: _tr(
              '• Truth flows DOWNWARD: If A is True ➔ I is True; If E is True ➔ O is True.\n• Falsity flows UPWARD: If I is False ➔ A is False; If O is False ➔ E is False.',
              '• Dhugaan (Truth) GADI bu\'a (A=T ➔ I=T; E=T ➔ O=T).\n• Sobni (Falsity) OL ba\'a (I=F ➔ A=F; O=F ➔ E=F).',
              '• እውነት (Truth) ወደ ታች ይወርዳል (A=T ➔ I=T; E=T ➔ O=T)።\n• ሐሰት (Falsity) ወደ ላይ ይወጣል (I=F ➔ A=F; O=F ➔ E=F)።',
            ),
            color: const Color(0xFFFBBF24),
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // CHAPTER 6, LESSON 4: CONVERSION, OBVERSION & CONTRAPOSITION MATRIX
  // ===========================================================================
  Widget _buildCh6OperationsMatrixDiagram() {
    return _diagramContainer(
      badge: _tr('🔄 3 LOGICAL OPERATIONS MASTER TABLE', '🔄 GABATEE HOJIIWWAN LOOJIKII 3N', '🔄 የ3ቱ ሎጂካዊ ስሌቶች ሰንጠረዥ'),
      title: _tr('Conversion, Obversion & Contraposition Validity', 'Sirrummaa Conversion, Obversion fi Contraposition', 'የConversion, Obversion እና Contraposition ተገቢነት'),
      child: Column(
        children: [
          _flowBox(
            title: _tr('1. CONVERSION (Switch S and P)', '1. CONVERSION (S fi P Wal-jijjiiri)', '1. CONVERSION (S እና Pን አቀያይር)'),
            sub: _tr(
              '• Valid ONLY for E ("No P are S") and I ("Some P are S")!\n• Invalid for A and O (Commits Illicit Conversion!).',
              '• E fi I QOFA irratti Valid dha!\n• A fi O irratti Invalid dha (Illicit Conversion).',
              '• ለE እና I ብቻ Valid ነው!\n• ለA እና O ግን Invalid ነው (Illicit Conversion)።',
            ),
            color: const Color(0xFF38BDF8),
          ),
          const SizedBox(height: 8),
          _flowBox(
            title: _tr('2. OBVERSION (Change Quality + Replace P with non-P)', '2. OBVERSION (Quality Jijjiiri + P gara non-P)', '2. OBVERSION (Quality ቀይር + Pን ወደ non-P)'),
            sub: _tr(
              '• Valid for ALL FOUR propositions (A, E, I, and O)!\n• A ➔ "No S are non-P" | E ➔ "All S are non-P" | I ➔ "Some S are not non-P" | O ➔ "Some S are non-P".',
              '• AFURANUU (A, E, I, fi O) irratti 100% VALID dha!\n• A ➔ "No S are non-P" | E ➔ "All S are non-P" | I ➔ "Some S are not non-P" | O ➔ "Some S are non-P".',
              '• ለአራቱም (A, E, I እና O) 100% VALID ነው!\n• A ➔ "No S are non-P" | E ➔ "All S are non-P" | I ➔ "Some S are not non-P" | O ➔ "Some S are non-P".',
            ),
            color: const Color(0xFF4ADE80),
          ),
          const SizedBox(height: 8),
          _flowBox(
            title: _tr('3. CONTRAPOSITION (Switch S and P + Negate BOTH to non-P and non-S)', '3. CONTRAPOSITION (non-P fi non-S Wal-jijjiiri)', '3. CONTRAPOSITION (non-P እና non-Sን አቀያይር)'),
            sub: _tr(
              '• Valid ONLY for A ("All non-P are non-S") and O ("Some non-P are not non-S")!\n• Invalid for E and I (Commits Illicit Contraposition!).',
              '• A fi O QOFA irratti Valid dha!\n• E fi I irratti Invalid dha (Illicit Contraposition).',
              '• ለA እና O ብቻ Valid ነው!\n• ለE እና I ግን Invalid ነው (Illicit Contraposition)።',
            ),
            color: const Color(0xFFA855F7),
          ),
        ],
      ),
    );
  }
}


class _VennDiagramPainter extends CustomPainter {
  final String propositionType;
  final bool isLight;

  _VennDiagramPainter({required this.propositionType, this.isLight = false});

  @override
  void paint(Canvas canvas, Size size) {
    final midX = size.width / 2;
    final centerY = size.height * 0.55;
    final radius = size.height * 0.37;

    // Position circles relative to midX and radius so they ALWAYS overlap on any screen width!
    final centerS = Offset(midX - (radius * 0.55), centerY);
    final centerP = Offset(midX + (radius * 0.55), centerY);

    final pathS = Path()..addOval(Rect.fromCircle(center: centerS, radius: radius));
    final pathP = Path()..addOval(Rect.fromCircle(center: centerP, radius: radius));

    final cyanCol = isLight ? const Color(0xFF0284C7) : const Color(0xFF00F0FF);
    final sCol = isLight ? const Color(0xFF0284C7) : const Color(0xFF38BDF8);
    final pCol = isLight ? const Color(0xFF7C3AED) : const Color(0xFFA855F7);
    final pLabelCol = isLight ? const Color(0xFF7C3AED) : const Color(0xFFE9D5FF);
    final successCol = isLight ? const Color(0xFF059669) : const Color(0xFF4ADE80);
    final goldCol = isLight ? const Color(0xFFB45309) : const Color(0xFFFBBF24);

    final shadePaint = Paint()
      ..color = cyanCol.withValues(alpha: isLight ? 0.25 : 0.38)
      ..style = PaintingStyle.fill;

    // Shade regions for Universal Propositions (A and E)
    if (propositionType == 'A') {
      final sMinusP = Path.combine(PathOperation.difference, pathS, pathP);
      canvas.drawPath(sMinusP, shadePaint);
    } else if (propositionType == 'E') {
      final sIntersectP = Path.combine(PathOperation.intersect, pathS, pathP);
      canvas.drawPath(sIntersectP, shadePaint);
    }

    // Draw Circle Outlines
    final borderS = Paint()
      ..color = sCol
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4;
    final borderP = Paint()
      ..color = pCol
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4;

    canvas.drawPath(pathS, borderS);
    canvas.drawPath(pathP, borderP);

    // Draw Labels S and P directly above each circle
    _drawCenteredLabel(
      canvas,
      'S (Subject)',
      Offset(centerS.dx - (radius * 0.25), centerY - radius - 14),
      sCol,
      11.5,
    );
    _drawCenteredLabel(
      canvas,
      'P (Predicate)',
      Offset(centerP.dx + (radius * 0.25), centerY - radius - 14),
      pLabelCol,
      11.5,
    );

    // Exact center of the left crescent (S outside P) is midX - radius
    final leftCrescentCenter = Offset(midX - radius, centerY);
    // Exact center of the middle intersection lens (S ∩ P) is midX
    final middleLensCenter = Offset(midX, centerY);

    if (propositionType == 'A') {
      _drawCenteredLabel(canvas, 'EMPTY', leftCrescentCenter, cyanCol, 9.5);
    } else if (propositionType == 'E') {
      _drawCenteredLabel(canvas, 'EMPTY', middleLensCenter, cyanCol, 9.5);
    } else if (propositionType == 'I') {
      _drawCenteredLabel(canvas, '✖', middleLensCenter, successCol, 18);
    } else if (propositionType == 'O') {
      _drawCenteredLabel(canvas, '✖', leftCrescentCenter, goldCol, 18);
    }
  }

  void _drawCenteredLabel(Canvas canvas, String text, Offset centerPos, Color color, double fontSize) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(color: color, fontSize: fontSize, fontWeight: FontWeight.w900),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(centerPos.dx - (tp.width / 2), centerPos.dy - (tp.height / 2)));
  }

  @override
  bool shouldRepaint(covariant _VennDiagramPainter oldDelegate) =>
      oldDelegate.propositionType != propositionType ||
      oldDelegate.isLight != isLight;
}

/// Interactive Economics Reference Cards for Haramaya University ECON 1011: Introduction to Economics.
/// Full 6-Chapter coverage matching HU CBE Curriculum (Chapters 1 to 6).
class EconInteractiveReferenceCard extends StatefulWidget {
  final int chapterNumber;
  final int lessonIndex;
  final EagleLang lang;

  const EconInteractiveReferenceCard({
    super.key,
    required this.chapterNumber,
    required this.lessonIndex,
    required this.lang,
  });

  @override
  State<EconInteractiveReferenceCard> createState() => _EconInteractiveReferenceCardState();
}

class _EconInteractiveReferenceCardState extends State<EconInteractiveReferenceCard> {
  // Chapter 1 State
  String _ch1Tab = 'PPF'; // 'PPF' or 'CIRCULAR_FLOW'
  String _selectedPpfPoint = 'ON_CURVE'; // 'INSIDE', 'ON_CURVE', 'OUTSIDE'

  // Chapter 2 State
  String _ch2Tab = 'ELASTICITY'; // 'ELASTICITY' or 'SHIFTS_MATRIX'
  String _selectedShift = 'D_UP_S_UP'; // 'D_UP_S_UP', 'D_UP_S_DOWN', 'D_DOWN_S_UP', 'D_DOWN_S_DOWN'

  // Chapter 3 State
  String _ch3Tab = 'ORDINAL'; // 'CARDINAL' or 'ORDINAL'
  String _selectedBudgetEvent = 'INCOME_RISE'; // 'INCOME_RISE', 'PRICE_X_FALL'

  // Chapter 4 State
  String _ch4Tab = 'STAGES'; // 'STAGES' or 'DUALITY'
  String _selectedStage = 'STAGE_2'; // 'STAGE_1', 'STAGE_2', 'STAGE_3'

  // Chapter 5 State
  String _ch5Tab = 'STRUCTURES'; // 'STRUCTURES' or 'SHUTDOWN'
  String _selectedStructure = 'PERFECT_COMP'; // 'PERFECT_COMP', 'MONOP_COMP', 'OLIGOPOLY', 'MONOPOLY'

  // Chapter 6 State
  String _ch6Tab = 'LADDER'; // 'LADDER' or 'CYCLE'
  String _selectedCyclePhase = 'PEAK'; // 'PEAK', 'RECESSION', 'TROUGH', 'RECOVERY'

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

  EagleColors get _c => EagleColors.of(context);

  @override
  Widget build(BuildContext context) {
    if (widget.lessonIndex != 0) return const SizedBox.shrink();
    if (widget.chapterNumber == 1) {
      return _buildChapter1Card();
    } else if (widget.chapterNumber == 2) {
      return _buildChapter2Card();
    } else if (widget.chapterNumber == 3) {
      return _buildChapter3Card();
    } else if (widget.chapterNumber == 4) {
      return _buildChapter4Card();
    } else if (widget.chapterNumber == 5) {
      return _buildChapter5Card();
    } else if (widget.chapterNumber == 6) {
      return _buildChapter6Card();
    }
    return const SizedBox.shrink();
  }

  // ===========================================================================
  // CHAPTER 1: PPF & CIRCULAR FLOW
  // ===========================================================================
  Widget _buildChapter1Card() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFF10B981).withValues(alpha: 0.4), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeaderBadge(
            badge: '⚡ ECON 1011 • CH 1 FOUNDATIONS',
            title: _tr(
              'PPF & Circular Flow Model Master Card',
              'PPF fi Moodeela Naannawa Dinagdee',
              'የምርት ዕድል ወሰን (PPF) እና የክብ ዑደት ሞዴል',
            ),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildTabPill(
                  label: _tr('PPF & Opportunity Cost', 'PPF & Baasii Carraa', 'PPF እና የዕድል ወጪ'),
                  isSelected: _ch1Tab == 'PPF',
                  onTap: () => setState(() => _ch1Tab = 'PPF'),
                ),
                const SizedBox(width: 8),
                _buildTabPill(
                  label: _tr('2 & 3-Sector Circular Flow', 'Naannawa Sektera 2 fi 3', 'የ2 እና 3 ዘርፍ የክብ ዑደት'),
                  isSelected: _ch1Tab == 'CIRCULAR_FLOW',
                  onTap: () => setState(() => _ch1Tab = 'CIRCULAR_FLOW'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          if (_ch1Tab == 'PPF') ...[
            Text(
              _tr(
                'Production Possibility Frontier (PPF) Point Explorer:',
                'Qorannoo Qabxiilee Sarara PPF:',
                'የምርት ዕድል ወሰን (PPF) የነጥቦች መመርመሪያ፦',
              ),
              style: TextStyle(color: _c.adaptAccent(const Color(0xFF38BDF8)), fontSize: 13, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildChoiceChip('ON_CURVE', _tr('Point On Frontier', 'Qabxii Sarara Irraa', 'በመስመሩ ላይ ያለ ነጥብ'), 'Pareto Efficient'),
                  _buildChoiceChip('INSIDE', _tr('Point Inside Curve', 'Qabxii Sararaan Keessa', 'ከመስመሩ ውስጥ ያለ ነጥብ'), 'Inefficient (Underemployed)'),
                  _buildChoiceChip('OUTSIDE', _tr('Point Outside Curve', 'Qabxii Sararaan Alaa', 'ከመስመሩ ውጭ ያለ ነጥብ'), 'Unattainable (Scarcity)'),
                ],
              ),
            ),
            const SizedBox(height: 10),
            _buildPpfPointDetail(),
            const SizedBox(height: 12),
            _buildInfoCard(
              title: _tr('Law of Increasing Opportunity Cost', 'Seera Dabaliinsa Baasii Carraa', 'የእድገታዊ ዕድል ወጪ ሕግ'),
              desc: _tr(
                'PPF is concave (bowed outward) to the origin because productive resources are specialized and not perfectly adaptable to all uses. Moving resources from butter to guns yields progressively smaller gains in guns per unit of butter sacrificed (Marginal Rate of Transformation MRT = |Delta Guns / Delta Butter| rises).',
                'PPF gara alaatti kan gombifameef (concave) qabeenyi oomishaa meeshaa hundumaaf wal qixa waan hin mijoofneef (specialized). Buttera irraa gara qawweetti yeroo jijjiirru baasiin carraa dabalaa deema (MRT = |Delta Guns / Delta Butter| ni dabala).',
                'የPPF መስመር ወደ ውጭ ያጎበጠው (concave) የምርት ግብዓቶች የተለዩ (specialized) ስለሆኑና ለአንዱ ምርት የሚስማማው ለሌላው ፍጹም ተስማሚ ስላልሆነ ነው። ተጨማሪ ጠመንጃ ለማምረት የሚሠዋው ቅቤ መጠን እየጨመረ ይሄዳል (MRT = |Delta Guns / Delta Butter| ይጨምራል)።',
              ),
              color: const Color(0xFF10B981),
            ),
          ] else ...[
            _buildCircularFlowSection(),
          ],
        ],
      ),
    );
  }

  Widget _buildPpfPointDetail() {
    String pointTitle = '';
    String status = '';
    String description = '';
    Color cardColor = const Color(0xFF10B981);

    if (_selectedPpfPoint == 'ON_CURVE') {
      pointTitle = _tr('Points on the Curve (e.g., A, B, C)', 'Qabxiilee Sarara Irra Jiran (fakk. A, B, C)', 'በመስመሩ ላይ ያሉ ነጥቦች (ምሳሌ፡ A፣ B፣ C)');
      status = _tr('Efficient & Fully Employed', 'Gahumsa Qaba & Guutummaatti Hojii Irra Oole', 'ውጤታማና ሙሉ በሙሉ በሥራ ላይ የዋለ');
      description = _tr(
        'All available scarce resources are fully and efficiently utilized with current technology. Producing more of one good requires sacrificing some of the other (trade-off).',
        'Qabeenyi jiru hundi teeknooloojii yeroo ammaatiin guutummaatti fi gahumsan hojii irra ooleera. Oomisha tokko dabaluun isa kaan aarsaa gochuu gaafata.',
        'ያሉት ውስን ሀብቶች በሙሉ በወቅቱ ቴክኖሎጂ ሙሉ በሙሉና በውጤታማነት ጥቅም ላይ ውለዋል። አንዱን ምርት ለመጨመር ሌላውን መሠዋት ግድ ይላል።',
      );
      cardColor = const Color(0xFF10B981);
    } else if (_selectedPpfPoint == 'INSIDE') {
      pointTitle = _tr('Points Inside the Curve (e.g., Point D)', 'Qabxii Sararaan Keessa Jiru (fakk. D)', 'ከመስመሩ በስተውስጥ ያለ ነጥብ (ምሳሌ፡ ነጥብ D)');
      status = _tr('Attainable but Inefficient (Underemployment)', 'Kan Danda\'amu garuu Hanqina Gahumsaa (Hoji-dhabdummaa)', 'ሊደረስበት የሚችል ግን ውጤታማ ያልሆነ (ሥራ አጥነት)');
      description = _tr(
        'Resources are idle, unemployed, or misallocated. Society could produce more of both goods without sacrificing either by eliminating resource waste.',
        'Qabeenyi hojii malee taa\'eera (unemployed) ykn qisaasa\'eera. Hojii dhabdummaa balleessuun oomisha meeshaa lamaaniiyyuu dabaluun ni danda\'ama.',
        'ሀብቶች ያለሥራ ተቀምጠዋል፣ ሥራ አጥነት አለ ወይም ብክነት አለ። ብክነትን በማስወገድ የሁለቱንም ምርቶች መጠን በአንድ ላይ ማሳደግ ይቻላል።',
      );
      cardColor = const Color(0xFFFBBF24);
    } else {
      pointTitle = _tr('Points Outside the Curve (e.g., Point E)', 'Qabxii Sararaan Alaa Jiru (fakk. E)', 'ከመስመሩ በስተውጭ ያለ ነጥብ (ምሳሌ፡ ነጥብ E)');
      status = _tr('Unattainable with Current Resources', 'Qabeenya Yeroo Ammaatiin Kan Hin Danda\'amne', 'ባለው ሀብት የማይደረስበት (እጥረት)');
      description = _tr(
        'Reflects the fundamental problem of SCARCITY. Cannot be achieved today. Can be reached only in the future through economic growth (technological progress or new resources).',
        'Rakkina bu\'uuraa HANQINA (scarcity) agarsiisa. Guddina dinagdee fi fooyya\'iinsa teeknooloojiitiin qofa gara fuulduraatti qaqqabama.',
        'መሠረታዊውን የሀብት እጥረት ያሳያል። ዛሬ ሊደረስበት አይችልም፤ ወደፊት በኢኮኖሚ ዕድገትና በቴክኖሎጂ መሻሻል ብቻ ሊደረስበት ይችላል።',
      );
      cardColor = const Color(0xFFEF4444);
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cardColor.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: cardColor.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.check_circle_outline_rounded, color: cardColor, size: 18),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                pointTitle,
                style: TextStyle(color: cardColor, fontWeight: FontWeight.bold, fontSize: 12),
              ),
            ),
          ],
          ),
          const SizedBox(height: 4),
          Text(status, style: TextStyle(color: _c.textPrimary, fontWeight: FontWeight.w700, fontSize: 11)),
          const SizedBox(height: 4),
          Text(description, style: TextStyle(color: _c.textSecondary, fontSize: 10.5, height: 1.35)),
        ],
      ),
    );
  }

  Widget _buildCircularFlowSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _tr('Circular Flow of Economic Activity:', 'Naannawa Sochii Dinagdee:', 'የኢኮኖሚ እንቅስቃሴ ክብ ዑደት፦'),
          style: const TextStyle(color: Color(0xFF10B981), fontSize: 13, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        _buildInfoCard(
          title: _tr('2-Sector Circular Flow Model', 'Moodeela Naannawa Sektera 2', 'የ2 ዘርፍ የክብ ዑደት ሞዴል'),
          desc: _tr(
            '• Households: Own factors of production (Labor, Land, Capital, Entrepreneurship); supply them in the FACTOR MARKET and receive factor income (Wages, Rent, Interest, Profit). They spend income on consumer goods in the PRODUCT MARKET.\n• Firms: Hire factor inputs in factor markets and produce goods/services sold in product markets to earn sales revenue.\n• Equilibrium: Total National Product = Total National Factor Income = Total National Expenditure.',
            '• Maatii (Households): Qabeenya oomishaa (Hojii, Lafa, Kaappitaala) qabu; Gabaa Galteetti gurguranii mindaa fi kiraa argatu. Galii sana Gabaa Meeshaa keessatti oomisha bituuf baasu.\n• Dhaabbilee (Firms): Galteewwan bitanii oomisha gabaaf dhiheessu.\n• Walgitiinsa: Oomisha Waliigalaa = Galii Waliigalaa = Baasii Waliigalaa.',
            '• አባወራዎች (Households)፡ የምርት ግብዓቶችን (የሰው ኃይል፣ መሬት፣ ካፒታል) በባለቤትነት ይዘው በግብዓት ገበያ ያቀርባሉ፤ ገቢም (ደመወዝ፣ ኪራይ፣ ትርፍ) ያገኛሉ። ገቢያቸውን በፍጆታ ገበያ ዕቃዎችን ለመግዛት ያወጡታል።\n• ድርጅቶች (Firms)፡ ግብዓቶችን ቀጥረው ዕቃዎችን በማምረት በምርት ገበያ ይሸጣሉ።\n• ሚዛን፡ ጠቅላላ ምርት = ጠቅላላ ገቢ = ጠቅላላ ወጪ።',
          ),
          color: const Color(0xFF00F0FF),
        ),
        const SizedBox(height: 8),
        _buildInfoCard(
          title: _tr('3-Sector Model: Adding Government & Leakages vs Injections', 'Moodeela Sektera 3: Mootummaa fi Baasii/Galii', 'የ3 ዘርፍ ሞዴል፡ የመንግስት ሚናና ፍሳሾች ከክትባቶች'),
          desc: _tr(
            '• Leakages (Withdrawals from Flow): Savings (S) + Taxes (T).\n• Injections (Additions to Flow): Investment (I) + Government Spending (G).\n• Macroeconomic Equilibrium Condition: S + T = I + G.',
            '• Leakages (Galiirraa kan ba\'an): Qusannoo (S) + Gibira (T).\n• Injections (Galiitti kan dabalaman): Inveestimentii (I) + Baasii Mootummaa (G).\n• Haala Walgitiinsaa: S + T = I + G.',
            '• ፍሳሾች (Leakages - ከዑደቱ የሚወጡ)፡ ቁጠባ (S) + ግብር (T)።\n• ክትባቶች (Injections - ወደ ዑደቱ የሚገቡ)፡ ኢንቨስትመንት (I) + የመንግስት ወጪ (G)።\n• አጠቃላይ የማክሮ ኢኮኖሚ ሚዛን፡ S + T = I + G።',
          ),
          color: const Color(0xFFFBBF24),
        ),
      ],
    );
  }

  // ===========================================================================
  // CHAPTER 2: ELASTICITY & SIMULTANEOUS SHIFT MATRIX
  // ===========================================================================
  Widget _buildChapter2Card() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _c.adaptAccent(const Color(0xFF38BDF8)).withValues(alpha: 0.4), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeaderBadge(
            badge: '⚡ ECON 1011 • CH 2 ELASTICITY & SHIFTS',
            title: _tr(
              'Elasticity Master Matrix & Shift Visualizer',
              'Gabatee Olaanaa Elastisiti fi Jijjiirama Gabaa',
              'የመለጠጥ (Elasticity) ማትሪክስ እና የገበያ ለውጦች መተንተኛ',
            ),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildTabPill(
                  label: _tr('Elasticity Spectrum', 'Spectrum Elastisiti', 'የመለጠጥ ዓይነቶች'),
                  isSelected: _ch2Tab == 'ELASTICITY',
                  onTap: () => setState(() => _ch2Tab = 'ELASTICITY'),
                ),
                const SizedBox(width: 8),
                _buildTabPill(
                  label: _tr('Simultaneous Shifts Matrix', 'Gabatee Jijjiirama D & S', 'የፍላጎትና አቅርቦት የጋራ ለውጥ'),
                  isSelected: _ch2Tab == 'SHIFTS_MATRIX',
                  onTap: () => setState(() => _ch2Tab = 'SHIFTS_MATRIX'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          if (_ch2Tab == 'ELASTICITY') ...[
            Text(
              _tr('Price Elasticity of Demand (|Ed|) & Total Revenue Test:', 'Elastisiti Gatii (|Ed|) fi Qorannoo Galii (TR):', 'የዋጋ ፍላጎት መለጠጥ (|Ed|) እና የጠቅላላ ገቢ (TR) ፈተና፦'),
              style: TextStyle(color: _c.adaptAccent(const Color(0xFF38BDF8)), fontSize: 13, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            _buildElasticityTable(),
            const SizedBox(height: 12),
            _buildInfoCard(
              title: _tr('Income (Ei) & Cross-Price (Exy) Elasticities', 'Elastisiti Galii (Ei) fi Meeshaa Biroo (Exy)', 'የገቢ (Ei) እና የተሻጋሪ ዋጋ (Exy) መለጠጥ'),
              desc: _tr(
                '• Income Elasticity (Ei):\n  - Normal Good: Ei > 0 (Luxury if Ei > 1; Necessity if 0 < Ei < 1)\n  - Inferior Good: Ei < 0 (consumption falls as income rises)\n• Cross-Price Elasticity (Exy):\n  - Substitutes: Exy > 0 (e.g., Tea and Coffee; Price of coffee rises -> Demand for tea rises)\n  - Complements: Exy < 0 (e.g., Car and Petrol; Price of fuel rises -> Demand for cars falls)\n  - Unrelated / Independent: Exy = 0',
                '• Elastisiti Galii (Ei):\n  - Meeshaa Idilee: Ei > 0 (Qananii yoo Ei > 1; Bu\'uuraa yoo 0 < Ei < 1)\n  - Meeshaa Gad-aanaa: Ei < 0 (galii yoo dabalu gaaffiin gadi bu\'a)\n• Cross-Price Elasticity (Exy):\n  - Meeshaalee Wal Bakka Bu\'an (Substitutes): Exy > 0 (Shayi fi Buna)\n  - Meeshaalee Wal Deeggaran (Complements): Exy < 0 (Konkolaataa fi Boba\'aa)\n  - Walitti Dhufeenya Kan Hin Qabne: Exy = 0',
                '• የገቢ መለጠጥ (Ei)፦\n  - መደበኛ ዕቃ፡ Ei > 0 (ቅንጦት ከሆነ Ei > 1፤ መሠረታዊ ከሆነ 0 < Ei < 1)\n  - ዝቅተኛ ዕቃ (Inferior)፡ Ei < 0 (ገቢ ሲጨምር ፍላጎቱ ይቀንሳል)\n• የተሻጋሪ ዋጋ መለጠጥ (Exy)፦\n  - ተተኪ ዕቃዎች (Substitutes)፡ Exy > 0 (ሻይ እና ቡና)\n  - አጋዥ ዕቃዎች (Complements)፡ Exy < 0 (መኪና እና ነዳጅ)\n  - ግንኙነት የሌላቸው፡ Exy = 0',
              ),
              color: const Color(0xFF10B981),
            ),
          ] else ...[
            Text(
              _tr('Simultaneous Demand & Supply Shifts Inspector:', 'Qorannoo Jijjiirama Gaaffii fi Dhiheessii Yeroo Tokkoo:', 'የፍላጎትና አቅርቦት በአንድ ጊዜ የመቀያየር መተንተኛ፦'),
              style: const TextStyle(color: Color(0xFFFBBF24), fontSize: 13, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildChoiceChip('D_UP_S_UP', 'D ↑ and S ↑', 'Q ↑ Definite | P Ambiguous'),
                  _buildChoiceChip('D_UP_S_DOWN', 'D ↑ and S ↓', 'P ↑ Definite | Q Ambiguous'),
                  _buildChoiceChip('D_DOWN_S_UP', 'D ↓ and S ↑', 'P ↓ Definite | Q Ambiguous'),
                  _buildChoiceChip('D_DOWN_S_DOWN', 'D ↓ and S ↓', 'Q ↓ Definite | P Ambiguous'),
                ],
              ),
            ),
            const SizedBox(height: 10),
            _buildShiftDetail(),
          ],
        ],
      ),
    );
  }

  Widget _buildElasticityTable() {
    final rows = [
      {'val': '|Ed| > 1', 'type': 'Elastic', 'tr_rise': 'TR Decreases', 'tr_fall': 'TR Increases'},
      {'val': '|Ed| = 1', 'type': 'Unitary', 'tr_rise': 'TR Constant', 'tr_fall': 'TR Constant (Max)'},
      {'val': '|Ed| < 1', 'type': 'Inelastic', 'tr_rise': 'TR Increases', 'tr_fall': 'TR Decreases'},
      {'val': '|Ed| = 0', 'type': 'Perfect Inelastic', 'tr_rise': 'TR Proportional ↑', 'tr_fall': 'TR Proportional ↓'},
      {'val': '|Ed| = ∞', 'type': 'Perfect Elastic', 'tr_rise': 'TR Drops to Zero', 'tr_fall': 'Infinite Demand'},
    ];

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _c.borderSubtle),
      ),
      child: Table(
        columnWidths: const {
          0: FlexColumnWidth(1.2),
          1: FlexColumnWidth(1.5),
          2: FlexColumnWidth(1.6),
          3: FlexColumnWidth(1.6),
        },
        children: [
          TableRow(
            decoration: const BoxDecoration(
              color: Color(0xFF334155),
              borderRadius: BorderRadius.vertical(top: Radius.circular(11)),
            ),
            children: [
              _tableCell('Value', isHeader: true),
              _tableCell('Classification', isHeader: true),
              _tableCell('If Price Rises (P ↑)', isHeader: true),
              _tableCell('If Price Falls (P ↓)', isHeader: true),
            ],
          ),
          ...rows.map((r) => TableRow(
                children: [
                  _tableCell(r['val']!, isCode: true, color: _c.adaptAccent(const Color(0xFF38BDF8))),
                  _tableCell(r['type']!),
                  _tableCell(r['tr_rise']!, color: r['tr_rise']!.contains('Inc') ? const Color(0xFF4ADE80) : const Color(0xFFF87171)),
                  _tableCell(r['tr_fall']!, color: r['tr_fall']!.contains('Inc') ? const Color(0xFF4ADE80) : const Color(0xFFF87171)),
                ],
              )),
        ],
      ),
    );
  }

  Widget _buildShiftDetail() {
    String title = '';
    String pImpact = '';
    String qImpact = '';
    String logic = '';

    if (_selectedShift == 'D_UP_S_UP') {
      title = 'Demand Increases (D ↑) and Supply Increases (S ↑)';
      pImpact = 'Ambiguous (Uncertain - depends on relative shifts)';
      qImpact = 'Equilibrium Quantity (Q) DEFINITELY RISES (Q ↑)';
      logic = 'Both forces push for more output. If Delta D > Delta S, Price rises; if Delta S > Delta D, Price falls; if Delta D = Delta S, Price stays unchanged.';
    } else if (_selectedShift == 'D_UP_S_DOWN') {
      title = 'Demand Increases (D ↑) and Supply Decreases (S ↓)';
      pImpact = 'Equilibrium Price (P) DEFINITELY RISES (P ↑)';
      qImpact = 'Ambiguous (Uncertain - depends on relative shifts)';
      logic = 'Higher demand and scarcer supply both drive prices up. Quantity change depends on which shift is larger.';
    } else if (_selectedShift == 'D_DOWN_S_UP') {
      title = 'Demand Decreases (D ↓) and Supply Increases (S ↑)';
      pImpact = 'Equilibrium Price (P) DEFINITELY FALLS (P ↓)';
      qImpact = 'Ambiguous (Uncertain - depends on relative shifts)';
      logic = 'Lower demand and surplus supply both force prices down. Quantity change depends on relative shift magnitudes.';
    } else {
      title = 'Demand Decreases (D ↓) and Supply Decreases (S ↓)';
      pImpact = 'Ambiguous (Uncertain - depends on relative shifts)';
      qImpact = 'Equilibrium Quantity (Q) DEFINITELY FALLS (Q ↓)';
      logic = 'Both forces contract output. Price effect depends on whether demand or supply contracted more.';
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFFBBF24).withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(color: Color(0xFFFBBF24), fontWeight: FontWeight.bold, fontSize: 12)),
          const SizedBox(height: 6),
          Row(
            children: [
              Text('Price (P): ', style: TextStyle(color: _c.textSecondary, fontSize: 11, fontWeight: FontWeight.bold)),
              Expanded(child: Text(pImpact, style: TextStyle(color: pImpact.contains('DEFINITELY') ? const Color(0xFF4ADE80) : _c.adaptAccent(const Color(0xFF38BDF8)), fontSize: 11, fontWeight: FontWeight.w600))),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Text('Quantity (Q): ', style: TextStyle(color: _c.textSecondary, fontSize: 11, fontWeight: FontWeight.bold)),
              Expanded(child: Text(qImpact, style: TextStyle(color: qImpact.contains('DEFINITELY') ? const Color(0xFF4ADE80) : _c.adaptAccent(const Color(0xFF38BDF8)), fontSize: 11, fontWeight: FontWeight.w600))),
            ],
          ),
          const SizedBox(height: 6),
          Text(logic, style: TextStyle(color: _c.textMuted, fontSize: 10.5, height: 1.35)),
        ],
      ),
    );
  }

  // ===========================================================================
  // CHAPTER 3: CARDINAL VS ORDINAL UTILITY & TANGENCY
  // ===========================================================================
  Widget _buildChapter3Card() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFA855F7).withValues(alpha: 0.4), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeaderBadge(
            badge: '⚡ ECON 1011 • CH 3 CONSUMER BEHAVIOR',
            title: _tr(
              'Cardinal vs. Ordinal Tangency (MRS = Px/Py)',
              'Faayidaa Kaardinaal fi Ordiinaal (Tangency)',
              'የካርዲናል እና ኦርዲናል ተጠቃሚ ሚዛን (MRS = Px/Py)',
            ),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildTabPill(
                  label: _tr('Cardinal Equi-Marginal', 'Faayidaa Kaardinaalaa', 'ካርዲናል እኩል-ተጨማሪ ሚዛን'),
                  isSelected: _ch3Tab == 'CARDINAL',
                  onTap: () => setState(() => _ch3Tab = 'CARDINAL'),
                ),
                const SizedBox(width: 8),
                _buildTabPill(
                  label: _tr('Ordinal Tangency (MRS)', 'Ordiinaal & Tangency', 'ኦርዲናል የመነካካት ሁኔታ (MRS)'),
                  isSelected: _ch3Tab == 'ORDINAL',
                  onTap: () => setState(() => _ch3Tab = 'ORDINAL'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          if (_ch3Tab == 'CARDINAL') ...[
            _buildInfoCard(
              title: _tr('Law of Diminishing Marginal Utility', 'Seera Faayidaa Dabalataa Gadi Bu\'aa', 'የቀናሽ ተጨማሪ እርካታ ሕግ'),
              desc: _tr(
                '• As consumption of a good increases, each successive unit adds less to total satisfaction (Marginal Utility MU falls).\n• When Total Utility (TU) is at maximum, Marginal Utility is zero (MU = 0).\n• If consumption continues past maximum TU, Marginal Utility becomes negative (MU < 0), causing TU to decline.',
                '• Yeroo fayyadama meeshaa tokkoo daballu, dabalanni faayidaa (MU) gadi bu\'aa deema.\n• Yeroo Faayidaan Waliigalaa (TU) sadarkaa guddaa irra ga\'u, MU\'n zeeroo ta\'a (MU = 0).\n• TU erga max ta\'ee booda yoo itti fufe, MU\'n negative ta\'ee TU\'n gadi bu\'a.',
                '• የአንድ ዕቃ ፍጆታ እየጨመረ በሄደ ቁጥር በእያንዳንዱ ተጨማሪ ዕቃ የሚገኘው እርካታ (MU) ይቀንሳል።\n• ጠቅላላ እርካታ (TU) ጣሪያው ላይ ሲደርስ፣ ተጨማሪ እርካታ በትክክል ዜሮ (MU = 0) ይሆናል።\n• ከጣሪያው በኋላ ፍጆታ ከቀጠለ፣ MU ኔጌቲቭ ሆኖ ጠቅላላ እርካታ ይቀንሳል።',
              ),
              color: const Color(0xFFA855F7),
            ),
            const SizedBox(height: 10),
            _buildInfoCard(
              title: _tr('Cardinal Consumer Equilibrium (Equi-Marginal Rule)', 'Walgitiinsa Fayyadamaa Kaardinaal', 'የካርዲናል ተጠቃሚ ሚዛን ቀመር'),
              desc: _tr(
                'A utility-maximizing consumer allocates money income such that the marginal utility per Birr spent on every good is identical:\n  MU_X / P_X = MU_Y / P_Y = ... = MU_N / P_N = MU_money\nSubject to the budget constraint: P_X · X + P_Y · Y = M.',
                'Fayyadamtootni faayidaa guddisuuf maallaqa isaanii akkasitti qoodu:\n  MU_X / P_X = MU_Y / P_Y = ... = MU_N / P_N = MU_maallaqaa\nBaajata: P_X · X + P_Y · Y = M.',
                'ተጠቃሚው እርካታውን ለማብዛት በሚያወጣው እያንዳንዱ ብር የሚያገኘውን ተጨማሪ እርካታ እኩል ያደርጋል፦\n  MU_X / P_X = MU_Y / P_Y = ... = MU_N / P_N = የገንዘብ ተጨማሪ እርካታ\nበበጀት ወሰኑ መሠረት፡ P_X · X + P_Y · Y = M።',
              ),
              color: const Color(0xFF38BDF8),
            ),
          ] else ...[
            _buildInfoCard(
              title: _tr('Ordinal Consumer Equilibrium: Tangency Condition', 'Walgitiinsa Fayyadamaa Ordiinaal: Tangency', 'የኦርዲናል ተጠቃሚ ሚዛን፡ የመነካካት ሁኔታ'),
              desc: _tr(
                'Equilibrium occurs where the highest attainable Indifference Curve is TANGENT to the Budget Line:\n  Slope of Indifference Curve = Slope of Budget Line\n  MRS_XY = P_X / P_Y  (or MU_X / MU_Y = P_X / P_Y)\nAt this unique tangency point, the consumer\'s subjective willingness to trade good Y for X matches the objective market exchange rate.',
                'Walgitiinsi kan uumamu bakka sararri Indifference sarara Baajataatti TANGENT ta\'utti:\n  Slope Indifference = Slope Baajataa\n  MRS_XY = P_X / P_Y  (MU_X / MU_Y = P_X / P_Y)\nQabxii kanatti fedhiin fayyadamaa fi gatiin gabaa wal simee bu\'aa ol\'aanaan argama.',
                'የተጠቃሚ ሚዛን የሚፈጠረው ከፍተኛው የኢንዲፈረንስ ከርቭ ከበጀት መስመሩ ጋር በሚነካካበት (Tangency) ነጥብ ላይ ነው፦\n  የኢንዲፈረንስ ከርቭ ስሎፕ = የበጀት መስመር ስሎፕ\n  MRS_XY = P_X / P_Y  (ወይም MU_X / MU_Y = P_X / P_Y)\nበዚህ ነጥብ ላይ የተጠቃሚው የመለዋወጥ ፍላጎት ከገበያው የዋጋ ምጣኔ ጋር እኩል ይሆናል።',
              ),
              color: const Color(0xFF00F0FF),
            ),
            const SizedBox(height: 10),
            Text(
              _tr('Budget Line Shifts vs. Rotations:', 'Sochii fi Naanna\'a Sarara Baajataa:', 'የበጀት መስመር መዛወርና መሽከርከር፦'),
              style: const TextStyle(color: Color(0xFFFBBF24), fontSize: 13, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildChoiceChip('INCOME_RISE', _tr('Income M Rises', 'Galiin M Yoo Dabalu', 'ገቢ M ሲጨምር'), 'Parallel Shift Outward'),
                  _buildChoiceChip('PRICE_X_FALL', _tr('Price P_X Falls', 'Gatiin P_X Yoo Gadi Bu\'u', 'የX ዋጋ ሲቀንስ'), 'Rotates / Pivots Outward'),
                ],
              ),
            ),
            const SizedBox(height: 8),
            _buildBudgetEventDetail(),
          ],
        ],
      ),
    );
  }

  Widget _buildBudgetEventDetail() {
    String title = '';
    String changeType = '';
    String explanation = '';

    if (_selectedBudgetEvent == 'INCOME_RISE') {
      title = _tr('Income Change: M Increases (Prices Fixed)', 'Jijjiirama Galii: M ni dabala', 'የገቢ ለውጥ፡ ገቢ M ይጨምራል (ዋጋዎች ሳይለወጡ)');
      changeType = _tr('PARALLEL SHIFT OUTWARD', 'SOCHII WALIIN HIRIIRAA (PARALLEL)', 'ትይዩ ወደ ውጭ መገፋት (PARALLEL SHIFT)');
      explanation = _tr(
        'Because relative prices P_X / P_Y do not change, the slope remains constant. Both intercepts (M / P_X and M / P_Y) increase by the exact same proportion, shifting the budget line parallel outward to expand the consumer opportunity set.',
        'Gatiin waan hin jijjiiramneef slope\'n dhaabbataadha. Qabxiileen lamaanuu (M/P_X fi M/P_Y) dabalanii sararri baajataa parallel ta\'ee gara alaatti siqa.',
        'የዋጋ ምጣኔው ሳይለወጥ ስለሚቆይ ስሎፑ ቋሚ ነው። ሁለቱም መነሻዎች (M/P_X እና M/P_Y) በእኩል መጠን ስለሚጨምሩ የበጀት መስመሩ ትይዩ ሆኖ ወደ ውጭ ይገፋል፤ የተጠቃሚው የመግዛት አቅም ይሰፋል።',
      );
    } else {
      title = _tr('Price Change: P_X Falls (Income & P_Y Fixed)', 'Jijjiirama Gatii: Gatiin X gadi bu\'a', 'የዋጋ ለውጥ፡ የX ዋጋ ይቀንሳል (ገቢና የY ዋጋ ሳይለወጡ)');
      changeType = _tr('ROTATION / PIVOT OUTWARD ALONG X-AXIS', 'NAANNA\'A (PIVOT) GARA MIRGAATTI', 'መሽከርከር (PIVOT ROTATION)');
      explanation = _tr(
        'The Y-intercept (M / P_Y) remains completely anchored and fixed. The X-intercept (M / P_X) increases, rotating the budget line outward around the fixed Y-pivot, making the slope flatter (-P_X / P_Y decreases in absolute value).',
        'Qabxiin Y (M / P_Y) bakka jirutti rarra\'ee hafa. Qabxiin X (M / P_X) garuu gara mirgaatti naanna\'ee slope\'n laafaa (flatter) ta\'a.',
        'የY መነሻ ነጥብ (M / P_Y) ሳይለወጥ እንዳለ ይቆማል። የX መነሻ (M / P_X) ግን ስለሚጨምር የበጀት መስመሩ በY ዘንግ ላይ ቆሞ በX ዘንግ ወደ ውጭ ይሽከረከራል፤ ስሎፑም ይረግባል (flatter ይሆናል)።',
      );
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _c.adaptAccent(const Color(0xFF38BDF8)).withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(color: _c.adaptAccent(const Color(0xFF38BDF8)), fontWeight: FontWeight.bold, fontSize: 12)),
          const SizedBox(height: 4),
          Text(changeType, style: const TextStyle(color: Color(0xFF4ADE80), fontWeight: FontWeight.w700, fontSize: 11)),
          const SizedBox(height: 4),
          Text(explanation, style: TextStyle(color: _c.textSecondary, fontSize: 10.5, height: 1.35)),
        ],
      ),
    );
  }

  // ===========================================================================
  // CHAPTER 4: 3 STAGES OF PRODUCTION & MIRROR-IMAGE DUALITY
  // ===========================================================================
  Widget _buildChapter4Card() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFF22C55E).withValues(alpha: 0.4), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeaderBadge(
            badge: '⚡ ECON 1011 • CH 4 PRODUCTION & COSTS',
            title: _tr(
              '3 Stages of Production & Mirror-Image Duality',
              'Sadarkaalee 3n Oomishaa fi Daawwitii Baasii',
              'ሦስቱ የምርት ደረጃዎችና የወጪ መስታወት ዝምድና (MC = w/MP_L)',
            ),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildTabPill(
                  label: _tr('3 Stages of Production', 'Sadarkaalee 3n Oomishaa', '3ቱ የአጭር ጊዜ የምርት ደረጃዎች'),
                  isSelected: _ch4Tab == 'STAGES',
                  onTap: () => setState(() => _ch4Tab = 'STAGES'),
                ),
                const SizedBox(width: 8),
                _buildTabPill(
                  label: _tr('Mirror Duality (MC & AVC)', 'Duality Baasii (MC & AVC)', 'የምርትና ወጪ የተገላቢጦሽ መስታወት'),
                  isSelected: _ch4Tab == 'DUALITY',
                  onTap: () => setState(() => _ch4Tab = 'DUALITY'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          if (_ch4Tab == 'STAGES') ...[
            Text(
              _tr('Short-Run Stages of Production (Variable Input Labor L):', 'Sadarkaalee Oomishaa Yeroo Gabaabaa:', 'የአጭር ጊዜ የምርት ደረጃዎች መመርመሪያ፦'),
              style: const TextStyle(color: Color(0xFF22C55E), fontSize: 13, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildChoiceChip('STAGE_1', 'Stage I (L = 0 to max AP_L)', 'Irrational (Underutilization)'),
                  _buildChoiceChip('STAGE_2', 'Stage II (max AP_L to max TP)', 'Rational & Efficient Stage'),
                  _buildChoiceChip('STAGE_3', 'Stage III (MP_L < 0)', 'Irrational (Overcrowding)'),
                ],
              ),
            ),
            const SizedBox(height: 10),
            _buildStageDetail(),
          ] else ...[
            _buildDualitySection(),
          ],
        ],
      ),
    );
  }

  Widget _buildStageDetail() {
    String title = '';
    String status = '';
    String boundaries = '';
    String economicBehavior = '';
    Color color = const Color(0xFF22C55E);

    if (_selectedStage == 'STAGE_1') {
      title = 'Stage I: Increasing & Peak Average Productivity';
      status = 'Economically Irrational Stage (Underutilization of Fixed Capital)';
      boundaries = 'From Labor L = 0 up to where Average Product reaches maximum (MP_L = AP_L).';
      economicBehavior = 'Marginal product exceeds average product (MP_L > AP_L). Fixed capital is under-utilized relative to labor. Because AP_L is rising, Average Variable Cost (AVC) is falling. A rational producer will NEVER stop producing in Stage I because hiring more labor increases average efficiency.';
      color = const Color(0xFFFBBF24);
    } else if (_selectedStage == 'STAGE_2') {
      title = 'Stage II: The Law of Diminishing Returns (The Economic Stage)';
      status = 'The ONLY Economically Rational & Efficient Operating Stage!';
      boundaries = 'From maximum AP_L (MP_L = AP_L) down to where MP_L = 0 (maximum Total Product TP).';
      economicBehavior = 'Marginal product is strictly positive but diminishing (0 <= MP_L <= AP_L). Both AP_L and MP_L decline. Any rational profit-maximizing firm operates exclusively within Stage II, selecting the exact employment level based on the wage rate and output price.';
      color = const Color(0xFF22C55E);
    } else {
      title = 'Stage III: Negative Marginal Returns';
      status = 'Economically Irrational Stage (Overcrowding & Plant Congestion)';
      boundaries = 'From where MP_L = 0 and MP_L becomes negative (MP_L < 0) onwards.';
      economicBehavior = 'Hiring additional workers actually REDUCES total product (TP falls). Workers get in each other\'s way and break equipment. Total output can be increased simply by firing the excess workers without spending any additional money!';
      color = const Color(0xFFEF4444);
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.layers_outlined, color: color, size: 18),
              const SizedBox(width: 6),
              Expanded(child: Text(title, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 12))),
            ],
          ),
          const SizedBox(height: 4),
          Text(status, style: TextStyle(color: _c.textPrimary, fontWeight: FontWeight.w700, fontSize: 11)),
          const SizedBox(height: 4),
          Text('Boundaries: $boundaries', style: TextStyle(color: _c.adaptAccent(const Color(0xFF38BDF8)), fontSize: 10.5, fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          Text(economicBehavior, style: TextStyle(color: _c.textSecondary, fontSize: 10.5, height: 1.35)),
        ],
      ),
    );
  }

  Widget _buildDualitySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildInfoCard(
          title: _tr('Mathematical Duality: Cost Curves are Mirror Images of Product Curves', 'Duality Herregaa: Baasii fi Oomisha', 'የሂሳብ ዝምድና፡ የወጪ ከርቮች የምርት ከርቮች የተገለበጠ መስታወት ናቸው'),
          desc: _tr(
            '• MC = d(TVC)/dQ = w / MP_L\n• AVC = TVC / Q = w / AP_L\n\nKey Dual Correspondences:\n1. When MP_L is at its MAXIMUM -> Marginal Cost (MC) is at its MINIMUM (inflection point of TP).\n2. When AP_L is at its MAXIMUM -> Average Variable Cost (AVC) is at its MINIMUM (boundary of Stage I and II).\n3. Where MP_L intersects AP_L from above -> MC intersects AVC from below at min AVC.\n4. Vertical Distance: ATC - AVC = AFC = TFC / Q (shrinks continuously towards zero as output expands).',
            '• MC = w / MP_L\n• AVC = w / AP_L\n\nWalitti dhufeenya guddaa:\n1. Yeroo MP_L sadarkaa GUDDAA (max) irra ga\'u -> MC\'n sadarkaa GADI AANAA (min) irra ga\'a.\n2. Yeroo AP_L sadarkaa GUDDAA irra ga\'u -> AVC\'n sadarkaa GADI AANAA irra ga\'a.\n3. Bakka MP\'n AP gubbaadhaa murutti -> MC\'n AVC jalaan qabxii isa gadi aanaa irratti mura.\n4. Fageenyi ATC fi AVC gidduu AFC dha (ATC - AVC = TFC / Q).',
            '• MC = w / MP_L\n• AVC = w / AP_L\n\nዋና ዋና የተገላቢጦሽ ነጥቦች፦\n1. MP_L ከፍተኛው ጣሪያ ላይ ሲደርስ -> ተጨማሪ ወጪ (MC) ዝቅተኛው ወለል ላይ ይሆናል።\n2. AP_L ከፍተኛው ጣሪያ ላይ ሲደርስ -> አማካይ ተለዋዋጭ ወጪ (AVC) ዝቅተኛው ወለል ላይ ይሆናል።\n3. MP ከላይ ሆኖ APን በሚቆርጥበት ነጥብ -> MC ከታች ሆኖ AVCን በዝቅተኛው ነጥቡ ላይ ይቆርጠዋል።\n4. በATC እና AVC መካከል ያለው የቁመት ርቀት AFC = TFC / Q ሲሆን ምርት ሲጨምር እየጠበበ ይሄዳል።',
          ),
          color: const Color(0xFF00F0FF),
        ),
      ],
    );
  }

  // ===========================================================================
  // CHAPTER 5: 4 MARKET STRUCTURES & SHUTDOWN RULES
  // ===========================================================================
  Widget _buildChapter5Card() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFEC4899).withValues(alpha: 0.4), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeaderBadge(
            badge: '⚡ ECON 1011 • CH 5 MARKET STRUCTURES',
            title: _tr(
              '4 Market Structures Comparison & Shutdown Matrix',
              'Gabaalee 4n fi Qajeelfama Cufuu (Shutdown)',
              '4ቱ የገበያ መዋቅሮች እና ሥራ የማቆም ውሳኔ መመሪያ',
            ),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildTabPill(
                  label: _tr('4 Market Structures Table', 'Gabatee Gabaalee 4n', '4ቱ የገበያ መዋቅሮች ሰንጠረዥ'),
                  isSelected: _ch5Tab == 'STRUCTURES',
                  onTap: () => setState(() => _ch5Tab = 'STRUCTURES'),
                ),
                const SizedBox(width: 8),
                _buildTabPill(
                  label: _tr('Profit & Shutdown Rules', 'Bu\'aa fi Cufuu Dhaabbataa', 'የትርፍ፣ ኪሳራና የመዝጊያ ደንቦች'),
                  isSelected: _ch5Tab == 'SHUTDOWN',
                  onTap: () => setState(() => _ch5Tab = 'SHUTDOWN'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          if (_ch5Tab == 'STRUCTURES') ...[
            Text(
              _tr('Comprehensive Market Structures Comparison:', 'Gabatee Wal-dorgommii Gabaalee 4n:', 'የአራቱ የገበያ መዋቅሮች ንጽጽር ሰንጠረዥ፦'),
              style: const TextStyle(color: Color(0xFFEC4899), fontSize: 13, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            _buildMarketStructuresTable(),
            const SizedBox(height: 12),
            _buildInfoCard(
              title: _tr('Golden Rule of Profit Maximization', 'Seera Warqee Bu\'aa Guddisuu', 'የትርፍ ማብዣ የወርቅ ሕግ'),
              desc: _tr(
                'In ALL market structures, total profit is maximized where MARGINAL REVENUE EQUALS MARGINAL COST (MR = MC), provided MC is rising (cuts MR from below).\n• Perfect Competition: P = AR = MR = MC\n• Monopoly & Imperfect Competition: P = AR > MR = MC (creates deadweight loss).',
                'Gabaalee hunda keessatti bu\'aan kan guddatu bakka MARGINAL REVENUE = MARGINAL COST (MR = MC) ta\'uttidha.\n• Dorgommii Guutuu: P = AR = MR = MC\n• Monopoly: P = AR > MR = MC (qisaasa\'ina uuma).',
                'በሁሉም የገበያ ዓይነቶች ውስጥ ትርፍ ከፍተኛ የሚሆነው ተጨማሪ ገቢ ከተጨማሪ ወጪ ጋር እኩል በሚሆንበት (MR = MC) ነጥብ ላይ ነው (MC ወደ ላይ እየወጣ መሆን አለበት)።\n• ፍጹም ውድድር፡ P = AR = MR = MC\n• ሞኖፖሊ፡ P = AR > MR = MC (የህብረተሰብ ሀብት ብክነት ይፈጥራል)።',
              ),
              color: const Color(0xFF10B981),
            ),
          ] else ...[
            _buildShutdownRulesSection(),
          ],
        ],
      ),
    );
  }

  Widget _buildMarketStructuresTable() {
    final rows = [
      {'struct': 'Perfect Comp', 'num': 'Very Large', 'prod': 'Homogeneous', 'entry': 'Free / None', 'control': 'None (Price Taker)', 'demand': 'Horizontal (P = MR)'},
      {'struct': 'Monop. Comp', 'num': 'Many', 'prod': 'Differentiated', 'entry': 'Free / Easy', 'control': 'Slight / Branding', 'demand': 'Downward (Elastic)'},
      {'struct': 'Oligopoly', 'num': 'Few Dominant', 'prod': 'Identical/Diff', 'entry': 'High Barriers', 'control': 'Mutual Interdependence', 'demand': 'Kinked / Inelastic'},
      {'struct': 'Monopoly', 'num': 'Single Seller', 'prod': 'Unique (No subst)', 'entry': 'Blocked', 'control': 'Full (Price Maker)', 'demand': 'Downward (Industry)'},
    ];

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _c.borderSubtle),
      ),
      child: Table(
        columnWidths: const {
          0: FlexColumnWidth(1.6),
          1: FlexColumnWidth(1.2),
          2: FlexColumnWidth(1.5),
          3: FlexColumnWidth(1.3),
          4: FlexColumnWidth(1.6),
        },
        children: [
          TableRow(
            decoration: const BoxDecoration(
              color: Color(0xFF334155),
              borderRadius: BorderRadius.vertical(top: Radius.circular(11)),
            ),
            children: [
              _tableCell('Market', isHeader: true),
              _tableCell('Firms', isHeader: true),
              _tableCell('Product', isHeader: true),
              _tableCell('Entry', isHeader: true),
              _tableCell('Control over Price', isHeader: true),
            ],
          ),
          ...rows.map((r) => TableRow(
                children: [
                  _tableCell(r['struct']!, isCode: true, color: const Color(0xFFEC4899)),
                  _tableCell(r['num']!),
                  _tableCell(r['prod']!),
                  _tableCell(r['entry']!),
                  _tableCell(r['control']!, color: _c.adaptAccent(const Color(0xFF38BDF8))),
                ],
              )),
        ],
      ),
    );
  }

  Widget _buildShutdownRulesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _tr('Short-Run Profit, Loss & Shutdown Decision Thresholds:', 'Murtoowwan Bu\'aa, Kasaaraa fi Cufuu Yeroo Gabaabaa:', 'የአጭር ጊዜ ትርፍ፣ ኪሳራና ሥራ የማቆም ውሳኔ ወለሎች፦'),
          style: const TextStyle(color: Color(0xFFEC4899), fontSize: 13, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        _buildInfoCard(
          title: _tr('1. Supernormal Profit: Price > Average Total Cost (P > ATC)', '1. Bu\'aa Guddaa: Gatii > ATC (P > ATC)', '1. ከፍተኛ ትርፍ፡ ዋጋ > አማካይ ጠቅላላ ወጪ (P > ATC)'),
          desc: _tr(
            'The firm earns positive economic profit (Total Revenue > Total Economic Costs). Profit = (P - ATC) · Q > 0. In the long run, this attracts new firms into competitive industries.',
            'Dhaabbatichi bu\'aa dinagdee poozatiivii argata (TR > TC). Yeroo dheeraa keessatti dorgomtoota haaraa gabaatti affeera.',
            'ድርጅቱ አዎንታዊ የኢኮኖሚክስ ትርፍ ያገኛል (TR > TC)። በረጅም ጊዜ ውስጥ አዳዲስ ተወዳዳሪ ድርጅቶችን ወደ ገበያው ይስባል።',
          ),
          color: const Color(0xFF4ADE80),
        ),
        const SizedBox(height: 8),
        _buildInfoCard(
          title: _tr('2. Breakeven Point: Price = Minimum ATC (P = min ATC)', '2. Wal-qixxee: Gatii = Min ATC', '2. እኩል በእኩል መውጫ፡ ዋጋ = ዝቅተኛው ATC'),
          desc: _tr(
            'Economic profit is zero (normal profit). The firm covers all explicit costs and owners receive exactly their opportunity costs of capital and time. Firm continues producing.',
            'Bu\'aan dinagdee zeeroo dha (bu\'aa idilee). Abbaan qabeenyaa baasii carraa isaa guutummaatti argata. Dhaabbatichi oomishuu itti fufa.',
            'የኢኮኖሚክስ ትርፍ ዜሮ (መደበኛ ትርፍ) ነው፤ ድርጅቱ ሁሉንም ወጪዎች ሸፍኖ ባለቤቱ ተገቢውን የዕድል ወጪ ያገኛል። ማምረቱን ይቀጥላል።',
          ),
          color: const Color(0xFF38BDF8),
        ),
        const SizedBox(height: 8),
        _buildInfoCard(
          title: _tr('3. Operating at a Loss: min AVC <= Price < ATC', '3. Kasaaraa Keessatti Oomishuu: min AVC <= P < ATC', '3. በኪሳራ ማምረት መቀጠል፡ min AVC <= ዋጋ < ATC'),
          desc: _tr(
            'The firm incurs an economic loss, BUT because Price covers all variable operating costs and a fraction of fixed overhead, operating loss is LESS than fixed cost loss if shut down! The firm MUST CONTINUE PRODUCING in the short run to minimize losses.',
            'Dhaabbatichi kasaaraa keessa jira garuu gatiin baasii variable hunda waan haguuguuf cufamuurra oomishuu yoo itti fufe kasaaraan isaa ni xiqqaata (Loss < TFC). YEROO GABAABAA OOMISHUU ITTI FUFUU QABA!',
            'ድርጅቱ ኪሳራ ቢያጋጥመውም ዋጋው ተለዋዋጭ ወጪዎችን በሙሉ ስለሚሸፍን ሥራ ከማቆም ይልቅ ቢያመርት ኪሳራው ይቀንሳል (ኪሳራ < TFC)። በአጭር ጊዜ ውስጥ ማምረቱን መቀጠል አለበት!',
          ),
          color: const Color(0xFFFBBF24),
        ),
        const SizedBox(height: 8),
        _buildInfoCard(
          title: _tr('4. Shutdown Condition: Price < Minimum AVC (P < min AVC)', '4. Cufuu Dhaabbataa: Gatii < Min AVC (P < min AVC)', '4. ድርጅቱን የመዝጋት ውሳኔ፡ ዋጋ < ዝቅተኛው AVC (P < min AVC)'),
          desc: _tr(
            'Revenue cannot even cover variable operating expenses (TR < TVC). Every unit produced ADDS more losses on top of fixed costs. The firm MUST SHUT DOWN IMMEDIATELY to limit total losses to fixed costs (TFC) only!',
            'Gatiin baasii variable illee hin haguugu (TR < TVC). Oomishtichi DAWWITTI CUFAMEE kasaaraa gara TFC qofatti daangessuu qaba!',
            'የሚገኘው ገቢ ተለዋዋጭ ወጪን እንኳ አይሸፍንም (TR < TVC)። ባመረተ ቁጥር ተጨማሪ ኪሳራ ይጨምራል። ኪሳራውን ወደ ቋሚ ወጪ (TFC) ብቻ ለመገደብ ወዲያውኑ ድርጅቱን መዝጋት አለበት!',
          ),
          color: const Color(0xFFEF4444),
        ),
      ],
    );
  }

  // ===========================================================================
  // CHAPTER 6: NATIONAL INCOME ACCOUNTING LADDER & BUSINESS CYCLE
  // ===========================================================================
  Widget _buildChapter6Card() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFF59E0B).withValues(alpha: 0.4), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeaderBadge(
            badge: '⚡ ECON 1011 • CH 6 MACROECONOMICS',
            title: _tr(
              'National Income Ladder & Business Cycle Visualizer',
              'Sadarkaa Galii Biyyaalessaa fi Marsaa Dinagdee',
              'የአገር አቀፍ ገቢ ደረጃዎችና የኢኮኖሚ ዑደት መተንተኛ',
            ),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildTabPill(
                  label: _tr('National Income Ladder', 'Sadarkaa Galii (Ladder)', 'የአገር አቀፍ ገቢ መወጣጫ'),
                  isSelected: _ch6Tab == 'LADDER',
                  onTap: () => setState(() => _ch6Tab = 'LADDER'),
                ),
                const SizedBox(width: 8),
                _buildTabPill(
                  label: _tr('Business Cycle & Stabilization', 'Marsaa Dinagdee & Tasgabbii', 'የኢኮኖሚ ዑደትና ማረጋጊያ ፖሊሲ'),
                  isSelected: _ch6Tab == 'CYCLE',
                  onTap: () => setState(() => _ch6Tab = 'CYCLE'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          if (_ch6Tab == 'LADDER') ...[
            Text(
              _tr('The 7-Step National Income Accounting Ladder:', 'Sadarkaalee 7n Herrega Galii Biyyaalessaa:', '7ቱ የአገር አቀፍ ገቢ ስሌት ደረጃዎች፦'),
              style: const TextStyle(color: Color(0xFFF59E0B), fontSize: 13, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            _buildIncomeLadder(),
            const SizedBox(height: 12),
            _buildInfoCard(
              title: _tr('GDP Deflator vs. Consumer Price Index (CPI)', 'GDP Deflator fi CPI', 'የGDP ዲፍሌተር እና የሸማቾች ዋጋ መመዘኛ (CPI)'),
              desc: _tr(
                '• GDP Deflator = (Nominal GDP / Real GDP) × 100\n  - Covers ALL final goods/services produced DOMESTICALLY (includes capital goods & government purchases).\n  - Excludes imported consumer goods; uses changing Paasche weights.\n• CPI (Consumer Price Index):\n  - Covers ONLY consumer goods and services bought by urban households.\n  - Includes imported consumer goods; uses fixed Laspeyres basket weights.',
                '• GDP Deflator = (Nominal GDP / Real GDP) × 100\n  - Oomisha biyya keessaa hunda qabata (meeshaalee kaappitaalaa dabalatee).\n  - Meeshaalee alaa dhufan (imports) hin qabatu.\n• CPI:\n  - Meeshaalee maatiin bitatan qofa qabata.\n  - Meeshaalee alaa dhufan ni qabata; gabatee meeshaa dhaabbataa (fixed basket) fayyadama.',
                '• GDP Deflator = (Nominal GDP / Real GDP) × 100\n  - በአገር ውስጥ የተመረቱ አጠቃላይ ምርቶችን (የካፒታልና የመንግስት ዕቃዎችን ጨምሮ) ይሸፍናል፤ ከውጭ የሚገቡትን አያካትትም።\n• CPI (የሸማቾች ዋጋ መመዘኛ)፦\n  - አባወራዎች የሚገዟቸውን የፍጆታ ዕቃዎች ብቻ ይሸፍናል፤ ከውጭ የሚገቡ የፍጆታ ዕቃዎችን ያካትታል፤ ቋሚ ቅርጫት ይጠቀማል።',
              ),
              color: const Color(0xFF38BDF8),
            ),
          ] else ...[
            Text(
              _tr('The 4 Business Cycle Phases & Policy Levers:', 'Marsaalee 4n Dinagdee fi Imaammata Mootummaa:', '4ቱ የኢኮኖሚ ዑደት ደረጃዎችና የመንግስት ፖሊሲዎች፦'),
              style: const TextStyle(color: Color(0xFFF59E0B), fontSize: 13, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildChoiceChip('PEAK', '1. Peak / Boom', 'Max Output & Inflation'),
                  _buildChoiceChip('RECESSION', '2. Recession / Contraction', 'Falling GDP & Rising Layoffs'),
                  _buildChoiceChip('TROUGH', '3. Trough / Depression', 'Lowest Activity Point'),
                  _buildChoiceChip('RECOVERY', '4. Recovery / Expansion', 'Rebounding Growth & Jobs'),
                ],
              ),
            ),
            const SizedBox(height: 10),
            _buildCyclePhaseDetail(),
            const SizedBox(height: 12),
            _buildInfoCard(
              title: _tr('Counter-Cyclical Macroeconomic Stabilization Matrix', 'Imaammata Tasgabbii Dinagdee', 'የማክሮ ኢኮኖሚ ማረጋጊያ ፖሊሲ ማትሪክስ'),
              desc: _tr(
                '• During Recession (Combat Unemployment):\n  - Expansionary Fiscal Policy: Cut Taxes (T ↓) and Increase Government Spending (G ↑).\n  - Expansionary Monetary Policy: Increase Money Supply (M_s ↑) and Lower Interest Rates (r ↓).\n• During Boom / Inflation (Cool Down Overheating):\n  - Contractionary Fiscal Policy: Raise Taxes (T ↑) and Slash Government Spending (G ↓).\n  - Contractionary Monetary Policy: Reduce Money Supply (M_s ↓) and Raise Interest Rates (r ↑).',
                '• Yeroo Kuffaatii Dinagdee (Recession):\n  - Fiscal: Gibira hir\'isuu (T ↓) fi Baasii mootummaa dabaluu (G ↑).\n  - Monetary: Dhiheessii maallaqaa dabaluu (M_s ↑) fi Dhala gadi buusuu (r ↓).\n• Yeroo Ho\'iinsa Gatii (Inflation):\n  - Fiscal: Gibira dabaluu (T ↑) fi Baasii mootummaa hir\'isuu (G ↓).\n  - Monetary: Dhiheessii maallaqaa hir\'isuu fi Dhala dabaluu.',
                '• በኢኮኖሚ ድቀት ወቅት (ሥራ አጥነትን ለመቀነስ)፦\n  - ፊስካል ፖሊሲ፡ ግብር መቀነስ (T ↓) እና የመንግስት ወጪን መጨመር (G ↑)።\n  - የገንዘብ ፖሊሲ፡ የገንዘብ አቅርቦትን መጨመር (M_s ↑) እና የወለድ ምጣኔን መቀነስ (r ↓)።\n• በዋጋ ግሽበት ወቅት (ኢኮኖሚውን ለማረጋጋት)፦\n  - ፊስካል ፖሊሲ፡ ግብር መጨመር (T ↑) እና የመንግስት ወጪን መቀነስ (G ↓)።\n  - የገንዘብ ፖሊሲ፡ የገንዘብ አቅርቦትን መቀነስ እና የወለድ ምጣኔን ማሳደግ።',
              ),
              color: const Color(0xFF10B981),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildIncomeLadder() {
    final steps = [
      {'step': 'Step 1: GDP', 'formula': 'GDP = C + I + G + (X - M)', 'desc': 'Market value of all final goods produced within borders.'},
      {'step': 'Step 2: GNP', 'formula': 'GNP = GDP + NFI', 'desc': 'GDP + Net Factor Income from abroad (earned by citizens).'},
      {'step': 'Step 3: NNP', 'formula': 'NNP = GNP - Depreciation', 'desc': 'Subtracts capital consumption allowance (wear and tear).'},
      {'step': 'Step 4: NI', 'formula': 'NI = NNP - Indirect Business Taxes', 'desc': 'Total earnings of all factors of production in the nation.'},
      {'step': 'Step 5: PI', 'formula': 'PI = NI - Retained Earnings - Corp Tax + Transfers', 'desc': 'Total income actually received by households before tax.'},
      {'step': 'Step 6: DI', 'formula': 'DI = PI - Personal Direct Taxes', 'desc': 'Disposable take-home income available for C + Savings S.'},
      {'step': 'Step 7: Deflator', 'formula': 'GDP Deflator = (Nominal / Real) × 100', 'desc': 'Measures economy-wide domestic price-level inflation.'},
    ];

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _c.borderSubtle),
      ),
      child: Column(
        children: steps.map((s) {
          final isEven = steps.indexOf(s) % 2 == 0;
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: isEven ? const Color(0xFF1E293B) : const Color(0xFF243044),
              border: Border(bottom: BorderSide(color: _c.diagramSubtleFill)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 90,
                  child: Text(s['step']!, style: const TextStyle(color: Color(0xFFF59E0B), fontWeight: FontWeight.bold, fontSize: 11)),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(s['formula']!, style: TextStyle(color: _c.adaptAccent(const Color(0xFF38BDF8)), fontWeight: FontWeight.w600, fontSize: 11)),
                      const SizedBox(height: 2),
                      Text(s['desc']!, style: TextStyle(color: _c.textMuted, fontSize: 10)),
                    ],
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildCyclePhaseDetail() {
    String title = '';
    String features = '';
    String policyAction = '';
    Color color = const Color(0xFFF59E0B);

    if (_selectedCyclePhase == 'PEAK') {
      title = '1. Peak / Boom: Maximum Economic Prosperity';
      features = 'Real GDP reaches its absolute cyclical high; maximum employment; factory capacity strained; demand-pull inflation accelerates.';
      policyAction = 'Contractionary policy: Raise interest rates and reduce government spending to curb dangerous overheating.';
      color = const Color(0xFF22C55E);
    } else if (_selectedCyclePhase == 'RECESSION') {
      title = '2. Contraction / Recession: The Eve of Depression';
      features = 'Real GDP falls for 2+ consecutive quarters; consumer demand plummets; business unsold inventories pile up; worker layoffs escalate.';
      policyAction = 'Expansionary policy: Cut taxes, boost infrastructure investments, and inject liquidity via the central bank.';
      color = const Color(0xFFFBBF24);
    } else if (_selectedCyclePhase == 'TROUGH') {
      title = '3. Trough / Depression: Rock-Bottom Economic Activity';
      features = 'Lowest turning point of the business cycle; widespread business bankruptcies; widespread cyclical unemployment; deflated prices.';
      policyAction = 'Aggressive stimulus: Quantitative easing, emergency lending facilities, and social safety-net cash transfers.';
      color = const Color(0xFFEF4444);
    } else {
      title = '4. Recovery / Expansion: Economic Rebound';
      features = 'Consumer confidence restores; commercial banks resume lending; factory orders expand; employment steadily grows toward full capacity.';
      policyAction = 'Neutral / Accommodative policy: Maintain steady credit access while monitoring inflation indicators.';
      color = const Color(0xFF38BDF8);
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.timeline_rounded, color: color, size: 18),
              const SizedBox(width: 6),
              Expanded(child: Text(title, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 12))),
            ],
          ),
          const SizedBox(height: 4),
          Text(features, style: TextStyle(color: _c.textPrimary, fontSize: 10.5, height: 1.35)),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Recommended Policy: ', style: TextStyle(color: Color(0xFFF59E0B), fontWeight: FontWeight.bold, fontSize: 10.5)),
              Expanded(child: Text(policyAction, style: TextStyle(color: _c.textSecondary, fontSize: 10.5))),
            ],
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // SHARED UI HELPER WIDGETS
  // ===========================================================================
  Widget _buildHeaderBadge({required String badge, required String title}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: const Color(0xFF10B981).withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFF10B981).withValues(alpha: 0.5)),
          ),
          child: Text(
            badge,
            style: const TextStyle(color: Color(0xFF10B981), fontSize: 10.5, fontWeight: FontWeight.w800, letterSpacing: 0.5),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          title,
          style: TextStyle(color: _c.textPrimary, fontSize: 15, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Widget _buildTabPill({required String label, required bool isSelected, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF10B981) : const Color(0xFF1E293B),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isSelected ? const Color(0xFF10B981) : _c.borderSubtle),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.black : Colors.white70,
            fontSize: 11,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _buildChoiceChip(String key, String label, String subtitle) {
    bool isSelected = false;
    VoidCallback onSelect;

    if (widget.chapterNumber == 1) {
      isSelected = _selectedPpfPoint == key;
      onSelect = () => setState(() => _selectedPpfPoint = key);
    } else if (widget.chapterNumber == 2) {
      isSelected = _selectedShift == key;
      onSelect = () => setState(() => _selectedShift = key);
    } else if (widget.chapterNumber == 3) {
      isSelected = _selectedBudgetEvent == key;
      onSelect = () => setState(() => _selectedBudgetEvent = key);
    } else if (widget.chapterNumber == 4) {
      isSelected = _selectedStage == key;
      onSelect = () => setState(() => _selectedStage = key);
    } else if (widget.chapterNumber == 5) {
      isSelected = _selectedStructure == key;
      onSelect = () => setState(() => _selectedStructure = key);
    } else {
      isSelected = _selectedCyclePhase == key;
      onSelect = () => setState(() => _selectedCyclePhase = key);
    }

    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: ChoiceChip(
        label: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: TextStyle(color: isSelected ? Colors.black : _c.textPrimary, fontSize: 11, fontWeight: FontWeight.bold)),
            Text(subtitle, style: TextStyle(color: isSelected ? Colors.black87 : _c.adaptAccent(const Color(0xFF38BDF8)), fontSize: 9.5)),
          ],
        ),
        selected: isSelected,
        selectedColor: const Color(0xFF10B981),
        backgroundColor: _c.diagramInnerBg,
        onSelected: (_) => onSelect(),
      ),
    );
  }

  Widget _buildInfoCard({required String title, required String desc, Color color = const Color(0xFF10B981)}) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 11.5)),
          const SizedBox(height: 5),
          Text(desc, style: TextStyle(color: _c.textSecondary, fontSize: 10.5, height: 1.35)),
        ],
      ),
    );
  }

  Widget _tableCell(String text, {bool isHeader = false, bool isCode = false, Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
      child: Text(
        text,
        style: TextStyle(
          color: color ?? (isHeader ? Colors.white : Colors.white70),
          fontWeight: isHeader ? FontWeight.bold : (isCode ? FontWeight.w600 : FontWeight.normal),
          fontSize: isHeader ? 11 : 10,
          fontFamily: isCode ? 'monospace' : null,
        ),
      ),
    );
  }
}

// =============================================================================
// ENGLISH INTERACTIVE REFERENCE CARD (FLEN 1011 UNITS 1 TO 5)
// =============================================================================
class EnglishInteractiveReferenceCard extends StatefulWidget {
  final int chapterNumber;
  final int lessonIndex;
  final EagleLang lang;

  const EnglishInteractiveReferenceCard({
    super.key,
    required this.chapterNumber,
    required this.lessonIndex,
    required this.lang,
  });

  @override
  State<EnglishInteractiveReferenceCard> createState() => _EnglishInteractiveReferenceCardState();
}

class _EnglishInteractiveReferenceCardState extends State<EnglishInteractiveReferenceCard> {
  // Unit 1 State
  String _u1Tab = 'MODALS'; // 'MODALS' or 'TENSES'
  String _selectedModal = 'HAD_BETTER'; // 'SHOULD', 'OUGHT_TO', 'HAD_BETTER'

  // Unit 2 State
  String _u2Tab = 'CONDITIONALS'; // 'CONDITIONALS' or 'CONTEXT_CLUES'
  String _selectedConditional = 'TYPE_3'; // 'TYPE_0', 'TYPE_1', 'TYPE_2', 'TYPE_3', 'INVERTED', 'MIXED'

  // Unit 3 State
  String _u3Tab = 'TIMELINE'; // 'TIMELINE' or 'STATIVE'
  String _selectedTenseGroup = 'PERFECT'; // 'SIMPLE', 'CONTINUOUS', 'PERFECT', 'PERF_CONT'

  // Unit 4 State
  String _u4Tab = 'DENOTATION'; // 'DENOTATION' or 'PHRASAL'
  String _selectedPhrasalCategory = 'SEPARABLE'; // 'SEPARABLE', 'INSEPARABLE', 'THREE_WORD', 'INTRANSITIVE'

  // Unit 5 State
  String _u5Tab = 'VOICE_COLLOCATIONS'; // 'VOICE_COLLOCATIONS' or 'REPORTED_WRITING'
  String _selectedWritingType = 'EXPOSITORY'; // 'EXPOSITORY', 'DESCRIPTIVE', 'PERSUASIVE', 'NARRATIVE'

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

  EagleColors get _c => EagleColors.of(context);

  @override
  Widget build(BuildContext context) {
    if (widget.lessonIndex != 0) return const SizedBox.shrink();
    switch (widget.chapterNumber) {
      case 1:
        return _buildUnit1Card();
      case 2:
        return _buildUnit2Card();
      case 3:
        return _buildUnit3Card();
      case 4:
        return _buildUnit4Card();
      case 5:
      default:
        return _buildUnit5Card();
    }
  }

  // ===========================================================================
  // UNIT 1: MODALS OF ADVICE & PRESENT PERFECT VS. SIMPLE PAST
  // ===========================================================================
  Widget _buildUnit1Card() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _c.adaptAccent(const Color(0xFF38BDF8)).withValues(alpha: 0.4), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeaderBadge(
            badge: '🇬🇧 FLEN 1011 • UNIT 1 STUDY SKILLS & GRAMMAR',
            title: _tr(
              'Modals of Advice & Present Perfect vs. Simple Past',
              'Gorsa Modals fi Present Perfect vs. Simple Past',
              'የምክር ሞዳሎች እና Present Perfect ከSimple Past ንጽጽር',
            ),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildTabPill(
                  label: _tr('Modals of Advice', 'Gorsa Modals', 'የምክር ሞዳሎች'),
                  isSelected: _u1Tab == 'MODALS',
                  onTap: () => setState(() => _u1Tab = 'MODALS'),
                ),
                const SizedBox(width: 8),
                _buildTabPill(
                  label: _tr('Present Perfect vs. Past', 'Present Perfect vs. Past', 'Present Perfect እና Simple Past'),
                  isSelected: _u1Tab == 'TENSES',
                  onTap: () => setState(() => _u1Tab = 'TENSES'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          if (_u1Tab == 'MODALS') ...[
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildSubChoiceChip('SHOULD', 'should + V1', 'General recommendation', _selectedModal == 'SHOULD', () => setState(() => _selectedModal = 'SHOULD')),
                  _buildSubChoiceChip('OUGHT_TO', 'ought to + V1', 'Moral obligation / duty', _selectedModal == 'OUGHT_TO', () => setState(() => _selectedModal = 'OUGHT_TO')),
                  _buildSubChoiceChip('HAD_BETTER', 'had better not + V1', 'Urgent / negative warning', _selectedModal == 'HAD_BETTER', () => setState(() => _selectedModal = 'HAD_BETTER')),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _buildModalDetail(),
            const SizedBox(height: 12),
            _buildInfoCard(
              title: _tr('HU Exam Golden Rules for Advice Modals', 'Seerota Qormaata HU: Modals', 'የሐረማያ ፈተና ወርቃማ የምክር ህጎች'),
              desc: _tr(
                '• "had better" refers strictly to the PRESENT/FUTURE (not past!).\n• Negative Trap: ALWAYS "had better not + V1" (NEVER "had not better" or "had better to"!).\n• Questions: Use "Where should I go?" (NEVER "ought to I").\n• Emergency situation (bleeding/danger): Choose "had better" ("We had better take him to hospital").',
                '• "had better" yeroo ammaa fi fuuldura qofa agarsiisa (darbe miti!).\n• Dogoggora Negaatiivii: Yeroo hunda "had better not + V1" (matumaa "had not better" hin jedhamu!).\n• Gaaffii keessatti: "Where should I go?" fayyadama.\n• Yeroo balaa hatattamaa (dhiiguu): "had better" filadhu.',
                '• "had better" የሚያመለክተው አሁንን ወይም ወደፊትን ብቻ ነው (ያለፈን አይደለም!)።\n• የአሉታዊ ወጥመድ፡ ሁልጊዜ "had better not + V1" ነው ("had not better" ወይም "had better to" ተብሎ አይጻፍም!)።\n• በጥያቄ ጊዜ፡ "Where should I go?" ጥቅም ላይ ይውላል ("ought to I" አይባልም)።\n• የድንገተኛ አደጋ (ደም መፍሰስ)፡ "had better" ይመረጣል።',
              ),
              color: const Color(0xFF38BDF8),
            ),
          ] else ...[
            _buildInfoCard(
              title: _tr('Present Perfect vs. Simple Past Decision Matrix', 'Gabatee Murtii Present Perfect fi Past', 'የPresent Perfect እና Simple Past መለያ ማትሪክስ'),
              desc: _tr(
                '• SIMPLE PAST (Finished Definite Time):\n  - Formula: Subject + V2\n  - Markers: yesterday, last year, three years ago, in 1990, in the 19th century.\n  - Example: "Yesterday we submitted the assignment."\n\n• PRESENT PERFECT (Unspecified / Past-to-Present Span):\n  - Formula: Subject + have/has + V3\n  - Markers: just, already, yet, ever, never, since 2011, for five years, in the last hundred years.\n  - Example: "It has been five years since we graduated."',
                '• SIMPLE PAST (Yeroo Xumuramee fi Murtaa\'aa):\n  - Formula: Subject + V2\n  - Mallattoolee: yesterday, last year, three years ago, in the 19th century.\n  - Fakkeenya: "Yesterday we submitted the assignment."\n\n• PRESENT PERFECT (Yeroo Hin Murtoofne / Hanga Ammaatti):\n  - Formula: Subject + have/has + V3\n  - Mallattoolee: just, already, yet, ever, never, since, for, in the last hundred years.\n  - Fakkeenya: "It has been five years since we graduated."',
                '• SIMPLE PAST (የተጠናቀቀ የተወሰነ ጊዜ)፦\n  - ቀመር፡ ባለቤት + V2\n  - አመልካቾች፡ yesterday, last year, three years ago, in the 19th century።\n  - ምሳሌ፡ "Yesterday we submitted the assignment."\n\n• PRESENT PERFECT (ጊዜው ያልተወሰነ / እስከ አሁን የቀጠለ)፦\n  - ቀመር፡ ባለቤት + have/has + V3\n  - አመልካቾች፡ just, already, yet, ever, never, since, for, in the last hundred years።\n  - ምሳሌ፡ "It has been five years since we graduated."',
              ),
              color: const Color(0xFF10B981),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildModalDetail() {
    String rule = '';
    String example = '';
    String negative = '';
    Color color = const Color(0xFF38BDF8);

    if (_selectedModal == 'SHOULD') {
      rule = 'Sensible advice, recommendation, or opinion. Takes a bare infinitive without "to".';
      example = '"You should wear a helmet when riding a motorbike." / "Yes, I think we should!"';
      negative = 'Negative: should not / shouldn\'t + bare infinitive ("I don\'t think they should get married.")';
      color = const Color(0xFF38BDF8);
    } else if (_selectedModal == 'OUGHT_TO') {
      rule = 'Moral duty, social convention, or logical expectation. Strictly demands the particle "to".';
      example = '"You ought to apologize to your instructor." / "I ought to help her."';
      negative = 'Negative: ought not to + V1 ("You ought not to go to bed so late.")';
      color = const Color(0xFFA855F7);
    } else {
      rule = 'Strong advice with an explicit warning of severe negative consequences if not obeyed.';
      example = '"We had better take him to the hospital right now (or he will bleed to death)."';
      negative = 'Negative Trap: had better not + bare infinitive ("Are you going out? I had better not.")';
      color = const Color(0xFFF59E0B);
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(rule, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 11.5)),
          const SizedBox(height: 6),
          Text(example, style: TextStyle(color: _c.textPrimary, fontSize: 11, fontStyle: FontStyle.italic)),
          const SizedBox(height: 4),
          Text(negative, style: const TextStyle(color: Color(0xFFEF4444), fontSize: 10.5, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  // ===========================================================================
  // UNIT 2: THE 5 CONDITIONAL TYPES & 4 CONTEXT CLUE STRATEGIES
  // ===========================================================================
  Widget _buildUnit2Card() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFF818CF8).withValues(alpha: 0.4), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeaderBadge(
            badge: '🇬🇧 FLEN 1011 • UNIT 2 CONDITIONALS & VOCABULARY',
            title: _tr(
              'The 5 Conditional Types & 4 Context Clue Strategies',
              'Akaakuulee 5n Conditionals fi Mala 4n Jechootaa',
              '5ቱ የቅድመ-ሁኔታ ዓይነቶችና 4ቱ የአውድ ፍንጭ ስልቶች',
            ),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildTabPill(
                  label: _tr('The 5 Conditionals', 'Akaakuu 5n Conditionals', '5ቱ ቅድመ-ሁኔታዎች'),
                  isSelected: _u2Tab == 'CONDITIONALS',
                  onTap: () => setState(() => _u2Tab = 'CONDITIONALS'),
                ),
                const SizedBox(width: 8),
                _buildTabPill(
                  label: _tr('4 Context Clue Strategies', 'Mala 4n Jechootaa', '4ቱ የአውድ ፍንጭ ስልቶች'),
                  isSelected: _u2Tab == 'CONTEXT_CLUES',
                  onTap: () => setState(() => _u2Tab = 'CONTEXT_CLUES'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          if (_u2Tab == 'CONDITIONALS') ...[
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildSubChoiceChip('TYPE_0', 'Type 0: Zero', 'If + Pres, ... Pres', _selectedConditional == 'TYPE_0', () => setState(() => _selectedConditional = 'TYPE_0')),
                  _buildSubChoiceChip('TYPE_1', 'Type 1: First', 'If + Pres, ... will + V1', _selectedConditional == 'TYPE_1', () => setState(() => _selectedConditional = 'TYPE_1')),
                  _buildSubChoiceChip('TYPE_2', 'Type 2: Second', 'If + Past, ... would + V1', _selectedConditional == 'TYPE_2', () => setState(() => _selectedConditional = 'TYPE_2')),
                  _buildSubChoiceChip('TYPE_3', 'Type 3: Third', 'If + had + V3, would have', _selectedConditional == 'TYPE_3', () => setState(() => _selectedConditional = 'TYPE_3')),
                  _buildSubChoiceChip('INVERTED', 'Inverted Type 3', 'Had you come...', _selectedConditional == 'INVERTED', () => setState(() => _selectedConditional = 'INVERTED')),
                  _buildSubChoiceChip('MIXED', 'Mixed Conditionals', 'Past cause, present effect', _selectedConditional == 'MIXED', () => setState(() => _selectedConditional = 'MIXED')),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _buildConditionalDetail(),
            const SizedBox(height: 12),
            _buildInfoCard(
              title: _tr('Conditional Conjunctions & Future Time Trap', 'Walgahii Conditionals & Dogoggora Boruu', 'የቅድመ-ሁኔታ መስተፃምሮችና የወደፊት ጊዜ ወጥመድ'),
              desc: _tr(
                '• "unless" = "if ... not" ("I don\'t get A\'s unless I study hard"). Do NOT add another negative!\n• Future Time Clause: Even when referring to "tomorrow", the conditional clause strictly takes Simple Present ("I am happy to discuss if you have time tomorrow" — NEVER "will have"!).',
                '• "unless" = "if ... not" (yoo ... baate). Negaatiivii lammaffaa hin dabalin!\n• Yeroo fuulduraa: "tomorrow" kan jedhu yoo jiraatellee if-clause keessatti Simple Present qofa ("if you have time tomorrow" — matumaa "will have" hin jedhamu!).',
                '• "unless" ማለት "if ... not" (ካልሆነ በስተቀር) ነው። ሌላ አሉታዊ ቃል አይጨመርበትም!\n• የወደፊት ጊዜ አረፍተ-ነገር፡ "tomorrow" ቢኖር እንኳ በif-clause ውስጥ Simple Present ጥቅም ላይ ይውላል ("if you have time tomorrow" እንጂ "will have" በፍጹም አይባልም!)።',
              ),
              color: const Color(0xFF818CF8),
            ),
          ] else ...[
            _buildInfoCard(
              title: _tr('The 4 Strategic Methods of Guessing Unfamiliar Words', 'Malooleen 4 Jechoota Haaraa Tilmaamuuf', 'አዳዲስ ቃላትን ከአውድ ለመረዳት 4ቱ ስልቶች'),
              desc: _tr(
                '1. Contextual Clues: Surrounding scenarios reveal meaning ("proprietors" = business owners; "restitution" = compensation; "intoxicated" = drunk).\n2. Word Formation (Morphology): Analyzing prefixes, bases & suffixes ("un-pardon-able" = cannot be forgiven; "bio-de-grad-able" = decomposed by biological agents).\n3. Synonym & Antonym Clues: Parallel or contrastive words in the text.\n4. Punctuation Clues: Commas, dashes, or parentheses enclosing immediate definitions.',
                '1. Contextual Clues: Haala barruu keessaa ("proprietors" = abbootii qabeenyaa; "restitution" = beenyaa; "intoxicated" = machaa\'e).\n2. Word Formation: Maxxantoota sakatta\'uu ("un-pardon-able"; "bio-de-grad-able").\n3. Synonym & Antonym Clues: Jechoota walfakkatan ykn faallaa ilaaluu.\n4. Punctuation Clues: Qoodduu, sarara ykn boqonnaa hiika qabatanii dhufan.',
                '1. Contextual Clues (የአውድ ፍንጮች)፦ አከባቢው ያለው ጽሑፍ ትርጉሙን ያሳያል ("proprietors" = የንግድ ባለቤቶች፤ "restitution" = ካሳ፤ "intoxicated" = የሰከረ)።\n2. Word Formation (የቃላት አፈጣጠር)፦ ቅጥያዎችን በመመርመር ("un-pardon-able" = ይቅርታ የማይደረግለት፤ "bio-de-grad-able" = በተፈጥሮ የሚፈርስ)።\n3. Synonym & Antonym (ተመሳሳይና ተቃራኒ ፍንጮች)፦ በጽሑፉ ውስጥ ያሉ ተነጻጻሪ ቃላት።\n4. Punctuation Clues (የስርዓተ-ነጥብ ፍንጮች)፦ ኮማዎች፣ ቅንፎችና ሰረዞች ትርጉሙን ይይዛሉ።',
              ),
              color: const Color(0xFF34D399),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildConditionalDetail() {
    String formula = '';
    String usage = '';
    String example = '';
    Color color = const Color(0xFF818CF8);

    if (_selectedConditional == 'TYPE_0') {
      formula = 'If + Present Simple, ... Present Simple';
      usage = 'Scientific laws, universal truths, invariable causal results.';
      example = '"If you heat ice, it melts." / "If water reaches 100°C, it boils."';
      color = const Color(0xFF38BDF8);
    } else if (_selectedConditional == 'TYPE_1') {
      formula = 'If + Present Simple, ... will / can / may + V1';
      usage = 'Real, open future possibilities and their realistic results.';
      example = '"If I don\'t finish it tonight, I will get an F on the project."';
      color = const Color(0xFF34D399);
    } else if (_selectedConditional == 'TYPE_2') {
      formula = 'If + Past Simple (V2), ... would / could / might + V1';
      usage = 'Hypothetical / unreal present or future condition. Subjunctive "were" for ALL persons.';
      example = '"If I were you, I would try to do better on the next test." (were for I/he/she/it)';
      color = const Color(0xFFFBBF24);
    } else if (_selectedConditional == 'TYPE_3') {
      formula = 'If + Past Perfect (had + V3), ... would have + V3';
      usage = 'Impossible unfulfilled past condition (past regret / speculation). "had had" when main verb is have.';
      example = '"If I had had a different family, I wouldn\'t have grown up here in Harar."';
      color = const Color(0xFFEF4444);
    } else if (_selectedConditional == 'INVERTED') {
      formula = 'Had + Subject + (not) + V3, ... would have + V3';
      usage = 'Omission of "if" in formal academic English using subject-auxiliary inversion.';
      example = '"Had you come with us, you would have seen an interesting film." / "Hadn\'t I studied hard..."';
      color = const Color(0xFFA855F7);
    } else {
      formula = 'If + Past Perfect (had + V3), ... would + V1 [now]';
      usage = 'Past condition leading to a present ongoing consequence.';
      example = '"If you had done your homework when I asked you, you would be allowed to go out now."';
      color = const Color(0xFFEC4899);
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(formula, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 12, fontFamily: 'monospace')),
          const SizedBox(height: 5),
          Text(usage, style: TextStyle(color: _c.textSecondary, fontSize: 11)),
          const SizedBox(height: 5),
          Text(example, style: TextStyle(color: _c.textPrimary, fontSize: 11, fontStyle: FontStyle.italic)),
        ],
      ),
    );
  }

  // ===========================================================================
  // UNIT 3: MASTER 12-TENSE TIMELINE & SIGNAL WORDS
  // ===========================================================================
  Widget _buildUnit3Card() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFF59E0B).withValues(alpha: 0.4), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeaderBadge(
            badge: '🇬🇧 FLEN 1011 • UNIT 3 TENSE TIMELINE',
            title: _tr(
              'Master 12-Tense Timeline & Stative Verbs Trap',
              'Timeline Caasluga 12n fi Dogoggora State Verbs',
              'የ12ቱ የእንግሊዝኛ ጊዜያት ማትሪክስና የStative Verbs ወጥመድ',
            ),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildTabPill(
                  label: _tr('12-Tense Matrix', 'Gabatee Caasluga 12n', 'የ12ቱ ጊዜያት ሰንጠረዥ'),
                  isSelected: _u3Tab == 'TIMELINE',
                  onTap: () => setState(() => _u3Tab = 'TIMELINE'),
                ),
                const SizedBox(width: 8),
                _buildTabPill(
                  label: _tr('Stative Verbs & Past-Before-Past', 'State Verbs & Past-Before-Past', 'Stative Verbs እና ቀዳሚ ያለፈ ጊዜ'),
                  isSelected: _u3Tab == 'STATIVE',
                  onTap: () => setState(() => _u3Tab = 'STATIVE'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          if (_u3Tab == 'TIMELINE') ...[
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildSubChoiceChip('SIMPLE', 'Simple Tenses', 'Habitual / completed / scheduled', _selectedTenseGroup == 'SIMPLE', () => setState(() => _selectedTenseGroup = 'SIMPLE')),
                  _buildSubChoiceChip('CONTINUOUS', 'Continuous Tenses', 'Ongoing in progress', _selectedTenseGroup == 'CONTINUOUS', () => setState(() => _selectedTenseGroup = 'CONTINUOUS')),
                  _buildSubChoiceChip('PERFECT', 'Perfect Tenses', 'Prior completed benchmark', _selectedTenseGroup == 'PERFECT', () => setState(() => _selectedTenseGroup = 'PERFECT')),
                  _buildSubChoiceChip('PERF_CONT', 'Perfect Continuous', 'Ongoing duration up to point', _selectedTenseGroup == 'PERF_CONT', () => setState(() => _selectedTenseGroup = 'PERF_CONT')),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _buildTenseGroupDetail(),
            const SizedBox(height: 12),
            _buildInfoCard(
              title: _tr('Future Tenses Contrast (Continuous vs. Perfect vs. Perf Cont)', 'Garaagarummaa Yeroo Fuulduraa 3n', 'የወደፊት ጊዜያት ንጽጽር (Continuous vs. Perfect vs. Perf Cont)'),
              desc: _tr(
                '• Simple Future ("will + V1"): Used after "I hope" / "I promise" ("I hope you will keep your promise!").\n• Future Continuous ("will be + V-ing"): Action in progress at a future moment ("Tomorrow at 10 AM, I will be taking my exam").\n• Future Perfect ("will have + V3"): Completed BY a future deadline ("I will have completed this course by next year").\n• Future Perfect Continuous ("will have been + V-ing"): Ongoing duration up to a future point ("By next month, I will have been studying for two years").',
                '• Simple Future ("will + V1"): "I hope" / "I promise" booda ("I hope you will keep your promise!").\n• Future Continuous ("will be + V-ing"): Yeroo fuulduraatti kan adeemsarra jiru.\n• Future Perfect ("will have + V3"): Wanta yeroo fuulduraa tokko DURA xumuramu ("by next year").\n• Future Perfect Continuous ("will have been + V-ing"): Dheerina yeroo hanga fuulduraatti.',
                '• Simple Future ("will + V1")፦ ከ"I hope" / "I promise" በኋላ ጥቅም ላይ ይውላል ("I hope you will keep your promise!")።\n• Future Continuous ("will be + V-ing")፦ ወደፊት በተወሰነ ሰዓት በመካሄድ ላይ የሚሆን ድርጊት።\n• Future Perfect ("will have + V3")፦ ወደፊት ከተወሰነ ጊዜ በፊት (by next year) ተጠናቆ የሚያበቃ ድርጊት።\n• Future Perfect Continuous ("will have been + V-ing")፦ ወደፊት እስከሚደርስ ጊዜ ድረስ ያለውን የቆይታ ጊዜ ያጎላል።',
              ),
              color: const Color(0xFFF59E0B),
            ),
          ] else ...[
            _buildInfoCard(
              title: _tr('State (Non-Continuous) Verbs Trap', 'Dogoggora State (Non-Continuous) Verbs', 'የሁኔታ ግሶች (Stative Verbs) ወጥመድ'),
              desc: _tr(
                '• Verbs of cognition, emotion, perception & possession describe unchanging states, NOT dynamic actions.\n• They CANNOT take "-ing" continuous form, even when referring to "now"!\n• Verbs: know, understand, believe, think, want, need, like, love, own, belong, seem, hear.\n• CORRECT: "I understand the grammar now." (NEVER "I am understanding now"!).',
                '• Gochimoonni yaada sammuu, miiraa fi qabeenyummaa haala dhaabbataa ibsu malee gocha socho\'aa miti.\n• Matumaa "-ing" hin fudhatan, yeroo ammaayyuu yoo ta\'e!\n• Jechoota: know, understand, believe, want, need, like, love, own, belong, seem.\n• SIRRII: "I understand the grammar now." (matumaa "I am understanding" hin jedhamu!).',
                '• የአእምሮ፣ የስሜትና የባለቤትነት ግሶች ቋሚ ሁኔታን እንጂ ተንቀሳቃሽ ድርጊትን አይገልጹም።\n• ድርጊቱ አሁን የሚከሰት ቢሆንም እንኳ "-ing" አይወስዱም!\n• ግሶች፡ know, understand, believe, want, need, like, love, own, belong, seem, hear።\n• ትክክል፡ "I understand the grammar now" ("I am understanding" በፍጹም አይባልም!)።',
              ),
              color: const Color(0xFFEF4444),
            ),
            const SizedBox(height: 10),
            _buildInfoCard(
              title: _tr('Past-Before-Past Chronological Ordering', 'Tartiba Gochoota Darban Lamaan (Past-Before-Past)', 'ቀዳሚ ያለፈ ጊዜ ቅደም ተከተል (Past-Before-Past)'),
              desc: _tr(
                '• In two past events, the EARLIER 1st action takes Past Perfect ("had + V3"), and the SUBSEQUENT 2nd action takes Simple Past (V2).\n• Example (Sep 2021 HU Exam Q34): "American soldiers had withdrawn [1st] from Kabul before Taliban militants retook it [2nd] a month ago."\n• Interrupted Action: Past Continuous interrupted by Simple Past ("The boys were playing games when it started raining").',
                '• Gochoota darban lama keessaa inni dura ta\'e Past Perfect ("had + V3"), inni booda ta\'e Simple Past (V2) fudhata.\n• Fakkeenya (Qormaata Sep 2021 Q34): "American soldiers had withdrawn from Kabul before Taliban militants retook it."\n• Gocha addaan cite: "The boys were playing games when it started raining".',
                '• ባለፈው ጊዜ ከተከናወኑ ሁለት ድርጊቶች ውስጥ፤ ቀድሞ የተፈጸመው 1ኛ ድርጊት Past Perfect ("had + V3")፤ ቀጥሎ የተፈጸመው 2ኛ ድርጊት Simple Past (V2) ይወስዳል።\n• ምሳሌ (ሴፕቴምበር 2021 Q34)፡ "American soldiers had withdrawn from Kabul before Taliban militants retook it a month ago."\n• መቋረጥ፡ "The boys were playing games when it started raining"።',
              ),
              color: const Color(0xFF38BDF8),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTenseGroupDetail() {
    String present = '';
    String past = '';
    String future = '';

    if (_selectedTenseGroup == 'SIMPLE') {
      present = 'Present Simple: V1 / V-s ("Hikma always goes to bed at 12 p.m.")';
      past = 'Past Simple: V2 ("Yesterday we submitted the exam.")';
      future = 'Simple Future: will + V1 ("I hope you will keep your promise!")';
    } else if (_selectedTenseGroup == 'CONTINUOUS') {
      present = 'Present Continuous: am/is/are + V-ing ("We are studying English right now.")';
      past = 'Past Continuous: was/were + V-ing ("The boys were playing games when it rained.")';
      future = 'Future Continuous: will be + V-ing ("Tomorrow at 10 AM, I will be writing my test.")';
    } else if (_selectedTenseGroup == 'PERFECT') {
      present = 'Present Perfect: have/has + V3 ("It has been five years since we met.")';
      past = 'Past Perfect: had + V3 ("Soldiers had withdrawn before militants retook it.")';
      future = 'Future Perfect: will have + V3 ("I will have completed this course by next year.")';
    } else {
      present = 'Present Perf Cont: have/has been + V-ing ("She has been studying for 3 hours.")';
      past = 'Past Perf Cont: had been + V-ing ("He had been reading for an hour when I came.")';
      future = 'Future Perf Cont: will have been + V-ing ("By next month, I will have been learning for 2 years.")';
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF59E0B).withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFF59E0B).withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(present, style: const TextStyle(color: Color(0xFF34D399), fontSize: 11, fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          Text(past, style: TextStyle(color: _c.adaptAccent(const Color(0xFF38BDF8)), fontSize: 11, fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          Text(future, style: const TextStyle(color: Color(0xFFFBBF24), fontSize: 11, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  // ===========================================================================
  // UNIT 4: DENOTATION VS. CONNOTATION & PHRASAL VERBS
  // ===========================================================================
  Widget _buildUnit4Card() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFEC4899).withValues(alpha: 0.4), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeaderBadge(
            badge: '🇬🇧 FLEN 1011 • UNIT 4 VOCABULARY & PHRASAL VERBS',
            title: _tr(
              'Denotation vs. Connotation & Phrasal Verbs Matrix',
              'Denotation vs. Connotation fi Phrasal Verbs',
              'Denotation vs. Connotation እና የPhrasal Verbs ማትሪክስ',
            ),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildTabPill(
                  label: _tr('Denotation vs. Connotation', 'Denotation vs. Connotation', 'Denotation vs. Connotation'),
                  isSelected: _u4Tab == 'DENOTATION',
                  onTap: () => setState(() => _u4Tab = 'DENOTATION'),
                ),
                const SizedBox(width: 8),
                _buildTabPill(
                  label: _tr('Phrasal Verbs Catalog', 'Tarree Phrasal Verbs', 'የPhrasal Verbs ዝርዝር'),
                  isSelected: _u4Tab == 'PHRASAL',
                  onTap: () => setState(() => _u4Tab = 'PHRASAL'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          if (_u4Tab == 'DENOTATION') ...[
            _buildInfoCard(
              title: _tr('Denotation vs. Connotation Core Concepts', 'Hiika Qajeelaa fi Dabalataa', 'ቀጥተኛ እና ስሜታዊ ትርጉሞች'),
              desc: _tr(
                '• Denotative Meaning (from Latin "denotare" = to mark out): Literal, explicit dictionary definition.\n• Connotative Meaning: Emotional, cultural, or symbolic aura (Positive +, Negative -, Neutral 0).\n• The Spectrum: "group" (Neutral), "club" (Positive - fellowship), "clique" (Negative - snobbish circle).\n• Activity 4.3.1: Positive: unique, mother, economical, elated | Negative: childish, skinny, snake | Neutral: group, adolescent.\n• Cultural Symbols: Lion (Brave/Hero), Cross (Christianity/Church), Crescent (Islam/Mosque), Ford Mustang (Speed, power, wild freedom).\n• Prefix "co-": Together / jointly (co-operate, co-exist, co-author).',
                '• Denotative: Hiika galmee jechootaa kan qajeelaa (Laatiin "denotare").\n• Connotative: Miira dabalataa (Poozatiivii +, Negaatiivii -, Neutral 0).\n• Spectrum: "group" (Neutral), "club" (+), "clique" (-) (garee of-tuultotaa).\n• Activity 4.3.1: (+) unique, mother, economical, elated | (-) childish, skinny, snake | (0) group, adolescent.\n• Mallattoolee: Leenca (Goota), Fannoo (Kiristaana), Baatii (Islaama), Ford Mustang (Saffisa, bilisummaa).\n• Maxxantuu "co-": Waliin / jointly (co-operate, co-exist).',
                '• Denotative (ከላቲን "denotare")፦ ቀጥተኛ የመዝገበ-ቃላት ትርጉም።\n• Connotative፦ ስሜታዊና ባህላዊ አንድምታ (አዎንታዊ +፣ አሉታዊ -፣ ገለልተኛ 0)።\n• ንጽጽር፡ "group" (ገለልተኛ)፣ "club" (አዎንታዊ)፣ "clique" (አሉታዊ - አግላይ ስብስብ)።\n• መልመጃ 4.3.1፡ (+) unique, mother, economical, elated | (-) childish, skinny, snake | (0) group, adolescent።\n• ባህላዊ ምልክቶች፡ አንበሳ (ጀግና)፣ መስቀል (ክርስትና)፣ ጨረቃ (እስልምና)፣ ፎርድ ሙስታንግ (ፍጥነትና ነጻነት)።\n• "co-" ቅጥያ፦ አብሮ/በጋራ (co-operate, co-exist)።',
              ),
              color: const Color(0xFFEC4899),
            ),
            const SizedBox(height: 10),
            _buildInfoCard(
              title: _tr('Favorable vs. Unfavorable Connotation Pairs', 'Jechoota Gaarii fi Badaa', 'ተመራጭና አሳናሽ ቃላት ጥንዶች'),
              desc: _tr(
                '• thrifty / frugal (+) vs. cheap / penny-pinching (-)\n• slender (+) vs. skinny / scrawny (-)\n• childlike (+) vs. childish (-)\n• statesman (+) vs. politician (-)\n• chef (+) vs. cook (-)',
                '• thrifty / frugal (+) vs cheap / stingy (-)\n• slender (+) vs skinny (-)\n• childlike (+) vs childish (-)\n• statesman (+) vs politician (-)\n• chef (+) vs cook (-)',
                '• thrifty / frugal (+) ከ cheap / penny-pinching (-)\n• slender (+) ከ skinny / scrawny (-)\n• childlike (+) ከ childish (-)\n• statesman (+) ከ politician (-)\n• chef (+) ከ cook (-)',
              ),
              color: const Color(0xFF818CF8),
            ),
          ] else ...[
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildSubChoiceChip('SEPARABLE', 'Separable Transitive', 'Pronoun in MIDDLE', _selectedPhrasalCategory == 'SEPARABLE', () => setState(() => _selectedPhrasalCategory = 'SEPARABLE')),
                  _buildSubChoiceChip('INSEPARABLE', 'Inseparable Transitive', 'Object AFTER prep', _selectedPhrasalCategory == 'INSEPARABLE', () => setState(() => _selectedPhrasalCategory = 'INSEPARABLE')),
                  _buildSubChoiceChip('THREE_WORD', '3-Word Phrasal', 'Always inseparable', _selectedPhrasalCategory == 'THREE_WORD', () => setState(() => _selectedPhrasalCategory = 'THREE_WORD')),
                  _buildSubChoiceChip('INTRANSITIVE', 'Intransitive (No Object)', 'Action stops with verb', _selectedPhrasalCategory == 'INTRANSITIVE', () => setState(() => _selectedPhrasalCategory = 'INTRANSITIVE')),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _buildPhrasalDetail(),
          ],
        ],
      ),
    );
  }

  Widget _buildPhrasalDetail() {
    String title = '';
    String rule = '';
    String catalog = '';
    Color color = const Color(0xFFEC4899);

    if (_selectedPhrasalCategory == 'SEPARABLE') {
      title = 'Separable Phrasal Verbs (The Pronoun Rule)';
      rule = 'MANDATORY RULE: If object is a pronoun (it, them, him, her), it MUST go BETWEEN the verb and particle ("look it up", "try them on" — NEVER "try on them"!).';
      catalog = '• call off = cancel ("call off the meeting")\n• put off = postpone\n• put out = extinguish a fire\n• turn down = reject an offer / lower volume\n• hand in = submit an assignment\n• fill out = complete a form\n• bring up = mention a topic / raise children\n• make up = invent a story or lie\n• make out = hear / decipher with difficulty\n• hold up = delay / rob with a weapon';
      color = const Color(0xFF38BDF8);
    } else if (_selectedPhrasalCategory == 'INSEPARABLE') {
      title = 'Inseparable Transitive Phrasal Verbs';
      rule = 'RULE: The object (even if a pronoun!) ALWAYS comes AFTER the preposition ("got over it", NEVER "got it over").';
      catalog = '• get over = recover from illness / sorrow ("got over the flu")\n• go over = review thoroughly ("went over the notes")\n• look after = take care of\n• look into = investigate / inspect\n• run into / run across = meet by chance\n• take after = resemble a parent / ancestor';
      color = const Color(0xFF34D399);
    } else if (_selectedPhrasalCategory == 'THREE_WORD') {
      title = 'Three-Word Phrasal Verbs (Verb + Particle + Preposition)';
      rule = 'RULE: Always transitive and 100% INSEPARABLE. Object comes after the final preposition.';
      catalog = '• come up with = invent / contribute an idea or money\n• cut down on = reduce / curtail expenses or consumption\n• drop out of = leave school / college before graduating\n• get along with = maintain friendly relations with\n• get away with = escape blame or punishment\n• put up with = tolerate / endure unpleasant behavior\n• look forward to = anticipate with joy (FOLLOWED BY GERUND V-ing!)\n• look up to = admire / respect vs. look down on = despise\n• run out of = exhaust supply completely';
      color = const Color(0xFFFBBF24);
    } else {
      title = 'Intransitive Phrasal Verbs (Take NO Direct Object)';
      rule = 'RULE: These verbs express actions that do not pass to an object. They stand alone.';
      catalog = '• break down = stop functioning (car/engine) or weep\n• pass out = faint / lose consciousness vs. come to = awaken\n• get by = survive financially with modest resources\n• show up = arrive / appear at a venue\n• show off = boast / display proudly';
      color = const Color(0xFFEF4444);
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 12)),
          const SizedBox(height: 4),
          Text(rule, style: TextStyle(color: _c.textPrimary, fontSize: 11, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Text(catalog, style: TextStyle(color: _c.textSecondary, fontSize: 10.5, height: 1.4)),
        ],
      ),
    );
  }

  // ===========================================================================
  // UNIT 5: VOICE, COLLOCATIONS, REPORTED SPEECH & 4 WRITING TYPES
  // ===========================================================================
  Widget _buildUnit5Card() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFF10B981).withValues(alpha: 0.4), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeaderBadge(
            badge: '🇬🇧 FLEN 1011 • UNIT 5 GRAMMAR & DISCOURSE',
            title: _tr(
              'Voice, Collocations, Reported Speech & 4 Writing Types',
              'Voice, Collocations, Reported Speech fi Akaakuu 4n Barreeffamaa',
              'አድራጊና ተገብሮ፣ ቃላት ጥምረት፣ የተዘዋዋሪ ንግግርና 4ቱ የጽሑፍ ዓይነቶች',
            ),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildTabPill(
                  label: _tr('Voice & Collocations', 'Voice & Collocations', 'Voice እና Collocations'),
                  isSelected: _u5Tab == 'VOICE_COLLOCATIONS',
                  onTap: () => setState(() => _u5Tab = 'VOICE_COLLOCATIONS'),
                ),
                const SizedBox(width: 8),
                _buildTabPill(
                  label: _tr('Reported Speech & 4 Writing Types', 'Reported Speech & Writing', 'Reported Speech እና 4ቱ የጽሑፍ ዓይነቶች'),
                  isSelected: _u5Tab == 'REPORTED_WRITING',
                  onTap: () => setState(() => _u5Tab = 'REPORTED_WRITING'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          if (_u5Tab == 'VOICE_COLLOCATIONS') ...[
            _buildInfoCard(
              title: _tr('Active-to-Passive Rules & The Intransitive Trap', 'Seera Active gara Passive & Intransitive', 'የActive-to-Passive ሕጎችና የማይሻገሩ ግሶች ወጥመድ'),
              desc: _tr(
                '• Present Simple Passive: is/are + V3 ("Injera is placed on the plate").\n• Present Continuous Passive: is/are + being + V3 ("The wall is being painted").\n• Present Perfect Passive: has/have + been + V3 ("A graph has been developed").\n• Imperatives Passive: Let + Object + be + V3 ("Shut the door" -> "Let the door be shut").\n• INTRANSITIVE VERBS (NO PASSIVE): Verbs like "die", "arrive", "happen" CANNOT be passive! "342,070 died" (NEVER "were died"!), "the bus arrived" (NEVER "was arrived"!).\n• Dangling Modifier: "To save time, the paper was written on a computer" -> Revised: "To save time, Kristin wrote the paper on a computer."',
                '• Present Simple: is/are + V3 ("Injera is placed").\n• Present Continuous: is/are + being + V3.\n• Present Perfect: has/have + been + V3.\n• Ajaja: "Let + Object + be + V3" ("Let the door be shut").\n• INTRANSITIVE VERBS: "die", "arrive" matumaa passive hin qaban! "342,070 died" (malee "were died" miti!).\n• Dangling Modifier: "To save time, Kristin wrote the paper on a computer."',
                '• Present Simple Passive: is/are + V3 ("Injera is placed")።\n• Present Continuous Passive: is/are + being + V3።\n• Present Perfect Passive: has/have + been + V3።\n• የትዕዛዝ አረፍተ-ነገሮች፡ "Let + Object + be + V3" ("Let the door be shut")።\n• የማይሻገሩ ግሶች (ተገብሮ የሌላቸው)፡ እንደ "die"፣ "arrive" ያሉ ግሶች በፍጹም passive አይሆኑም! "342,070 died" ("were died" በፍጹም ስህተት ነው!)።\n• የተንጠለጠለ ገላጭ (Dangling modifier) ማስተካከል፡ "To save time, Kristin wrote the paper on a computer"።',
              ),
              color: const Color(0xFF10B981),
            ),
            const SizedBox(height: 10),
            _buildInfoCard(
              title: _tr('The 12 Core Verb Collocations: make vs. do', 'Collocations: make vs. do', '12ቱ ቁልፍ Collocations፡ make vs. do'),
              desc: _tr(
                '• DO (tasks, duties, obligations): do business, do homework, do a favor, do research, do your best.\n• MAKE (producing/creating an outcome): make a mistake (NEVER do a mistake!), make a decision, make an effort, make progress, make a noise.\n• Other Core Collocations: pay attention, save time, keep a secret / promise, break the law / record, catch a cold / disease, take notes / break, go bankrupt / abroad, get married / angry.\n• "Population" Collocations: population density, population pyramid, population growth, population explosion, urban/rural population.',
                '• DO (hojii fi dirqamaaf): do business, do homework, do a favor.\n• MAKE (bu\'aa haaraa uumuuf): make a mistake (matumaa do a mistake miti!), make a decision, make an effort, make progress.\n• Kanneen biroo: pay attention, save time, keep a secret, break the law, catch a cold, take notes, go bankrupt, get married.\n• "Population": population density, population pyramid, population growth, population explosion.',
                '• DO (ለስራና ግዴታ)፡ do business, do homework, do a favor።\n• MAKE (አዲስ ውጤት ለመፍጠር)፡ make a mistake ("do a mistake" በፍጹም ስህተት ነው!)፣ make a decision, make an effort, make progress።\n• ሌሎችም፡ pay attention, save time, keep a secret, break the law, catch a cold, take notes, go bankrupt, get married።\n• ከ"Population" ጋር፡ population density, population pyramid, population growth, population explosion።',
              ),
              color: const Color(0xFF38BDF8),
            ),
          ] else ...[
            _buildInfoCard(
              title: _tr('Reported Speech Backshifting & Deixis Table', 'Reported Speech Backshifting & Yeroo', 'የReported Speech የጊዜና የቃላት ለውጥ ሰንጠረዥ'),
              desc: _tr(
                '• Present Simple -> Past Simple | Present Continuous -> Past Continuous\n• Simple Past & Present Perfect -> Past Perfect ("had + V3")\n• Past Perfect remains Past Perfect (NO change!)\n• will -> would | can -> could | must -> had to\n• Time Deixis: today -> that day | tomorrow -> the next day | yesterday -> the day before | this -> that | here -> there | now -> then.',
                '• Present Simple -> Past Simple | Present Continuous -> Past Continuous\n• Simple Past fi Present Perfect -> Past Perfect ("had + V3")\n• Past Perfect hin jijjiiramu!\n• will -> would | can -> could | must -> had to\n• Yeroo: today -> that day | tomorrow -> the next day | yesterday -> the day before | this -> that | here -> there.',
                '• Present Simple -> Past Simple | Present Continuous -> Past Continuous\n• Simple Past እና Present Perfect -> Past Perfect ("had + V3")\n• Past Perfect አይቀየርም!\n• will -> would | can -> could | must -> had to\n• የጊዜ ቃላት፡ today -> that day | tomorrow -> the next day | yesterday -> the day before | this -> that | here -> there።',
              ),
              color: const Color(0xFFA855F7),
            ),
            const SizedBox(height: 10),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildSubChoiceChip('EXPOSITORY', '1. Expository', 'Objective facts & how-to', _selectedWritingType == 'EXPOSITORY', () => setState(() => _selectedWritingType = 'EXPOSITORY')),
                  _buildSubChoiceChip('DESCRIPTIVE', '2. Descriptive', '5 sensory word-picture', _selectedWritingType == 'DESCRIPTIVE', () => setState(() => _selectedWritingType = 'DESCRIPTIVE')),
                  _buildSubChoiceChip('PERSUASIVE', '3. Persuasive', 'Convincing with reasons', _selectedWritingType == 'PERSUASIVE', () => setState(() => _selectedWritingType = 'PERSUASIVE')),
                  _buildSubChoiceChip('NARRATIVE', '4. Narrative', 'Chronological story & plot', _selectedWritingType == 'NARRATIVE', () => setState(() => _selectedWritingType = 'NARRATIVE')),
                ],
              ),
            ),
            const SizedBox(height: 10),
            _buildWritingTypeDetail(),
          ],
        ],
      ),
    );
  }

  Widget _buildWritingTypeDetail() {
    String title = '';
    String purpose = '';
    String examples = '';
    Color color = const Color(0xFF10B981);

    if (_selectedWritingType == 'EXPOSITORY') {
      title = '1. Expository Writing (To Explain & Instruct)';
      purpose = 'Exposes, informs, and explains facts, statistics, and step-by-step processes objectively without personal opinions or emotional bias.';
      examples = 'Examples: Textbooks, cooking recipes, user manuals, scientific research articles, encyclopedia entries.';
      color = const Color(0xFF38BDF8);
    } else if (_selectedWritingType == 'DESCRIPTIVE') {
      title = '2. Descriptive Writing (To Paint a Sensory Word Picture)';
      purpose = 'Appeals vividly to the five physical senses (sight, sound, smell, taste, touch) using sensory imagery, similes, and metaphors.';
      examples = 'Examples: Poetry, nature writing, travel memoirs, character sensory sketches in fiction.';
      color = const Color(0xFFEC4899);
    } else if (_selectedWritingType == 'PERSUASIVE') {
      title = '3. Persuasive / Argumentative Writing (To Convince)';
      purpose = 'Aims to persuade or motivate the reader to adopt the author\'s point of view or take action using logical reasons, evidence, and appeals.';
      examples = 'Examples: Advertisements, newspaper editorials, debate speeches, letters of complaint / recommendation, critical reviews.';
      color = const Color(0xFFF59E0B);
    } else {
      title = '4. Narrative Writing (To Tell a Story)';
      purpose = 'Recounts an event or sequence of events in chronological order with characters, setting, conflict, dialogue, and plot resolution.';
      examples = 'Examples: Novels, short stories, autobiographies, historical biographies, personal anecdotes.';
      color = const Color(0xFFA855F7);
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 12)),
          const SizedBox(height: 4),
          Text(purpose, style: TextStyle(color: _c.textPrimary, fontSize: 11)),
          const SizedBox(height: 6),
          Text(examples, style: TextStyle(color: _c.textSecondary, fontSize: 10.5, fontStyle: FontStyle.italic)),
        ],
      ),
    );
  }

  // ===========================================================================
  // SHARED REUSABLE UI HELPERS
  // ===========================================================================
  Widget _buildHeaderBadge({required String badge, required String title}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: const Color(0xFF38BDF8).withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: _c.adaptAccent(const Color(0xFF38BDF8)).withValues(alpha: 0.5)),
          ),
          child: Text(
            badge,
            style: TextStyle(color: _c.adaptAccent(const Color(0xFF38BDF8)), fontSize: 10.5, fontWeight: FontWeight.w800, letterSpacing: 0.5),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          title,
          style: TextStyle(color: _c.textPrimary, fontSize: 15, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Widget _buildTabPill({required String label, required bool isSelected, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF38BDF8) : const Color(0xFF1E293B),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isSelected ? _c.adaptAccent(const Color(0xFF38BDF8)) : _c.borderSubtle),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.black : Colors.white70,
            fontSize: 11,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _buildSubChoiceChip(String key, String label, String subtitle, bool isSelected, VoidCallback onSelect) {
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: ChoiceChip(
        label: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: TextStyle(color: isSelected ? Colors.black : _c.textPrimary, fontSize: 11, fontWeight: FontWeight.bold)),
            Text(subtitle, style: TextStyle(color: isSelected ? Colors.black87 : _c.adaptAccent(const Color(0xFF38BDF8)), fontSize: 9.5)),
          ],
        ),
        selected: isSelected,
        selectedColor: _c.adaptAccent(const Color(0xFF38BDF8)),
        backgroundColor: _c.diagramInnerBg,
        onSelected: (_) => onSelect(),
      ),
    );
  }

  Widget _buildInfoCard({required String title, required String desc, Color color = const Color(0xFF38BDF8)}) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 11.5)),
          const SizedBox(height: 5),
          Text(desc, style: TextStyle(color: _c.textSecondary, fontSize: 10.5, height: 1.35)),
        ],
      ),
    );
  }
}

/// Interactive Moral and Citizenship Education Reference Cards for Haramaya University MCED 1011 / MCIE 1012.
/// Full 4-Chapter coverage matching HU MoSHE Curriculum (Chapters 1 to 4).
class CivicsInteractiveReferenceCard extends StatefulWidget {
  final int chapterNumber;
  final int lessonIndex;
  final EagleLang lang;

  const CivicsInteractiveReferenceCard({
    super.key,
    required this.chapterNumber,
    required this.lessonIndex,
    required this.lang,
  });

  @override
  State<CivicsInteractiveReferenceCard> createState() => _CivicsInteractiveReferenceCardState();
}

class _CivicsInteractiveReferenceCardState extends State<CivicsInteractiveReferenceCard> {
  // Chapter 1 State
  String _ch1Tab = 'MIN_VS_MAX'; // 'MIN_VS_MAX' or 'POLITICAL_CULTURES'
  String _ch1Concept = 'MINIMAL'; // 'MINIMAL' or 'MAXIMAL'
  String _ch1Culture = 'PARTICIPANT'; // 'PAROCHIAL', 'SUBJECT', 'PARTICIPANT'

  // Chapter 2 State
  String _ch2Tab = 'THEORIES'; // 'THEORIES' or 'ROSS_DUTIES'
  String _ch2Theory = 'DEONTOLOGY'; // 'TELEOLOGY', 'DEONTOLOGY', 'VIRTUE', 'META_ETHICS'
  String _ch2Duty = 'FIDELITY'; // 'FIDELITY', 'REPARATION', 'GRATITUDE', 'JUSTICE', 'BENEFICENCE', 'SELF_IMPROVEMENT', 'NON_MALEFICENCE'

  // Chapter 3 State
  String _ch3Tab = 'MONTEVIDEO'; // 'MONTEVIDEO', 'STATE_THEORIES', 'HOHFELD', 'NATIONALITY'
  String _ch3StateTheory = 'PLURALIST'; // 'PLURALIST', 'MARXIST', 'LEVIATHAN', 'PATRIARCHAL'
  String _ch3Hohfeld = 'CLAIM'; // 'LIBERTY', 'CLAIM', 'POWER', 'IMMUNITY'

  // Chapter 4 State
  String _ch4Tab = 'CONSTITUTIONS'; // 'CONSTITUTIONS', 'VASAK_HR', 'NON_DEROGABLE'
  String _ch4ConstYear = '1995'; // '1931', '1955', '1987', '1995'
  String _ch4HrGen = 'GEN1'; // 'GEN1', 'GEN2', 'GEN3'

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

  EagleColors get _c => EagleColors.of(context);

  @override
  Widget build(BuildContext context) {
    if (widget.lessonIndex != 0) return const SizedBox.shrink();
    if (widget.chapterNumber == 1) {
      return _buildChapter1Card();
    } else if (widget.chapterNumber == 2) {
      return _buildChapter2Card();
    } else if (widget.chapterNumber == 3) {
      return _buildChapter3Card();
    } else if (widget.chapterNumber == 4) {
      return _buildChapter4Card();
    }
    return const SizedBox.shrink();
  }

  // ===========================================================================
  // CHAPTER 1: MINIMAL VS MAXIMAL & POLITICAL CULTURES
  // ===========================================================================
  Widget _buildChapter1Card() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFF59E0B).withValues(alpha: 0.5), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.account_balance_rounded, color: _c.accentGoldText, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _tr(
                    '🏛️ Civics Ch 1: Minimal vs. Maximal & Almond-Verba Political Cultures',
                    '🏛️ Lammummaa Boq 1: Minimal vs. Maximal & Aadaa Siyaasaa Almond-Verba',
                    '🏛️ ሥነ-ዜጋ ምዕ 1፡ Minimal vs. Maximal እና የአልሞንድ-ቨርባ የፖለቲካ ባሕል',
                  ),
                  style: TextStyle(color: _c.accentGoldText, fontWeight: FontWeight.bold, fontSize: 13),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Tab Switcher
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildTabPill('MIN_VS_MAX', _tr('Minimal vs. Maximal', 'Minimal vs. Maximal', 'Minimal vs. Maximal'), _ch1Tab == 'MIN_VS_MAX', () {
                  setState(() => _ch1Tab = 'MIN_VS_MAX');
                }, activeColor: const Color(0xFFF59E0B)),
                const SizedBox(width: 8),
                _buildTabPill('POLITICAL_CULTURES', _tr('Almond & Verba 3 Cultures', 'Aadaa Siyaasaa 3n', '3ቱ የፖለቲካ ባሕሎች'), _ch1Tab == 'POLITICAL_CULTURES', () {
                  setState(() => _ch1Tab = 'POLITICAL_CULTURES');
                }, activeColor: _c.adaptAccent(const Color(0xFF38BDF8))),
              ],
            ),
          ),
          const SizedBox(height: 14),

          if (_ch1Tab == 'MIN_VS_MAX') ...[
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildSubChip('MINIMAL', 'Minimalist Civics', _ch1Concept == 'MINIMAL', () {
                    setState(() => _ch1Concept = 'MINIMAL');
                  }, activeColor: const Color(0xFFEF4444)),
                  const SizedBox(width: 8),
                  _buildSubChip('MAXIMAL', 'Maximalist Civics', _ch1Concept == 'MAXIMAL', () {
                    setState(() => _ch1Concept = 'MAXIMAL');
                  }, activeColor: const Color(0xFF10B981)),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _buildInfoCard(
              title: _ch1Concept == 'MINIMAL'
                  ? '🏛️ Minimalist Civic Education (HU Midterm Q15 Focus!)'
                  : '🌟 Maximalist Civic Education (Active Democracy!)',
              desc: _ch1Concept == 'MINIMAL'
                  ? '• Scope: Content-led, textbook-bound, and teacher-centered.\n• Assessment: Strictly examination-based testing restricted to classroom consumption.\n• Student Role: Passive recipient of information; low interactive civic engagement.\n• Exam Trap: Claiming maximalist civics is for classroom consumption is FALSE!'
                  : '• Scope: Holistic integration of Knowledge, Values, and Practical Skills.\n• Method: Participatory, interactive debate, community problem-solving, and civic reflection.\n• Goal: Lifelong active, responsible democratic citizenship extending far beyond school walls.\n• Aristotle Dictum: "Citizens must be educated to suit the constitution of the State."',
              color: _ch1Concept == 'MINIMAL' ? const Color(0xFFEF4444) : const Color(0xFF10B981),
            ),
          ] else ...[
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildSubChip('PAROCHIAL', '1. Parochial Culture', _ch1Culture == 'PAROCHIAL', () {
                    setState(() => _ch1Culture = 'PAROCHIAL');
                  }, activeColor: _c.textSecondary),
                  const SizedBox(width: 6),
                  _buildSubChip('SUBJECT', '2. Subject Culture', _ch1Culture == 'SUBJECT', () {
                    setState(() => _ch1Culture = 'SUBJECT');
                  }, activeColor: const Color(0xFFF59E0B)),
                  const SizedBox(width: 6),
                  _buildSubChip('PARTICIPANT', '3. Participant Culture', _ch1Culture == 'PARTICIPANT', () {
                    setState(() => _ch1Culture = 'PARTICIPANT');
                  }, activeColor: _c.adaptAccent(const Color(0xFF00F0FF))),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _buildInfoCard(
              title: _ch1Culture == 'PAROCHIAL'
                  ? '⛺ Parochial Political Culture (Almond & Verba)'
                  : (_ch1Culture == 'SUBJECT'
                      ? '📜 Subject Political Culture (Authoritarian Conformity)'
                      : '🗳️ Participant Political Culture (Democracy Sine Qua Non!)'),
              desc: _ch1Culture == 'PAROCHIAL'
                  ? '• Citizens have virtually no orientation toward central political institutions or policy.\n• The political role of individuals is completely insignificant or non-existent.\n• Predominates in traditional, tribal, or remote rural communities.'
                  : (_ch1Culture == 'SUBJECT'
                      ? '• Citizens are acutely aware of governmental authority and laws but see themselves purely as passive subjects.\n• High orientation toward governmental outputs (police, taxes), but zero input participation.\n• Common under authoritarian regimes and non-democratic dictatorships.'
                      : '• Citizens are active, informed participants in both political inputs (debating, petitioning, voting) and outputs.\n• High political efficacy; citizens believe their voice shapes governmental action.\n• HU Final Exam T/F Q4: Stating role is insignificant in participant culture is FALSE!'),
              color: _ch1Culture == 'PARTICIPANT' ? const Color(0xFF00F0FF) : const Color(0xFFF59E0B),
            ),
          ],
        ],
      ),
    );
  }

  // ===========================================================================
  // CHAPTER 2: NORMATIVE ETHICS MATRIX & ROSS'S 7 DUTIES
  // ===========================================================================
  Widget _buildChapter2Card() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFA855F7).withValues(alpha: 0.5), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.balance_rounded, color: Color(0xFFC084FC), size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _tr(
                    '🎓 Civics Ch 2: Normative Ethics Matrix & Ross 7 Prima Facie Duties',
                    '🎓 Lammummaa Boq 2: Ti\'ooriiwwan Falaasama Naamusaa & Dirqamoota Ross 7n',
                    '🎓 ሥነ-ዜጋ ምዕ 2፡ የሥነ-ምግባር ንድፈ-ሐሳቦችና 7ቱ የሮስ Prima Facie ግዴታዎች',
                  ),
                  style: const TextStyle(color: Color(0xFFC084FC), fontWeight: FontWeight.bold, fontSize: 13),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Tab Switcher
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildTabPill('THEORIES', _tr('Normative Theories Matrix', 'Ti\'ooriiwwan 4n', '4ቱ ንድፈ-ሐሳቦች'), _ch2Tab == 'THEORIES', () {
                  setState(() => _ch2Tab = 'THEORIES');
                }, activeColor: const Color(0xFFA855F7)),
                const SizedBox(width: 8),
                _buildTabPill('ROSS_DUTIES', _tr('W.D. Ross 7 Duties', 'Dirqamoota Ross 7n', '7ቱ የሮስ ግዴታዎች'), _ch2Tab == 'ROSS_DUTIES', () {
                  setState(() => _ch2Tab = 'ROSS_DUTIES');
                }, activeColor: const Color(0xFF34D399)),
              ],
            ),
          ),
          const SizedBox(height: 14),

          if (_ch2Tab == 'THEORIES') ...[
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildSubChip('TELEOLOGY', '1. Teleology / Consequences', _ch2Theory == 'TELEOLOGY', () {
                    setState(() => _ch2Theory = 'TELEOLOGY');
                  }, activeColor: _c.adaptAccent(const Color(0xFF38BDF8))),
                  const SizedBox(width: 6),
                  _buildSubChip('DEONTOLOGY', '2. Deontology / Duty (Kant)', _ch2Theory == 'DEONTOLOGY', () {
                    setState(() => _ch2Theory = 'DEONTOLOGY');
                  }, activeColor: const Color(0xFFA855F7)),
                  const SizedBox(width: 6),
                  _buildSubChip('VIRTUE', '3. Virtue Ethics (Aristotle)', _ch2Theory == 'VIRTUE', () {
                    setState(() => _ch2Theory = 'VIRTUE');
                  }, activeColor: const Color(0xFFF59E0B)),
                  const SizedBox(width: 6),
                  _buildSubChip('META_ETHICS', '4. Meta-Ethics (Ayer)', _ch2Theory == 'META_ETHICS', () {
                    setState(() => _ch2Theory = 'META_ETHICS');
                  }, activeColor: const Color(0xFFEC4899)),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _buildInfoCard(
              title: _ch2Theory == 'TELEOLOGY'
                  ? '🎯 Teleological / Consequentialist Ethics ("The End Justifies the Means")'
                  : (_ch2Theory == 'DEONTOLOGY'
                      ? '📜 Deontological Ethics ("The Means Justifies the End")'
                      : (_ch2Theory == 'VIRTUE'
                          ? '👑 Aristotle Virtue Ethics ("What Sort of Person Should I Be?")'
                          : '🧠 Meta-Ethics: Cognitivism vs. Emotivism (A.J. Ayer)')),
              desc: _ch2Theory == 'TELEOLOGY'
                  ? '• Core Principle: An action is morally right if and only if its consequences produce the greatest net good.\n• Bentham: Quantitative utilitarianism using 7-dimension Hedonic Calculus (rude is NOT an aspect!).\n• J.S. Mill: Qualitative utilitarianism ("Better Socrates dissatisfied than a fool satisfied!").\n• Dilemma: In the missile crisis, utilitarians advise hacking the system to save lives!'
                  : (_ch2Theory == 'DEONTOLOGY'
                      ? '• Core Principle: Actions are intrinsically right or wrong based on duty, regardless of outcomes!\n• Immanuel Kant: Categorical Imperative (Universality, Humanity as an End, and Autonomy).\n• Good Will: The ONLY thing that is good without qualification.\n• Dilemma: Deontologists follow the professional code against unauthorized hacking, even in war!'
                      : (_ch2Theory == 'VIRTUE'
                          ? '• Core Principle: Morality stems from character, virtues, and habits rather than rigid rules or consequences.\n• Doctrine of the Mean (Golden Mean): Virtue is the intermediate state between deficiency and excess (e.g., Courage is between Cowardice and Foolhardiness).\n• Cardinal Virtues: Prudence, Temperance, Fortitude, Justice. (Intemperance is a vice!).'
                          : '• Focus: Analyzes the meaning, nature, and origin of ethical concepts and language.\n• Cognitivism: Moral claims express truth-apt factual beliefs.\n• Emotivism (Boo/Hooray Theory, A.J. Ayer): Moral statements merely express subjective emotional approval or disapproval; they are non-cognitive and cannot be true or false!')),
              color: _ch2Theory == 'DEONTOLOGY' ? const Color(0xFFA855F7) : const Color(0xFF38BDF8),
            ),
          ] else ...[
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildSubChip('FIDELITY', 'Fidelity', _ch2Duty == 'FIDELITY', () {
                    setState(() => _ch2Duty = 'FIDELITY');
                  }, activeColor: const Color(0xFF34D399)),
                  const SizedBox(width: 6),
                  _buildSubChip('REPARATION', 'Reparation', _ch2Duty == 'REPARATION', () {
                    setState(() => _ch2Duty = 'REPARATION');
                  }, activeColor: _c.adaptAccent(const Color(0xFF38BDF8))),
                  const SizedBox(width: 6),
                  _buildSubChip('GRATITUDE', 'Gratitude', _ch2Duty == 'GRATITUDE', () {
                    setState(() => _ch2Duty = 'GRATITUDE');
                  }, activeColor: const Color(0xFFF59E0B)),
                  const SizedBox(width: 6),
                  _buildSubChip('JUSTICE', 'Justice', _ch2Duty == 'JUSTICE', () {
                    setState(() => _ch2Duty = 'JUSTICE');
                  }, activeColor: const Color(0xFFA855F7)),
                  const SizedBox(width: 6),
                  _buildSubChip('BENEFICENCE', 'Beneficence', _ch2Duty == 'BENEFICENCE', () {
                    setState(() => _ch2Duty = 'BENEFICENCE');
                  }, activeColor: const Color(0xFFEC4899)),
                  const SizedBox(width: 6),
                  _buildSubChip('NON_MALEFICENCE', 'Non-Maleficence', _ch2Duty == 'NON_MALEFICENCE', () {
                    setState(() => _ch2Duty = 'NON_MALEFICENCE');
                  }, activeColor: const Color(0xFFEF4444)),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _buildInfoCard(
              title: '⚖️ W.D. Ross: Prima Facie Duty of ${_ch2Duty.replaceAll('_', ' ')} (HU Exam Matching!)',
              desc: _ch2Duty == 'FIDELITY'
                  ? '• Duty of Fidelity: The obligation to keep promises, remain faithful, and tell the truth.'
                  : (_ch2Duty == 'REPARATION'
                      ? '• Duty of Reparation: The obligation to compensate and make amends to others for previous wrongful injuries.'
                      : (_ch2Duty == 'GRATITUDE'
                          ? '• Duty of Gratitude: The obligation to thank and repay benefactors who have performed helpful services.'
                          : (_ch2Duty == 'JUSTICE'
                              ? '• Duty of Justice: The obligation to distribute pleasure, happiness, and burdens fairly in accordance with merit.'
                              : (_ch2Duty == 'BENEFICENCE'
                                  ? '• Duty of Beneficence: The obligation to improve the condition of other human beings in terms of virtue, intelligence, and pleasure.'
                                  : '• Duty of Non-Maleficence: The absolute duty to avoid injuring others (Ross noted non-maleficence takes priority over beneficence!).')))),
              color: const Color(0xFF34D399),
            ),
          ],
        ],
      ),
    );
  }

  // ===========================================================================
  // CHAPTER 3: MONTEVIDEO, 4 STATE THEORIES & HOHFELD RIGHTS
  // ===========================================================================
  Widget _buildChapter3Card() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFF10B981).withValues(alpha: 0.5), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.public_rounded, color: Color(0xFF34D399), size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _tr(
                    '🌍 Civics Ch 3: Montevideo 1933, State Theories & Hohfeld Rights',
                    '🌍 Lammummaa Boq 3: Montevideo 1933, Ti\'ooriiwwan Mootummaa & Mirgoota Hohfeld',
                    '🌍 ሥነ-ዜጋ ምዕ 3፡ ሞንቴቪዲዮ 1933፣ የመንግሥት ንድፈ-ሐሳቦችና የሆህፌልድ መብቶች',
                  ),
                  style: const TextStyle(color: Color(0xFF34D399), fontWeight: FontWeight.bold, fontSize: 13),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Tab Switcher
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildTabPill('MONTEVIDEO', _tr('Montevideo 4 Elements', 'Montevideo 4n', 'ሞንቴቪዲዮ 4 መመዘኛዎች'), _ch3Tab == 'MONTEVIDEO', () {
                  setState(() => _ch3Tab = 'MONTEVIDEO');
                }, activeColor: const Color(0xFF10B981)),
                const SizedBox(width: 8),
                _buildTabPill('STATE_THEORIES', _tr('4 State Theories', 'Ti\'ooriiwwan 4n', '4ቱ ንድፈ-ሐሳቦች'), _ch3Tab == 'STATE_THEORIES', () {
                  setState(() => _ch3Tab = 'STATE_THEORIES');
                }, activeColor: _c.adaptAccent(const Color(0xFF38BDF8))),
                const SizedBox(width: 8),
                _buildTabPill('HOHFELD', _tr('Hohfeld 4 Rights', 'Mirgoota Hohfeld 4n', '4ቱ የሆህፌልድ መብቶች'), _ch3Tab == 'HOHFELD', () {
                  setState(() => _ch3Tab = 'HOHFELD');
                }, activeColor: const Color(0xFFF59E0B)),
                const SizedBox(width: 8),
                _buildTabPill('NATIONALITY', _tr('Ethiopian Nationality Law', 'Seera Lammummaa', 'የኢትዮጵያ ዜግነት ሕግ'), _ch3Tab == 'NATIONALITY', () {
                  setState(() => _ch3Tab = 'NATIONALITY');
                }, activeColor: const Color(0xFFA855F7)),
              ],
            ),
          ),
          const SizedBox(height: 14),

          if (_ch3Tab == 'MONTEVIDEO') ...[
            _buildInfoCard(
              title: '🏛️ Montevideo Convention (1933) Article 1: 4 Essential Elements of State',
              desc: '1. Defined Territory: Terrestrial soil, territorial waters, and subsoil/airspace enclosed by recognized boundaries.\n2. Permanent Population: A stable human populace linked together by citizenship and resident community.\n3. Effective Government: Administrative machinery capable of enacting and enforcing laws and keeping public order.\n4. Sovereignty: Ultimate internal supremacy and complete external independence from foreign dictate.\n• Modern Law: Adds 5. International Recognition (by UN and foreign sovereign states).',
              color: const Color(0xFF10B981),
            ),
          ] else if (_ch3Tab == 'STATE_THEORIES') ...[
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildSubChip('PLURALIST', 'Pluralist (Referee)', _ch3StateTheory == 'PLURALIST', () {
                    setState(() => _ch3StateTheory = 'PLURALIST');
                  }, activeColor: _c.adaptAccent(const Color(0xFF38BDF8))),
                  const SizedBox(width: 6),
                  _buildSubChip('MARXIST', 'Marxist (Class Tool)', _ch3StateTheory == 'MARXIST', () {
                    setState(() => _ch3StateTheory = 'MARXIST');
                  }, activeColor: const Color(0xFFEF4444)),
                  const SizedBox(width: 6),
                  _buildSubChip('LEVIATHAN', 'Leviathan (Monster)', _ch3StateTheory == 'LEVIATHAN', () {
                    setState(() => _ch3StateTheory = 'LEVIATHAN');
                  }, activeColor: const Color(0xFFF59E0B)),
                  const SizedBox(width: 6),
                  _buildSubChip('PATRIARCHAL', 'Patriarchal (Gender)', _ch3StateTheory == 'PATRIARCHAL', () {
                    setState(() => _ch3StateTheory = 'PATRIARCHAL');
                  }, activeColor: const Color(0xFFEC4899)),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _buildInfoCard(
              title: _ch3StateTheory == 'PLURALIST'
                  ? '⚖️ Pluralist Theory: State as Neutral Umpire / Referee'
                  : (_ch3StateTheory == 'MARXIST'
                      ? '☭ Marxist Theory: State as Instrument of Class Oppression'
                      : (_ch3StateTheory == 'LEVIATHAN'
                          ? '🐉 Leviathan Theory: State as Self-Serving Budget Maximizer'
                          : '♀️ Patriarchal Theory: State as Enforcer of Male Domination')),
              desc: _ch3StateTheory == 'PLURALIST'
                  ? '• Origin: Liberal political philosophy (Locke, Dahl).\n• The state does not pursue its own selfish interest; it acts as an impartial broker and neutral referee arbitrating among diverse competing interest groups in civil society.'
                  : (_ch3StateTheory == 'MARXIST'
                      ? '• Origin: Karl Marx and Friedrich Engels.\n• The state is rooted in the economic infrastructure; the executive committee of the modern state is merely a committee for managing the common affairs of the bourgeoisie.'
                      : (_ch3StateTheory == 'LEVIATHAN'
                          ? '• Origin: New Right and Public Choice theory (James Buchanan).\n• Bureaucrats and politicians seek to continually expand state power, taxation, and budgets at the expense of citizen freedoms and economic efficiency.'
                          : '• Origin: Feminist political jurisprudence.\n• The state exercises power to entrench patriarchal gender hierarchies and systematically undervalue women in both private and public spheres.')),
              color: const Color(0xFF38BDF8),
            ),
          ] else if (_ch3Tab == 'HOHFELD') ...[
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildSubChip('LIBERTY', '1. Liberty (Privilege)', _ch3Hohfeld == 'LIBERTY', () {
                    setState(() => _ch3Hohfeld = 'LIBERTY');
                  }, activeColor: _c.adaptAccent(const Color(0xFF38BDF8))),
                  const SizedBox(width: 6),
                  _buildSubChip('CLAIM', '2. Claim (Correlative Duty)', _ch3Hohfeld == 'CLAIM', () {
                    setState(() => _ch3Hohfeld = 'CLAIM');
                  }, activeColor: const Color(0xFF10B981)),
                  const SizedBox(width: 6),
                  _buildSubChip('POWER', '3. Power (Legal Alteration)', _ch3Hohfeld == 'POWER', () {
                    setState(() => _ch3Hohfeld = 'POWER');
                  }, activeColor: const Color(0xFFF59E0B)),
                  const SizedBox(width: 6),
                  _buildSubChip('IMMUNITY', '4. Immunity (Protection)', _ch3Hohfeld == 'IMMUNITY', () {
                    setState(() => _ch3Hohfeld = 'IMMUNITY');
                  }, activeColor: const Color(0xFFA855F7)),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _buildInfoCard(
              title: '📜 Wesley Hohfeld: Incidents of Rights ($_ch3Hohfeld)',
              desc: _ch3Hohfeld == 'LIBERTY'
                  ? '• Liberty Right (Privilege): Freedom to act without anyone else having a claim to stop you, but no one has a duty to assist you (e.g., freedom to stroll in a public forest).'
                  : (_ch3Hohfeld == 'CLAIM'
                      ? '• Claim Right: Correlative Duty! A right held against another person or state that imposes an obligatory duty on that duty-bearer to provide or refrain (e.g., right to healthcare).'
                      : (_ch3Hohfeld == 'POWER'
                          ? '• Power Right: The legal authority to modify, create, or extinguish legal entitlements (e.g., making a will, contracting, or passing parliamentary legislation).'
                          : '• Immunity Right: Protection from having one’s legal entitlements altered or abolished by another party (e.g., constitutional immunity against unreasonable search).')),
              color: const Color(0xFFF59E0B),
            ),
          ] else ...[
            _buildInfoCard(
              title: '🇪🇹 Ethiopian Nationality Law: Proclamation No. 378/2003 & FDRE Art. 33',
              desc: '• Jus Sanguinis ONLY: Ethiopian citizenship by birth is acquired SOLELY by blood descent (if at least one parent is Ethiopian).\n• Jus Soli EXCLUDED: Being born on Ethiopian soil does NOT grant citizenship.\n• Dual Citizenship BANNED: Acquiring another nationality automatically forfeits Ethiopian nationality (Art. 20).\n• Involuntary Deprivation FORBIDDEN: Article 33 guarantees no Ethiopian citizen can be deprived of citizenship against their will!',
              color: const Color(0xFFA855F7),
            ),
          ],
        ],
      ),
    );
  }

  // ===========================================================================
  // CHAPTER 4: CONSTITUTIONS TIMELINE & KAREL VASAK 3 GENERATIONS
  // ===========================================================================
  Widget _buildChapter4Card() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _c.adaptAccent(const Color(0xFF00F0FF)).withValues(alpha: 0.5), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.menu_book_rounded, color: _c.adaptAccent(const Color(0xFF00F0FF)), size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _tr(
                    '📜 Civics Ch 4: 4 Ethiopian Constitutions & Karel Vasak HR Generations',
                    '📜 Lammummaa Boq 4: Seenaa Heerota Itoophiyaa 4n & Dhaloota Mirgoota Karel Vasak',
                    '📜 ሥነ-ዜጋ ምዕ 4፡ 4ቱ የኢትዮጵያ ሕገ-መንግሥታት እና 3ቱ የካሬል ቫሳክ ሰብዓዊ መብት ትውልዶች',
                  ),
                  style: TextStyle(color: _c.adaptAccent(const Color(0xFF00F0FF)), fontWeight: FontWeight.bold, fontSize: 13),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Tab Switcher
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildTabPill('CONSTITUTIONS', _tr('4 Ethiopian Constitutions', 'Heerota Itoophiyaa 4n', '4ቱ የኢትዮጵያ ሕገ-መንግሥታት'), _ch4Tab == 'CONSTITUTIONS', () {
                  setState(() => _ch4Tab = 'CONSTITUTIONS');
                }, activeColor: _c.adaptAccent(const Color(0xFF00F0FF))),
                const SizedBox(width: 8),
                _buildTabPill('VASAK_HR', _tr('Vasak 3 Generations of HR', 'Dhaloota Mirgootaa 3n', '3ቱ የቫሳክ መብት ትውልዶች'), _ch4Tab == 'VASAK_HR', () {
                  setState(() => _ch4Tab = 'VASAK_HR');
                }, activeColor: const Color(0xFF34D399)),
                const SizedBox(width: 8),
                _buildTabPill('NON_DEROGABLE', _tr('Non-Derogable Rights', 'Mirgoota Hin Mulqamne', 'የማይጣሱ መብቶች'), _ch4Tab == 'NON_DEROGABLE', () {
                  setState(() => _ch4Tab = 'NON_DEROGABLE');
                }, activeColor: const Color(0xFFEF4444)),
              ],
            ),
          ),
          const SizedBox(height: 14),

          if (_ch4Tab == 'CONSTITUTIONS') ...[
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildSubChip('1931', '1931 Written', _ch4ConstYear == '1931', () {
                    setState(() => _ch4ConstYear = '1931');
                  }, activeColor: const Color(0xFFF59E0B)),
                  const SizedBox(width: 6),
                  _buildSubChip('1955', '1955 Revised', _ch4ConstYear == '1955', () {
                    setState(() => _ch4ConstYear = '1955');
                  }, activeColor: _c.adaptAccent(const Color(0xFF38BDF8))),
                  const SizedBox(width: 6),
                  _buildSubChip('1987', '1987 PDRE', _ch4ConstYear == '1987', () {
                    setState(() => _ch4ConstYear = '1987');
                  }, activeColor: const Color(0xFFEF4444)),
                  const SizedBox(width: 6),
                  _buildSubChip('1995', '1995 FDRE', _ch4ConstYear == '1995', () {
                    setState(() => _ch4ConstYear = '1995');
                  }, activeColor: const Color(0xFF10B981)),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _buildInfoCard(
              title: _ch4ConstYear == '1931'
                  ? '👑 1931 Imperial Constitution (Emperor Haile Selassie I)'
                  : (_ch4ConstYear == '1955'
                      ? '📜 1955 Revised Constitution (Prompted by Eritrea Federation)'
                      : (_ch4ConstYear == '1987'
                          ? '☭ 1987 PDRE Constitution (Derg: 1st Separation of State & Religion)'
                          : '🇪🇹 1995 FDRE Constitution (Article 8: Popular Sovereignty)')),
              desc: _ch4ConstYear == '1931'
                  ? '• Significance: The very first written constitution in Ethiopian history.\n• Purpose: Consolidated absolute imperial authority and modernized state taxation/administration.\n• Sovereignty: Vested solely in the Emperor by divine right.'
                  : (_ch4ConstYear == '1955'
                      ? '• Catalyst: UN Resolution 390A federating Eritrea with Ethiopia in 1952.\n• Features: Introduced an elected Chamber of Deputies and codified a formal Bill of Rights (though executive power remained imperial).'
                      : (_ch4ConstYear == '1987'
                          ? '• Significance: First constitution in Ethiopian history to officially separate state and religion!\n• Political Structure: Established a socialist secular republic governed by the Workers\' Party of Ethiopia (Shengo).'
                          : '• Article 8 (Popular Sovereignty): Ultimate sovereign authority resides in the Nations, Nationalities and Peoples of Ethiopia.\n• Structure: Ethnic-based multinational federalism with two houses (House of Peoples\' Representatives and House of Federation).\n• High HR Density: Dedicates one-third of all articles (13–44) to Human and Democratic Rights!')),
              color: const Color(0xFF00F0FF),
            ),
          ] else if (_ch4Tab == 'VASAK_HR') ...[
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildSubChip('GEN1', '1st Gen (Liberty)', _ch4HrGen == 'GEN1', () {
                    setState(() => _ch4HrGen = 'GEN1');
                  }, activeColor: _c.adaptAccent(const Color(0xFF38BDF8))),
                  const SizedBox(width: 6),
                  _buildSubChip('GEN2', '2nd Gen (Equality)', _ch4HrGen == 'GEN2', () {
                    setState(() => _ch4HrGen = 'GEN2');
                  }, activeColor: const Color(0xFF10B981)),
                  const SizedBox(width: 6),
                  _buildSubChip('GEN3', '3rd Gen (Fraternity)', _ch4HrGen == 'GEN3', () {
                    setState(() => _ch4HrGen = 'GEN3');
                  }, activeColor: const Color(0xFFA855F7)),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _buildInfoCard(
              title: _ch4HrGen == 'GEN1'
                  ? '🕊️ First-Generation Human Rights (Civil & Political / Liberty)'
                  : (_ch4HrGen == 'GEN2'
                      ? '⚖️ Second-Generation Human Rights (Socio-Economic / Equality)'
                      : '🤝 Third-Generation Human Rights (Solidarity / Fraternity)'),
              desc: _ch4HrGen == 'GEN1'
                  ? '• Nature: "Negative Rights" requiring the state to refrain from interference.\n• Examples: Right to life, liberty, fair trial, freedom of speech, assembly, and movement.\n• Historical Roots: 17th–18th century Enlightenment thinkers (John Locke).'
                  : (_ch4HrGen == 'GEN2'
                      ? '• Nature: "Positive Rights" obligating the state to proactively invest and provide.\n• Examples: Right to work, fair wages, protection against unemployment, health, education, and social security.\n• HU Exam T/F Q2: Right to work is a 2nd Gen right (TRUE!).'
                      : '• Nature: Collective / Group solidarity rights.\n• Examples: Right to peace, clean healthy environment, self-determination, and sustainable development.\n• Beneficiaries: Entire communities, peoples, and future generations.'),
              color: const Color(0xFF34D399),
            ),
          ] else ...[
            _buildInfoCard(
              title: '🛡️ Strictly Non-Derogable Human Rights (FDRE Art. 93(4) & AMU Q14)',
              desc: 'During an officially proclaimed state of emergency, certain rights CAN NEVER be suspended:\n1. Right to Life (freedom from arbitrary execution).\n2. Freedom from Torture, cruel, inhuman, or degrading punishment.\n3. Freedom from Slavery and Servitude.\n4. Freedom of Thought, Conscience, and Religion.\n5. Non-Retroactivity of Criminal Law (nulla poena sine lege).\n• Exam Trap: Claiming all rights can be suspended during emergencies is FALSE!',
              color: const Color(0xFFEF4444),
            ),
          ],
        ],
      ),
    );
  }

  // --- Helpers ---
  Widget _buildTabPill(String key, String label, bool isSelected, VoidCallback onTap, {required Color activeColor}) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? activeColor.withValues(alpha: 0.25) : const Color(0xFF1E293B),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: isSelected ? activeColor : _c.borderSubtle),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? activeColor : Colors.white70,
            fontSize: 11,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _buildSubChip(String key, String label, bool isSelected, VoidCallback onTap, {required Color activeColor}) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: isSelected ? activeColor : const Color(0xFF1E293B),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: isSelected ? activeColor : _c.borderSubtle),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.black : Colors.white70,
            fontSize: 10.5,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _buildInfoCard({required String title, required String desc, Color color = const Color(0xFF00F0FF)}) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 11.5)),
          const SizedBox(height: 6),
          Text(desc, style: TextStyle(color: _c.textSecondary, fontSize: 10.5, height: 1.4)),
        ],
      ),
    );
  }
}

/// Interactive History of Ethiopia and the Horn Reference Cards for
/// Haramaya University HIST 1012 (Units 1 to 7 across 3 Core Modules).
class HistoryInteractiveReferenceCard extends StatefulWidget {
  final int chapterNumber;
  final int lessonIndex;
  final EagleLang lang;

  const HistoryInteractiveReferenceCard({
    super.key,
    required this.chapterNumber,
    required this.lessonIndex,
    required this.lang,
  });

  @override
  State<HistoryInteractiveReferenceCard> createState() =>
      _HistoryInteractiveReferenceCardState();
}

class _HistoryInteractiveReferenceCardState
    extends State<HistoryInteractiveReferenceCard> {
  // Unit 1 State (Hominids & Language Families)
  String _u1Tab = 'FOSSILS'; // 'FOSSILS' or 'LANGUAGES'
  String _u1Fossil = 'KADABBA'; // 'KADABBA', 'RAMIDUS', 'AFARENSIS', 'GARHI', 'ERECTUS', 'SAPIENS'
  String _u1LangFamily = 'CUSHITIC'; // 'CUSHITIC', 'SEMITIC', 'OMOTIC', 'NILO_SAHARAN'

  // Unit 2 State (Ancient Polities & External Contacts)
  String _u2Tab = 'POLITIES'; // 'POLITIES' or 'CONTACTS'
  String _u2Polity = 'AKSUM'; // 'PUNT', 'DAAMAT', 'AKSUM', 'ZAGWE'
  String _u2Contact = 'ADULIS'; // 'ADULIS', 'ALEXANDRIA', 'ZEILA', 'PRESTER_JOHN'

  // Unit 3 State (Conflicts, Treaties & State Formation)
  String _u3Tab = 'CONFLICTS'; // 'CONFLICTS' or 'TREATIES'
  String _u3Conflict = 'GRAGN'; // 'GRAGN', 'OROMO', 'SUSENYOS', 'ZEMENE_MESAFINT'
  String _u3Treaty = 'WUCHALE'; // 'MAQDALA', 'HEWETT', 'WUCHALE', 'ADWA'

  // Unit 4 State (Late 13th to Early 16th C.)
  String _u4Tab = 'DYNASTY'; // 'DYNASTY' or 'TRADE_SULTANATES'
  String _u4Dynasty = 'SOLOMONIC'; // 'SOLOMONIC', 'AMBA_GISHEN', 'EWOSTATIANS', 'ZARA_YAQOB'
  String _u4Trade = 'CAUSES'; // 'CAUSES', 'IFAT_ADAL', 'ENTREPOTS', 'QUEEN_ELLENI'

  // Unit 5 State (Early 16th to End of 18th C.)
  String _u5Tab = 'CONFLICTS'; // 'CONFLICTS' or 'INSTITUTIONS'
  String _u5Conflict = 'SHIMBRA_KURE'; // 'SHIMBRA_KURE', 'GRAGN_LEGACY', 'JESUIT_MISSION', 'ZEMENE_MESAFINT'
  String _u5Institution = 'GADAA_LUBA'; // 'GADAA_LUBA', 'INTEGRATION', 'FASILEDES_GONDAR', 'SOUTHERN_POLITIES'

  // Unit 6 State (1800 to 1941)
  String _u6Tab = 'UNIFICATION'; // 'UNIFICATION' or 'BATTLES_RESISTANCE'
  String _u6Unification = 'GIBE_TRADE'; // 'GIBE_TRADE', 'KASA_HAILU', 'TEWODROS_GAFAT', 'MENELIK_EXPANSION'
  String _u6Resistance = 'YOHANNES_HEWETT'; // 'YOHANNES_HEWETT', 'WUCHALE_ADWA', 'LIJ_IYASU', 'FASCIST_OCCUPATION'

  // Unit 7 State (1941 to 1994)
  String _u7Tab = 'POST_WAR'; // 'POST_WAR' or 'REVOLUTION_DERG'
  String _u7PostWar = 'ANGLO_US'; // 'ANGLO_US', 'ERITREA_FEDERATION', 'COUP_1960', 'PEASANT_REBELLIONS'
  String _u7Revolution = 'STUDENT_MTA'; // 'STUDENT_MTA', 'DERG_LAND_REFORM', 'RED_TERROR_SOMALI', 'PDRE_TRANSITION'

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

  EagleColors get _c => EagleColors.of(context);

  @override
  Widget build(BuildContext context) {
    if (widget.lessonIndex != 0) return const SizedBox.shrink();
    if (widget.chapterNumber == 1) {
      return _buildUnit1Card();
    } else if (widget.chapterNumber == 2) {
      return _buildUnit2Card();
    } else if (widget.chapterNumber == 3) {
      return _buildUnit3Card();
    } else if (widget.chapterNumber == 4) {
      return _buildUnit4Card();
    } else if (widget.chapterNumber == 5) {
      return _buildUnit5Card();
    } else if (widget.chapterNumber == 6) {
      return _buildUnit6Card();
    } else if (widget.chapterNumber == 7) {
      return _buildUnit7Card();
    } else {
      return _buildUnit1Card();
    }
  }

  // ===========================================================================
  // UNIT 1: HOMINID FOSSILS & LANGUAGE FAMILIES
  // ===========================================================================
  Widget _buildUnit1Card() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFF59E0B), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.history_edu, color: _c.accentGoldText, size: 22),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _tr(
                    '📜 HIST 1012 Unit 1: Evolution, Fossil Sites & Language Families',
                    '📜 HIST 1012 Kutaa 1: Evoluushinii, Bakka Fosiilii & Maatii Afaanii',
                    '📜 HIST 1012 ክፍል 1፡ ዝግመተ-ለውጥ፣ የፎሲል ቦታዎችና የቋንቋ ቤተሰቦች',
                  ),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Sub-Tab Switcher
          Row(
            children: [
              Expanded(
                child: _chip(
                  label: _tr('💀 Hominid Fossils', '💀 Fosiilii Namaa', '💀 የሰው ፎሲሎች'),
                  isSelected: _u1Tab == 'FOSSILS',
                  onTap: () => setState(() => _u1Tab = 'FOSSILS'),
                  activeColor: const Color(0xFFF59E0B),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _chip(
                  label: _tr('🗣️ Language Families', '🗣️ Maatii Afaanii', '🗣️ የቋንቋ ቤተሰቦች'),
                  isSelected: _u1Tab == 'LANGUAGES',
                  onTap: () => setState(() => _u1Tab = 'LANGUAGES'),
                  activeColor: const Color(0xFF10B981),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          if (_u1Tab == 'FOSSILS') ...[
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _chip(
                    label: 'A. r. kadabba (5.8–5.2 Ma)',
                    isSelected: _u1Fossil == 'KADABBA',
                    onTap: () => setState(() => _u1Fossil = 'KADABBA'),
                  ),
                  const SizedBox(width: 6),
                  _chip(
                    label: 'A. r. ramidus (4.4 Ma)',
                    isSelected: _u1Fossil == 'RAMIDUS',
                    onTap: () => setState(() => _u1Fossil = 'RAMIDUS'),
                  ),
                  const SizedBox(width: 6),
                  _chip(
                    label: 'Lucy / Dinkinesh (3.18 Ma)',
                    isSelected: _u1Fossil == 'AFARENSIS',
                    onTap: () => setState(() => _u1Fossil = 'AFARENSIS'),
                  ),
                  const SizedBox(width: 6),
                  _chip(
                    label: 'A. garhi (2.5 Ma)',
                    isSelected: _u1Fossil == 'GARHI',
                    onTap: () => setState(() => _u1Fossil = 'GARHI'),
                  ),
                  const SizedBox(width: 6),
                  _chip(
                    label: 'Homo erectus (1.6 Ma)',
                    isSelected: _u1Fossil == 'ERECTUS',
                    onTap: () => setState(() => _u1Fossil = 'ERECTUS'),
                  ),
                  const SizedBox(width: 6),
                  _chip(
                    label: 'H. sapiens (195k–160k BP)',
                    isSelected: _u1Fossil == 'SAPIENS',
                    onTap: () => setState(() => _u1Fossil = 'SAPIENS'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _buildFossilDetailCard(),
          ] else ...[
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _chip(
                    label: 'Cushitic (Largest Family)',
                    isSelected: _u1LangFamily == 'CUSHITIC',
                    onTap: () => setState(() => _u1LangFamily = 'CUSHITIC'),
                  ),
                  const SizedBox(width: 6),
                  _chip(
                    label: 'Ethio-Semitic (South/North)',
                    isSelected: _u1LangFamily == 'SEMITIC',
                    onTap: () => setState(() => _u1LangFamily = 'SEMITIC'),
                  ),
                  const SizedBox(width: 6),
                  _chip(
                    label: 'Omotic (Omo River Basin)',
                    isSelected: _u1LangFamily == 'OMOTIC',
                    onTap: () => setState(() => _u1LangFamily = 'OMOTIC'),
                  ),
                  const SizedBox(width: 6),
                  _chip(
                    label: 'Nilo-Saharan (West Border)',
                    isSelected: _u1LangFamily == 'NILO_SAHARAN',
                    onTap: () => setState(() => _u1LangFamily = 'NILO_SAHARAN'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _buildLanguageDetailCard(),
          ],
        ],
      ),
    );
  }

  Widget _buildFossilDetailCard() {
    String name = '';
    String site = '';
    String age = '';
    String significance = '';
    String examTrap = '';

    switch (_u1Fossil) {
      case 'KADABBA':
        name = 'Ardipithecus ramidus kadabba';
        site = 'Middle Awash Valley (by Yohannes Haile-Selassie)';
        age = '5.8 – 5.2 Million Years B.P.';
        significance = _tr(
          'Earliest verified bipedal hominid ancestor discovered in Ethiopia; predates Lucy by ~2.5 million years.',
          'Fosiilii nama durii miila lamaan deemu isa durii Awaash Giddu-galeessaatti argame; waggaa miliyoona 2.5n Luusii dursiiti.',
          'በመካከለኛው አዋሽ በዶ/ር ዮሐንስ ኃይለ-ሥላሴ የተገኘ፤ በሁለት እግሩ የሚራመድ ቀደምት ቅድመ-አያት ነው። ከሉሲ በ2.5 ሚሊዮን ዓመታት ይቀድማል።',
        );
        examTrap = _tr(
          '⚠️ HU Midterm Q1 Source 1495: Ardipithecus ramidus kadabba was discovered at MIDDLE AWASH, NOT Hadar or Omo!',
          '⚠️ Qormaata HU Q1: Kadabba kan argame MIDDLE AWASH keessatti, Hadar ykn Omo miti!',
          '⚠️ የሐረማያ ሚድ Q1፡ ካዳባ የተገኘው መካከለኛው አዋሽ (Middle Awash) እንጂ ሐዳር ወይም ኦሞ አይደለም!',
        );
        break;
      case 'RAMIDUS':
        name = 'Ardipithecus ramidus ramidus';
        site = 'Aramis (Middle Awash, by Tim White)';
        age = '4.4 Million Years B.P.';
        significance = _tr(
          'Nicknamed "Ardi"; 45% complete female skeleton demonstrating facultative bipedalism and tree-climbing adaptations.',
          'Maqaa "Ardi" jedhamuun beekama; qorannoo Tim White-tiin Aramisitti argame.',
          '"አርዲ" በመባል የምትታወቀው፤ በአራሚስ (መካከለኛው አዋሽ) የተገኘች 4.4 ሚሊዮን ዓመት ዕድሜ ያላት ፎሲል ናት።',
        );
        examTrap = _tr(
          '⚠️ Root Trap: Discovered at Aramis (1994), not Hadar. Proves bipedalism originated in woodland, not open savannah!',
          '⚠️ Qabxii Qormaataa: Aramis irratti argame; dhalooti namaa bosona keessatti miila lamaan adeemuu jalqabe.',
          '⚠️ የፈተና ወጥመድ፡ የተገኘችው አራሚስ ውስጥ እንጂ ሐዳር አይደለም፤ በዛፍ ላይም የመውጣት አቅም ነበራት።',
        );
        break;
      case 'AFARENSIS':
        name = 'Australopithecus afarensis (Lucy / Dinkinesh)';
        site = 'Hadar, Afar (by Donald Johanson & Maurice Taieb, 1974)';
        age = '3.18 Million Years B.P.';
        significance = _tr(
          '40% complete adult female skeleton; unequivocal evidence of habitual upright bipedal walking; cranial capacity ~400 cc.',
          'Dinkinesh / Luusii: Fosiilii beekamaa %40 guutuu ta\'ee Hadaritti argame; miila lamaan deemuu mirkaneesse.',
          'ድንቅነሽ / ሉሲ፡ በሐዳር የተገኘች 40% የተሟላ አፅም፤ ቀጥ ብላ በሁለት እግሯ እንደምትራመድ ያረጋገጠች የዓለም ቅርስ ናት።',
        );
        examTrap = _tr(
          '⚠️ HU Midterm Trap: Australopithecus afarensis was found at HADAR (1974), NOT Bouri or Melka Kunture!',
          '⚠️ Qormaata HU: Dinkinesh kan argamte HADAR keessatti, Bouri ykn Melka Kunture miti!',
          '⚠️ የፈተና ጥያቄ፡ ድንቅነሽ የተገኘችው በሐዳር (Hadar) እንጂ ቡሪ ወይም መልካ ቁንጡሬ አይደለም!',
        );
        break;
      case 'GARHI':
        name = 'Australopithecus garhi';
        site = 'Bouri, Middle Awash (by Berhane Asfaw & Tim White, 1999)';
        age = '2.5 Million Years B.P.';
        significance = _tr(
          '"Garhi" means "surprise" in Afar language. Associated with antelope bones displaying cut marks made by stone tools!',
          '"Garhi" jechuun Afaan Affaariin "raajii" jechuudha. Meeshaa dhagaatiin lafee qaluu waliin wal-qabata.',
          '"ጋርሂ" በአፋርኛ "ድንቅ/ሰርፕራይዝ" ማለት ነው። በድንጋይ መሣሪያ ሥጋ የተቆረጠባቸውን አጥንቶች ይዞ የተገኘ አስደናቂ ፎሲል ነው።',
        );
        examTrap = _tr(
          '⚠️ HU Midterm Q3 Source 1495: Discovered at BOURI, Middle Awash! Meaning = "surprise" in Afar!',
          '⚠️ Qormaata HU Q3: Bakka BOURI irratti argame! Hiikni isaas "Raajii" (Surprise) jechuudha!',
          '⚠️ የሐረማያ ሚድ Q3፡ የተገኘው በቡሪ (BOURI) መካከለኛው አዋሽ ነው! ትርጓሜውም "ድንቅ/አጃኢብ" ማለት ነው!',
        );
        break;
      case 'ERECTUS':
        name = 'Homo erectus (Upright Human)';
        site = 'Melka Kunture, Konso-Gardula, Omo Basin';
        age = '1.9 Million – 400,000 B.P.';
        significance = _tr(
          'First hominin to invent Acheulean bifacial handaxes, control fire, and migrate out of Africa into Eurasia.',
          'Sanyii namaa isa jalqaba abidda qabsiisuu danda\'e, qottoo Acheulean hojjete, fi Afriikaa ba\'ee faffaca\'e.',
          'እሳትን ለመጀመሪያ ጊዜ የተቆጣጠረ፣ የአሹሊያን (Acheulean) ባለሁለት-ስለት መጥረቢያ የሠራ እና ከቀንድ አፍሪካ ወደ ውጭ የተሰደደ የመጀመሪያው ዝርያ ነው።',
        );
        examTrap = _tr(
          '⚠️ HU Midterm Q17 & Q27: Homo erectus was the FIRST to use and control FIRE! (Not H. habilis or Australopithecus).',
          '⚠️ Qormaata HU Q17 & Q27: Homo erectus ABIDDA isa jalqaba to\'atedha!',
          '⚠️ የፈተና ጥያቄ Q17 እና Q27፡ እሳትን ለመጀመሪያ ጊዜ የተቆጣጠረው ሆሞ ኢሬክተስ (Homo erectus) ነው!',
        );
        break;
      case 'SAPIENS':
      default:
        name = 'Homo sapiens idaltu / Omo Kibish I & II';
        site = 'Omo Kibish (195,000 BP) & Herto, Middle Awash (160,000 BP)';
        age = '195,000 – 160,000 B.P.';
        significance = _tr(
          'Direct anatomical modern human ancestors. Discovered by Richard Leakey (Omo Kibish) and Berhane Asfaw (Herto Idaltu).',
          'Nama ammayyaa isa qulqulluu (Anatomically Modern Humans). Omo Kibish fi Herto keessatti argaman.',
          'የቀደምት ዘመናዊ የሰው ልጅ ቅሪቶች (Omo Kibish እና Homo sapiens idaltu) በኢትዮጵያ ተገኝተው የሰው ልጅ መገኛ መሆኗን አረጋግጠዋል።',
        );
        examTrap = _tr(
          '⚠️ Module Fact: Omo Kibish (195k BP) is the oldest modern Homo sapiens fossil on Earth, cementing Ethiopia as the Cradle of Humankind!',
          '⚠️ Qabxii Guddaa: Omo Kibish fosiilii Homo sapiens isa addunyaa irratti durii ta\'uun beekama!',
          '⚠️ ወሳኝ ነጥብ፡ ኦሞ ኪቢሽ በዓለም ላይ ካሉ የሆሞ ሳፒየንስ ፎሲሎች ቀዳሚው በመሆን ኢትዮጵያ የሰው ልጅ መገኛ መሆኗን ያረጋግጣል!',
        );
        break;
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1B4B).withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFFBBF24).withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(name, style: TextStyle(color: _c.accentGoldText, fontWeight: FontWeight.bold, fontSize: 13.5)),
          const SizedBox(height: 6),
          Text('📍 Site: $site', style: TextStyle(color: _c.textPrimary, fontSize: 11.5)),
          Text('⏳ Age: $age', style: TextStyle(color: _c.adaptAccent(const Color(0xFF38BDF8)), fontSize: 11.5, fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          Text(significance, style: TextStyle(color: _c.textSecondary, fontSize: 11, height: 1.35)),
          Divider(color: _c.borderSubtle, height: 16),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFF78350F).withValues(alpha: 0.35),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFF59E0B)),
            ),
            child: Text(examTrap, style: TextStyle(color: _c.accentGoldText, fontSize: 11, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildLanguageDetailCard() {
    String familyName = '';
    String subBranches = '';
    String examFocus = '';

    switch (_u1LangFamily) {
      case 'CUSHITIC':
        familyName = _tr('Cushitic Super-Branch (Afro-Asiatic)', 'Afaanota Kuush (Cushitic)', 'የኩሽ ቋንቋዎች ቤተሰብ');
        subBranches = _tr(
          '• Lowland East Cushitic: Afan Oromo, Somali, Afar, Saho\n• Highland East Cushitic: Sidama, Hadiyya, Gedeo, Kembata, Burji, Alaba\n• Central Cushitic (Agaw): Bilen, Agaw-Awi, Himtanga, Qemant\n• Southern Cushitic: Dahalo, Iraqw (Tanzania)',
          '• Lowland East: Afaan Oromoo, Somaaliffaa, Affaar, Saahoo\n• Highland East: Sidaamu Afoo, Hadiyya, Gedeo, Kambaata, Burji\n• Central (Agaw): Bilen, Awiya, Himtanga, Qimaant',
          '• ቆላማ ምሥራቅ ኩሽ፡ አፋን ኦሮሞ፣ ሶማሊኛ፣ አፋርኛ፣ ሳሆኛ\n• ደጋማ ምሥራቅ ኩሽ፡ ሲዳምኛ፣ ሃዲይኛ፣ ጌዴኦኛ፣ ከምባትኛ፣ ቡርጂ\n• ማዕከላዊ ኩሽ (አገው)፡ ብሌን፣ አዊኛ፣ ሂምታንጋ፣ ቅማንትኛ',
        );
        examFocus = _tr(
          '⚠️ HU Midterm Q12: Cushitic is the LARGEST language family in Ethiopia and the Horn in both speaker population and land distribution!',
          '⚠️ Qormaata HU Q12: Kuush (Cushitic) baay\'ina dubbattootaa fi bal\'ina lafaatiin isa GUDDAADHA!',
          '⚠️ የሐረማያ ሚድ Q12፡ ኩሻዊ በሕዝብ ቁጥርም ሆነ በቆዳ ስፋት በአፍሪካ ቀንድ ትልቁ የቋንቋ ቤተሰብ ነው!',
        );
        break;
      case 'SEMITIC':
        familyName = _tr('Ethio-Semitic Branch (Afro-Asiatic)', 'Afaanota Semitic (Ethio-Semitic)', 'የሴማዊ ቋንቋዎች ቅርንጫፍ');
        subBranches = _tr(
          '• North Ethio-Semitic: Ge\'ez (liturgical), Tigrinya, Tigre\n• South Ethio-Semitic (Transversal): Amharic, Argobba, Harari, Zay (Lake Ziway islands)\n• South Ethio-Semitic (Outer): Gurage cluster (Silte, Wolane, Soddo/Kistane, Sebat Bet Gurage, Chaha)',
          '• North Semitic: Ge\'ez, Tigrinya, Tigre\n• South Semitic: Amariffaa, Argobba, Harari, Zay\n• Outer South Semitic: Silte, Wolane, Soddo, Sebat Bet Gurage',
          '• ሰሜን ሴማዊ፡ ግዕዝ፣ ትግርኛ፣ ትግሬ\n• ደቡብ ሴማዊ (Transversal)፡ አማርኛ፣ አርጎብኛ፣ ሐረሪ፣ ዛይ\n• ደቡብ ሴማዊ (Outer)፡ ስልጤ፣ ወላኔ፣ ጉራጊኛ (ሶዶ፣ ቸሃ፣ እኖር)',
        );
        examFocus = _tr(
          '⚠️ HU Midterm Q4 Source 1496: Zay, Harari, Silte, Wolane belong to the SEMITIC family ONLY! (Major exam trap: students mistake Zay or Silte for Cushitic/Omotic).',
          '⚠️ Qormaata HU Q4: Zay, Harari, Silte, fi Wolane maatii SEMITIC qofa keessatti ramadamu!',
          '⚠️ የሐረማያ ሚድ Q4፡ ዛይ፣ ሐረሪ፣ ስልጤ፣ እና ወላኔ የሴማዊ (Semitic) ቋንቋዎች ብቻ ናቸው!',
        );
        break;
      case 'OMOTIC':
        familyName = _tr('Omotic Branch (Afro-Asiatic Indigenous)', 'Afaanota Omootikii (Omotic)', 'የኦሞቲክ ቋንቋዎች ቤተሰብ');
        subBranches = _tr(
          '• North Omotic: Wolayta, Gamo, Gofa, Dawro, Malo, Konta\n• West Omotic / Kafa-Shekka: Kafa, Shekkacho, Yem, Shinasha, Bench, Maji\n• South Omotic (Aroid): Ari, Hamer-Banna, Dime, Karo, Male',
          '• North Omotic: Wolayta, Gamo, Gofa, Dawro\n• Kafa-Shekka: Kafa, Shekkacho, Yem, Shinasha, Bench\n• South Omotic: Ari, Hamer, Banna, Dime, Karo',
          '• ሰሜን ኦሞቲክ፡ ወላይትኛ፣ ጋሞኛ፣ ጎፍኛ፣ ዳውሮኛ\n• ከፋ-ሸካ፡ ከፍኛ፣ ሸኪቾ፣ የምኛ፣ ሺናሻ፣ ቤንች\n• ደቡብ ኦሞቲክ፡ አሪኛ፣ ሐመር-ባና፣ ዲሜ፣ ካሮ',
        );
        examFocus = _tr(
          '⚠️ HU Exam Fact: Omotic languages are almost entirely indigenous to the Omo River basin of southwestern Ethiopia (historically grouped under Western Cushitic).',
          '⚠️ Qabxii Qormaataa: Afaanonni Omotic sulula Laga Omoo keessatti qofa kan dubbataman ta\'uu hubadhu.',
          '⚠️ የፈተና ነጥብ፡ የኦሞቲክ ቋንቋዎች በደቡብ-ምዕራብ ኢትዮጵያ በኦሞ ወንዝ ተፋሰስ ብቻ የሚገኙ ብቸኛ አገር-በቀል ቋንቋዎች ናቸው።',
        );
        break;
      case 'NILO_SAHARAN':
      default:
        familyName = _tr('Nilo-Saharan Super-Family', 'Maatii Afaanota Nilo-Saharan', 'የኒሎ-ሳህራን የቋንቋ ቤተሰብ');
        subBranches = _tr(
          '• Chari-Nile (Eastern Sudanic): Anywa, Nuer, Majang, Me\'en, Suri, Murle\n• Berta Group: Berta, Benishangul borderlands\n• Koman Group: Komo, Kwegu, Opuuo, Mao\n• Gumuz Group: Gumuz (Blue Nile valley)\n• Kunama: Spoken in northwestern borderlands',
          '• Eastern Sudanic: Anywa, Nuer, Majang, Suri\n• Berta: Naannoo Benishangul-Gumuz\n• Gumuz: Sulula Abbayyaa\n• Kunama: Naannoo daangaa Kaaba-Dhihaa',
          '• ምሥራቅ ሱዳናዊ፡ አኝዋክ፣ ኑዌር፣ ማጃንግ፣ ሱሪ\n• ቤርታ፡ በቤኒሻንጉል ጉሙዝ\n• ጉሙዝ፡ በአባይ ሸለቆ\n• ኩናማ፡ በሰሜን-ምዕራብ የኢትዮጵያ ድንበር',
        );
        examFocus = _tr(
          '⚠️ Super-Phylum Trap: In Ethiopia, languages belong to TWO super-phyla: Afro-Asiatic (Semitic, Cushitic, Omotic) and NILO-SAHARAN (along the western Sudanic frontier)!',
          '⚠️ Qabxii Guddaa: Itoophiyaa keessatti maatiin afaanii guguddoon LAMA: Afro-Asiatic fi NILO-SAHARAN dha!',
          '⚠️ ወሳኝ ነጥብ፡ በኢትዮጵያ ያሉት ቋንቋዎች የሚመደቡት በሁለት አበይት የቋንቋ ቤተሰቦች ነው፦ አፍሮ-እስያቲክ እና ኒሎ-ሳህራን!',
        );
        break;
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF064E3B).withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF10B981).withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(familyName, style: TextStyle(color: _c.accentSuccess, fontWeight: FontWeight.bold, fontSize: 13.5)),
          const SizedBox(height: 8),
          Text(subBranches, style: TextStyle(color: _c.textPrimary, fontSize: 11.5, height: 1.4)),
          Divider(color: _c.borderSubtle, height: 16),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFF052E16),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFF10B981)),
            ),
            child: Text(examFocus, style: TextStyle(color: _c.accentSuccess, fontSize: 11, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // UNIT 2: ANCIENT POLITIES & EXTERNAL CONTACTS
  // ===========================================================================
  Widget _buildUnit2Card() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _c.adaptAccent(const Color(0xFF00F0FF)), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.account_balance_rounded, color: _c.adaptAccent(const Color(0xFF00F0FF)), size: 22),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _tr(
                    '🏺 HIST 1012 Unit 2: Ancient Polities, Red Sea Trade & Inscriptions',
                    '🏺 HIST 1012 Kutaa 2: Mootummoota Durii, Daldala Galaana Diimaa',
                    '🏺 HIST 1012 ክፍል 2፡ ጥንታዊ መንግሥታት፣ የቀይ ባሕር ንግድና ጽሑፎች',
                  ),
                  style: TextStyle(color: _c.textPrimary, fontWeight: FontWeight.bold, fontSize: 13),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Sub-Tab Switcher
          Row(
            children: [
              Expanded(
                child: _chip(
                  label: _tr('🏺 Ancient Polities', '🏺 Mootummoota Durii', '🏺 ጥንታዊ መንግሥታት'),
                  isSelected: _u2Tab == 'POLITIES',
                  onTap: () => setState(() => _u2Tab = 'POLITIES'),
                  activeColor: _c.adaptAccent(const Color(0xFF00F0FF)),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _chip(
                  label: _tr('⛵ External Contacts', '⛵ Quunnamtii Alaa', '⛵ የውጭ ግንኙነቶች'),
                  isSelected: _u2Tab == 'CONTACTS',
                  onTap: () => setState(() => _u2Tab = 'CONTACTS'),
                  activeColor: const Color(0xFFA855F7),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          if (_u2Tab == 'POLITIES') ...[
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _chip(
                    label: 'Land of Punt',
                    isSelected: _u2Polity == 'PUNT',
                    onTap: () => setState(() => _u2Polity = 'PUNT'),
                  ),
                  const SizedBox(width: 6),
                  _chip(
                    label: 'Da\'amat (Yeha / Mukarib)',
                    isSelected: _u2Polity == 'DAAMAT',
                    onTap: () => setState(() => _u2Polity = 'DAAMAT'),
                  ),
                  const SizedBox(width: 6),
                  _chip(
                    label: 'Aksumite Empire',
                    isSelected: _u2Polity == 'AKSUM',
                    onTap: () => setState(() => _u2Polity = 'AKSUM'),
                  ),
                  const SizedBox(width: 6),
                  _chip(
                    label: 'Zagwe Dynasty (Lalibela)',
                    isSelected: _u2Polity == 'ZAGWE',
                    onTap: () => setState(() => _u2Polity = 'ZAGWE'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _buildPolityDetailCard(),
          ] else ...[
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _chip(
                    label: 'Adulis & Periplus',
                    isSelected: _u2Contact == 'ADULIS',
                    onTap: () => setState(() => _u2Contact = 'ADULIS'),
                  ),
                  const SizedBox(width: 6),
                  _chip(
                    label: 'Alexandria / Egypt Coptic',
                    isSelected: _u2Contact == 'ALEXANDRIA',
                    onTap: () => setState(() => _u2Contact = 'ALEXANDRIA'),
                  ),
                  const SizedBox(width: 6),
                  _chip(
                    label: 'Zeila & Shewa Sultanate',
                    isSelected: _u2Contact == 'ZEILA',
                    onTap: () => setState(() => _u2Contact = 'ZEILA'),
                  ),
                  const SizedBox(width: 6),
                  _chip(
                    label: 'Prester John Legend',
                    isSelected: _u2Contact == 'PRESTER_JOHN',
                    onTap: () => setState(() => _u2Contact = 'PRESTER_JOHN'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _buildContactDetailCard(),
          ],
        ],
      ),
    );
  }

  Widget _buildPolityDetailCard() {
    String title = '';
    String era = '';
    String description = '';
    String huTrap = '';

    switch (_u2Polity) {
      case 'PUNT':
        title = _tr('The Land of Punt (Earliest Recorded Polity)', 'Biyya Punt (Mootummaa Durii)', 'የፑንት ምድር (የመጀመሪያው መንግሥት)');
        era = 'c. 3rd Millennium – 1st Millennium B.C.';
        description = _tr(
          'Exported myrrh, frankincense, ebony, gold, and ivory to Pharaonic Egypt. Famously depicted on Queen Hatshepsut\'s Deir el-Bahri temple walls (1493 BC) featuring King Perehu and Queen Ati.',
          'Itoophiyaa fi Gibtsi gidduutti daldala qumbii, ixaanaa, warqee fi ilka arbaa gaggeessaa turte.',
          'ለግብጽ ፈርዖኖች ከርቤ፣ ዕጣን፣ ዝሆን ጥርስና ወርቅ ትልክ ነበር። በንግሥት ሀትሼፕሱት የደይር ኤል-ባሕሪ ቤተ-መቅደስ ግድግዳ ላይ በ1493 ቅ.ክ ተቀርጿል።',
        );
        huTrap = _tr(
          '⚠️ HU Exam Fact: Queen Ati and King Perehu ruled Punt during Egyptian Queen Hatshepsut\'s expedition in 1493 BC!',
          '⚠️ Qabxii HU: Mootichi Perehu fi Nigist Ati yeroo Hatshepsut daldala Punt hoogganaa turan.',
          '⚠️ የፈተና ነጥብ፡ ንጉሥ ፔሬሁ እና ንግሥት አቲ በ1493 ቅ.ክ የፑንት መሪዎች ነበሩ!',
        );
        break;
      case 'DAAMAT':
        title = _tr('The Polity of Da\'amat (Yeha)', 'Mootummaa Da\'amat (Yeha)', 'የዳአማት መንግሥት (ይሐ)');
        era = 'c. 5th Century B.C.';
        description = _tr(
          'Capital at Yeha; constructed the monumental stone temple of Almaqah. Rulers held the politico-religious title "Mukarib" and inscribed stone slabs in South Arabian Sabaean script.',
          'Teessoon isaa Yeha yoo ta\'u, barreeffama South Arabia fi maqaa Mukarib fayyadamaa turte.',
          'ዋና ከተማዋ ይሐ (Yeha) ነበረች፤ ገዢዎቿ "ሙካሪብ" (Mukarib) የሚል ማዕረግ ይጠቀሙ ነበር። በደቡብ ዓረብ ፊደላት ድንጋይ ላይ ጽፈዋል።',
        );
        huTrap = _tr(
          '⚠️ HU Midterm Q2 Source 1508: FALSE that Da\'amat used Ge\'ez for Egypt relations! It used Sabaean script and had ties to South Arabia!',
          '⚠️ Qormaata HU Q2: Da\'amat afaan Ge\'ez tiin Gibtsi waliin barreessiti jechuun SOBA! Barreeffamni ishee Sabaean dha!',
          '⚠️ የሐረማያ ሚድ Q2፡ ዳአማት በግዕዝ ቋንቋ ከግብጽ ጋር ተጻጻፈች የሚለው ፍጹም ስህተት ነው! ጽሑፎቿ በደቡብ ዓረብ ፊደላት ነበሩ!',
        );
        break;
      case 'AKSUM':
        title = _tr('The Aksumite Empire', 'Mootummaa Aksum', 'የአክሱም መንግሥት');
        era = 'c. 1st Century – 8th Century A.D.';
        description = _tr(
          'Major world power controlling Red Sea trade via Adulis port. King Endubis minted the first coins (c. 270 AD); King Ezana embraced Christianity (~330 AD) and inscribed trilingual stelae (Greek, Sabaean, Ge\'ez); King Kaleb invaded South Arabia (525 AD).',
          'Mootummaa addunyaa gurguddoo 4n keessaa tokko; saantii baase; bara Ezana Kiristaanummaa fudhate.',
          'ከዓለም አበይት መንግሥታት አንዱ፤ ንጉሥ እንዱቢስ ሳንቲም ቀርጿል፤ ንጉሥ ዒዛና ክርስትናን ተቀብሎ በሦስት ቋንቋ ጽፏል፤ ንጉሥ ካሌብ የመንን ተቆጣጥሯል።',
        );
        huTrap = _tr(
          '⚠️ HU Midterm Q1 Source 1508: Aksum declined due to LOSS of Red Sea maritime trade after Arab expansion, plus Beja and Agaw rebellions!',
          '⚠️ Qormaata HU Q1: Aksum kan kufte daldala Galaana Diimaa dhabuu fi fincila Beja fi Agaw tiin!',
          '⚠️ የሐረማያ ሚድ Q1፡ የአክሱም ውድቀት ዋነኛ ምክንያት የቀይ ባሕር የንግድ መስመር በአረቦች መዘጋትና የቤጃ/አገው አመጽ ነው!',
        );
        break;
      case 'ZAGWE':
      default:
        title = _tr('The Zagwe Dynasty (Bugna / Lasta)', 'Bulchiinsa Zagwe (Lasta)', 'የዛግዌ ሥርወ-መንግሥት (ላስታ)');
        era = 'c. 1150 – 1270 A.D.';
        description = _tr(
          'Founded by Mera Teklehaimanot of the Agaw people; capital at Adafa in Bugna/Lasta. Famous for King Lalibela\'s 11 monolithic rock-hewn churches, architectural masterpieces excavated out of living basalt stone.',
          'Mera Teklehaimanot-tiin hundeeffame; Mootichi Lalibela manneen qulqullummaa dhagaa 11 soqe.',
          'በሜራ ተክለሃይማኖት የተመሠረተ፤ ዋና ከተማው አዳፋ (ቡግና) ነበር። ንጉሥ ላሊበላ 11ቱን ከአንድ ወጥ ድንጋይ የተፈለፈሉ አብያተ ክርስቲያናት አንጿል።',
        );
        huTrap = _tr(
          '⚠️ HU Midterm Q3 & Q7: Founded by MERA TEKLEHAIMANOT (Q3); like late Aksumites, Zagwe rulers used ROVING POLITICAL CENTERS (Q7)!',
          '⚠️ Qormaata HU Q3 & Q7: Mera Teklehaimanot-tiin hundeeffame; akka Aksum wiirtuu joortuu (roving center) fayyadaman!',
          '⚠️ የሐረማያ ሚድ Q3 እና Q7፡ መሥራቹ ሜራ ተክለሃይማኖት ነው (Q3)፤ እንደ አክሱም ነገሥታት ተንቀሳቃሽ የድንኳን ከተማ (Roving Center) ይጠቀሙ ነበር (Q7)!',
        );
        break;
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _c.adaptAccent(const Color(0xFF00F0FF)).withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(color: _c.adaptAccent(const Color(0xFF00F0FF)), fontWeight: FontWeight.bold, fontSize: 13.5)),
          const SizedBox(height: 4),
          Text('⏳ Chronology: $era', style: TextStyle(color: _c.accentGoldText, fontSize: 11.5, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Text(description, style: TextStyle(color: _c.textPrimary, fontSize: 11.5, height: 1.4)),
          Divider(color: _c.borderSubtle, height: 16),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFF0F172A),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: _c.adaptAccent(const Color(0xFF00F0FF))),
            ),
            child: Text(huTrap, style: TextStyle(color: _c.accentCyan, fontSize: 11, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildContactDetailCard() {
    String title = '';
    String focus = '';

    switch (_u2Contact) {
      case 'ADULIS':
        title = _tr('Adulis Port & The Periplus of the Erythrean Sea', 'Wodbaa Adulis & Periplus', 'የአዱሊስ ወደብና ፔሪፕለስ');
        focus = _tr(
          '• Described in the 1st-century A.D. Greek merchant guide "Periplus of the Erythrean Sea".\n• Exported ivory, rhinoceros horns, hippopotamus hides, and slaves in exchange for Roman glass, textiles, and iron weapons.\n• Served as the economic lifeline of Aksum until its destruction around 702 AD by Arab naval raids.',
          '• Sanada daldalaa jaarraa 1ffaa Periplus keessatti ibsame.\n• Ilka arbaa, qocaa, fi warqee gurguruun meeshaa waranaafi uffata warra Roomaa irraa galchaa turan.',
          '• በ1ኛው ክ/ዘመን በግሪክ መርከበኞች ማስታወሻ "Periplus of the Erythrean Sea" ላይ ተመዝግቧል።\n• የአክሱም የኢኮኖሚ ደም-ስር የነበረች ሲሆን የዝሆን ጥርስን፣ ወርቅንና ቆዳን በመላክ ከሮም ጋር ትነግድ ነበር።',
        );
        break;
      case 'ALEXANDRIA':
        title = _tr('Relations with Egypt & Alexandria Coptic Church', 'Hariiroo Gibtsi & Phaaphaasii Iskandariyaa', 'ከግብጽና ከእስክንድርያ ጋር የነበረው ግንኙነት');
        focus = _tr(
          '• Frumentius (Abba Salama / Kasate Berhan) consecrated as first bishop of Ethiopia by Athanasius of Alexandria in 330 AD.\n• Established 1,600-year institutional reliance on Egypt for appointing the Abun (metropolitan bishop).\n• In return, Ethiopian kings protected Christian pilgrims to Jerusalem and guaranteed safety of Muslim subjects.',
          '• Abbaa Salaamaa (Frumentius) Phaaphaasii Iskandariyaatiin muudamee waggaa 1600f Phaaphaasiin Gibtsii dhufaa ture.\n• Itoophiyaan Laga Abbayyaa fi eegumsa Musliimotaan hariiroo kana eegaa turte.',
          '• ፍሬምናጦስ (አባ ሰላማ) በ330 ዓ.ም በእስክንድርያው አትናቴዎስ ተሹሞ የመጀመሪያው ጳጳስ ሆነ።\n• ለ1600 ዓመታት ጳጳስ ከግብጽ ሲመጣ የቆየ ሲሆን መሠረቱም ሃይማኖታዊ ዲፕሎማሲ ነበር።',
        );
        break;
      case 'ZEILA':
        title = _tr('Zeila Port & Interior Muslim Sultanates', 'Wodbaa Zeila & Sulxaanummaa Shawaa', 'የዘይላ ወደብና የሙስሊም ሡልጣኔቶች');
        focus = _tr(
          '• Zeila (Gulf of Aden) was the primary commercial caravan gateway through which Islam expanded peacefully inland.\n• Sultanate of Shewa (Makhzumite dynasty, 896 AD) was the EARLIEST recorded inland Muslim state, succeeded by Ifat and Adal.\n• Controlled the strategic trade routes connecting the Ethiopian rift valley to the Indian Ocean.',
          '• Zeila karaan daldalaa fi amantiin Islaamaa ittiin seene isa guddaadha.\n• Sulxaanummaan Shawaa (896 Dh.K.B) mootummaa Musliimaa isa jalqabaati.',
          '• ዘይላ እስልምና በሰላማዊ የንግድ መስመር ወደ ቀንድ አፍሪካ የገባበት ዋነኛ በር ነበረች።\n• የሸዋ ሡልጣኔት (896 ዓ.ም) ቀዳሚው የውስጥ ሙስሊም መንግሥት ሲሆን በመቀጠልም ይፋትና አዳል ተፈጠሩ።',
        );
        break;
      case 'PRESTER_JOHN':
      default:
        title = _tr('The Legend of Prester John & Europe', 'Seenaa Prester John & Awurooppaa', 'የፕሬስተር ጆን አፈ-ታሪክና አውሮፓ');
        focus = _tr(
          '• 12th–15th century European myth about a wealthy Christian priest-king reigning in the Orient/Africa.\n• In 1400, Emperor Dawit I received letters from Venice; in 1407, Ethiopian monks arrived at the Council of Constance.\n• Inspired Portuguese maritime voyages around Africa, culminating in the 1541 expedition of Cristovão da Gama.',
          '• Mootii Kiristaanaa Afrikaa keessaa jedhamee Awurooppaanotaan yaaddame.\n• Dooniiwwan Poorchugaal Afriikaa marsanii gara Itoophiyaa akka dhufan sababa ta\'e.',
          '• በአውሮፓውያን ዘንድ በምሥራቅ/አፍሪካ ያለ ሀብታም ክርስቲያን ንጉሥ ተብሎ ይታመን ነበር።\n• ፖርቹጋሎች አፍሪካን ዞረው ወደ ሕንድና ኢትዮጵያ እንዲመጡና በ1541 የክርስቶቫኦ ዳጋማ ጦር እንዲገባ አነሳስቷል።',
        );
        break;
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF3B0764).withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFA855F7).withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(color: Color(0xFFC084FC), fontWeight: FontWeight.bold, fontSize: 13.5)),
          const SizedBox(height: 8),
          Text(focus, style: TextStyle(color: _c.textPrimary, fontSize: 11.5, height: 1.4)),
        ],
      ),
    );
  }

  // ===========================================================================
  // UNIT 3: 16TH-19TH CENTURY CONFLICTS, TREATIES & STATE FORMATION
  // ===========================================================================
  Widget _buildUnit3Card() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFEC4899), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.shield_rounded, color: Color(0xFFF472B6), size: 22),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _tr(
                    '⚔️ HIST 1012 Unit 3: 16th-19th C. Wars, Treaties & Battle of Adwa',
                    '⚔️ HIST 1012 Kutaa 3: Waraana, Waliigaltee Jaarraa 16–19 & Adwa',
                    '⚔️ HIST 1012 ክፍል 3፡ ከ16-19ኛው ክ/ዘ ጦርነቶች፣ ውሎች እና የአድዋ ድል',
                  ),
                  style: TextStyle(color: _c.textPrimary, fontWeight: FontWeight.bold, fontSize: 13),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Sub-Tab Switcher
          Row(
            children: [
              Expanded(
                child: _chip(
                  label: _tr('⚔️ Major Conflicts', '⚔️ Waraana Gurguddoo', '⚔️ አበይት ግጭቶች'),
                  isSelected: _u3Tab == 'CONFLICTS',
                  onTap: () => setState(() => _u3Tab = 'CONFLICTS'),
                  activeColor: const Color(0xFFEC4899),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _chip(
                  label: _tr('📜 Treaties & Adwa', '📜 Waliigaltee & Adwa', '📜 ውሎችና አድዋ'),
                  isSelected: _u3Tab == 'TREATIES',
                  onTap: () => setState(() => _u3Tab = 'TREATIES'),
                  activeColor: const Color(0xFFEAB308),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          if (_u3Tab == 'CONFLICTS') ...[
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _chip(
                    label: 'Ahmad Gragn (1529–43)',
                    isSelected: _u3Conflict == 'GRAGN',
                    onTap: () => setState(() => _u3Conflict = 'GRAGN'),
                  ),
                  const SizedBox(width: 6),
                  _chip(
                    label: 'Oromo Movement & Gadaa',
                    isSelected: _u3Conflict == 'OROMO',
                    onTap: () => setState(() => _u3Conflict = 'OROMO'),
                  ),
                  const SizedBox(width: 6),
                  _chip(
                    label: 'Susenyos & Catholic War',
                    isSelected: _u3Conflict == 'SUSENYOS',
                    onTap: () => setState(() => _u3Conflict = 'SUSENYOS'),
                  ),
                  const SizedBox(width: 6),
                  _chip(
                    label: 'Zemene Mesafint (1769–55)',
                    isSelected: _u3Conflict == 'ZEMENE_MESAFINT',
                    onTap: () => setState(() => _u3Conflict = 'ZEMENE_MESAFINT'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _buildConflictDetailCard(),
          ] else ...[
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _chip(
                    label: 'Maqdala (Tewodros II, 1868)',
                    isSelected: _u3Treaty == 'MAQDALA',
                    onTap: () => setState(() => _u3Treaty = 'MAQDALA'),
                  ),
                  const SizedBox(width: 6),
                  _chip(
                    label: 'Hewett Treaty (1884)',
                    isSelected: _u3Treaty == 'HEWETT',
                    onTap: () => setState(() => _u3Treaty = 'HEWETT'),
                  ),
                  const SizedBox(width: 6),
                  _chip(
                    label: 'Wuchale Treaty Art. XVII',
                    isSelected: _u3Treaty == 'WUCHALE',
                    onTap: () => setState(() => _u3Treaty = 'WUCHALE'),
                  ),
                  const SizedBox(width: 6),
                  _chip(
                    label: 'Battle of Adwa (1896)',
                    isSelected: _u3Treaty == 'ADWA',
                    onTap: () => setState(() => _u3Treaty = 'ADWA'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _buildTreatyDetailCard(),
          ],
        ],
      ),
    );
  }

  Widget _buildConflictDetailCard() {
    String title = '';
    String description = '';
    String huTrap = '';

    switch (_u3Conflict) {
      case 'GRAGN':
        title = _tr('Wars of Imam Ahmad Gragn (1529–1543)', 'Waraana Ahmad Giraany (1529–1543)', 'የኢማም አህመድ ግራኝ ጦርነት (1529–1543)');
        description = _tr(
          'Battle of Shimbra Kure (1529): Adal forces under Imam Ahmad defeated Emperor Lebne Dengel. Portuguese contingent of 400 soldiers arrived under Cristovão da Gama in 1541 to aid Christians; Ottoman Turks supplied Adal with matchlock firearms. Imam Ahmad fell at Battle of Woyna Dega (1543).',
          'Waraana Shimbra Kuree (1529) irraa eegalee hanga Woyna Degaa (1543)tti dhiigni dhangala\'e; Poorchugaal fi Turkooti hirmaatan.',
          'የሽምብራ ኩሬ ጦርነት (1529) የግራኝ የበላይነት የተረጋገጠበት ነበር። ፖርቹጋል 400 ወታደሮችን ለክርስቲያኑ መንግሥት ስትልክ ኦቶማን ቱርክ ደግሞ ለአዳል የጦር መሣሪያ ሰጠች። ግራኝ በወይና ደጋ (1543) ተገደለ።',
        );
        huTrap = _tr(
          '⚠️ HU Midterm Q18 Source 1512: NOT TRUE that the Christian Kingdom emerged stronger! Both Christian and Adal states were completely exhausted, facilitating the Oromo movement!',
          '⚠️ Qormaata HU Q18: Mootummaan Kiristaanaa cimee ba\'e jechuun SOBA! Lamaan isaaniyyuu waan laafaniif sochiin Oromoo saffise!',
          '⚠️ የሐረማያ ሚድ Q18፡ የክርስቲያን መንግሥት ጠንክሮ ወጣ የሚለው ስህተት ነው! ሁለቱም ኃይሎች በከፍተኛ ሁኔታ ስለደከሙ ለኦሮሞ ሕዝብ እንቅስቃሴ በር ከፈተ!',
        );
        break;
      case 'OROMO':
        title = _tr('Oromo Population Movement & Gadaa System', 'Sochii Ummata Oromoo & Sirna Gadaa', 'የኦሮሞ ሕዝብ እንቅስቃሴና የገዳ ሥርዓት');
        description = _tr(
          'Organized under the egalitarian Gadaa socio-political system (governed by 8-year generational cycles and Chafe assemblies). Two major confederacies (Borana and Barentu) expanded northward from Madda Walabu through adoption mechanisms: Moggaasa (clan incorporation) and Guddifacha (child adoption).',
          'Sirna Gadaa fi Chafeetiin hoogganamuun Booranaa fi Barentuun Madda Walaabuu ka\'anii Moggaasaa fi Guddifachaan bal\'atan.',
          'በገዳ ሥርዓት እየተመሩ በቦረናና በባረንቱ አበይት ኮንፌዴሬሽኖች ከ16ኛው ክ/ዘመን ጀምሮ ተንቀሳቀሱ። ሞጋሳ (የጎሳ ውህደት) እና ጉዲፈቻ የሰላማዊ ውህደት ዋነኛ መሣሪያዎች ነበሩ።',
        );
        huTrap = _tr(
          '⚠️ High Yield Exam Fact: Moggaasa was the formal incorporation of non-Oromo groups into Oromo clans with full equal rights and protection!',
          '⚠️ Qabxii Guddaa: Moggaasaan saboota biroo gara qomoo Oromootti walqixxummaadhaan makuuf sirna ooledha.',
          '⚠️ ወሳኝ ነጥብ፡ ሞጋሳ ማለት ኦሮሞ ያልሆኑ ማኅበረሰቦችን እኩል መብት በመስጠት በክብር ወደ ኦሮሞ ጎሳ የማዋሃድ ሥርዓት ነበር!',
        );
        break;
      case 'SUSENYOS':
        title = _tr('Emperor Susenyos & Catholic Abdication (1632)', 'Mooticha Susenyos & Amantii Kaatolikii (1632)', 'ዓፄ ሱስንዮስና የካቶሊክ ውድቀት (1632)');
        description = _tr(
          'Influenced by Jesuit missionary Pedro Páez, Susenyos declared Roman Catholicism the state religion in 1622 under Patriarch Afonso Mendes, outlawing traditional Sabbath and circumcision. Resulted in savage religious civil war. After the bloody Battle of Denqez, Susenyos abdicated in favor of his son Fasiladas.',
          'Susenyos amantii Kaatolikii labsuun waraana dhiigaa kaase; booda amantii deebisee ilma isaa Faasiiladasitti taayitaa kenne.',
          'ዓፄ ሱስንዮስ በ1622 የካቶሊክን ሃይማኖት የመንግሥት ሃይማኖት አደረጉ። ይህም ወደ ከባድ የእርስ በርስ ደም መፋሰስ አመራ። በመጨረሻም በ1632 ሥልጣናቸውን ለፋሲለደስ አስረከቡ።',
        );
        huTrap = _tr(
          '⚠️ HU Midterm Q17 Source 1512: Susenyos abdicated because of WIDESPREAD REBELLIONS and bloodshed against his pro-Catholic policy! Fasiladas founded Gondar (1636) and expelled the Jesuits.',
          '⚠️ Qormaata HU Q17: Sababa fincilaa fi dhangala\'aa dhiigaa amantii Kaatolikiitiin taayitaa gadhiise; Faasiiladas immoo Gonder hundeesse.',
          '⚠️ የሐረማያ ሚድ Q17፡ ሱስንዮስ ሥልጣን የለቀቁት በካቶሊክ ፖሊሲያቸው ምክንያት በተነሳው ከባድ ሕዝባዊ አመጽና ደም መፋሰስ የተነሳ ነው!',
        );
        break;
      case 'ZEMENE_MESAFINT':
      default:
        title = _tr('The Zemene Mesafint / Era of Princes (1769–1855)', 'Zemene Mesafint (1769–1855)', 'ዘመነ መሳፍንት (1769–1855)');
        description = _tr(
          'Inaugurated when Ras Mikael Sehul of Tigray assassinated King Iyoas in 1769. Characterized by regional decentralization (powerful Rases in Tigray, Gojjam, Wollo, Begemdir, Semien), doctrinal schisms in the Church (Tewahedo, Qibat, Sost Lidet), and dominance of the Yejju dynasty (Warra Seh) until Kassa Hailu defeated Ras Ali II in 1853.',
          'Bara 1769 Ras Mikael Sehul mooticha ajjeesuun jalqabame; hanga Tewodros II taayitaa qabatutti mootonni Gondar humna hin qaban turan.',
          'በ1769 ራስ ሚካኤል ስሑል ንጉሥ ኢዮአስን በመግደል ጀመሩት። ነገሥታቱ አሻንጉሊት ሆነው የየጁ ባላባቶች (ወረ ሼህ) አገሪቱን እስከ ቴዎድሮስ መነሳት ድረስ ተቆጣጠሩ።',
        );
        huTrap = _tr(
          '⚠️ HU Midterm Q16 Source 1512: Zemene Mesafint was marked by all EXCEPT the complete destruction of the monarchical institution! Kings continued to be crowned as puppets!',
          '⚠️ Qormaata HU Q16: Mootummaan Gondar guutummaatti hin badne; mootonni akka meeshaa taayitaa qofa ta\'anii turan!',
          '⚠️ የሐረማያ ሚድ Q16፡ በዘመነ መሳፍንት የንጉሠ-ነገሥቱ ተቋም ሙሉ በሙሉ አልፈረሰም፤ ነገሥታቱ ሥልጣን አልባ ሆነው ይቀመጡ ነበር!',
        );
        break;
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1B4B),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFEC4899).withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(color: Color(0xFFF472B6), fontWeight: FontWeight.bold, fontSize: 13.5)),
          const SizedBox(height: 8),
          Text(description, style: TextStyle(color: _c.textPrimary, fontSize: 11.5, height: 1.4)),
          Divider(color: _c.borderSubtle, height: 16),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFF831843).withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFEC4899)),
            ),
            child: Text(huTrap, style: TextStyle(color: _c.accentPink, fontSize: 11, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildTreatyDetailCard() {
    String title = '';
    String focus = '';

    switch (_u3Treaty) {
      case 'MAQDALA':
        title = _tr('Battle of Maqdala & Emperor Tewodros II (1868)', 'Waraana Maqdala & Tewodros II (1868)', 'የመቅደላ ጦርነትና ዓፄ ቴዎድሮስ (1868)');
        focus = _tr(
          '• Tewodros II began modern reunification, centralizing provincial taxation and manufacturing weapons at Gafat.\n• British Napier Expedition (1867-68) invaded after European captives were imprisoned.\n• Tewodros committed suicide on April 13, 1868, choosing death over foreign captivity.',
          '• Tewodros II Itoophiyaa ammayyaa tokkoomsuu fi meeshaa waraanaa Gafatitti hojjechuun beekama.\n• Ebla 13, 1868 waraana Maqdala irratti harka kennuu diduun of ajjeese.',
          '• ዓፄ ቴዎድሮስ ዘመናዊ አንድነትን የጀመሩና በጋፋት መድፍ ያቀለጡ ቆራጥ መሪ ነበሩ።\n• ሚያዝያ 13 ቀን 1868 ዓ.ም በመቅደላ ለቅኝ ገዢዎች እጅ አልሰጥም በማለት ራሳቸውን ሰውተዋል።',
        );
        break;
      case 'HEWETT':
        title = _tr('Hewett Treaty / Treaty of Adwa (1884)', 'Waliigaltee Hewett (1884)', 'የሂወት ስምምነት (1884)');
        focus = _tr(
          '• Signed between Emperor Yohannes IV and Rear Admiral William Hewett on behalf of Britain and Egypt.\n• Ethiopia assisted the evacuation of trapped Anglo-Egyptian garrisons from eastern Sudan during the Mahdist rebellion.\n• In return, Britain promised free transit through Massawa and ceded Bogos to Ethiopia—a promise Britain promptly betrayed by handing Massawa to Italy in 1885!',
          '• Yohannes IV fi Ingilizii gidduutti mallatteeffame; waraana Mahdist jalaa humna Gibtsii baasuuf.\n• Ingiliziin Massawaa bilisa goona jettee booda Xaaliyaaniif laattee gante.',
          '• በዓፄ ዮሐንስና በብሪታንያ የተፈረመ ስምምነት፤ የግብጽ ወታደሮችን ከማህዲስት አመጽ ለማዳን የተደረገ ነበር።\n• ብሪታንያ ምጽዋን በነጻ ታስረክባለች ብትልም በ1885 ግን ለጣሊያን አሳልፋ ሰጠችው።',
        );
        break;
      case 'WUCHALE':
        title = _tr('Wuchale Treaty & The Article XVII Deception (1889)', 'Waliigaltee Wuchale & Keeyyata XVII (1889)', 'የውጫሌ ውል እና የአንቀጽ 17 ክህደት (1889)');
        focus = _tr(
          '• Signed on May 2, 1889 between King Menelik II and Count Pietro Antonelli.\n• Article XVII discrepancy: The Amharic text stated Ethiopia "CAN" utilize Italian diplomatic channels optionally; the Italian text deceitfully stated Ethiopia "MUST" conduct all foreign affairs through Rome (establishing an Italian protectorate!).\n• Menelik formally abrogated the treaty in February 1893, leading directly to the 1895-1896 war!',
          '• Keeyyanni 17 Afaan Amariffaan "fayyadamuu dandeessi" jedha; Afaan Xaaliyaaniin ammoo "dirqama itti fayyadama" jedhee sobe.\n• Menelik waliigalticha diiguun gara Waraana Adwaatti geesse.',
          '• በግንቦት 2 ቀን 1889 በዳግማዊ ምኒልክና በአንቶኔሊ ተፈረመ።\n• በአማርኛው አንቀጽ 17 ኢትዮጵያ በጣሊያን በኩል መጻጻፍ "ትችላለች" ሲል፣ በጣሊያንኛው ግን "ይገባታል" (የጣሊያን ጥገኛ ናት) በማለት ተንኮል ሠሩ።\n• ምኒልክ በ1893 ውሉን ሙሉ በሙሉ ሰረዙት፤ ይህም ለአድዋ ጦርነት መነሻ ሆነ።',
        );
        break;
      case 'ADWA':
      default:
        title = _tr('The Battle of Adwa (March 1, 1896)', 'Waraana Adwa (Bitootessa 1, 1896)', 'የታላቁ አድዋ ድል (የካቲት 23 ቀን 1888 ዓ.ም)');
        focus = _tr(
          '• Decisive clash against General Oreste Baratieri\'s invading Italian army.\n• Over 100,000 unified Ethiopian patriotic forces under Menelik II, Empress Taytu Betul, Ras Makonnen, Ras Mengesha, and Fitawrari Gebeyehu crushed the Italian colonial army.\n• Treaty of Addis Ababa (Oct 1896) annulled Wuchale and forced Italy to recognize unconditional Ethiopian sovereignty!',
          '• Bitootessa 1, 1896 Itoophiyaan humna koloneeffataa Xaaliyaanii guutummaatti barbadeessite.\n• Birmadummaan Itoophiyaa addunyaa irratti mirkanaa\'e; mallattoo bilisummaa gurraachotaa ta\'e.',
          '• የካቲት 23 ቀን 1888 ዓ.ም በዳግማዊ ምኒልክና በእቴጌ ጣይቱ መሪነት የተካሄደ የጥቁር ሕዝቦች ድል።\n• ጄኔራል ባራቲየሪ የተመራው የጣሊያን ጦር ተደመሰሰ፤ በጥቅምት 1889 የአዲስ አበባ ውል ጣሊያን የኢትዮጵያን ሙሉ ነፃነት እንድታከብር አስገደዳት።',
        );
        break;
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF422006).withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFEAB308).withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(color: _c.accentGoldText, fontWeight: FontWeight.bold, fontSize: 13.5)),
          const SizedBox(height: 8),
          Text(focus, style: TextStyle(color: _c.textPrimary, fontSize: 11.5, height: 1.4)),
        ],
      ),
    );
  }

  // ===========================================================================
  // UNIT 4: LATE 13TH TO EARLY 16TH C. (SOLOMONIC, SULTANATES & TRADE)
  // ===========================================================================
  Widget _buildUnit4Card() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFF8B5CF6), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.castle_rounded, color: Color(0xFFC084FC), size: 22),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _tr(
                    'ðŸ“œ HIST 1012 Unit 4: Late 13th to Early 16th C. Dynasty & Trade',
                    'ðŸ“œ HIST 1012 Kutaa 4: Solomoonikii, Sulxaanummaa fi Daldala',
                    'ðŸ“œ HIST 1012 áŠ­ááˆ 4á¡ á‹¨áˆ°áˆˆáˆžáŠ“á‹Š áˆ¥áˆ­á‹ˆ-áˆ˜áŠ•áŒáˆ¥á‰µá£ áˆ±áˆáŒ£áŠ”á‰¶á‰½áŠ“ á‹¨áŠ•áŒá‹µ áˆ˜áˆµáˆ˜áˆ®á‰½',
                  ),
                  style: TextStyle(color: _c.textPrimary, fontWeight: FontWeight.bold, fontSize: 13),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Sub-Tab Switcher
          Row(
            children: [
              Expanded(
                child: _chip(
                  label: _tr('ðŸ‘‘ Solomonic & Church', 'ðŸ‘‘ Solomoonikii & Waldaa', 'ðŸ‘‘ áˆ°áˆˆáˆžáŠ“á‹ŠáŠ“ á‰¤á‰°-áŠ­áˆ…áŠá‰µ'),
                  isSelected: _u4Tab == 'DYNASTY',
                  onTap: () => setState(() => _u4Tab = 'DYNASTY'),
                  activeColor: const Color(0xFF8B5CF6),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _chip(
                  label: _tr('ðŸ•Œ Sultanates & Trade', 'ðŸ•Œ Sulxaanummaa & Daldala', 'ðŸ•Œ áˆ±áˆáŒ£áŠ”á‰¶á‰½áŠ“ áŠ•áŒá‹µ'),
                  isSelected: _u4Tab == 'TRADE_SULTANATES',
                  onTap: () => setState(() => _u4Tab = 'TRADE_SULTANATES'),
                  activeColor: const Color(0xFFA855F7),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          if (_u4Tab == 'DYNASTY') ...[
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _chip(
                    label: 'Solomonic & Kebra Nagast',
                    isSelected: _u4Dynasty == 'SOLOMONIC',
                    onTap: () => setState(() => _u4Dynasty = 'SOLOMONIC'),
                  ),
                  const SizedBox(width: 6),
                  _chip(
                    label: 'Amba-Gishen Royal Prison',
                    isSelected: _u4Dynasty == 'AMBA_GISHEN',
                    onTap: () => setState(() => _u4Dynasty = 'AMBA_GISHEN'),
                  ),
                  const SizedBox(width: 6),
                  _chip(
                    label: 'Ewostatians vs. Estifanosites',
                    isSelected: _u4Dynasty == 'EWOSTATIANS',
                    onTap: () => setState(() => _u4Dynasty = 'EWOSTATIANS'),
                  ),
                  const SizedBox(width: 6),
                  _chip(
                    label: 'Zara-Yaqob Reforms (1434-68)',
                    isSelected: _u4Dynasty == 'ZARA_YAQOB',
                    onTap: () => setState(() => _u4Dynasty = 'ZARA_YAQOB'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _buildU4DynastyDetailCard(),
          ] else ...[
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _chip(
                    label: 'Trade Hegemony (Zeila)',
                    isSelected: _u4Trade == 'CAUSES',
                    onTap: () => setState(() => _u4Trade = 'CAUSES'),
                  ),
                  const SizedBox(width: 6),
                  _chip(
                    label: 'Walasma: Ifat & Adal',
                    isSelected: _u4Trade == 'IFAT_ADAL',
                    onTap: () => setState(() => _u4Trade = 'IFAT_ADAL'),
                  ),
                  const SizedBox(width: 6),
                  _chip(
                    label: 'Massawa & Zeila Entrepots',
                    isSelected: _u4Trade == 'ENTREPOTS',
                    onTap: () => setState(() => _u4Trade = 'ENTREPOTS'),
                  ),
                  const SizedBox(width: 6),
                  _chip(
                    label: 'Queen Elleni & Portugal (1512)',
                    isSelected: _u4Trade == 'QUEEN_ELLENI',
                    onTap: () => setState(() => _u4Trade = 'QUEEN_ELLENI'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _buildU4TradeDetailCard(),
          ],
        ],
      ),
    );
  }

  Widget _buildU4DynastyDetailCard() {
    String title = '';
    String era = '';
    String description = '';
    String huTrap = '';

    switch (_u4Dynasty) {
      case 'SOLOMONIC':
        title = _tr('The Solomonic "Restoration" & Kebra Nagast (1270)', 'Deebisanii Dhaabuu Solomoonikii (1270)', 'á‹¨áˆ°áˆˆáˆžáŠ“á‹Š áˆ¥áˆ­á‹ˆ-áˆ˜áŠ•áŒáˆ¥á‰µ á‰°áˆƒá‹µáˆ¶áŠ“ áŠ­á‰¥áˆ¨ áŠáŒˆáˆ¥á‰µ (1270)');
        era = '1270 â€“ 1974 A.D.';
        description = _tr(
          'â€¢ In 1270, Yekuno-Amlak overthrew the last Zagwe king (Yetbarek) claiming legitimacy as a descendant of King Solomon and Queen Makeda (Sheba).\nâ€¢ The legendary text Kebra Nagast ("Glory of Kings") served as the ideological constitution of the dynasty.\nâ€¢ Rulers lived in mobile tent encampments ("roving capitals") rather than a fixed capital.',
          'â€¢ Bara 1270tti Yekuno-Amlak Zaaguwee kuffiisuun mootummaa Solomoonik hundeesse.\nâ€¢ Kebra Nagast sanyii Mooticha Solomoon fi Giiftii Maakidaa dhiigaan dhufuu mirkaneessuuf itti fayyadaman.\nâ€¢ Teessoo dhaabbataa osoo hin qabaatin wiirtuu joortuu fayyadamaa turan.',
          'â€¢ á‰ 1270 á‹­áŠ©áŠ–-áŠ áˆáˆ‹áŠ­ á‹¨á‹›áŒá‹ŒáŠ• áˆ˜áŠ•áŒáˆ¥á‰µ áŒ¥áˆŽ áŠ¨áŠ•áŒ‰áˆ¥ áˆ°áˆŽáˆžáŠ•áŠ“ áŠ•áŒáˆ¥á‰µ áˆ›áŠ­á‹³ á‹¨á‰°áŒˆáŠ˜áˆ áŠáŠ á‰ áˆ›áˆˆá‰µ á‹™á‹áŠ‘áŠ• á‹«á‹˜á¢\nâ€¢ áŠ­á‰¥áˆ¨ áŠáŒˆáˆ¥á‰µ áˆˆáˆ¥áˆ­á‹ˆ-áˆ˜áŠ•áŒáˆ¥á‰± áˆ­á‹•á‹®á‰°-á‹“áˆˆáˆ›á‹Š áˆ•áŒ‹á‹ŠáŠá‰µ áˆ˜áˆ áˆ¨á‰µ áˆ†áŠ– áŠ áŒˆáˆáŒáˆáˆá¢\nâ€¢ áŠáŒˆáˆ¥á‰³á‰± á‰‹áˆš áŠ¨á‰°áˆ› áˆ³á‹­áŠ–áˆ«á‰¸á‹ á‰°áŠ•á‰€áˆ³á‰ƒáˆ½ á‹¨á‹µáŠ•áŠ³áŠ• áŠ¨á‰°áˆ› á‹­áŒ á‰€áˆ™ áŠá‰ áˆ­á¢',
        );
        huTrap = _tr(
          'âš ï¸ HU Midterm Exam Q10 & T/F Q1: Yekuno-Amlak claimed legitimacy via KEBRA NAGAST, NOT Fetha Nagast or Book of Aksum!',
          'âš ï¸ Qabxii HU: Yekuno-Amlak seera qabeessummaa Kebra Nagast irraa argate malee Fetha Nagast irraa miti!',
          'âš ï¸ á‹¨áˆá‰°áŠ“ áˆ›áˆµá‰³á‹ˆáˆ»á¡ á‹­áŠ©áŠ–-áŠ áˆáˆ‹áŠ­ áˆ•áŒ‹á‹ŠáŠá‰±áŠ• á‹«áˆ¨áŒ‹áŒˆáŒ á‹ á‰ áŠ­á‰¥áˆ¨ áŠáŒˆáˆ¥á‰µ áŠ¥áŠ•áŒ‚ á‰ áá‰µáˆ áŠáŒˆáˆ¥á‰µ áŠ áˆáŠá‰ áˆ¨áˆ!',
        );
        break;
      case 'AMBA_GISHEN':
        title = _tr('Royal Mountain Prison at Amba-Gishen (c. 1300)', 'Mana Hidhaa Moototaa Amba-Gishen (~1300)', 'á‹¨áŠ áˆá‰£ áŒáˆ½áŠ• áŠ•áŒ‰áˆ£á‹Š áŠ¥áˆµáˆ­ á‰¤á‰µ (1300 áŒˆá‹°áˆ›)');
        era = 'c. 1300 â€“ 1540s';
        description = _tr(
          'â€¢ Established around 1300 by Emperor Widim-Ra\'ad (r. 1299â€“1314) at the natural mountain fortress of Amba-Gishen in Wollo.\nâ€¢ All male princes of the Solomonic bloodline were detained there to eliminate palace civil wars and succession rivalry.\nâ€¢ Remained operational until sacked and breached during the 16th-century wars of Ahmad Gragn.',
          'â€¢ Naannoo 1300tti Mooticha Widim-Ra\'ad mana hidhaa gaara Amba-Gishen hundeesse.\nâ€¢ Ilmaan dhiiraa moototaa achitti hidhamuun lola taayitaa ittisaa turan.\nâ€¢ Hanga waraana Ahmad Giraanyiitti tajaajila kenne.',
          'â€¢ á‰ 1300 áŒˆá‹°áˆ› á‰ á‹“á„ á‹á‹µáˆ-áˆ«á‹•á‹µ á‰ áŠ áˆá‰£ áŒáˆ½áŠ• á‰°áˆ«áˆ« áˆ‹á‹­ á‰°áˆ˜áˆ áˆ¨á‰°á¢\nâ€¢ á‹¨áˆ°áˆˆáˆžáŠ“á‹Š á‹˜áˆ­ á‹«áˆ‹á‰¸á‹ á‹¨á‹ˆáŠ•á‹µ áˆá‹‘áˆ‹áŠ• á‰ á‹™á‹áŠ• áˆ½áŠ©á‰» áŒ¦áˆ­áŠá‰µ áŠ¥áŠ•á‹³á‹­á‰€áˆ°á‰…áˆ± á‰³áˆµáˆ¨á‹á‰ á‰³áˆá¢\nâ€¢ á‰ 16áŠ›á‹ áŠ­/á‹˜áˆ˜áŠ• á‰ áŠ áˆ…áˆ˜á‹µ áŒáˆ«áŠ áŒ¦áˆ­ áŠ¥áˆµáŠ¨á‰°á‹°áˆ˜áˆ°áˆ° á‹µáˆ¨áˆµ áŠ áŒˆáˆáŒáˆáˆá¢',
        );
        huTrap = _tr(
          'âš ï¸ HU Midterm Exam Q12: Widim-Ra\'ad (r. 1299-1314) founded Amba-Gishen around 1300, NOT Amde-Tsion or Zara-Yaqob!',
          'âš ï¸ Qabxii HU: Widim-Ra\'ad mana hidhaa Amba-Gishen hundeesse malee Amde-Tsion miti!',
          'âš ï¸ á‹¨áˆá‰°áŠ“ áˆ›áˆµá‰³á‹ˆáˆ»á¡ áŠ áˆá‰£ áŒáˆ½áŠ•áŠ• á‹«á‰‹á‰‹áˆ˜á‹ á‹“á„ á‹á‹µáˆ-áˆ«á‹•á‹µ (1299-1314) áŠá‹ áŠ¥áŠ•áŒ‚ á‹“á„ á‹áˆá‹°-áŒ½á‹®áŠ• áŠ á‹­á‹°áˆˆáˆ!',
        );
        break;
      case 'EWOSTATIANS':
        title = _tr('Ewostatewos vs. Estifanosites Movements', 'Sochii Ewosxaatewoos fi Isxifaanoosotaa', 'á‹¨áŠ¤á‹ŽáˆµáŒ£á‰´á‹ŽáˆµáŠ“ á‹¨áŠ¥áˆµáŒ¢á‹áŠ–áˆ³á‹á‹«áŠ• áŠ•á‰…áŠ“á‰„á‹Žá‰½');
        era = '14th â€“ 15th Centuries';
        description = _tr(
          'â€¢ Ewostatewos Movement (14th C.): Championed strict observance of the Saturday Sabbath alongside Sunday; faced exile until reconciled by Zara-Yaqob in 1450.\nâ€¢ Estifanosites / Stephanites (15th C.): Led by Abba Estifanos, demanded extreme monastic poverty, manual labor self-subsistence, and strict autonomy from secular state rulers (refusing royal prostration).',
          'â€¢ Ewosxaatewoos (jaarraa 14ffaa): Sanbata Sanbataa kabajuu barsiise; 1450tti araarame.\nâ€¢ Isxifaanoosotni (jaarraa 15ffaa): Hiyyummaa, hojiin of-danda\'uu fi mootichaaf jilbeeffachuu diduu irratti cichan.',
          'â€¢ á‹¨áŠ¤á‹ŽáˆµáŒ£á‰´á‹Žáˆµ áŠ•á‰…áŠ“á‰„ (14áŠ›á‹ áŠ­/á‹˜)á¡ á‹¨á‰…á‹³áˆœ áˆ°áŠ•á‰ á‰µ áŠ¨áŠ¥áˆá‹µ áŠ¥áŠ©áˆ áŠ¥áŠ•á‹µá‰µáŠ¨á‰ áˆ­ áŠ áŒ¥á‰¥á‰† áŠ áˆµá‰°áˆ›áˆ¨á¤ á‰ 1450 á‰ á‹˜áˆ­á‹“ á‹«á‹•á‰†á‰¥ á‰³áˆ¨á‰€á¢\nâ€¢ áŠ¥áˆµáŒ¢á‹áŠ–áˆ³á‹á‹«áŠ• (15áŠ›á‹ áŠ­/á‹˜)á¡ ááŒ¹áˆ á‹µáˆ…áŠá‰µáŠ•á£ á‰ áŒ‰áˆá‰ á‰µ áˆ«áˆµáŠ• áˆ˜á‰»áˆáŠ•áŠ“ áˆˆá‹“áˆˆáˆ›á‹Š áŠ•áŒ‰áˆ¥ áŠ áŠ•áˆ°áŒá‹µáˆ áˆ›áˆˆá‰µáŠ• áŠ áˆµá‰°áˆ›áˆ©á¢',
        );
        huTrap = _tr(
          'âš ï¸ HU Midterm Q8 & T/F Q9: Ewostatians = Saturday Sabbath; Estifanosites = poverty, self-subsistence, and rejecting secular authority!',
          'âš ï¸ Qabxii HU: Ewosxaatewoos = Sanbata duraa; Isxifaanoosotni = hiyyummaa fi mootummaa biyya lafaa diduu!',
          'âš ï¸ á‹¨áˆá‰°áŠ“ áˆ›áˆµá‰³á‹ˆáˆ»á¡ áŠ¤á‹ŽáˆµáŒ£á‰´á‹Žáˆ³á‹á‹«áŠ• = á‹¨á‰€á‹³áˆšá‰µ áˆ°áŠ•á‰ á‰µá¤ áŠ¥áˆµáŒ¢á‹áŠ–áˆ³á‹á‹«áŠ• = á‹µáˆ…áŠá‰µá£ áˆ«áˆµáŠ• áˆ˜á‰»áˆáŠ“ áˆˆáŠ•áŒ‰áˆ¥ áŠ áˆˆáˆ˜áŠ•á‰ áˆ­áŠ¨áŠ­!',
        );
        break;
      case 'ZARA_YAQOB':
      default:
        title = _tr('Emperor Zara-Yaqob\'s Reforms & Diplomacy (1434â€“1468)', 'Haaromsa Mooticha Zara-Yaqob (1434â€“1468)', 'á‹¨á‹“á„ á‹˜áˆ­á‹“ á‹«á‹•á‰†á‰¥ áˆ›áˆ»áˆ»á‹«á‹Žá‰½áŠ“ á‹²á•áˆŽáˆ›áˆ² (1434â€“1468)');
        era = '1434 â€“ 1468 A.D.';
        description = _tr(
          'â€¢ Resolved the Sabbath controversy at the Council of Debre Mitmaq (1450), reconciling the Ewostatians.\nâ€¢ Authored seminal religious treatises, most notably Metsafe-Birhan ("Book of Light").\nâ€¢ Crushed Sultan Ahmad Badlay of Adal at the Battle of Yeguba (1445).\nâ€¢ Dispatched Pietro Rombulo to European courts in 1450 to acquire skilled artisans and technical assistance.',
          'â€¢ Falmii Sanbataa Yaa\'ii Dabra Mitmaaq (1450) irratti araarse; kitaaba Metsafe-Birhan barreesse.\nâ€¢ Sulxaan Ahmad Badlaay lola Yeguubaa (1445) irratti mo\'e; Pietro Rombulo gara Awrooppaatti erge.',
          'â€¢ á‰ á‹°á‰¥áˆ¨ áˆáŒ¥áˆ›á‰… áŒ‰á‰£áŠ¤ (1450) á‹¨áˆ°áŠ•á‰ á‰µáŠ• áŠ­áˆ­áŠ­áˆ­ áˆá‰³á¤ áˆ˜áŒ½áˆáˆ á‰¥áˆ­áˆƒáŠ•áŠ• á‹°áˆ¨áˆ°á¢\nâ€¢ á‹¨áŠ á‹³áˆáŠ• áˆ±áˆáŒ£áŠ• áŠ áˆ…áˆ˜á‹µ á‰ á‹µáˆ‹á‹­áŠ• á‰ á‹¨áŒ‰á‰£ áŒ¦áˆ­áŠá‰µ (1445) áŠ áˆ¸áŠáˆá¤ á‰ 1450 á’á‹¬á‰µáˆ® áˆ®áˆá‰¡áˆŽáŠ• á‹ˆá‹° áŠ á‹áˆ®á“ áˆ‹áŠ¨á¢',
        );
        huTrap = _tr(
          'âš ï¸ HU Midterm Exam Q11: Zara-Yaqob reconciled Ewostatians, authored Metsafe-Birhan, defeated Badlay at Yeguba (1445), and sent Rombulo to Europe!',
          'âš ï¸ Qabxii HU: Zara-Yaqob Ewosxaatewoos araarse, Metsafe-Birhan barreesse, Badlaay Yeguubaatti mo\'e!',
          'âš ï¸ á‹¨áˆá‰°áŠ“ áˆ›áˆµá‰³á‹ˆáˆ»á¡ á‹˜áˆ­á‹“ á‹«á‹•á‰†á‰¥ áŠ¤á‹ŽáˆµáŒ£á‰´á‹Žáˆ³á‹á‹«áŠ•áŠ• áŠ áˆµá‰³áˆ¨á‰€á£ áˆ˜áŒ½áˆáˆ á‰¥áˆ­áˆƒáŠ•áŠ• áŒ»áˆá£ á‰ á‹¨áŒ‰á‰£ áŠ áˆ…áˆ˜á‹µ á‰ á‹µáˆ‹á‹­áŠ• á‹µáˆ áŠ á‹°áˆ¨áŒˆ!',
        );
        break;
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF8B5CF6).withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(color: Color(0xFFC084FC), fontWeight: FontWeight.bold, fontSize: 13.5)),
          const SizedBox(height: 4),
          Text('â³ Chronology: $era', style: TextStyle(color: _c.accentGoldText, fontSize: 11.5, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Text(description, style: TextStyle(color: _c.textPrimary, fontSize: 11.5, height: 1.4)),
          Divider(color: _c.borderSubtle, height: 16),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFF0F172A),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFF8B5CF6)),
            ),
            child: Text(huTrap, style: TextStyle(color: _c.accentPurple, fontSize: 11, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildU4TradeDetailCard() {
    String title = '';
    String focus = '';

    switch (_u4Trade) {
      case 'CAUSES':
        title = _tr('Underlying Cause of Christian-Muslim Conflicts', 'Sababa Walitti Bu\'iinsa Kiristaana fi Muslimaa', 'á‹¨áŠ­áˆ­áˆµá‰²á‹«áŠ•áŠ“ áˆ™áˆµáˆŠáˆ áŒáŒ­á‰µ á‹‹áŠ“ áˆ˜áŠ•áˆµáŠ¤');
        focus = _tr(
          'â€¢ PRIMARY CAUSE: Economic rivalry over control of the long-distance trade route through Zeila port connecting southwestern resources (gold, civet, ivory) to the sea.\nâ€¢ Religion functioned as an ideological banner of mobilization rather than the foundational root cause.\nâ€¢ Trade was both the engine for the rise of Muslim sultanates and vital to Christian monarchs.',
          'â€¢ Sababni bu\'uuraa dorgommii dinagdee karaa daldala buufata Zeylaa to\'achuu irratti ture.\nâ€¢ Amantiin akka meeshaa kakaasutti fayyade malee sababa ka\'umsaa isa duraa miti.\nâ€¢ Daldalli sulxaanotaafi mootota kiristaanaatiif madda dinagdee isa guddaa ture.',
          'â€¢ á‹‹áŠ“ áˆ˜áŠ•áˆµáŠ¤á¡ á‰ á‹˜á‹­áˆ‹ á‹ˆá‹°á‰¥ á‰ áŠ©áˆ á‹«áˆˆá‹áŠ• á‹¨áˆ©á‰… áŠ•áŒá‹µ áˆ˜áˆµáˆ˜áˆ­áŠ“ áŒˆá‰¢ áˆˆáˆ˜á‰†áŒ£áŒ áˆ­ á‹¨á‰°á‹°áˆ¨áŒˆ á‹¨áŠ¢áŠ®áŠ–áˆš á‰áŠ­áŠ­áˆ­ áŠ¥áŠ•áŒ‚ áˆƒá‹­áˆ›áŠ–á‰µ áŠ áˆáŠá‰ áˆ¨áˆ!\nâ€¢ áˆƒá‹­áˆ›áŠ–á‰µ áˆˆáˆ•á‹á‰¥ á‰…áˆµá‰€áˆ³áŠ“ á‹ˆá‰³á‹°áˆ­ áˆ›áˆ°á‰£áˆ°á‰¢á‹«áŠá‰µ áŠ áŒˆáˆáŒáˆáˆá¢\nâ€¢ áŠ•áŒá‹µ áˆˆáˆ±áˆáŒ£áŠ”á‰¶á‰½ áˆ˜áŠáˆ³á‰µáˆ áˆ†áŠ áˆˆáŠ­áˆ­áˆµá‰²á‹«áŠ‘ áˆ˜áŠ•áŒáˆ¥á‰µ áˆ…áˆá‹áŠ“ á‹ˆáˆ³áŠ áˆ˜áˆ áˆ¨á‰µ áŠá‰ áˆ­á¢',
        );
        break;
      case 'IFAT_ADAL':
        title = _tr('Walasma Dynasty: Founding of Ifat (1285) & Adal (1367)', 'Ka\'umsa Ifaat (1285) fi Adaal (1367)', 'á‹¨á‹‹áˆ‹áˆµáˆ› áˆ¥áˆ­á‹ˆ-áˆ˜áŠ•áŒáˆ¥á‰µá¡ á‹¨áŠ¢á‹á‰µ (1285) áŠ¥áŠ“ áŠ á‹³áˆ (1367) áˆ˜áˆ˜áˆ¥áˆ¨á‰µ');
        focus = _tr(
          'â€¢ Sultanate of Ifat: Founded in 1285 in eastern Shoa by Umar Walasma, establishing Walasma dynastic hegemony.\nâ€¢ Relocation to Adal (1367): Following devastating wars with Emperor Amde-Tsion, the Walasma clan moved southeastward to Dakar near Harar, establishing the Sultanate of Adal.\nâ€¢ Shifted capital to Harar in 1520 under Sultan Abu Bakr.',
          'â€¢ Ifaat: Bara 1285tti Umar Walaasmaatiin Shawaa bahaatti hundeeffame.\nâ€¢ Adaal (1367): Lola Amde-Tsion booda qomoon Walaasmaa gara Daakar (Harar) socho\'uun Adaal hundeesse.\nâ€¢ Bara 1520tti gara Harar magaalaa guddittii godhate.',
          'â€¢ á‹¨áŠ¢á‹á‰µ áˆ±áˆáŒ£áŠ”á‰µá¡ á‰ 1285 á‰ á‹‘áˆ˜áˆ­ á‹‹áˆ‹áˆµáˆ› á‰ áˆáˆ¥áˆ«á‰… áˆ¸á‹‹ á‰°áˆ˜áˆ áˆ¨á‰°á¢\nâ€¢ á‹¨áŠ á‹³áˆ áˆ˜áˆ˜áˆ¥áˆ¨á‰µ (1367)á¡ áŠ¨á‹“á„ á‹áˆá‹°-áŒ½á‹®áŠ• áŒ‹áˆ­ áŠ¨á‰°á‹°áˆ¨áŒˆá‹ áŒ¦áˆ­áŠá‰µ á‰ áŠ‹áˆ‹ á‹ˆá‹° á‹³áŠ«áˆ­ (áˆáˆ¨áˆ­ áŠ á‰…áˆ«á‰¢á‹«) á‰ áˆ›áˆáŒáˆáŒ áŠ á‹³áˆáŠ• áˆ˜áˆ áˆ¨á‰±á¢\nâ€¢ á‰ 1520 á‹‹áŠ“ áŠ¨á‰°áˆ›á‹áŠ• á‹ˆá‹° áˆáˆ¨áˆ­ áŠ á‹›á‹ˆáˆ©á¢',
        );
        break;
      case 'ENTREPOTS':
        title = _tr('Medieval Market Entrepots: Massawa & Zeila Routes', 'Wiirtuulee Gabaa Masawaa fi Zeylaa', 'á‹¨áˆ˜áŠ«áŠ¨áˆˆáŠ›á‹ á‹˜áˆ˜áŠ• á‹¨áŒˆá‰ á‹« áˆ›á‹•áŠ¨áˆ‹á‰µá¡ áˆáŒ½á‹‹áŠ“ á‹˜á‹­áˆ‹');
        focus = _tr(
          'â€¢ Massawa Route Entrepots: Dabarwa (political seat of the Bahre-Negash / "Ruler of the Sea") and Asmara in the northern highlands.\nâ€¢ Zeila Route Entrepots: Gandabalo, Weez-Gebeya ("Main Market"), and Wasel in the eastern interior.\nâ€¢ Traded commodities: gold, civet, ivory, wax, coffee, ironware, and imported textiles/firearms.',
          'â€¢ Karaa Masawaa: Dabarwaa (teessoo Bahre-Nagaash) fi Asmaraa wiirtuu gabaa turan.\nâ€¢ Karaa Zeylaa: Gandabaaloo, Weez-Gabaa, fi Waasel wiirtuulee gurguddoo turan.\nâ€¢ Warqee, dhiibaadduu, ilka arbaa fi meeshaaleen alaa ittiin daldalamaa turan.',
          'â€¢ á‹¨áˆáŒ½á‹‹ áˆ˜áˆµáˆ˜áˆ­ áˆ›á‹•áŠ¨áˆ‹á‰µá¡ á‹³á‰£áˆ­á‹‹ (á‹¨á‰£áˆ•áˆ¨-áŠáŒ‹áˆ½ áˆ˜á‰€áˆ˜áŒ«) áŠ¥áŠ“ áŠ áˆµáˆ˜áˆ« áŠá‰ áˆ©á¢\nâ€¢ á‹¨á‹˜á‹­áˆ‹ áˆ˜áˆµáˆ˜áˆ­ áˆ›á‹•áŠ¨áˆ‹á‰µá¡ áŒ‹áŠ•á‹³á‰£áˆŽá£ á‹Šá‹-áŒˆá‰ á‹« áŠ¥áŠ“ á‹‹áˆ°áˆ á‹‹áŠ“ á‹‹áŠ“ á‹¨á‹áˆµáŒ¥ áŒˆá‰ á‹«á‹Žá‰½ áŠá‰ áˆ©á¢\nâ€¢ á‹ˆáˆ­á‰…á£ á‹á‰£á‹µá£ á‹¨á‹áˆ†áŠ• áŒ¥áˆ­áˆµá£ áˆ°áˆ áŠ¥áŠ•á‹²áˆáˆ á‹¨á‹áŒ­ áŒ¨áˆ­á‰†á‰½áŠ“ áˆ˜áˆ£áˆªá‹«á‹Žá‰½ á‹­áŠáŒˆá‹±á‰£á‰¸á‹ áŠá‰ áˆ­á¢',
        );
        break;
      case 'QUEEN_ELLENI':
      default:
        title = _tr('15th-Century Ethio-European Contact & Queen Elleni (1512)', 'Hariiroo Awrooppaa fi Giiftii Elenii (1512)', 'á‹¨15áŠ›á‹ áŠ­/á‹˜ á‹¨áŠ¢á‰µá‹®-áŠ á‹áˆ®á“ áŒáŠ•áŠ™áŠá‰µáŠ“ áŠ•áŒáˆ¥á‰µ áŠ¥áˆŒáŠ’');
        focus = _tr(
          'â€¢ Motivated by the European Legend of Prester John and Ethiopian royal requests for technical/artisan assistance (NOT colonialism!).\nâ€¢ Queen Mother/Regent Elleni dispatched Armenian envoy Mathew (Matewos) to King Manuel I of Portugal in 1512 requesting military alliance against Adal/Ottoman expansion.\nâ€¢ Laid the diplomatic groundwork for the 1541 military expedition of Cristovao da Gama.',
          'â€¢ Oduu durii Prester John fi fedhii ogeessota Awrooppaa argachuu irratti hundaa\'e (kolonii miti!).\nâ€¢ Giiftiin Elenii bara 1512tti ergamaa Armeeniyaa Maatewoos gara Poorchugaalitti erguun walta\'iinsa waraanaa gaafatte.\nâ€¢ Kunis bu\'uura duula waraanaa Cristovao da Gama bara 1541 ta\'e.',
          'â€¢ á‰ á•áˆ¬áˆµá‰°áˆ­ áŒ†áŠ• áŠ áˆ-á‰³áˆªáŠ­áŠ“ á‹¨áŠ¢á‰µá‹®áŒµá‹« áŠáŒˆáˆ¥á‰³á‰µ á‰ áˆáˆˆáŒ‰á‰µ á‹¨á‰´áŠ­áŠ’áŠ­áŠ“ á‹¨áŒ¦áˆ­ áˆ˜áˆ£áˆªá‹« á‰£áˆˆáˆ™á‹«á‹Žá‰½ ááˆ‹áŒŽá‰µ á‹¨á‰°áˆ˜áˆ áˆ¨á‰° áŠ¥áŠ•áŒ‚ (á‹¨á‰…áŠ áŒá‹›á‰µ áŠ áˆáŠá‰ áˆ¨áˆ!)á¢\nâ€¢ áŠ•áŒáˆ¥á‰µ áŠ¥áˆŒáŠ’ á‰ 1512 áŠ áˆ­áˆ˜áŠ“á‹Šá‹áŠ• áˆ˜áˆáŠ¥áŠ­á‰°áŠ› áˆ›á‰´á‹ŽáˆµáŠ• á‹ˆá‹° á–áˆ­á‰±áŒ‹áˆ á‰ áˆ˜áˆ‹áŠ­ áŠ¨áŠ á‹³áˆ áŒ¥á‰ƒá‰µ áˆˆáˆ˜áŠ¨áˆ‹áŠ¨áˆ á‹ˆá‰³á‹°áˆ«á‹Š áŒ¥áˆáˆ¨á‰µ áŒ á‹¨á‰€á‰½á¢\nâ€¢ á‰ 1541 áˆˆáŠ­áˆ­áˆµá‰¶á‰«áŠ¦ á‹³áŒ‹áˆ› áŒ¦áˆ­ áˆ˜áˆáŒ£á‰µ áˆ˜áˆ áˆ¨á‰µ áˆ†áŠá¢',
        );
        break;
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF3B0764).withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFA855F7).withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(color: Color(0xFFC084FC), fontWeight: FontWeight.bold, fontSize: 13.5)),
          const SizedBox(height: 8),
          Text(focus, style: TextStyle(color: _c.textPrimary, fontSize: 11.5, height: 1.4)),
        ],
      ),
    );
  }

  // ===========================================================================
  // UNIT 5: EARLY 16TH TO END OF 18TH C. (GRAGN, GADAA, GONDAR & ZEMENE MESAFINT)
  // ===========================================================================
  Widget _buildUnit5Card() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFF10B981), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.auto_stories_rounded, color: Color(0xFF34D399), size: 22),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _tr(
                    'âš”ï¸ HIST 1012 Unit 5: Early 16th to End of 18th C. Gragn, Gadaa & Gondar',
                    'âš”ï¸ HIST 1012 Kutaa 5: Waraana Giraany, Sirna Gadaa fi Gondar',
                    'âš”ï¸ HIST 1012 áŠ­ááˆ 5á¡ á‹¨áŒáˆ«áŠ áŒ¦áˆ­áŠá‰µá£ á‹¨áŒ‹á‹³ áˆ¥áˆ­á‹“á‰µá£ á‹¨áŒŽáŠ•á‹°áˆ­ á‹˜áˆ˜áŠ•áŠ“ á‹˜áˆ˜áŠ áˆ˜áˆ³ááŠ•á‰µ',
                  ),
                  style: TextStyle(color: _c.textPrimary, fontWeight: FontWeight.bold, fontSize: 13),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Sub-Tab Switcher
          Row(
            children: [
              Expanded(
                child: _chip(
                  label: _tr('âš”ï¸ Gragn & Zemene Mesafint', 'âš”ï¸ Waraana Giraany & Mesafint', 'âš”ï¸ á‹¨áŒáˆ«áŠ áŒ¦áˆ­áŠá‰µáŠ“ á‹˜áˆ˜áŠ áˆ˜áˆ³ááŠ•á‰µ'),
                  isSelected: _u5Tab == 'CONFLICTS',
                  onTap: () => setState(() => _u5Tab = 'CONFLICTS'),
                  activeColor: const Color(0xFF10B981),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _chip(
                  label: _tr('ðŸ“œ Gadaa & Institutions', 'ðŸ“œ Sirna Gadaa & Bulchiinsa', 'ðŸ“œ á‹¨áŒ‹á‹³ áˆ¥áˆ­á‹“á‰µáŠ“ á‰°á‰‹áˆ›á‰µ'),
                  isSelected: _u5Tab == 'INSTITUTIONS',
                  onTap: () => setState(() => _u5Tab = 'INSTITUTIONS'),
                  activeColor: const Color(0xFF059669),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          if (_u5Tab == 'CONFLICTS') ...[
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _chip(
                    label: 'Shimbra Kure (1529) & Woina-Dega',
                    isSelected: _u5Conflict == 'SHIMBRA_KURE',
                    onTap: () => setState(() => _u5Conflict = 'SHIMBRA_KURE'),
                  ),
                  const SizedBox(width: 6),
                  _chip(
                    label: 'Mutual Exhaustion & Emir Nur',
                    isSelected: _u5Conflict == 'GRAGN_LEGACY',
                    onTap: () => setState(() => _u5Conflict = 'GRAGN_LEGACY'),
                  ),
                  const SizedBox(width: 6),
                  _chip(
                    label: 'Jesuit Mission & Susenyos (1632)',
                    isSelected: _u5Conflict == 'JESUIT_MISSION',
                    onTap: () => setState(() => _u5Conflict = 'JESUIT_MISSION'),
                  ),
                  const SizedBox(width: 6),
                  _chip(
                    label: 'Mentewab & Mikael Sehul (1769)',
                    isSelected: _u5Conflict == 'ZEMENE_MESAFINT',
                    onTap: () => setState(() => _u5Conflict = 'ZEMENE_MESAFINT'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _buildU5ConflictDetailCard(),
          ] else ...[
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _chip(
                    label: 'Gadaa System & Luba Grade',
                    isSelected: _u5Institution == 'GADAA_LUBA',
                    onTap: () => setState(() => _u5Institution = 'GADAA_LUBA'),
                  ),
                  const SizedBox(width: 6),
                  _chip(
                    label: 'Guddifachaa & Moggaasaa',
                    isSelected: _u5Institution == 'INTEGRATION',
                    onTap: () => setState(() => _u5Institution = 'INTEGRATION'),
                  ),
                  const SizedBox(width: 6),
                  _chip(
                    label: 'Fasiledes: Gondar & Closed-Door',
                    isSelected: _u5Institution == 'FASILEDES_GONDAR',
                    onTap: () => setState(() => _u5Institution = 'FASILEDES_GONDAR'),
                  ),
                  const SizedBox(width: 6),
                  _chip(
                    label: 'Enarya Mikretcho & Zara Yaqob',
                    isSelected: _u5Institution == 'SOUTHERN_POLITIES',
                    onTap: () => setState(() => _u5Institution = 'SOUTHERN_POLITIES'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _buildU5InstitutionDetailCard(),
          ],
        ],
      ),
    );
  }

  Widget _buildU5ConflictDetailCard() {
    String title = '';
    String focus = '';

    switch (_u5Conflict) {
      case 'SHIMBRA_KURE':
        title = _tr('Battle of Shimbra Kure (1529) & Woina-Dega (1543)', 'Lola Shimbra Kuree (1529) fi Wayna-Dagaa (1543)', 'á‹¨áˆºáˆá‰¥áˆ« áŠ©áˆ¬ (1529) áŠ¥áŠ“ á‹¨á‹ˆá‹­áŠ“ á‹°áŒ‹ (1543) áŒ¦áˆ­áŠá‰¶á‰½');
        focus = _tr(
          'â€¢ Battle of Shimbra Kure (1529): Imam Ahmad Gragn defeated Emperor Libne-Dingil, opening the highlands to conquest (HU exam note: 1529, NOT 1329!).\nâ€¢ Bati Del Wanbera: Daughter of Mahfuz and wife of Ahmad Gragn who gave political-military leadership and insisted on continuing campaigns.\nâ€¢ Battle of Woina-Dega (Feb 25, 1543): Emperor Gelawdewosâ€”advised by Queen Mother Seble-Wongel and aided by Portuguese musketeersâ€”defeated and killed Ahmad Gragn near Lake Tana.',
          'â€¢ Shimbra Kuree (1529): Imam Ahmad Libne-Dingil injifachuun olka\'iinsa qabate (bara 1529 malee 1329 miti!).\nâ€¢ Baatii Dambal-Wambaraa: Intala Mahfuz fi haadha warraa Ahmad kan duula waraanaa hoogganaa turte.\nâ€¢ Wayna-Dagaa (Guraandhala 25, 1543): Galaawdewos gorsa Sabla-Wangeel fi musketeerota Poorchugaaliin Ahmadiin ajjeese.',
          'â€¢ á‹¨áˆºáˆá‰¥áˆ« áŠ©áˆ¬ áŒ¦áˆ­áŠá‰µ (1529)á¡ áŠ¢áˆ›áˆ áŠ áˆ…áˆ˜á‹µ áŒáˆ«áŠ á‹“á„ áˆá‰¥áŠ-á‹µáŠ•áŒáˆáŠ• áŠ áˆ¸áŠáˆ (áˆ›áˆµá‰³á‹ˆáˆ»á¡ 1529 áŠá‹ 1329 áŠ á‹­á‹°áˆˆáˆ!)á¢\nâ€¢ á‰£á‰² á‹µáˆ á‹ˆáŠ•á‰ áˆ«á¡ á‹¨áˆ˜áˆá‰á‹ áˆáŒ…áŠ“ á‹¨áŠ áˆ…áˆ˜á‹µ áŒáˆ«áŠ áˆšáˆµá‰µ á‹¨áŠá‰ áˆ¨á‰½ á‰†áˆ«áŒ¥ áˆ˜áˆªá¢\nâ€¢ á‹¨á‹ˆá‹­áŠ“ á‹°áŒ‹ áŒ¦áˆ­áŠá‰µ (á‹¨áŠ«á‰²á‰µ 25, 1543)á¡ á‹“á„ áŒˆáˆ‹á‹á‹´á‹Žáˆµ á‰ áŠ¥á‰´áŒŒ áˆ°á‰¥áˆˆ-á‹ˆáŠ•áŒŒáˆ áˆáŠ­áˆ­áŠ“ á‰ á–áˆ­á‰±áŒ‹áˆ á‹ˆá‰³á‹°áˆ®á‰½ á‰³áŒá‹ž áŠ áˆ…áˆ˜á‹µ áŒáˆ«áŠáŠ• áŒˆá‹°áˆˆá¢',
        );
        break;
      case 'GRAGN_LEGACY':
        title = _tr('Consequences of the War & Emir Nur ibn Mujahid (1559)', 'Bu\'aa Waraanaa fi Amiir Nuur (1559)', 'á‹¨áŒ¦áˆ­áŠá‰± á‹áŒ¤á‰¶á‰½áŠ“ áŠ áˆšáˆ­ áŠ‘áˆ­ áŠ¢á‰¥áŠ• áˆ™áŒƒáˆ‚á‹µ (1559)');
        focus = _tr(
          'â€¢ Mutual Exhaustion: Both the Christian Kingdom and Adal were completely depleted of wealth and military manpower (stating the Christian kingdom emerged stronger is FALSE!).\nâ€¢ Power Vacuum: Paved the way for the large-scale Oromo population movement throughout the Horn.\nâ€¢ Emir Nur ibn Mujahid: Successor of Gragn who defeated and killed Emperor Gelawdewos at Fatagar in 1559 and constructed the famous protective walled Jegol around Harar.',
          'â€¢ Lamaan isaaniyyuu waan laafaniif (mootummaan kiristaanaa cimee ba\'e jechuun SOBA!) sochiin uummata Oromoo saffise.\nâ€¢ Amiir Nuur bara 1559tti Galaawdewos ajjeese; dallaa Jaagol Harar ijaare.',
          'â€¢ áˆáˆˆá‰±áˆ áŠƒá‹­áˆŽá‰½ á‰ áŠ¨áá‰°áŠ› áˆáŠ”á‰³ á‰°á‹³áŠ¨áˆ™ (á‹¨áŠ­áˆ­áˆµá‰²á‹«áŠ• áˆ˜áŠ•áŒáˆ¥á‰µ áŒ áŠ•áŠ­áˆ® á‹ˆáŒ£ á‹¨áˆšáˆˆá‹ á‹áˆ¸á‰µ áŠá‹!)á¤ á‹­áˆ…áˆ áˆˆáŠ¦áˆ®áˆž áˆ•á‹á‰¥ áŠ¥áŠ•á‰…áˆµá‰ƒáˆ´ áˆá‰¹ áˆáŠ”á‰³ áˆáŒ áˆ¨á¢\nâ€¢ áŠ áˆšáˆ­ áŠ‘áˆ­ áŠ¢á‰¥áŠ• áˆ™áŒƒáˆ‚á‹µ á‰ 1559 á‹“á„ áŒˆáˆ‹á‹á‹´á‹ŽáˆµáŠ• áŒˆá‹°áˆˆá¤ á‹¨áˆáˆ¨áˆ­áŠ• á‹¨áŒ€áŒŽáˆ áŒáŠ•á‰¥áˆ áŠ áŠáŒ¸á¢',
        );
        break;
      case 'JESUIT_MISSION':
        title = _tr('Jesuit Mission (1557) & Susenyos\'s Abdication (1632)', 'Ergama Jesuit (1557) fi Gadhiifama Susinyoos (1632)', 'á‹¨áŠ¢á‹¨áˆ±áˆ³á‹á‹«áŠ• á‰°áˆá‹•áŠ® (1557) áŠ¥áŠ“ á‹¨áˆ±áˆµáŠ•á‹®áˆµ á‹™á‹áŠ• áˆ˜áˆá‰€á‰… (1632)');
        focus = _tr(
          'â€¢ 1557 Jesuit Mission: Led by Andre de Oviedo to convert Ethiopia from Monophysite/Miaphysite Orthodoxy to Dyophysite Catholicism.\nâ€¢ Emperor Ze-Dingil: First monarch to secretly convert to Roman Catholicism.\nâ€¢ Emperor Susenyos: Publicly proclaimed Catholicism state religion in 1622 under Patriarch Afonso Mendes; faced relentless popular, noble, and peasant rebellions.\nâ€¢ 1632 Abdication: After massive casualties at the Battle of Denqez, Susenyos reinstated Orthodoxy and abdicated to his son Fasiledes.',
          'â€¢ Ergamni Jesuit 1557 Kaatolikii babal\'isuuf yaale; Ze-Dingil dhoksaan jijjiirame.\nâ€¢ Susinyoos 1622tti Kaatolikii amantii mootummaa taasise; fincilli bal\'aan dhiiga dhangalaase.\nâ€¢ Bara 1632tti Ortodoksii deebisee ilma isaa Faasiiladasitti taayitaa dabarsee gadhiise.',
          'â€¢ á‹¨1557á‰± á‰°áˆá‹•áŠ® á‰ áŠ áŠ•á‹µáˆ¬ á‹° áŠ¦á‰¬á‹¶ á‰°áˆ˜áˆ­á‰¶ áˆ˜áŒ£á¤ á‹˜-á‹µáŠ•áŒáˆ á‰ á‹µá‰¥á‰… á‰°áŒ áˆ˜á‰€á¢\nâ€¢ áˆ±áˆµáŠ•á‹®áˆµ á‰ 1622 áŠ«á‰¶áˆŠáŠ­áŠ• á‹¨áˆ˜áŠ•áŒáˆ¥á‰µ áˆƒá‹­áˆ›áŠ–á‰µ áŠ á‹°áˆ¨áŒˆá¤ á‹­áˆ…áˆ áŠ¨áá‰°áŠ› á‹¨áˆ•á‹á‰¥áŠ“ á‹¨áˆ˜áŠ³áŠ•áŠ•á‰µ áŠ áˆ˜áŒ½ áŠ áˆµáŠ¨á‰°áˆˆá¢\nâ€¢ á‰ 1632 á‰ áˆáˆ°áˆ°á‹ á‹°áˆ á‹¨á‰°áŒ¸áŒ¸á‰±á‰µ áˆ±áˆµáŠ•á‹®áˆµ áŠ¦áˆ­á‰¶á‹¶áŠ­áˆµáŠ• áˆ˜áˆáˆ°á‹ á‹™á‹áŠ‘áŠ• áˆˆáˆáŒƒá‰¸á‹ á‹áˆ²áˆˆá‹°áˆµ áŠ áˆµáˆ¨áŠ¨á‰¡á¢',
        );
        break;
      case 'ZEMENE_MESAFINT':
      default:
        title = _tr('Empress Mentewab & Ras Mikael Sehul (1769â€“1855)', 'Giiftii Mintiwab fi Ras Mikaa\'el Sihuul (1769)', 'áŠ¥á‰´áŒŒ áˆáŠ•á‰µá‹‹á‰¥á£ áˆ«áˆµ áˆšáŠ«áŠ¤áˆ áˆµáˆ‘áˆáŠ“ á‹˜áˆ˜áŠ áˆ˜áˆ³ááŠ•á‰µ (1769â€“1855)');
        focus = _tr(
          'â€¢ Empress Mentewab: Dominated Gondarine politics (1728â€“1768); invited Ras Mikael Sehul of Tigray to counter Queen Mother Wubit Amito and the Wollo Oromo court nobility.\nâ€¢ 1769 Coup: Ras Mikael Sehul deposed and assassinated King Iyoas in 1769, marking the formal beginning of the Zemene Mesafint ("Era of the Princes").\nâ€¢ Key Features: Weak puppet emperors, autonomous regional warlords (mesafint), and Yejju Oromo hegemony (the Warra Sheh dynasty), but NOT complete abolition of the monarchy.',
          'â€¢ Giiftiin Mintiwab dhiibbaa Wuubit Amitoo qolachuuf Ras Mikaa\'el Sihuul waamte.\nâ€¢ Mikaa\'el Sihuul 1769tti Mooticha Iyo\'aas ajjeesuun Zemene Mesafint eegalchiise.\nâ€¢ Barri kun mootota dadhaboo, aanga\'oota kutaalee, fi olaantummaa Warra Sheeh (Yajjuu) kan qabu ture.',
          'â€¢ áŠ¥á‰´áŒŒ áˆáŠ•á‰µá‹‹á‰¥ (1728â€“1768) á‹¨á‹ˆá‰¢á‰µ áŠ áˆšá‰¶áŠ•áŠ“ á‹¨á‹ˆáˆŽ áŠ¦áˆ®áˆžáŠ• á‰°áŒ½á‹•áŠ– áˆˆáˆ˜áŒá‰³á‰µ áˆ«áˆµ áˆšáŠ«áŠ¤áˆ áˆµáˆ‘áˆáŠ• áŒ áˆ©á¢\nâ€¢ áˆ«áˆµ áˆšáŠ«áŠ¤áˆ á‰ 1769 áŠ•áŒ‰áˆ¥ áŠ¢á‹®áŠ áˆµáŠ• á‰ áˆ›áˆµáŒˆá‹°áˆ á‹˜áˆ˜áŠ áˆ˜áˆ³ááŠ•á‰µáŠ• áŒ€áˆ˜áˆ©á¢\nâ€¢ á‹˜áˆ˜áŠ‘ á‰ á‹­áˆµáˆ™áˆ‹ áŠáŒˆáˆ¥á‰³á‰µá£ á‰ áŠ­áˆáˆ‹á‹Š áˆ˜áˆ³ááŠ•á‰µáŠ“ á‰ á‹¨áŒ (á‹ˆáˆ¨ áˆ¼áˆ…) á‹¨á‰ áˆ‹á‹­áŠá‰µ á‹¨áˆšá‰³á‹ˆá‰… áŠ¥áŠ•áŒ‚ á‹˜á‹á‹± áˆáŒ½áˆž áŠ áˆá‰°áˆ»áˆ¨áˆá¢',
        );
        break;
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF064E3B).withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF10B981).withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(color: Color(0xFF34D399), fontWeight: FontWeight.bold, fontSize: 13.5)),
          const SizedBox(height: 8),
          Text(focus, style: TextStyle(color: _c.textPrimary, fontSize: 11.5, height: 1.4)),
        ],
      ),
    );
  }

  Widget _buildU5InstitutionDetailCard() {
    String title = '';
    String focus = '';

    switch (_u5Institution) {
      case 'GADAA_LUBA':
        title = _tr('Oromo Gadaa Democratic System & The Luba Grade', 'Sirna Gadaa Oromoo fi Sadarkaa Luubaa', 'á‹¨áŠ¦áˆ®áˆž á‹¨áŒ‹á‹³ á‹²áˆžáŠ­áˆ«áˆ²á‹«á‹Š áˆ¥áˆ­á‹“á‰µáŠ“ á‹¨áˆ‰á‰£ á‹°áˆ¨áŒƒ');
        focus = _tr(
          'â€¢ Structural Principles: Democratic 8-year periodic succession, elected leadership, and institutional power-sharingâ€”leadership is NEVER for life!\nâ€¢ Luba Grade (ages 41â€“48): The governing council of the Gadaa system; its elected members administer the community for exactly 8 years under the Abba Gadaa.\nâ€¢ Chaffe Assembly: The national legislative and judicial assembly where laws (seera) were proclaimed.',
          'â€¢ Sirni Gadaa waggaa 8n aangoo nagaan walharkaa fuudhuu fi qoodiinsa aangoo qaba â€” gonkumaa aangoo umurii guutuu miti!\nâ€¢ Sadarkaan Luubaa (waggaa 41â€“48): Sadarkaa mootummaa fi bulchiinsa Gadaa ta\'ee Abbaa Gadaatiin durfama.\nâ€¢ Gumii Chaffee: Yaa\'ii seera baasuu fi murtii kennu isa olaanaadha.',
          'â€¢ á‹¨áŒ‹á‹³ áˆ¥áˆ­á‹“á‰µ á‰ á‹¨ 8 á‹“áˆ˜á‰± á‰ áˆ°áˆ‹áˆ›á‹Š áˆ˜áŠ•áŒˆá‹µ áˆ¥áˆáŒ£áŠ• á‹¨áˆšá‰°áˆ‹áˆˆáá‰ á‰µáŠ“ á‹¨áˆáˆ­áŒ« áŠ áˆ˜áˆ«áˆ­ á‹«áˆˆá‹ áˆ¥áˆ­á‹“á‰µ áŠá‹ â€” á‹¨á‹•á‹µáˆœ áˆáŠ­ áŠ áˆ˜áˆ«áˆ­ áˆáŒ½áˆž á‹¨áˆˆáˆ!\nâ€¢ á‹¨áˆ‰á‰£ á‹°áˆ¨áŒƒ (áŠ¨41â€“48 á‹“áˆ˜á‰µ)á¡ á‰ áŠ á‰£ áŒ‹á‹³ á‹¨áˆšáˆ˜áˆ«á‹áŠ“ áˆ˜áŠ•áŒáˆ¥á‰±áŠ• áˆˆ8 á‹“áˆ˜á‰³á‰µ á‹¨áˆšá‹«áˆµá‰°á‹³á‹µáˆ¨á‹ á‹¨áˆ¥áˆ« áŠ áˆµáˆáŒ»áˆš áŠ¥áˆ­áŠ¨áŠ• áŠá‹á¢\nâ€¢ á‹¨áŒ¨áŒ áŠ á‰£áˆ‹á‰µ áˆ•áŒ á‹¨áˆšá‹«á‹ˆáŒ¡á‰ á‰µáŠ“ áá‰µáˆ• á‹¨áˆšáˆ°áŒ¡á‰ á‰µ áŒ á‰…áˆ‹á‹­ áŒ‰á‰£áŠ¤ áŠá‹á¢',
        );
        break;
      case 'INTEGRATION':
        title = _tr('Oromo Integration Institutions: Guddifachaa & Moggaasaa', 'Tooftaalee Walitti-Makinsa Oromoo: Guddifachaa fi Moggaasaa', 'á‹¨áŠ¦áˆ®áˆž á‹áˆ…á‹°á‰µ áˆ¥áˆ­á‹“á‰¶á‰½á¡ áŒ‰á‹²áˆá‰»áŠ“ áˆžáŒˆáˆ³');
        focus = _tr(
          'â€¢ Guddifachaa: Individual or child adoption granting the adopted child full inheritance, family rights, and social status.\nâ€¢ Moggaasaa: Clan adoption into an Oromo gosa (clan) through solemn oath-taking, integrating whole non-Oromo communities.\nâ€¢ Bidirectional Dynamics: Resulted in deep cultural and linguistic exchange, mutual enrichment, and enduring inter-ethnic cohesion.',
          'â€¢ Guddifachaa: Mucaa/nama dhuunfaa gosaan guddisuu fi mirga dhaalaa guutuu kennuudha.\nâ€¢ Moggaasaa: Gosa guutuu gara gosa Oromootti kakuun makuu mirga lammiummaa guutuu qabuudha.\nâ€¢ Kunis jijjiirraa aadaa fi afaanii gabbise.',
          'â€¢ áŒ‰á‹²áˆá‰»á¡ á‹¨áˆ•áƒáŠ• á‹ˆá‹­áˆ á‹¨áŒáˆˆáˆ°á‰¥ áˆ›á‹°áŒŽ áˆ²áˆ†áŠ• áŠ¥áŠ©áˆ á‹¨á‹áˆ­áˆµáŠ“ á‹¨á‰¤á‰°áˆ°á‰¥ áˆ˜á‰¥á‰µ á‹­áˆ°áŒ£áˆá¤\nâ€¢ áˆžáŒˆáˆ³á¡ áˆ™áˆ‰ áŒŽáˆ£áŠ• á‰ áˆ›áˆ…á‰ áˆ«á‹Š á‰ƒáˆˆ-áˆ˜áˆáˆ‹ á‹ˆá‹° áŠ¦áˆ®áˆž áŒŽáˆ³ á‰ áˆ›áŠ«á‰°á‰µ áŠ¥áŠ©áˆ á‹œáŒáŠá‰µ áˆ˜áˆµáŒ á‰µ áŠá‹á¢\nâ€¢ á‹­áˆ…áˆ á‹¨áŒ‹áˆ« á‰£áˆ…áˆ‹á‹ŠáŠ“ á‰‹áŠ•á‰‹á‹Š áˆ˜áˆµá‰°áŒ‹á‰¥áˆ­áŠ• áŠ á‹³á‰¥áˆ¯áˆá¢',
        );
        break;
      case 'FASILEDES_GONDAR':
        title = _tr('Emperor Fasiledes: Gondar Capital & Closed-Door Policy', 'Faasiiladas: Magaalaa Gondar fi Imaammata Cufaa', 'á‹“á„ á‹áˆ²áˆˆá‹°áˆµá¡ á‹¨áŒŽáŠ•á‹°áˆ­ áŠ¨á‰°áˆ›áŠ“ á‹¨á‹áŒ-á‰ áˆ­ á–áˆŠáˆ² (1632â€“1667)');
        focus = _tr(
          'â€¢ Restored Orthodoxy & Expelled Jesuits: Ascended the throne in 1632, immediately restoring Orthodox Tewahedo Christianity and expelling Catholic Jesuits.\nâ€¢ Gondar Permanent Capital (1636): Founded Gondar in 1636, ending centuries of mobile tent capitals and initiating magnificent stone castle construction (Fasil Ghebbi).\nâ€¢ Royal Prison at Amba Wahni: Established Amba Wahni for royal prince confinement.\nâ€¢ Closed-Door Policy: Formed diplomatic ties with Yemen, Swahili, and coastal Muslim leaders to bar Europeans from entering Ethiopia.',
          'â€¢ 1632tti Ortodoksii deebise, ergoota Jesuit biyyaa baase.\nâ€¢ Bara 1636tti Gondar akka magaalaa guddittiitti hundeesse, galma Fasil Ghebbi ijaare.\nâ€¢ Mana hidhaa moototaa gara Amba Wahniitti jijjiire.\nâ€¢ Awrooppaanonni akka hin seenne Imaammata Balbala Cufaa (Closed-Door Policy) hojiirra oolche.',
          'â€¢ á‰ 1632 áŠ¦áˆ­á‰¶á‹¶áŠ­áˆµ á‰°á‹‹áˆ•á‹¶áŠ• áˆ˜áˆˆáˆ°á¤ á‹¨áŠ«á‰¶áˆŠáŠ­ áŠ¢á‹¨áˆ±áˆ³á‹á‹«áŠ• áˆšáˆµá‹®áŠ“á‹á‹«áŠ•áŠ• áŠ á‰£áˆ¨áˆ¨á¢\nâ€¢ á‰ 1636 áŒŽáŠ•á‹°áˆ­áŠ• á‰‹áˆš á‹‹áŠ“ áŠ¨á‰°áˆ› áŠ á‹µáˆ­áŒŽ áˆ˜áˆ áˆ¨á‰°á£ á‹¨á‹áˆ²áˆ áŒá‰¢áŠ• á‰¤á‰°-áˆ˜áŠ•áŒáˆ¥á‰³á‰µ áŒˆáŠá‰£á¢\nâ€¢ á‹¨áˆá‹‘áˆ‹áŠ•áŠ• áŠ¥áˆµáˆ­ á‰¤á‰µ á‹ˆá‹° áŠ áˆá‰£ á‹‹áˆ…áŠ’ áŠ á‹›á‹ˆáˆ¨á¢\nâ€¢ áŠ á‹áˆ®á“á‹á‹«áŠ• á‹ˆá‹° áŠ¢á‰µá‹®áŒµá‹« áŠ¥áŠ•á‹³á‹­áŒˆá‰¡ á‹¨á‹áŒ-á‰ áˆ­ á–áˆŠáˆ²áŠ• (Closed-Door Policy) áŠ á‹ˆáŒ€á¢',
        );
        break;
      case 'SOUTHERN_POLITIES':
      default:
        title = _tr('Southern Polities: Mikretcho & Zara Ya\'iqob\'s "Hatata"', 'Mootummoota Kibbaa fi "Hatata" Zara Ya\'iqob', 'á‹¨á‹°á‰¡á‰¥ áˆ˜áŠ•áŒáˆ¥á‰³á‰µ áˆšáŠ­áˆ¬á‰µá‰¾áŠ“ á‹¨á‹˜áˆ­á‹“ á‹«á‹•á‰†á‰¥ "áˆá‰°á‰³"');
        focus = _tr(
          'â€¢ Enarya and Kafa: In these southwestern kingdoms, executive and legislative governance rested with the Mikretcho (council of state advisors), which effectively checked the monarch\'s power.\nâ€¢ Zara Ya\'iqob (1599â€“1692): Renowned Ethiopian philosopher who authored the seminal rationalist treatise "Hatata" ("Inquiry"), championing rational skepticism, religious tolerance, and universal human equality.',
          'â€¢ Inaariyaa fi Kafaa keessatti aangoon dhugaa mana-marii gorsitootaa kan ta\'e Mikretcho harka ture.\nâ€¢ Jaarraa 17ffaatti barreeffama falaasamaa "Hatata" (Qorannoo Sammuu) kan barreesse falaasama beekamaa Zara Ya\'iqob ture.',
          'â€¢ á‰ áŠ¤áŠ“áˆ­á‹«áŠ“ á‰ áŠ«á‹ áˆ˜áŠ•áŒáˆ¥á‰³á‰µ á‹áˆµáŒ¥ á‰µáŠ­áŠ­áˆˆáŠ›á‹ á‹¨áˆ¥áˆáŒ£áŠ• áˆ›áˆ˜áŒ£áŒ áŠ› á‰ áˆšáŠ­áˆ¬á‰µá‰¾ (á‹¨áˆáŠ­áˆ­ á‰¤á‰µ áŠ á‰£áˆ‹á‰µ) áŠ¥áŒ… áŠá‰ áˆ­á¢\nâ€¢ á‰ 17áŠ›á‹ áˆ˜á‰¶ áŠ­ááˆˆ á‹˜áˆ˜áŠ• áˆáŠ­áŠ•á‹«á‰³á‹Š áˆáˆ­áˆáˆ­áŠ•áŠ“ áŠ¥áŠ©áˆáŠá‰µáŠ• á‹¨áˆ°á‰ áŠ¨á‹áŠ• "áˆá‰°á‰³" á‹¨á‰°áˆ°áŠ˜á‹áŠ• á‹¨ááˆáˆµááŠ“ á‹µáˆ­áˆ°á‰µ á‹¨áŒ»áˆá‹ áˆáˆ‹áˆµá‹á‹ á‹˜áˆ­á‹“ á‹«á‹•á‰†á‰¥ áŠá‹á¢',
        );
        break;
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF042F2E).withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF14B8A6).withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(color: _c.accentCyan, fontWeight: FontWeight.bold, fontSize: 13.5)),
          const SizedBox(height: 8),
          Text(focus, style: TextStyle(color: _c.textPrimary, fontSize: 11.5, height: 1.4)),
        ],
      ),
    );
  }

  // ===========================================================================
  // UNIT 6: 1800 TO 1941 (UNIFICATION, MODERNIZATION, ADWA & RESISTANCE)
  // ===========================================================================
  Widget _buildUnit6Card() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFEF4444), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.military_tech_rounded, color: Color(0xFFF87171), size: 22),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _tr(
                    'ðŸ‘‘ HIST 1012 Unit 6: 1800â€“1941 Unification, Modernization & Adwa',
                    'ðŸ‘‘ HIST 1012 Kutaa 6: Tokkummaa, Ammayyeessuu & Lola Adwaa',
                    'ðŸ‘‘ HIST 1012 áŠ­ááˆ 6á¡ áŠ áŠ•á‹µáŠá‰µá£ á‹˜áˆ˜áŠ“á‹ŠáŠá‰µá£ á‹¨áŠ á‹µá‹‹ á‹µáˆáŠ“ á‹¨áŒ£áˆŠá‹«áŠ• á‹ˆáˆ¨áˆ«',
                  ),
                  style: TextStyle(color: _c.textPrimary, fontWeight: FontWeight.bold, fontSize: 13),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Sub-Tab Switcher
          Row(
            children: [
              Expanded(
                child: _chip(
                  label: _tr('ðŸ‘‘ 19th C. Trade & Unification', 'ðŸ‘‘ Daldala & Tokkummaa', 'ðŸ‘‘ á‹¨19áŠ›á‹ áŠ­/á‹˜ áŠ•áŒá‹µáŠ“ áŠ áŠ•á‹µáŠá‰µ'),
                  isSelected: _u6Tab == 'UNIFICATION',
                  onTap: () => setState(() => _u6Tab = 'UNIFICATION'),
                  activeColor: const Color(0xFFEF4444),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _chip(
                  label: _tr('ðŸ›¡ï¸ Resistance & Occupation', 'ðŸ›¡ï¸ Qabsoo & Xaaliyaanii', 'ðŸ›¡ï¸ á‹áˆŽá‰½á£ áŠ á‹µá‹‹áŠ“ á‹ˆáˆ¨áˆ«'),
                  isSelected: _u6Tab == 'BATTLES_RESISTANCE',
                  onTap: () => setState(() => _u6Tab = 'BATTLES_RESISTANCE'),
                  activeColor: const Color(0xFFDC2626),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          if (_u6Tab == 'UNIFICATION') ...[
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _chip(
                    label: '5 Gibe Monarchies & Trade',
                    isSelected: _u6Unification == 'GIBE_TRADE',
                    onTap: () => setState(() => _u6Unification = 'GIBE_TRADE'),
                  ),
                  const SizedBox(width: 6),
                  _chip(
                    label: 'Kasa Hailu: 4 Battles (1852-55)',
                    isSelected: _u6Unification == 'KASA_HAILU',
                    onTap: () => setState(() => _u6Unification = 'KASA_HAILU'),
                  ),
                  const SizedBox(width: 6),
                  _chip(
                    label: 'Tewodros II: Gafat & Maqdela',
                    isSelected: _u6Unification == 'TEWODROS_GAFAT',
                    onTap: () => setState(() => _u6Unification = 'TEWODROS_GAFAT'),
                  ),
                  const SizedBox(width: 6),
                  _chip(
                    label: 'Menelik Expansion: Embabo & Qalad',
                    isSelected: _u6Unification == 'MENELIK_EXPANSION',
                    onTap: () => setState(() => _u6Unification = 'MENELIK_EXPANSION'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _buildU6UnificationDetailCard(),
          ] else ...[
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _chip(
                    label: 'Yohannes IV & Hewett Treaty',
                    isSelected: _u6Resistance == 'YOHANNES_HEWETT',
                    onTap: () => setState(() => _u6Resistance = 'YOHANNES_HEWETT'),
                  ),
                  const SizedBox(width: 6),
                  _chip(
                    label: 'Wuchale Art. XVII & Adwa (1896)',
                    isSelected: _u6Resistance == 'WUCHALE_ADWA',
                    onTap: () => setState(() => _u6Resistance = 'WUCHALE_ADWA'),
                  ),
                  const SizedBox(width: 6),
                  _chip(
                    label: 'Lij Iyasu Reforms (1913â€“16)',
                    isSelected: _u6Resistance == 'LIJ_IYASU',
                    onTap: () => setState(() => _u6Resistance = 'LIJ_IYASU'),
                  ),
                  const SizedBox(width: 6),
                  _chip(
                    label: 'Fascist Italian Occupation (1936â€“41)',
                    isSelected: _u6Resistance == 'FASCIST_OCCUPATION',
                    onTap: () => setState(() => _u6Resistance = 'FASCIST_OCCUPATION'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _buildU6ResistanceDetailCard(),
          ],
        ],
      ),
    );
  }

  Widget _buildU6UnificationDetailCard() {
    String title = '';
    String focus = '';

    switch (_u6Unification) {
      case 'GIBE_TRADE':
        title = _tr('5 Gibe Oromo Monarchies & Long-Distance Trade', 'Mootummoota Gibee Shananii fi Daldala', 'áŠ áˆáˆµá‰± á‹¨áŒŠá‰¤ áŠ¦áˆ®áˆž áˆ˜áŠ•áŒáˆ¥á‰³á‰µáŠ“ á‹¨áˆ©á‰… áŠ•áŒá‹µ');
        focus = _tr(
          'â€¢ Five Gibe Monarchies: Limmu-Enarya (earliest, founded by Bofo/Abba Gomol; peak under Ibsa/Abba Bagibo), Gumaa, Gomma, Jimma (Abba Jifar I), and Gera.\nâ€¢ Leeqaa-Naqamtee: Founded in Wollega by Bakaree Godana.\nâ€¢ Merchant Networks: Jabarti (northern Muslim merchants) and Afqala (southwestern Oromo Muslim merchants).\nâ€¢ Currencies: Amole (salt bars from Afar) and Austrian Maria Theresa Thalers (MTT).',
          'â€¢ Mootummoota Gibee shanan: Limmu-Inaariyaan ishee jalqabaa (Bofoo hundeesse, Ibsaan badhaate), Gumaa, Gommaa, Jimmaa, Geraa.\nâ€¢ Leeqaa-Naqamtee Bakaree Godanaatiin hundeeffame.\nâ€¢ Daldaltootni: Jabaartii (kaaba) fi Afqalaa (kibba-lixaa); sharafni Amoolee fi MTT turan.',
          'â€¢ áŠ áˆáˆµá‰± á‹¨áŒŠá‰¤ áˆ˜áŠ•áŒáˆ¥á‰³á‰µá¡ áˆŠáˆ™-áŠ¤áŠ“áˆ­á‹« (á‹¨áˆ˜áŒ€áˆ˜áˆªá‹«á‹‹á£ á‰ á‰¦áŽ á‰°áˆ˜áˆ áˆ¨á‰°á‰½á£ á‰ áŠ¢á‰¥áˆ³ á‰ áˆˆáŒ¸áŒˆá‰½)á£ áŒ‰áˆ›á£ áŒŽáˆ›á£ áŒ…áˆ›á£ áŒˆáˆ«á¢\nâ€¢ á‹¨áˆŒá‰ƒ-áŠá‰€áˆá‰´ áˆ˜áŠ•áŒáˆ¥á‰µ á‰ á‰£áŠ«áˆ¬ áŒŽá‹³áŠ“ á‰°áˆ˜áˆ áˆ¨á‰°á¢\nâ€¢ á‹‹áŠ“ áŠáŒ‹á‹´á‹Žá‰½á¡ áŒ€á‰ áˆ­á‰² (áˆ°áˆœáŠ•) áŠ¥áŠ“ áŠ áá‰€áˆ‹ (á‹°á‰¡á‰¥-áˆá‹•áˆ«á‰¥)á¤ áˆ˜áŒˆá‰ á‹«á‹«á¡ áŠ áˆžáˆŒ áŒ¨á‹áŠ“ áˆ›áˆªá‹« á‰´áˆ¬á‹› (MTT)á¢',
        );
        break;
      case 'KASA_HAILU':
        title = _tr('Kasa Hailu\'s 4 Battles Ending Zemene Mesafint (1852â€“1855)', 'Lolawwan 4 Kasaa Haayiluu (1852â€“1855)', 'á‹¨áŠ«áˆ³ áŠƒá‹­áˆ‰ 4 á‹ˆáˆ³áŠ áŒ¦áˆ­áŠá‰¶á‰½ (1852â€“1855)');
        focus = _tr(
          'â€¢ Gur Amba (Nov 1852): Defeated Dejjazmach Goshu Zewde of Gojjam.\nâ€¢ Gorgora Bichen/Togusa (Apr 1853): Defeated 4 allied Yejju generals under Birru Aligaz.\nâ€¢ Ayshal (June 1853): Decisively crushed the last Yejju regent Ras Ali II.\nâ€¢ Derasge (Feb 8, 1855): Defeated Dejjazmach Wube of Tigray and Semien; crowned Emperor Tewodros II the following day.',
          'â€¢ Gur Ambaa (Sadaasa 1852): Goshuu Zawdee mo\'e.\nâ€¢ Gorgoraa Bican/Xoogusaa (Ebla 1853): Birruu Aliigaaz mo\'e.\nâ€¢ Ayshaal (Waxabajjii 1853): Ras Alii 2ffaa mo\'e.\nâ€¢ Daraasgee (Guraandhala 8, 1855): Dejjazmach Wubee mo\'ee Teewodroos 2ffaa jedhamee muudame.',
          'â€¢ áŒ‰áˆ­ áŠ áˆá‰£ (áˆ…á‹³áˆ­ 1852)á¡ á‹¨áŒŽáŒƒáˆ™áŠ• á‹°áŒƒá‹áˆ›á‰½ áŒŽáˆ¹ á‹˜á‹á‹´áŠ• áŠ áˆ¸áŠáˆá¢\nâ€¢ áŒŽáˆ­áŒŽáˆ« á‰¢á‰¸áŠ•/áŒ¦áŒ‰áˆ³ (áˆšá‹«á‹á‹« 1853)á¡ á‰¥áˆ© á‹“áˆŠáŒ‹á‹áŠ• áŠ áˆ¸áŠáˆá¢\nâ€¢ áŠ á‹­áˆ»áˆ (áˆ°áŠ” 1853)á¡ á‹¨á‹¨áŒáŠ• áˆ«áˆµ á‹“áˆŠ 2áŠ›áŠ• á‹µáˆ áŠ á‹°áˆ¨áŒˆá¢\nâ€¢ á‹°áˆ«áˆµáŒŒ (á‹¨áŠ«á‰²á‰µ 8, 1855)á¡ á‹°áŒƒá‹áˆ›á‰½ á‹á‰¤áŠ• áŠ áˆ¸áŠ•áŽ á‰ áˆ›áŒáˆµá‰± á‹“á„ á‰´á‹Žá‹µáˆ®áˆµ 2áŠ› á‰°á‰¥áˆŽ áŠáŒˆáˆ á¢',
        );
        break;
      case 'TEWODROS_GAFAT':
        title = _tr('Tewodros II: Modernization at Gafat & Maqdela (1868)', 'Teewodroos 2ffaa: Gaafaat fi Maqdalaa (1868)', 'á‹“á„ á‰´á‹Žá‹µáˆ®áˆµ 2áŠ›á¡ áŒ‹á‹á‰µáŠ“ áˆ˜á‰…á‹°áˆ‹ (1868)');
        focus = _tr(
          'â€¢ Defeat at Dabarki (1848): Confrontation with Egyptian artillery convinced Tewodros of the urgent necessity for modern weapons.\nâ€¢ Gafat Industrial Complex: Compelled European missionaries to cast indigenous artillery, including the massive mortar "Sebastopol".\nâ€¢ Diplomatic Rift & Napier Expedition: Following imprisonment of Consul Cameron, Sir Robert Napier\'s British expedition breached Maqdela.\nâ€¢ Death by Suicide (April 13, 1868): Tewodros committed suicide on Easter Monday to deny the British the trophy of capturing him alive.',
          'â€¢ Lola Dabaarkii (1848) irratti waraana Gibxiin mo\'amuun teeknooloojii waraanaa akka barbaadu agarsiise.\nâ€¢ Gaafaatitti madaafa "Sebastopol" hojjechiise.\nâ€¢ Lola Aroogee booda Sir Robert Napier Maqdalaatti dhufe; Teewodroos Ebla 13, 1868tti of ajjeese.',
          'â€¢ á‰ 1848 á‰ á‹°á‰£áˆ­áŠª áŒ¦áˆ­áŠá‰µ á‰ áŒá‰¥áŒ½ áˆ˜á‹µá áˆ˜áˆ¸áŠá‰ á‹˜áˆ˜áŠ“á‹Š á‰´áŠ­áŠ–áˆŽáŒ‚ áŠ¥áŠ•á‹°áˆšá‹«áˆµáˆáˆáŒˆá‹ áŠ áˆ³áˆ˜áŠá‹á¢\nâ€¢ á‰ áŒ‹á‹á‰µ "áˆ´á‰£áˆµá‰¶á–áˆ" á‹¨á‰°áˆ°áŠ˜á‹áŠ• á‰³áˆ‹á‰… áˆ˜á‹µá áŠ áˆ áˆ«á¢\nâ€¢ á‰ áŠ¥áŠ•áŒáˆŠá‹ á‰†áŠ•áˆµáˆ áŠ«áˆœáˆ®áŠ• áˆ˜á‰³áˆ°áˆ­ áˆáŠ­áŠ•á‹«á‰µ á‰ áŠ“á’á‹¨áˆ­ á‹¨á‰°áˆ˜áˆ«á‹ áŒ¦áˆ­ áŠ áˆ®áŒŒ áˆ‹á‹­ á‹µáˆ áŠ«á‹°áˆ¨áŒˆ á‰ áŠ‹áˆ‹á£ á‰´á‹Žá‹µáˆ®áˆµ áˆšá‹«á‹á‹« 13, 1868 áˆ˜á‰…á‹°áˆ‹ áˆ‹á‹­ áˆ«áˆ±áŠ• áŠ áŒ á‹á¢',
        );
        break;
      case 'MENELIK_EXPANSION':
      default:
        title = _tr('Menelik II: Battle of Embabo & Territorial Expansion', 'Babal\'ina Minilik 2ffaa fi Lola Imbaaboo', 'á‹¨á‹³áŒáˆ›á‹Š áˆáŠ’áˆáŠ­ áŒá‹›á‰µ áˆ›áˆµá‹á‹á‰µáŠ“ á‹¨áŠ¤áˆá‰£á‰¦ áŒ¦áˆ­áŠá‰µ');
        focus = _tr(
          'â€¢ Battle of Embabo (June 6, 1882): Menelik defeated Negus Tekle-Haymanot of Gojjam, winning Shoan hegemony over the southwestern trade routes.\nâ€¢ Peaceful Submissions: Regions submitting without armed conflict (e.g. Jimma Abba Jifar II, Leeqaa) retained internal autonomy paying fixed Qurt-Gibbir.\nâ€¢ Armed Resistance: Areas mounting fierce resistance (Arssi at Azule 1886, Harar at Chalanqo 1887, Wolayta 1894, Kafa 1897) were subjected to the Naftegna-Gabbar garrison system and Qalad land measurement (1909/10).',
          'â€¢ Imbaaboo (Waxabajjii 6, 1882): Minilik Gojjaam mo\'ee kibba-lixaa to\'ate.\nâ€¢ Naannooleen nagaan galan Qurt-Gibbir kaffalan (fakkeenyaaf Jimmaa).\nâ€¢ Naannooleen lolan (Arsii, Harar, Wolayita, Kafa) sirna Nafxanyaa-Gabbaraa fi Qalad jala galan.',
          'â€¢ á‰ áŠ¤áˆá‰£á‰¦ áŒ¦áˆ­áŠá‰µ (áˆ°áŠ” 6, 1882) áˆáŠ’áˆáŠ­ á‹¨áŒŽáŒƒáˆ™áŠ• áŠ•áŒ‰áˆ¥ á‰°áŠ­áˆˆ-áˆƒá‹­áˆ›áŠ–á‰µáŠ• á‰ áˆ›áˆ¸áŠá á‹¨á‹°á‰¡á‰¥-áˆá‹•áˆ«á‰¥áŠ• áˆ˜áˆµáˆ˜áˆ­ á‰°á‰†áŒ£áŒ áˆ¨á¢\nâ€¢ á‰ áˆ°áˆ‹áˆ áŠ¥áŒ… á‹¨áˆ°áŒ¡ (áŠ¥áŠ•á‹° áŒ…áˆ› áŠ á‰£ áŒ…á‹áˆ­ 2áŠ›) áˆ«áˆµ-áŒˆá‹áŠá‰³á‰¸á‹áŠ• áŒ á‰¥á‰€á‹ á‰áˆ­áŒ¥-áŒá‰¥áˆ­ áŠ¨áˆáˆ‰á¢\nâ€¢ á‰ áŒ¦áˆ­áŠá‰µ á‹¨á‰°áŒ‹áˆáŒ¡ áŒáŠ• (áŠ áˆ­áˆ²á£ áˆáˆ¨áˆ­á£ á‹ˆáˆ‹á‹­á‰³á£ áŠ«á‹) á‹¨áŠááŒ áŠ›-áŒˆá‰£áˆ­ áˆ¥áˆ­á‹“á‰µáŠ“ á‹¨á‰ƒáˆ‹á‹µ (1909/10) á‹¨áˆ˜áˆ¬á‰µ áˆáŠ¬á‰µ á‰°áŒ£áˆˆá‰£á‰¸á‹á¢',
        );
        break;
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF450A0A).withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFEF4444).withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(color: Color(0xFFF87171), fontWeight: FontWeight.bold, fontSize: 13.5)),
          const SizedBox(height: 8),
          Text(focus, style: TextStyle(color: _c.textPrimary, fontSize: 11.5, height: 1.4)),
        ],
      ),
    );
  }

  Widget _buildU6ResistanceDetailCard() {
    String title = '';
    String focus = '';

    switch (_u6Resistance) {
      case 'YOHANNES_HEWETT':
        title = _tr('Yohannes IV: Egyptian Wars & Hewett Treaty (1884)', 'Yohaannis 4ffaa: Lola Gibxii fi Waliigaltee Hewett', 'á‹“á„ á‹®áˆáŠ•áˆµ 4áŠ›á¡ á‹¨áŒá‰¥áŒ½ áŒ¦áˆ­áŠá‰¶á‰½áŠ“ á‹¨áˆ‚á‹Œá‰µ á‹áˆ (1884)');
        focus = _tr(
          'â€¢ Battles of Gundet (1875) & Gura (1876): Decisively crushed Khedive Ismail\'s Egyptian invasions in the north.\nâ€¢ Liche Agreement (1878): Bound Menelik as King of Shoa under Yohannes\'s imperial authority.\nâ€¢ Hewett Treaty (1884): Brokered with Britain to evacuate Egyptian garrisons trapped in Sudan; in return, Britain promised Massawa to Ethiopia but treacherously handed it to Italy in 1885, while Mahdists invaded.\nâ€¢ Battle of Metemma (March 9, 1889): Yohannes was mortally wounded fighting Sudanese Mahdists.',
          'â€¢ Gundat (1875) fi Guraa (1876): Waraana Gibxii barbadeesse.\nâ€¢ Waliigaltee Hewett (1884): Waraana Gibxii baase; Biriitaaniyaan Masawaa Xaaliyaaniif kennitee Mahdistootnis Itoophiyaa weeraran.\nâ€¢ Lola Matammaa (Bitootessa 9, 1889): Yohaannis wareegame.',
          'â€¢ á‰ áŒ‰áŠ•á‹°á‰µ (1875) áŠ¥áŠ“ á‰ áŒ‰áˆ«á‹• (1876) á‹¨áŒá‰¥áŒ½áŠ• á‹ˆáˆ«áˆª áŒ¦áˆ­ á‹°áˆ˜áˆ°áˆ±á¢\nâ€¢ á‹¨áˆ‚á‹Œá‰µ á‹áˆ (1884)á¡ á‰ áˆ±á‹³áŠ• á‹¨á‰°áŠ¨á‰ á‰ á‹áŠ• á‹¨áŒá‰¥áŒ½ áŒ¦áˆ­ áŠ¥áŠ•á‹²á‹ˆáŒ£ áˆ¨á‹±á¤ áŠ¥áŠ•áŒáˆŠá‹ áˆáŒ½á‹‹áŠ• áˆˆáŠ¢á‰µá‹®áŒµá‹« áŠ¥áˆ°áŒ£áˆˆáˆ á‰¥áˆ‹ á‰ 1885 áˆˆáŒ£áˆŠá‹«áŠ• áŠ áˆ³áˆá‹ áˆ°áŒ á‰½á£ áˆ›áˆ…á‹²áˆµá‰¶á‰½áˆ áŠ¢á‰µá‹®áŒµá‹«áŠ• á‹ˆáˆ¨áˆ©á¢\nâ€¢ á‰ áˆ˜á‰°áˆ› áŒ¦áˆ­áŠá‰µ (áˆ˜áŒ‹á‰¢á‰µ 9, 1889) á‹®áˆáŠ•áˆµ á‰°áˆ°á‹á¢',
        );
        break;
      case 'WUCHALE_ADWA':
        title = _tr('Treaty of Wuchale (1889) & Battle of Adwa (1896)', 'Waliigaltee Wucaalee fi Lola Adwaa (1896)', 'á‹¨á‹áŒ«áˆŒ á‹áˆ (1889) áŠ¥áŠ“ á‹¨áŠ á‹µá‹‹ á‰³áˆ‹á‰… á‹µáˆ (1896)');
        focus = _tr(
          'â€¢ Treaty of Wuchale (May 2, 1889): Disputed Article XVIIâ€”Amharic version stated Ethiopia "may" use Italy\'s diplomatic offices; Italian version stated Ethiopia "must" (protectorate!).\nâ€¢ Abrogation & Mobilization: Menelik repudiated the treaty in 1893 and assembled over 100,000 patriotic fighters.\nâ€¢ Adwa (March 1, 1896): Unified Ethiopian forces routed Baratieri\'s colonial army at Adwa.\nâ€¢ Treaty of Addis Ababa (Oct 1896): Annulled Wuchale and compelled Italy to recognize unconditional Ethiopian sovereignty.',
          'â€¢ Keewwata 17ffaa: Afaan Amaaraan "ni dandeessi" jedha; Afaan Xaaliyaaniin garuu "dirqama" jedhee koloneeffachuu yaale.\nâ€¢ Lola Adwaa (Bitootessa 1, 1896): Humna Xaaliyaanii barbadeesse.\nâ€¢ Waliigalteen Addis Ababaa (Onkololeessa 1896) birmadummaa guutuu beekamtii kenne.',
          'â€¢ á‰ á‹áŒ«áˆŒ á‹áˆ (1889) áŠ áŠ•á‰€áŒ½ 17 á‹¨áŠ áˆ›áˆ­áŠ›á‹ "á‰µá‰½áˆ‹áˆˆá‰½" áˆ²áˆá£ á‹¨áŒ£áˆŠá‹«áŠ•áŠ›á‹ "á‹­áŒˆá‰£á‰³áˆ" (á‹¨áŒ£áˆŠá‹«áŠ• áŒ¥áŒˆáŠ› áŠ“á‰µ) á‰ áˆ›áˆˆá‰µ á‰°áŠ•áŠ®áˆ áˆ áˆ©á¢\nâ€¢ á‰ áˆ˜áŒ‹á‰¢á‰µ 1, 1896 á‰ áŠ á‹µá‹‹ áŒ¦áˆ­áŠá‰µ á‹¨á‰°á‰£á‰ áˆ¨á‹ á‹¨áŠ¢á‰µá‹®áŒµá‹« áˆ áˆ«á‹Šá‰µ á‹¨áŒ£áˆŠá‹«áŠ•áŠ• áŒ¦áˆ­ á‹°áˆ˜áˆ°áˆ°á¢\nâ€¢ á‰ áŒ¥á‰…áˆá‰µ 1896á‰± á‹¨áŠ á‹²áˆµ áŠ á‰ á‰£ á‹áˆ áŒ£áˆŠá‹«áŠ• á‹¨áŠ¢á‰µá‹®áŒµá‹«áŠ• áŠáƒáŠá‰µ á‹«áˆˆáˆáŠ•áˆ á‰…á‹µáˆ˜-áˆáŠ”á‰³ áŠ¥áŠ•á‹µá‰³áŠ¨á‰¥áˆ­ áŠ áˆµáŒˆá‹°á‹³á‰µá¢',
        );
        break;
      case 'LIJ_IYASU':
        title = _tr('Lij Iyasu\'s Progressive Reforms (1913â€“1916)', 'Haaromsa Lij Iyaasuu (1913â€“1916)', 'á‹¨áˆáŒ… áŠ¢á‹«áˆ± áˆ›áˆ»áˆ»á‹«á‹Žá‰½ (1913â€“1916)');
        focus = _tr(
          'â€¢ Abolished Quragna: Banned the archaic practice of chaining debtors to their creditors.\nâ€¢ Abolished Leba Shay: Outlawed the superstitious thief-catching ritual using drugging.\nâ€¢ Municipal Modernization: Created the Tirnbulle, Ethiopia\'s first modern municipal police force.\nâ€¢ Inclusivity: Appointed Ethiopian Muslims to administrative offices and built mosques, challenging Shoan conservative elites who ousted him on Sept 27, 1916.',
          'â€¢ Quraanyaa (hidhaa liqii) fi Leba Shay (hattu-baastuu) haqe.\nâ€¢ Poolisii magaalaa Xirimbullee hundeesse.\nâ€¢ Musliimotaaf mirga kennuun aanga\'oota Shawaa mormisiisee Fulbaana 27, 1916tti buufame.',
          'â€¢ áŠ áˆ°á‰ƒá‰‚á‹áŠ• á‹¨á‰áˆ«áŠ› áˆ¥áˆ­á‹“á‰µáŠ“ á‹¨áˆŒá‰£ áˆ»á‹­ áŠ áˆµáˆ›á‰³á‹Š áˆáˆ›á‹µáŠ• áŠ áˆµá‰€áˆ¨á¢\nâ€¢ á‹¨áŒ¥áˆ­áŠ•á‰¡áˆŒ áˆ›á‹˜áŒ‹áŒƒ á‰¤á‰µ á–áˆŠáˆµáŠ• áŠ á‰‹á‰‹áˆ˜á¢\nâ€¢ áˆˆáˆ™áˆµáˆŠáˆ™ áˆ›áˆ…á‰ áˆ¨áˆ°á‰¥ áŠ¥áŠ©áˆ áˆ˜á‰¥á‰µ á‰ áˆ˜áˆµáŒ á‰µ áˆ˜áˆµáŒŠá‹¶á‰½áŠ• áŠ áˆ áˆ«á¤ áˆ˜áˆµáŠ¨áˆ¨áˆ 27, 1916 áŠ¨áˆ¥áˆáŒ£áŠ• á‰°á‹ˆáŒˆá‹°á¢',
        );
        break;
      case 'FASCIST_OCCUPATION':
      default:
        title = _tr('Fascist Italian Invasion & 5-Year Occupation (1936â€“1941)', 'Weerara Faashistii Xaaliyaanii (1936â€“1941)', 'á‹¨á‹áˆºáˆµá‰µ áŒ£áˆŠá‹«áŠ• á‹ˆáˆ¨áˆ«áŠ“ á‹¨áŠ áˆáˆµá‰µ á‹“áˆ˜á‰µ áŠ áŒˆá‹›á‹ (1936â€“1941)');
        focus = _tr(
          'â€¢ Walwal Incident (Dec 1934): Italy manufactured a border dispute to invade on Oct 3, 1935.\nâ€¢ Italian East Africa (AOI): Partitioned the Horn into 6 administrative governorates (Eritrea, Amhara, Galla-Sidama, Harar, Scioa, Somalia) under Badoglio, Graziani (perpetrated Yekatit 12 massacre, Feb 1937), and Duke of Aosta.\nâ€¢ Patriotic Guerrilla War: Arbegnoch (patriots) waged incessant urban and bush guerrilla warfare.\nâ€¢ Liberation (May 5, 1941): Allied British and Ethiopian forces liberated Addis Ababa.',
          'â€¢ Walwal (Muddee 1934) sababeeffachuun Onkololeessa 3, 1935tti weerare.\nâ€¢ Baha Afrikaa Xaaliyaanii kutaalee 6tti qoodde (Graziani ajjeechaa Yekatit 12 raawwate).\nâ€¢ Arboonni qabsoo hidhannoo geggeessanii Caamsaa 5, 1941tti bilisa baasan.',
          'â€¢ áŠ¨á‹‹áˆá‹‹áˆ áŒáŒ­á‰µ (á‰³áˆ…áˆ³áˆµ 1934) á‰ áŠ‹áˆ‹ áŒ¥á‰…áˆá‰µ 3, 1935 áŠ¢á‰µá‹®áŒµá‹«áŠ• á‹ˆáˆ¨áˆ¨á¢\nâ€¢ á‹¨áŒ£áˆŠá‹«áŠ• áˆáˆ¥áˆ«á‰… áŠ ááˆªáŠ«áŠ• á‹ˆá‹° 6 áŠ áˆµá‰°á‹³á‹°áˆ«á‹Š áŠ­ááˆŽá‰½ áŠ¨ááˆŽ áŒˆá‹› (áŒáˆ«á‹šá‹«áŠ’ á‹¨á‹¨áŠ«á‰²á‰µ 12 áŒ­ááŒ¨á‹áŠ• áˆáŒ¸áˆ˜)á¢\nâ€¢ áŠ áˆ­á‰ áŠžá‰½ á‹¨á‹°áˆáŒ£ á‹áŒŠá‹« áŠ áŠ«áˆ‚á‹°á‹ áŠ¨áŠ¥áŠ•áŒáˆŠá‹ áŒ¦áˆ­ áŒ‹áˆ­ á‰ áˆ˜áˆ†áŠ• áŒáŠ•á‰¦á‰µ 5, 1941 áŠáƒáŠá‰µ á‰°áˆ˜áˆˆáˆ°á¢',
        );
        break;
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF450A0A).withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFB91C1C).withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(color: Color(0xFFF87171), fontWeight: FontWeight.bold, fontSize: 13.5)),
          const SizedBox(height: 8),
          Text(focus, style: TextStyle(color: _c.textPrimary, fontSize: 11.5, height: 1.4)),
        ],
      ),
    );
  }

  // ===========================================================================
  // UNIT 7: 1941 TO 1994 (POST-WAR, REVOLUTION, DERG & CONSTITUTIONAL TRANSITION)
  // ===========================================================================
  Widget _buildUnit7Card() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFF3B82F6), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.gavel_rounded, color: Color(0xFF60A5FA), size: 22),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _tr(
                    'ðŸ›ï¸ HIST 1012 Unit 7: 1941â€“1994 Post-War, Revolution & Transition',
                    'ðŸ›ï¸ HIST 1012 Kutaa 7: Booda-1941, Warraaqsa Dargii fi Ce\'umsa',
                    'ðŸ›ï¸ HIST 1012 áŠ­ááˆ 7á¡ áŠ¨1941â€“1994 á‹µáˆ…áˆ¨-áŠáƒáŠá‰µá£ áŠ á‰¥á‹®á‰µá£ á‹°áˆ­áŒáŠ“ á‹¨áˆ½áŒáŒáˆ­ á‹ˆá‰…á‰µ',
                  ),
                  style: TextStyle(color: _c.textPrimary, fontWeight: FontWeight.bold, fontSize: 13),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Sub-Tab Switcher
          Row(
            children: [
              Expanded(
                child: _chip(
                  label: _tr('ðŸ›ï¸ Post-1941 Imperial Era', 'ðŸ›ï¸ Bara Hayla Sillaasee', 'ðŸ›ï¸ á‹¨á‹µáˆ…áˆ¨-1941 áŠ•áŒ‰áˆ£á‹Š áˆ¥áˆ­á‹“á‰µ'),
                  isSelected: _u7Tab == 'POST_WAR',
                  onTap: () => setState(() => _u7Tab = 'POST_WAR'),
                  activeColor: const Color(0xFF3B82F6),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _chip(
                  label: _tr('ðŸš© Revolution, Derg & Transition', 'ðŸš© Warraaqsa, Dargii & Ce\'umsa', 'ðŸš© áŠ á‰¥á‹®á‰µá£ á‹°áˆ­áŒáŠ“ á‹¨áˆ½áŒáŒáˆ­ á‹ˆá‰…á‰µ'),
                  isSelected: _u7Tab == 'REVOLUTION_DERG',
                  onTap: () => setState(() => _u7Tab = 'REVOLUTION_DERG'),
                  activeColor: const Color(0xFF2563EB),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          if (_u7Tab == 'POST_WAR') ...[
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _chip(
                    label: 'Anglo-Ethiopian & US Alliance',
                    isSelected: _u7PostWar == 'ANGLO_US',
                    onTap: () => setState(() => _u7PostWar = 'ANGLO_US'),
                  ),
                  const SizedBox(width: 6),
                  _chip(
                    label: 'Eritrea Federation & Annexation',
                    isSelected: _u7PostWar == 'ERITREA_FEDERATION',
                    onTap: () => setState(() => _u7PostWar = 'ERITREA_FEDERATION'),
                  ),
                  const SizedBox(width: 6),
                  _chip(
                    label: 'Dec 1960 Coup: Mengistu & Girmame',
                    isSelected: _u7PostWar == 'COUP_1960',
                    onTap: () => setState(() => _u7PostWar = 'COUP_1960'),
                  ),
                  const SizedBox(width: 6),
                  _chip(
                    label: 'Woyane, Bale & Gojjam Revolts',
                    isSelected: _u7PostWar == 'PEASANT_REBELLIONS',
                    onTap: () => setState(() => _u7PostWar = 'PEASANT_REBELLIONS'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _buildU7PostWarDetailCard(),
          ] else ...[
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _chip(
                    label: 'Maccaa-Tuulamaa & Student Movement',
                    isSelected: _u7Revolution == 'STUDENT_MTA',
                    onTap: () => setState(() => _u7Revolution = 'STUDENT_MTA'),
                  ),
                  const SizedBox(width: 6),
                  _chip(
                    label: 'Derg Land Reforms: Proc. 31 & 47',
                    isSelected: _u7Revolution == 'DERG_LAND_REFORM',
                    onTap: () => setState(() => _u7Revolution = 'DERG_LAND_REFORM'),
                  ),
                  const SizedBox(width: 6),
                  _chip(
                    label: 'Red Terror & Karamara (1977-78)',
                    isSelected: _u7Revolution == 'RED_TERROR_SOMALI',
                    onTap: () => setState(() => _u7Revolution = 'RED_TERROR_SOMALI'),
                  ),
                  const SizedBox(width: 6),
                  _chip(
                    label: '1987 PDRE & 1991-94 Transition',
                    isSelected: _u7Revolution == 'PDRE_TRANSITION',
                    onTap: () => setState(() => _u7Revolution = 'PDRE_TRANSITION'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _buildU7RevolutionDetailCard(),
          ],
        ],
      ),
    );
  }

  Widget _buildU7PostWarDetailCard() {
    String title = '';
    String focus = '';

    switch (_u7PostWar) {
      case 'ANGLO_US':
        title = _tr('Anglo-Ethiopian Treaties & US Strategic Alliance', 'Waliigaltee Biriitish fi Tumsa Ameerikaa', 'á‹¨áŠ¥áŠ•áŒáˆŠá‹ áˆµáˆáˆáŠá‰¶á‰½áŠ“ á‹¨áŠ áˆœáˆªáŠ« áˆµá‰µáˆ«á‰´áŒ‚áŠ«á‹Š áŒ¥áˆáˆ¨á‰µ');
        focus = _tr(
          'â€¢ 1942 Anglo-Ethiopian Agreement: Subordinated Ethiopian sovereignty to British military administration and jurisdiction.\nâ€¢ 1944 Agreement: Restored internal governance, including sovereign control over the Franco-Ethiopian railway.\nâ€¢ US Strategic Pivot: Haile Selassie signed the Point Four technical agreement (1952) and the landmark 1953 Mutual Defense Agreement, securing US military aid in exchange for the Kagnew Station communications base in Asmara.',
          'â€¢ Waliigalteen 1942 Itoophiyaa to\'annoo Biriitish jala galche.\nâ€¢ Waliigalteen 1944 bilisummaa sarara baaburaa dabalatee deebise.\nâ€¢ Hayla Sillaaseen Ameerikaa waliin Point Four (1952) fi Buufata Kaagnew Asmaraa (1953) mallatteessee meeshaa waraanaa argate.',
          'â€¢ á‹¨1942á‰± áˆµáˆáˆáŠá‰µ áŠ¢á‰µá‹®áŒµá‹«áŠ• á‰ áŠ¥áŠ•áŒáˆŠá‹ á‹ˆá‰³á‹°áˆ«á‹Š á‰áŒ¥áŒ¥áˆ­ áˆ¥áˆ­ áŠ á‹°áˆ¨áŒˆá¢\nâ€¢ á‹¨1944á‰± áˆµáˆáˆáŠá‰µ á‹¨á‰£á‰¡áˆ­ áˆ˜áˆµáˆ˜áˆ©áŠ• áŒ¨áˆáˆ® áˆ‰á‹“áˆ‹á‹ŠáŠá‰µáŠ• áˆ˜áˆˆáˆ°á¢\nâ€¢ áŠ•áŒ‰áˆ  áŠáŒˆáˆ¥á‰± áŠ¨1952á‰± á‹¨á–á‹­áŠ•á‰µ áŽáˆ­ áˆµáˆáˆáŠá‰µáŠ“ áŠ¨1953á‰± á‹¨áŠ«áŒáŠ’á‹ áŒ£á‰¢á‹« á‹ˆá‰³á‹°áˆ«á‹Š áˆµáˆáˆáŠá‰µ á‰ áŠ‹áˆ‹ áŠ¨áŠ áˆœáˆªáŠ« áŒ‹áˆ­ áˆµá‰µáˆ«á‰´áŒ‚áŠ«á‹Š áŒ¥áˆáˆ¨á‰µ áˆ˜áˆ áˆ¨á‰±á¢',
        );
        break;
      case 'ERITREA_FEDERATION':
        title = _tr('Eritrea: UN Resolution 390-V (1950/52) & Annexation (1962)', 'Federeeshinii fi Dabalamuu Eritriyaa', 'á‹¨áŠ¤áˆ­á‰µáˆ« áŒá‹´áˆ¬áˆ½áŠ•áŠ“ á‰ áŠƒá‹­áˆ áˆ˜áŒ á‰…áˆˆáˆ (1952â€“1962)');
        focus = _tr(
          'â€¢ UN Resolution 390-V (Dec 1950): Federated Eritrea as an autonomous unit under the Ethiopian Crown (effective Sept 1952), spurring the 1955 Revised Constitution.\nâ€¢ Unilateral Dissolution (Nov 1962): The imperial regime dissolved the federal parliament and annexed Eritrea as a province.\nâ€¢ Liberation Warfare: Triggered the 30-year Eritrean armed conflict, initially waged by the Eritrean Liberation Front (ELF) and later dominated by the EPLF.',
          'â€¢ Murtii UN 390-V (1950/1952) Eritriyaa federeeshiiniin Itoophiyaa jalatti of-bulchitu taasise.\nâ€¢ Sadaasa 1962tti mootummaan federeeshinii diigee Eritriyaa kutaalee biyyaatti make.\nâ€¢ Kunis qabsoo hidhannoo waggaa 30 (ELF fi EPLF) kaase.',
          'â€¢ á‹¨á‰°áˆ˜á‹µ á‹¨á‹áˆ³áŠ” áˆáˆ³á‰¥ 390-V (1950/1952) áŠ¤áˆ­á‰µáˆ«áŠ• á‰ áŒá‹´áˆ¬áˆ½áŠ• áŠ¨áŠ¢á‰µá‹®áŒµá‹« áŒ‹áˆ­ áŠ áŒˆáŠ“áŠ˜ (á‹¨1955á‰±áŠ• á‹¨á‰°áˆ»áˆ»áˆˆ áˆ•áŒˆ-áˆ˜áŠ•áŒáˆ¥á‰µ áŠ áˆµáŠ¨á‰°áˆˆ)á¢\nâ€¢ á‰ áˆ…á‹³áˆ­ 1962 áŒá‹´áˆ¬áˆ½áŠ‘ á‰°áˆ½áˆ® áŠ¤áˆ­á‰µáˆ« áŒ á‰…áˆ‹á‹­ áŒá‹›á‰µ áˆ†áŠ“ á‰ áŠƒá‹­áˆ áŠ¥áŠ•á‹µá‰µáŒ á‰ƒáˆˆáˆ á‰°á‹°áˆ¨áŒˆá¢\nâ€¢ á‹­áˆ…áˆ áˆˆ30 á‹“áˆ˜á‰³á‰µ á‹¨á‰°áŠ«áˆ„á‹°á‹áŠ• á‹¨áŠ¤áˆ­á‰µáˆ« á‹¨á‰µáŒ¥á‰… á‰µáŒáˆ (á‰ áŒ€á‰¥áˆƒáŠ“ áˆ»á‹•á‰¢á‹«) á‰€áˆ°á‰€áˆ°á¢',
        );
        break;
      case 'COUP_1960':
        title = _tr('The December 1960 Coup Attempt: Mengistu & Girmame Neway', 'Yaalii Fonqolcha Mootummaa Muddee 1960', 'á‹¨á‰³áˆ…áˆ³áˆµ 1960 á‹¨áˆ˜áˆáŠ•á‰…áˆˆ áˆ˜áŠ•áŒáˆ¥á‰µ áˆ™áŠ¨áˆ«');
        focus = _tr(
          'â€¢ Leadership: Spearheaded by Brig. Gen. Mengistu Neway (commander of the Imperial Bodyguard - Kebur Zabagna) and his brother Girmame Neway.\nâ€¢ Proclamation: Proclaimed Crown Prince Asfaw Wossen constitutional monarch while Emperor Haile Selassie was on an official visit to Brazil.\nâ€¢ Suppression: Crushed by loyalist military forces under Gen. Merid Mengesha and the Air Force, but permanently destroyed the sacred aura of the imperial autocracy.',
          'â€¢ Biriigaadeer Jeneraal Mangistuu Niwaay fi Giraamaamee Niwaayiin geggeeffame.\nâ€¢ Hayla Sillaaseen Biraaziil daawwata osoo jiruu taayitaa qabatan.\nâ€¢ Humna qilleensaa fi raayyaa ittisaan fashaleeyyuu amantummaa mootichaa cabse.',
          'â€¢ á‰ áŠ­á‰¥áˆ­ á‹˜á‰ áŠ› áŠ á‹›á‹¥ á‰¥áˆ­áŒ‹á‹´áˆ­ áŒ„áŠ”áˆ«áˆ áˆ˜áŠ•áŒáˆ¥á‰± áŠ•á‹‹á‹­ áŠ¥áŠ“ á‰ áŒˆáˆ­áˆ›áˆœ áŠ•á‹‹á‹­ á‰°áˆ˜áˆ­á‰¶ á‰°áŠ«áˆ„á‹°á¢\nâ€¢ áŠ•áŒ‰áˆ  áŠáŒˆáˆ¥á‰± á‰ á‰¥áˆ«á‹šáˆ áŒ‰á‰¥áŠá‰µ áˆ‹á‹­ áˆ³áˆ‰ áŠ áˆáŒ‹ á‹ˆáˆ«áˆ½ áŠ áˆµá‹á‹ˆáˆ°áŠ•áŠ• á‰ á‹­áˆµáˆ™áˆ‹ áˆ¾áˆ™á¢\nâ€¢ á‰ áŒ„áŠ”áˆ«áˆ áˆ˜áˆªá‹µ áˆ˜áŠ•áŒˆáˆ» áŒ¦áˆ­áŠ“ áŠ á‹¨áˆ­ áŠƒá‹­áˆ á‰¢áŠ¨áˆ½ááˆá£ á‹¨áŠ•áŒ‰áˆ£á‹Šá‹áŠ• áŠ áŒˆá‹›á‹ á‹¨áˆ›á‹­áŠáŠ«áŠ«áŠá‰µ á‰…á‹ á‰µ áˆ°á‰ áˆ¨á‹á¢',
        );
        break;
      case 'PEASANT_REBELLIONS':
      default:
        title = _tr('Pre-1974 Peasant Revolts: Woyane, Bale & Gojjam', 'Fincilawwan Qotee Bulaa: Woyyaanee, Baalee & Gojjaam', 'á‹¨á‰…á‹µáˆ˜-1974 á‹¨áŒˆá‰ áˆ¬á‹Žá‰½ áŠ áˆ˜áŒ½á¡ á‰€á‹³áˆ›á‹­ á‹ˆá‹«áŠá£ á‰£áˆŒáŠ“ áŒŽáŒƒáˆ');
        focus = _tr(
          'â€¢ First Woyane (1943): Eastern Tigray peasant revolt led by Blatta Haile-Mariam Redda against tax extortion and corruption, suppressed via British RAF airstrikes.\nâ€¢ Bale Rebellion (1963â€“1970): Led by General Waqo Gutu against land alienation, heavy tax burdens, and religious discrimination.\nâ€¢ Gojjam Peasant Rebellion (1968): Armed revolt violently opposing land measurement and the 1967 Agricultural Income Tax law, forcing the crown to cancel tax collection.',
          'â€¢ Woyyaanee 1ffaa (1943): Tigraayitti Bilaattaa Hayla-Maariyaam Raddaan durfame.\nâ€¢ Fincila Baalee (1963â€“1970): Jeneraal Waaqo Guutuutiin saaminsa lafaafi gibira mormuun durfame.\nâ€¢ Fincila Gojjaam (1968): Seera gibira galii qonnaa 1967 mormuun ka\'e.',
          'â€¢ á‰€á‹³áˆ›á‹­ á‹ˆá‹«áŠ (1943)á¡ á‰ á‰µáŒáˆ«á‹­ á‰ á‰¥áˆ‹á‰³ áŠƒá‹­áˆˆ-áˆ›áˆ­á‹«áˆ áˆ¨á‹³ á‰°áˆ˜áˆ­á‰¶ á‰ áŠ¥áŠ•áŒáˆŠá‹ áŠ á‹¨áˆ­ áŠƒá‹­áˆ á‹µáŒ‹á á‰³áˆáŠá¢\nâ€¢ á‹¨á‰£áˆŒ áŠ áˆ˜áŒ½ (1963â€“1970)á¡ á‰ áŒ„áŠ”áˆ«áˆ á‹‹á‰† áŒ‰á‰± á‰°áˆ˜áˆ­á‰¶ á‹¨áˆ˜áˆ¬á‰µ áŠáŒ á‰ƒáŠ“ áŒá‰¥áˆ­áŠ• á‰°á‰ƒá‹ˆáˆ˜á¢\nâ€¢ á‹¨áŒŽáŒƒáˆ áŠ áˆ˜áŒ½ (1968)á¡ á‹¨1967á‰±áŠ• á‹¨áŒá‰¥áˆ­áŠ“ áŒˆá‰¢ áŒá‰¥áˆ­ áŠ á‹‹áŒ… á‰ áˆ˜á‰ƒá‹ˆáˆ á‰°á‰€áˆµá‰…áˆ¶ áˆ˜áŠ•áŒáˆ¥á‰µ áŒá‰¥áˆ©áŠ• áŠ¥áŠ•á‹²áˆ°áˆ­á‹ áŠ áˆµáŒˆá‹°á‹°á¢',
        );
        break;
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF1E3A8A).withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF3B82F6).withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(color: Color(0xFF60A5FA), fontWeight: FontWeight.bold, fontSize: 13.5)),
          const SizedBox(height: 8),
          Text(focus, style: TextStyle(color: _c.textPrimary, fontSize: 11.5, height: 1.4)),
        ],
      ),
    );
  }

  Widget _buildU7RevolutionDetailCard() {
    String title = '';
    String focus = '';

    switch (_u7Revolution) {
      case 'STUDENT_MTA':
        title = _tr('Maccaa-Tuulamaa (1963) & Ethiopian Student Movement', 'Waldaa Maccaa-Tuulamaa fi Sochii Barattootaa', 'á‹¨áˆ˜áŒ«áŠ“ á‰±áˆˆáˆ› áˆ›áŠ…á‰ áˆ­ áŠ¥áŠ“ á‹¨áŠ¢á‰µá‹®áŒµá‹« á‰°áˆ›áˆªá‹Žá‰½ áŠ•á‰…áŠ“á‰„');
        focus = _tr(
          'â€¢ Maccaa-Tuulamaa Self-Help Association (1963): Founded by General Tadesse Birru, Haile-Mariam Gamada, and Mamo Mezemir; championed Oromo literacy, development, and equality before state suppression in 1966.\nâ€¢ Ethiopian Student Movement (ESM): Ideologically energized by Wallelign Mekonnen (1969 "Question of Nationalities") and Tilahun Gizaw; rallied under the iconic banner "Land to the Tiller!" (Meret LaArashuu).',
          'â€¢ Waldaa Maccaa-Tuulamaa (1963): Jeneraal Taddasaa Birruu, Hayla-Maariyaam Gammadaa, fi Maammoo Mazamir fa\'aan mirga aadaa fi barnoota Oromoof falme.\nâ€¢ Sochii Barattootaa: Walalliny Makonniin fi Xilaahuun Gizaw fa\'aan "Lafti Qotee Bulaaf!" jechuun qabsaa\'e.',
          'â€¢ áˆ˜áŒ«áŠ“ á‰±áˆˆáˆ› (1963)á¡ á‰ áŒ„áŠ”áˆ«áˆ á‰³á‹°áˆ° á‰¥áˆ©á£ áŠƒá‹­áˆˆ-áˆ›áˆ­á‹«áˆ áŒˆáˆ˜á‹³ áŠ¥áŠ“ áˆ›áˆž áˆ˜á‹˜áˆáˆ­ á‰°áˆ˜áˆ­á‰¶ áˆˆáŠ¦áˆ®áˆž á‰‹áŠ•á‰‹á£ á‰µáˆáˆ…áˆ­á‰µáŠ“ á‰£áˆ…áˆ áˆ˜á‰¥á‰µ á‰³áŒˆáˆˆá¢\nâ€¢ á‹¨á‰°áˆ›áˆªá‹Žá‰½ áŠ•á‰…áŠ“á‰„á¡ á‹‹áˆˆáˆáŠ áˆ˜áŠ®áŠ•áŠ•áŠ“ áŒ¥áˆ‹áˆáŠ• áŒá‹›á‹ á‰°áˆ³á‰µáˆá‹á‰ á‰µ "áˆ˜áˆ¬á‰µ áˆ‹áˆ«áˆ¹!" á‹¨áˆšáˆˆá‹áŠ• á‰³áˆªáŠ«á‹Š áˆ˜áˆáŠ­áˆ­ áŠ áŠáŒˆá‰¡á¢',
        );
        break;
      case 'DERG_LAND_REFORM':
        title = _tr('1974 Revolution & Derg 1975 Land Reform Proclamations', 'Warraaqsa 1974 fi Labsiiwwan Jijjiirama Lafaa Dargii', 'á‹¨1974á‰± áŠ á‰¥á‹®á‰µáŠ“ á‹¨á‹°áˆ­áŒ á‹¨áˆ˜áˆ¬á‰µ á‹á‹‹áŒ†á‰½ (1975)');
        focus = _tr(
          'â€¢ Sept 12, 1974: The Derg (Armed Forces Coordinating Committee) deposed Emperor Haile Selassie.\nâ€¢ Proclamation No. 31 (March 4, 1975): Nationalized all rural land without compensation, abolished landlordism and tenancy, and established Peasant Associations (PAs).\nâ€¢ Proclamation No. 47 (July 26, 1975): Nationalized urban land and extra housing, establishing neighborhood Kebele associations.',
          'â€¢ Fulbaana 12, 1974tti Dargiin Hayla Sillaasee buuse.\nâ€¢ Labsii Lak. 31 (Bitootessa 4, 1975): Lafa baadiyyaa biyyoolessaa gochuun Waldaa Qotee Bulaa hundeesse.\nâ€¢ Labsii Lak. 47 (Adoolessa 26, 1975): Lafa magaalaafi manneen dabalataa biyyoolessaa gochuun Qubeelee (Kebele) hundeesse.',
          'â€¢ áˆ˜áˆµáŠ¨áˆ¨áˆ 12, 1974 á‹°áˆ­áŒ áŠ•áŒ‰áˆ  áŠáŒˆáˆ¥á‰±áŠ• áŠ¨áˆ¥áˆáŒ£áŠ• áŠ á‹ˆáˆ¨á‹°á¢\nâ€¢ á‹á‹‹áŒ… á‰áŒ¥áˆ­ 31 (áˆ˜áŒ‹á‰¢á‰µ 4, 1975)á¡ á‹¨áŒˆáŒ áˆ­ áˆ˜áˆ¬á‰µáŠ• á‹¨áˆ•á‹á‰¥ áŠ•á‰¥áˆ¨á‰µ áŠ á‹°áˆ¨áŒˆá£ áŒ­áˆ°áŠáŠá‰µáŠ• áŠ áˆµá‰€áˆ¨á£ á‹¨áŒˆá‰ áˆ¬ áˆ›áŠ…á‰ áˆ«á‰µáŠ• áŠ á‰‹á‰‹áˆ˜á¢\nâ€¢ á‹á‹‹áŒ… á‰áŒ¥áˆ­ 47 (áˆáˆáˆŒ 26, 1975)á¡ á‹¨áŠ¨á‰°áˆ› á‰¦á‰³áŠ“ á‰µáˆ­á á‰¤á‰¶á‰½áŠ• á‰ áˆ˜á‹áˆ¨áˆµ á‰€á‰ áˆŒá‹Žá‰½áŠ• áŠ á‰‹á‰‹áˆ˜á¢',
        );
        break;
      case 'RED_TERROR_SOMALI':
        title = _tr('Urban Red Terror & Ethio-Somali War (1977â€“1978)', 'Shororkeessummaa Diimaa fi Waraana Somaaliyaa (1977â€“78)', 'á‰€á‹­ áˆ½á‰¥áˆ­ áŠ¥áŠ“ á‹¨áŠ¢á‰µá‹®-áˆ¶áˆ›áˆŠ áŒ¦áˆ­áŠá‰µ (1977â€“1978)');
        focus = _tr(
          'â€¢ Red Terror (Qey Shibir, 1977â€“78): Mengistu\'s regime unleashed systematic urban extermination targeting the Ethiopian People\'s Revolutionary Party (EPRP).\nâ€¢ Somali Invasion (July 1977): Siad Barre\'s military invaded the Ogaden seeking "Greater Somalia".\nâ€¢ Cold War Realignment: Ethiopia shifted from the US to the Soviet bloc; with massive Soviet arms shipments and Cuban combat troops, Ethiopian forces routed the Somali army at Karamara in March 1978.',
          'â€¢ Shororkeessummaan Diimaa (1977â€“78) Dargiin EPRP fi mormitoota dhabamsiisuuf magaalaatti geggeeffame.\nâ€¢ Siyaad Baareen Adoolessa 1977tti Ogaadeen weerare.\nâ€¢ Itoophiyaan tumsa Gamtaa Sooviyeet, Kuubaa, fi Yaman Kibbaatiin Bitootessa 1978tti lola Karraamaraa irratti waraana Somaaliyaa injifatte.',
          'â€¢ á‰€á‹­ áˆ½á‰¥áˆ­ (1977â€“78)á¡ á‰ á‹°áˆ­áŒ áˆ˜áŠ•áŒáˆ¥á‰µ áŠ¢áˆ•áŠ á“áŠ•áŠ“ á‰°á‰ƒá‹‹áˆšá‹Žá‰½áŠ• áˆˆáˆ›áŒ¥á‹á‰µ á‹¨á‰³á‹ˆáŒ€ áŠ áˆ°á‰ƒá‰‚ á‹¨áŒ…áˆáˆ‹ áŒ­ááŒ¨á‹ áŠá‰ áˆ­á¢\nâ€¢ áˆáˆáˆŒ 1977 áˆ²á‹«á‹µ á‰£áˆ¬ áŠ¦áŒ‹á‹´áŠ•áŠ• á‹ˆáˆ¨áˆ¨á¢\nâ€¢ áŠ¢á‰µá‹®áŒµá‹« áŠ¨áˆ¶á‰ªá‹¨á‰µ áŠ…á‰¥áˆ¨á‰µá£ áŠ¨áŠ©á‰£ áŠ¥áŠ“ áŠ¨á‹°á‰¡á‰¥ á‹¨áˆ˜áŠ• á‰£áŒˆáŠ˜á‰½á‹ á‹ˆá‰³á‹°áˆ«á‹Š á‹•áˆ­á‹³á‰³ áˆ˜áŒ‹á‰¢á‰µ 1978 á‰ áŠ«áˆ«áˆ›áˆ« áŒ¦áˆ­áŠá‰µ á‹¨áˆ¶áˆ›áˆŠá‹«áŠ• áŒ¦áˆ­ áŠ áˆ¸áŠáˆá‰½á¢',
        );
        break;
      case 'PDRE_TRANSITION':
      default:
        title = _tr('1987 PDRE Constitution, Fall of Derg & Transition', 'Heera PDRE 1987, Kufaatii Dargii fi Ce\'umsa', 'á‹¨1987 á‹¨áŠ¢áˆ•á‹²áˆª áˆ•áŒˆ-áˆ˜áŠ•áŒáˆ¥á‰µá£ á‹¨á‹°áˆ­áŒ á‹á‹µá‰€á‰µáŠ“ á‹¨1991â€“1994 áˆ½áŒáŒáˆ­');
        focus = _tr(
          'â€¢ 1987 PDRE Constitution: Established the People\'s Democratic Republic of Ethiopia; first constitution to separate church and state.\nâ€¢ Collapse of the Derg (May 1991): Overthrown by the EPRDF coalition; Mengistu fled to Zimbabwe.\nâ€¢ July 1991 Transitional Charter: Established the Transitional Government of Ethiopia (TGE).\nâ€¢ Eritrean Independence: April 1993 UN-supervised referendum confirmed separation.\nâ€¢ Dec 8, 1994: FDRE Constitution adopted, establishing multinational federalism.',
          'â€¢ Heera PDRE 1987tti yeroo jalqabaaf amantii fi mootummaa addaan baase.\nâ€¢ Dargiin Caamsaa 1991tti EPRDF\'n kufe; Chaartariin Ce\'umsaa TGE hundeesse.\nâ€¢ Refarandamii 1993n Eritriyaan walaba baate; Heera FDRE Muddee 8, 1994 federaalizimii sabummaa eegale.',
          'â€¢ á‹¨1987á‰± á‹¨áŠ¢áˆ•á‹²áˆª (PDRE) áˆ•áŒˆ-áˆ˜áŠ•áŒáˆ¥á‰µ áˆˆáˆ˜áŒ€áˆ˜áˆªá‹« áŒŠá‹œ á‰¤á‰°-áŠ­áˆ…áŠá‰µáŠ•áŠ“ áˆ˜áŠ•áŒáˆ¥á‰µáŠ• áˆˆá‹¨á¢\nâ€¢ á‰ áŠ¢áˆ•áŠ á‹´áŒ á‰µáŒáˆ á‹°áˆ­áŒ áŒáŠ•á‰¦á‰µ 1991 á‹ˆá‹°á‰€á¤ á‹¨áˆáˆáˆŒ 1991 á‹¨áˆ½áŒáŒáˆ­ á‰»áˆ­á‰°áˆ­ TGEáŠ• áˆ˜áˆ áˆ¨á‰°á¢\nâ€¢ á‹¨1993á‰± á‹¨áŠ¤áˆ­á‰µáˆ« áŠáƒáŠá‰µ áˆªáˆáˆ¨áŠ•á‹°áˆ á‰°áŠ«áˆ„á‹°á¤ á‰³áˆ…áˆ³áˆµ 8, 1994 á‹¨áŠ¢áŒá‹²áˆª áˆ•áŒˆ-áˆ˜áŠ•áŒáˆ¥á‰µ áŒ¸á‹°á‰€á¢',
        );
        break;
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF1E3A8A).withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF2563EB).withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(color: Color(0xFF60A5FA), fontWeight: FontWeight.bold, fontSize: 13.5)),
          const SizedBox(height: 8),
          Text(focus, style: TextStyle(color: _c.textPrimary, fontSize: 11.5, height: 1.4)),
        ],
      ),
    );
  }

  Widget _chip({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
    Color activeColor = const Color(0xFF00F0FF),
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? activeColor.withValues(alpha: 0.22) : Colors.white10,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? activeColor : Colors.white24,
            width: isSelected ? 1.5 : 1.0,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.white70,
            fontSize: 11,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

// ===========================================================================
// HARAMAYA UNIVERSITY: SOCIAL ANTHROPOLOGY (ANTH 1012)
// Interactive Visual Reference Cards for All 7 MoSHE Units
// ===========================================================================

class AnthropologyInteractiveReferenceCard extends StatefulWidget {
  final int chapterNumber;
  final int lessonIndex;
  final EagleLang lang;

  const AnthropologyInteractiveReferenceCard({
    super.key,
    required this.chapterNumber,
    required this.lessonIndex,
    required this.lang,
  });

  @override
  State<AnthropologyInteractiveReferenceCard> createState() =>
      _AnthropologyInteractiveReferenceCardState();
}

class _AnthropologyInteractiveReferenceCardState
    extends State<AnthropologyInteractiveReferenceCard> {
  // Unit 1 State (Subfields & Principles)
  String _u1Tab = 'SUBFIELDS'; // 'SUBFIELDS' or 'PRINCIPLES'
  String _u1Subfield = 'PHYSICAL'; // 'PHYSICAL', 'ARCHAEOLOGY', 'LINGUISTIC', 'SOCIOCULTURAL'
  String _u1Principle = 'HOLISM'; // 'HOLISM', 'EMIC_ETIC', 'MISCONCEPTIONS'

  // Unit 2 State (Culture & Kinship)
  String _u2Tab = 'CULTURE'; // 'CULTURE' or 'KINSHIP'
  String _u2Culture = 'TYLOR'; // 'TYLOR', 'ADAPTIVE', 'RELATIVISM', 'CHANGE'
  String _u2Kinship = 'MARRIAGE'; // 'MARRIAGE', 'COUSINS', 'LEVIRATE', 'TRANSACTIONS', 'RESIDENCE'

  // Unit 3 State (Diversity & Culture Areas)
  String _u3Tab = 'DIVERSITY'; // 'DIVERSITY' or 'CULTURE_AREAS'
  String _u3Diversity = 'BIOCULTURAL'; // 'BIOCULTURAL', 'EVOLUTION', 'ADAPTATION', 'BERGMANN', 'RACE_MYTH'
  String _u3Area = 'PLOUGH'; // 'PLOUGH', 'ENSET', 'PASTORAL'

  // Unit 4 State (Occupational Marginalization & Vulnerability)
  String _u4Tab = 'OCCUPATIONAL'; // 'OCCUPATIONAL' or 'VULNERABILITY'
  String _u4Occupational = 'CRAFTWORKERS'; // 'CRAFTWORKERS', 'PARADOX', 'SPATIAL_ECONOMIC'
  String _u4Vulnerability = 'GENDER'; // 'GENDER', 'AGEISM', 'VULNERABILITY_DEF'

  // Unit 5 State (Theories of Ethnicity & Multiculturalism)
  String _u5Tab = 'THEORIES'; // 'THEORIES' or 'IDENTITY'
  String _u5Theory = 'PRIMORDIALISM'; // 'PRIMORDIALISM', 'INSTRUMENTALISM', 'CONSTRUCTIVISM'
  String _u5Identity = 'INTERNAL_EXTERNAL'; // 'INTERNAL_EXTERNAL', 'MULTICULTURALISM'

  // Unit 6 State (Customary Governance & Peacemaking)
  String _u6Tab = 'GOVERNANCE'; // 'GOVERNANCE' or 'PEACEMAKING'
  String _u6Governance = 'GEDEO'; // 'GEDEO', 'GAMO', 'OROMO'
  String _u6Peacemaking = 'RESTORATIVE'; // 'RESTORATIVE', 'WOMEN'

  // Unit 7 State (Indigenous Knowledge Systems)
  String _u7Tab = 'NATURE'; // 'NATURE' or 'DEVELOPMENT'
  String _u7Nature = 'IKS_CONCEPT'; // 'IKS_CONCEPT', 'PRACTICES'
  String _u7Development = 'DEV_ROLE'; // 'DEV_ROLE', 'EROSION'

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

  EagleColors get _c => EagleColors.of(context);

  @override
  Widget build(BuildContext context) {
    if (widget.lessonIndex != 0) return const SizedBox.shrink();
    if (widget.chapterNumber == 1) {
      return _buildUnit1Card();
    } else if (widget.chapterNumber == 2) {
      return _buildUnit2Card();
    } else if (widget.chapterNumber == 3) {
      return _buildUnit3Card();
    } else if (widget.chapterNumber == 4) {
      return _buildUnit4Card();
    } else if (widget.chapterNumber == 5) {
      return _buildUnit5Card();
    } else if (widget.chapterNumber == 6) {
      return _buildUnit6Card();
    } else if (widget.chapterNumber == 7) {
      return _buildUnit7Card();
    } else {
      return _buildUnit1Card();
    }
  }

  // ===========================================================================
  // UNIT 1: INTRODUCING ANTHROPOLOGY & ITS SUBJECT MATTER
  // ===========================================================================
  Widget _buildUnit1Card() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFF14B8A6), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.public, color: _c.accentCyan, size: 22),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _tr(
                    '🌍 ANTH 1012 Unit 1: Introducing Anthropology & Sub-fields',
                    '🌍 ANTH 1012 Kutaa 1: Seensa Antirooppooloojii fi Dameewwan Isaa',
                    '🌍 ANTH 1012 ክፍል 1፡ የአንትሮፖሎጂ መግቢያና ዋና ዋና ዘርፎች',
                  ),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _chip(
                  label: _tr('🏛️ 4 Sub-fields', '🏛️ Dameewwan 4n', '🏛️ 4ቱ ዘርፎች'),
                  isSelected: _u1Tab == 'SUBFIELDS',
                  onTap: () => setState(() => _u1Tab = 'SUBFIELDS'),
                  activeColor: const Color(0xFF14B8A6),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _chip(
                  label: _tr('🔍 Principles & Traps', '🔍 Qajeeltoo & Qormaata', '🔍 መርሆዎችና ወጥመዶች'),
                  isSelected: _u1Tab == 'PRINCIPLES',
                  onTap: () => setState(() => _u1Tab = 'PRINCIPLES'),
                  activeColor: const Color(0xFF059669),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (_u1Tab == 'SUBFIELDS') ...[
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _chip(
                    label: 'Physical / Biological',
                    isSelected: _u1Subfield == 'PHYSICAL',
                    onTap: () => setState(() => _u1Subfield = 'PHYSICAL'),
                    activeColor: const Color(0xFF14B8A6),
                  ),
                  const SizedBox(width: 6),
                  _chip(
                    label: 'Archaeology',
                    isSelected: _u1Subfield == 'ARCHAEOLOGY',
                    onTap: () => setState(() => _u1Subfield = 'ARCHAEOLOGY'),
                    activeColor: const Color(0xFF14B8A6),
                  ),
                  const SizedBox(width: 6),
                  _chip(
                    label: 'Linguistic',
                    isSelected: _u1Subfield == 'LINGUISTIC',
                    onTap: () => setState(() => _u1Subfield = 'LINGUISTIC'),
                    activeColor: const Color(0xFF14B8A6),
                  ),
                  const SizedBox(width: 6),
                  _chip(
                    label: 'Socio-Cultural',
                    isSelected: _u1Subfield == 'SOCIOCULTURAL',
                    onTap: () => setState(() => _u1Subfield = 'SOCIOCULTURAL'),
                    activeColor: const Color(0xFF14B8A6),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _buildUnit1SubfieldDetail(),
          ] else ...[
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _chip(
                    label: 'Holism & Broad Scope',
                    isSelected: _u1Principle == 'HOLISM',
                    onTap: () => setState(() => _u1Principle = 'HOLISM'),
                    activeColor: const Color(0xFF059669),
                  ),
                  const SizedBox(width: 6),
                  _chip(
                    label: 'Emic vs. Etic View',
                    isSelected: _u1Principle == 'EMIC_ETIC',
                    onTap: () => setState(() => _u1Principle = 'EMIC_ETIC'),
                    activeColor: const Color(0xFF059669),
                  ),
                  const SizedBox(width: 6),
                  _chip(
                    label: '4 Misconceptions',
                    isSelected: _u1Principle == 'MISCONCEPTIONS',
                    onTap: () => setState(() => _u1Principle = 'MISCONCEPTIONS'),
                    activeColor: const Color(0xFF059669),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _buildUnit1PrincipleDetail(),
          ],
        ],
      ),
    );
  }

  Widget _buildUnit1SubfieldDetail() {
    String title = '';
    String focus = '';
    String trap = '';

    switch (_u1Subfield) {
      case 'PHYSICAL':
        title = 'Physical / Biological Anthropology';
        focus = _tr(
          '• Investigates human biological evolution, genetics, and phenotypic variation.\n• Sub-branches: Paleoanthropology (analyzing fossil hominids like Lucy and Ardi) and Primatology (non-human primates like chimps).\n• Sources of variation: Natural selection, geographical isolation, and genetic mutations.',
          '• Jijjiirama tirannaa qaama namaa, jiiniitiiksii, fi garaagarummaa bifaa qorata.\n• Paaliyoo-antirooppooloojii (fosiilii nama durii akka Luusii qorata) fi Piraayimooloojii (hoosistoota nama hin taane qorata).\n• Maddi garaagarummaa: Filannoo uumamaa, adda bahuu lafaa, fi jijjiirama jiinii.',
          '• የሰው ልጅ አካላዊ ዝግመተ-ለውጥ፣ ጀነቲክስና የሰውነት ልዩነቶችን ያጠናል።\n• ንዑሳን ዘርፎች፡ ፓሊዮአንትሮፖሎጂ (እንደ ሉሲና አርዲ ያሉ ቅሪቶችን መመርመር) እና ፕራይማቶሎጂ (ፕራይሜቶችን ማጥናት)።\n• የሰው ልጅ ልዩነት ምንጮች፡ የተፈጥሮ ምርጫ፣ መልክዓ-ምድራዊ መነጠል እና የዘረ-መል ሚውቴሽን።',
        );
        trap = _tr(
          '⚠️ HU Midterm Trap: Contemporary cultural lifestyles do NOT cause biological DNA variations!',
          '⚠️ Qabxii Qormaataa: Aadaan ammayyaa jijjiirama jiiniitiiksii namaa hin uumu!',
          '⚠️ የፈተና ወጥመድ፡ የዘመናዊ ማኅበረሰብ ባህል ባዮሎጂካዊ የዘረ-መል ልዩነትን አያመጣም!',
        );
        break;
      case 'ARCHAEOLOGY':
        title = 'Archaeological Anthropology';
        focus = _tr(
          '• Reconstructs past lifeways through material culture.\n• Triad: Artifacts (portable tools, pottery, coins), Features (non-portable postholes, hearths, walls), and Eco-facts (organic seeds, bones, soils).\n• Historical Archaeology: Examines literate societies with written records.',
          '• Meeshaalee qabatamaa duriin jireenya hawaasa durii qorata.\n• Qoodiinsa: Artifacts (meeshaalee socho\'an: suphee, saantii), Features (kan hin sochoone: boolla utubaa/postholes, dallaa), fi Eco-facts (hafelee uumamaa: lafee, sanyii).\n• Historical Archaeology: Hawaasa barreeffama qabu qorata.',
          '• ያለፉ ማኅበረሰቦችን ቁሳዊ ቅሪት በመመርመር ታሪክን ያጠናል።\n• ክፍፍል፡ አርቲፋክትስ (ተንቀሳቃሽ፡ የሸክላ ዕቃዎች፣ ሳንቲሞች)፣ ፊቸርስ (የማይንቀሳቀሱ፡ የዓምድ ጉድጓዶች/postholes፣ ግንቦች)፣ እና ኢኮፋክትስ (የተፈጥሮ ዘሮች፣ አጥንቶች)።',
        );
        trap = _tr(
          '⚠️ HU Exam Classic: "Postholes" and building foundations are FEATURES, NOT artifacts! Human relationships cannot be directly excavated.',
          '⚠️ Qabxii Qormaataa: "Postholes" (boolla utubaa) Features dha malee Artifact miti! Hariiroon hawaasummaa kallattiin hin qotamu.',
          '⚠️ የፈተና ወጥመድ፡ የዓምድ መትከያ ጉድጓዶች (Postholes) ፊቸርስ እንጂ አርቲፋክትስ አይደሉም! ማኅበራዊ ግንኙነት በቀጥታ አይቆፈርም።',
        );
        break;
      case 'LINGUISTIC':
        title = 'Linguistic Anthropology';
        focus = _tr(
          '• Explores language structure, origin, and social usage.\n• 4 Branches: (1) Descriptive/Structural (phonology & syntax), (2) Historical (divergence & language families), (3) Ethnolinguistics (language & worldview), (4) Sociolinguistics (social class & dialect variation).',
          '• Caasaa afaanii, mada afaanii, fi itti fayyadama hawaasummaa qorata.\n• Damee 4: (1) Descriptive (sagalee fi seera), (2) Historical (jijjiirama afaanii yeroon), (3) Ethnolinguistics (afaan fi ilaalcha aadaa), (4) Sociolinguistics (garaagarummaa afaanii hawaasa keessatti).',
          '• የቋንቋ አወቃቀርን፣ አመጣጥንና ማኅበራዊ ፋይዳን ያጠናል።\n• 4ቱ ቅርንጫፎች፡ (1) ገላጭ (ድምፅና ሰዋሰው)፣ (2) ታሪካዊ (የቋንቋዎች መለያየትና የዘር ሐረግ)፣ (3) ኤትኖሊንግዊስቲክስ (ቋንቋና ባህላዊ አመለካከት)፣ (4) ሶሺዮሊንግዊስቲክስ (በማኅበራዊ ክፍሎች መካከል ያለ ልዩነት)።',
        );
        trap = _tr(
          '⚠️ Matching Trap: Ethnolinguistics = Language & Culture; Sociolinguistics = Variation within a language.',
          '⚠️ Qabxii Qormaataa: Ethnolinguistics = Afaanii fi Aadaa; Sociolinguistics = Garaagarummaa afaan tokko keessatti.',
          '⚠️ የፈተና ወጥመድ፡ ኤትኖሊንግዊስቲክስ = ቋንቋና ባህል፤ ሶሺዮሊንግዊስቲክስ = በአንድ ቋንቋ ውስጥ የሚታይ ማኅበራዊ ልዩነት።',
        );
        break;
      case 'SOCIOCULTURAL':
      default:
        title = 'Socio-Cultural Anthropology';
        focus = _tr(
          '• Studies living human cultures and social organizations.\n• Ethnography: Prolonged firsthand fieldwork, descriptive, single community focus.\n• Ethnology: Synthetic, cross-cultural comparative analysis building general theoretical models.',
          '• Aadaa fi gurmaa\'ina hawaasa ammayyaa jiraatu qorata.\n• Eetnoogiraafii: Hawaasa tokko keessa yeroo dheeraaf jiraachuun qorannoo ibsaa gaggeessuu.\n• Eetnooloojii: Ragaa qorattoota hedduu walbira qabuun tiyoorii waliigalaa baasuu.',
          '• የሰው ልጆችን ባህልና ማኅበራዊ አደረጃጀት ያጠናል።\n• ኢትኖግራፊ (Ethnography)፡ በአንድ ማኅበረሰብ ውስጥ በመኖር የሚዘጋጅ ዝርዝር ገላጭ ጥናት።\n• ኢትኖሎጂ (Ethnology)፡ የተለያዩ ማኅበረሰቦችን በማነጻጸር አጠቃላይ ንድፈ-ሐሳቦችን ማመንጨት።',
        );
        trap = _tr(
          '⚠️ Exam Rule: Classical anthropologists = Tylor, Malinowski, Evans-Pritchard. Charles Darwin is an evolutionary biologist, NOT an anthropologist!',
          '⚠️ Qormaata HU: Hayyoota klassiikaa = Tylor, Malinowski, Evans-Pritchard. Chaarlis Daarwiin baayooloojistii dha malee antirooppooloojistii miti!',
          '⚠️ የፈተና ጥያቄ፡ ታይለር፣ ማሊኖውስኪ እና ኢቫንስ-ፕሪትቻርድ የአንትሮፖሎጂ ፈር-ቀዳጆች ሲሆኑ፤ ቻርለስ ዳርዊን ግን የባዮሎጂ ሳይንቲስት ነው።',
        );
        break;
    }

    return _detailCard(title, focus, trap, const Color(0xFF14B8A6));
  }

  Widget _buildUnit1PrincipleDetail() {
    String title = '';
    String focus = '';
    String trap = '';

    switch (_u1Principle) {
      case 'HOLISM':
        title = 'Holism & Broad Scope';
        focus = _tr(
          '• Broad Scope: Studies all humans across all continents, prehistoric and modern. Not limited by time or space.\n• Holism: Views human beings as integrated biocultural wholes, linking economics, kinship, religion, and ecology.',
          '• Bal\'ina Qorannoo: Ilma namaa hunda bakkaafi yeroo malee qorata.\n• Waliigalummaa (Holism): Jireenya ilma namaa hunda (diinagdee, firummaa, amantii) akka qaama tokkootti walitti qabee ilaala.',
          '• ሰፊ ሽፋን (Broad Scope)፡ የሰውን ልጅ በሁሉም ቦታና ዘመን ያጠናል።\n• ሁለንተናዊነት (Holism)፡ የሰውን ልጅ ኢኮኖሚ፣ ዝምድናና ሃይማኖት እንደ አንድ የተሳሰረ አካል አድርጎ ይመረምራል።',
        );
        trap = _tr(
          '⚠️ HU T/F Question: Stating anthropology\'s scope is limited by space or time is strictly FALSE!',
          '⚠️ Qormaata T/F: Antirooppooloojiin bakkaa fi yeroon daangeffameera jechuun SOBA!',
          '⚠️ የፈተና ጥያቄ፡ አንትሮፖሎጂ በጊዜና በቦታ የተገደበ ነው የሚለው አባባል ፈጽሞ ሐሰት (FALSE) ነው!',
        );
        break;
      case 'EMIC_ETIC':
        title = 'Emic vs. Etic Perspectives';
        focus = _tr(
          '• Emic Perspective: Insider\'s viewpoint; captures how native informants conceptualize and explain their own world.\n• Etic Perspective: Outsider\'s viewpoint; applies scientific, comparative, and cross-cultural analytical categories.',
          '• Emic (Ilaalcha Keessaa): Akkaataa abbaan aadaa jireenya isaa itti hiiku.\n• Etic (Ilaalcha Alaa): Mala saayintawaa fi walbira qabinsaatiin qorataan ibsu.',
          '• ኤሚክ (Emic)፡ የማኅበረሰቡ የውስጥ እይታ፤ ሰዎች ለባህላቸው የሚሰጡት ትርጉም።\n• ኤቲክ (Etic)፡ የውጭ ተመራማሪው ሳይንሳዊና ንጽጽራዊ ምልከታ።',
        );
        trap = _tr(
          '⚠️ Core Trap: Emic = Native insider subjective meaning; Etic = Researcher scientific framework.',
          '⚠️ Qabxii Guddaa: Emic = Abbaa aadaa; Etic = Qorataa saayinsii.',
          '⚠️ ወሳኝ ነጥብ፡ ኤሚክ = የባለቤቱ የውስጥ እይታ፤ ኤቲክ = የተመራማሪው ሳይንሳዊ እይታ።',
        );
        break;
      case 'MISCONCEPTIONS':
      default:
        title = 'The 4 Major Misconceptions About Anthropology';
        focus = _tr(
          '• Myth 1: Only studies "primitive" or isolated non-literate societies.\n• Myth 2: Only conducts fieldwork in remote rural villages.\n• Myth 3: Only digs up fossil bones and ancient ruins.\n• Myth 4: Aims to preserve outdated customs and backwardness in living human museums.',
          '• Dogoggora 1: Hawaasa qarooma hin qabne qofa qorata.\n• Dogoggora 2: Baadiyyaa fagoo qofa qorata.\n• Dogoggora 3: Lafee durii qofa qota.\n• Dogoggora 4: Aadaa boodatti hafaa akka muuziyeemiitti tursiisuuf yaala.',
          '• የተሳሳተ አመለካከት 1፡ ያልሰለጠኑ/ጥንታዊ ማኅበረሰቦችን ብቻ ያጠናል።\n• የተሳሳተ አመለካከት 2፡ ገጠርን ብቻ ያጠናል።\n• የተሳሳተ አመለካከት 3፡ አሮጌ አጥንት መቆፈር ብቻ ነው።\n• የተሳሳተ አመለካከት 4፡ ኋላ-ቀር ልማዶችን በሙዚየም ጠብቆ ማቆየት ይፈልጋል።',
        );
        trap = _tr(
          '⚠️ Reality: Contemporary anthropologists study modern corporations, hospitals, urban transit, and global institutions!',
          '⚠️ Dhugaan Jiru: Antirooppooloojiin ammayyaa dhaabbilee daldalaa, hospitaala, fi magaalaas ni qorata!',
          '⚠️ እውነታው፡ ዘመናዊ አንትሮፖሎጂ ዓለም አቀፍ ተቋማትን፣ ሆስፒታሎችንና ከተሞችንም ያጠናል።',
        );
        break;
    }

    return _detailCard(title, focus, trap, const Color(0xFF059669));
  }

  // ===========================================================================
  // UNIT 2: HUMAN CULTURE AND TIES THAT CONNECT
  // ===========================================================================
  Widget _buildUnit2Card() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFF59E0B), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.diversity_3, color: _c.accentGoldText, size: 22),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _tr(
                    '🌍 ANTH 1012 Unit 2: Culture, Kinship, Marriage & Family',
                    '🌍 ANTH 1012 Kutaa 2: Aadaa, Firummaa, Gaa\'ela & Maatii',
                    '🌍 ANTH 1012 ክፍል 2፡ ባህል፣ ዝምድና፣ ጋብቻና ቤተሰብ',
                  ),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _chip(
                  label: _tr('🎭 Culture & Features', '🎭 Aadaa & Amala', '🎭 ባህልና መገለጫዎቹ'),
                  isSelected: _u2Tab == 'CULTURE',
                  onTap: () => setState(() => _u2Tab = 'CULTURE'),
                  activeColor: const Color(0xFFF59E0B),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _chip(
                  label: _tr('💍 Kinship & Marriage', '💍 Firummaa & Gaa\'ela', '💍 ዝምድናና ጋብቻ'),
                  isSelected: _u2Tab == 'KINSHIP',
                  onTap: () => setState(() => _u2Tab = 'KINSHIP'),
                  activeColor: const Color(0xFFD97706),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (_u2Tab == 'CULTURE') ...[
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _chip(
                    label: 'Tylor\'s Definition',
                    isSelected: _u2Culture == 'TYLOR',
                    onTap: () => setState(() => _u2Culture = 'TYLOR'),
                    activeColor: const Color(0xFFF59E0B),
                  ),
                  const SizedBox(width: 6),
                  _chip(
                    label: 'Adaptive / Maladaptive',
                    isSelected: _u2Culture == 'ADAPTIVE',
                    onTap: () => setState(() => _u2Culture = 'ADAPTIVE'),
                    activeColor: const Color(0xFFF59E0B),
                  ),
                  const SizedBox(width: 6),
                  _chip(
                    label: 'Ethnocentrism vs Relativism',
                    isSelected: _u2Culture == 'RELATIVISM',
                    onTap: () => setState(() => _u2Culture = 'RELATIVISM'),
                    activeColor: const Color(0xFFF59E0B),
                  ),
                  const SizedBox(width: 6),
                  _chip(
                    label: 'Mechanisms of Change',
                    isSelected: _u2Culture == 'CHANGE',
                    onTap: () => setState(() => _u2Culture = 'CHANGE'),
                    activeColor: const Color(0xFFF59E0B),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _buildUnit2CultureDetail(),
          ] else ...[
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _chip(
                    label: 'Incest & Exogamy',
                    isSelected: _u2Kinship == 'MARRIAGE',
                    onTap: () => setState(() => _u2Kinship = 'MARRIAGE'),
                    activeColor: const Color(0xFFD97706),
                  ),
                  const SizedBox(width: 6),
                  _chip(
                    label: 'Cross vs Parallel Cousins',
                    isSelected: _u2Kinship == 'COUSINS',
                    onTap: () => setState(() => _u2Kinship = 'COUSINS'),
                    activeColor: const Color(0xFFD97706),
                  ),
                  const SizedBox(width: 6),
                  _chip(
                    label: 'Levirate / Sororate / Polygamy',
                    isSelected: _u2Kinship == 'LEVIRATE',
                    onTap: () => setState(() => _u2Kinship = 'LEVIRATE'),
                    activeColor: const Color(0xFFD97706),
                  ),
                  const SizedBox(width: 6),
                  _chip(
                    label: 'Bride Price / Dowry',
                    isSelected: _u2Kinship == 'TRANSACTIONS',
                    onTap: () => setState(() => _u2Kinship = 'TRANSACTIONS'),
                    activeColor: const Color(0xFFD97706),
                  ),
                  const SizedBox(width: 6),
                  _chip(
                    label: 'Residence & Descent',
                    isSelected: _u2Kinship == 'RESIDENCE',
                    onTap: () => setState(() => _u2Kinship = 'RESIDENCE'),
                    activeColor: const Color(0xFFD97706),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _buildUnit2KinshipDetail(),
          ],
        ],
      ),
    );
  }

  Widget _buildUnit2CultureDetail() {
    String title = '';
    String focus = '';
    String trap = '';

    switch (_u2Culture) {
      case 'TYLOR':
        title = 'E.B. Tylor Definition & Culture Characteristics';
        focus = _tr(
          '• Culture: "That complex whole which includes knowledge, belief, art, morals, law, custom..."\n• Characteristics: Learned via enculturation (never genetic), shared, symbolic, integrated, dynamic (ever-changing).',
          '• E.B. Tylor: "Guutummaa walxaxaa beekumsa, amantii, aartii, naamusa, seera, duudhaa..."\n• Aadaan barama (jiiniitiin miti), qoodama, mallattoon guutama, yeroon jijjiirama.',
          '• ታይለር፡ "ዕውቀትን፣ እምነትን፣ ሥነ-ጥበብን፣ ሕግንና ልማድን ያካተተ ውስብስብ ድምር ነው..."\n• መገለጫዎች፡ በማኅበረሰብ ውስጥ የሚማሩት (በዘር አይወረስም)፣ ተጋሪ፣ ምልክታዊ፣ ሁልጊዜ ተለዋዋጭ።',
        );
        trap = _tr(
          '⚠️ HU Exam Question: Culture is NEVER transmitted biologically through DNA, and is NEVER completely static!',
          '⚠️ Qabxii Qormaataa: Aadaan jiiniitiin hin darbu, dhaabbataas miti!',
          '⚠️ የፈተና ጥያቄ፡ ባህል በዘረ-መል አይወረስም፤ ፈጽሞም የማይለወጥ (static) አይደለም!',
        );
        break;
      case 'ADAPTIVE':
        title = 'Adaptive & Maladaptive Feature of Culture';
        focus = _tr(
          '• Adaptive: Cultural traits enable humans to adapt to ecological environments and expand technology.\n• Maladaptive: The same traits may cause unintended environmental degradation and long-term societal hazards.\n• Verbatim Exam Example: Automobiles allow rapid movement (adaptive), but emit toxic exhausts driving ozone depletion and global warming (maladaptive).',
          '• Madaqsaa (Adaptive): Aadaan dachee madaquuf nama gargaara.\n• Miidhaa (Maladaptive): Gochi sun deebi\'ee balaa uumuu danda\'a.\n• Fkn HU Exam: Konkolaataan fageenya gabaabsa (adaptive), garuu aaraan qilleensa mancaasa (maladaptive).',
          '• አላማጅ (Adaptive)፡ ሰዎችን ከአካባቢ ጋር እንዲላመዱ ያደርጋል።\n• ጉዳት አምጪ (Maladaptive)፡ የከባቢ አየር ብክለትና አደጋዎችን ሊያስከትል ይችላል።\n• የፈተና ምሳሌ፡ መኪና ጉዞን ያቀላል (adaptive)፤ ጭሱ ግን አየርን ይበክላል (maladaptive)።',
        );
        trap = _tr(
          '⚠️ Verbatim HU Midterm Q6: Culture can be both Adaptive and Maladaptive simultaneously!',
          '⚠️ Qormaata HU: Aadaan Adaptive fi Maladaptive ta\'uu danda\'a!',
          '⚠️ የፈተና ጥያቄ፡ ባህል በአንድ ጊዜ አላማጅና ጉዳት አምጪ (Adaptive & Maladaptive) ሊሆን ይችላል!',
        );
        break;
      case 'RELATIVISM':
        title = 'Ethnocentrism vs. Cultural Relativism';
        focus = _tr(
          '• Ethnocentrism: Evaluating other cultures using one\'s own cultural standards as superior; leads to cultural bias.\n• Cultural Relativism: Methodological stance that cultural practices must be understood within their own cultural context.\n• Human Rights: Extreme moral relativism leaves no room to criticize injustice; balanced by Universal Human Rights.',
          '• Eetnoosentiiriizimii: Aadaa ofii isa gaarii gochuun kan namaa tuffachuu.\n• Cultural Relativism: Aadaa tokko haala qabatamaa isaa keessatti hubachuu.\n• Mirga Namoomaa: Mirgi namoomaa addunyaa gochoota hamoo aadaa qeequuf gargaara.',
          '• ኢትኖሴንትሪዝም፡ የራስን ባህል የበላይ አድርጎ የሌሎችን ማጣጣልና መናቅ።\n• ባህላዊ አንፃራዊነት፡ ባህልን በራሱ ማኅበራዊ አውድ መረዳት።\n• ሰብዓዊ መብቶች፡ ማንኛውም ጎጂ ባህል በዓለም አቀፍ የሰብዓዊ መብቶች መርሆዎች ይመረመራል።',
        );
        trap = _tr(
          '⚠️ Exam Rule: Anthropologists advocate Methodological Relativism for objective study, NOT extreme ethical nihilism.',
          '⚠️ Qabxii Guddaa: Antirooppooloojistoonni Methodological Relativism qofa deggeru.',
          '⚠️ የፈተና ወጥመድ፡ አንትሮፖሎጂስቶች ለጥናት የሚጠቀሙት ዘዴያዊ አንፃራዊነትን (Methodological Relativism) ነው።',
        );
        break;
      case 'CHANGE':
      default:
        title = 'Mechanisms of Cultural Change';
        focus = _tr(
          '• Enculturation: Lifelong learning of one\'s own culture from birth. (An internal transmission process, NOT a cross-cultural change mechanism!).\n• Diffusion: Borrowing cultural traits between societies (Direct, Forced, Indirect).\n• Acculturation: Massive ongoing cultural exchange resulting from continuous firsthand contact.',
          '• Enculturation: Aadaa ofii daa\'imummaa irraa barachuu (Jijjiirama aadaalee gidduu miti!).\n• Diffusion: Aadaa walirraa ergifachuu (kallattiin, dirqiin, al-kallattiin).\n• Acculturation: Walitti dhufeenya yeroo dheeraatiin aadaa jijjiirrachuu.',
          '• ኢንካልቸሬሽን (Enculturation)፡ የራስን ባህል ከውልደት ጀምሮ መማር (ይህ የውስጥ ትውውቅ እንጂ የባህሎች ልውውጥ አይደለም!)።\n• ዲፊዩዥን (Diffusion)፡ ባህልን ከአንዱ ማኅበረሰብ ወደ ሌላው ማሰራጨት።\n• አካልቸሬሽን (Acculturation)፡ በቀጣይነት በሚደረግ የገጽ ለገጽ ግንኙነት ባህልን መጋራት።',
        );
        trap = _tr(
          '⚠️ HU Midterm Trap: Enculturation is NOT a mechanism of cross-cultural change between two societies!',
          '⚠️ Qabxii Qormaataa: Enculturation jijjiirama aadaalee gidduu miti!',
          '⚠️ የፈተና ወጥመድ፡ ኢንካልቸሬሽን በባህሎች መካከል የሚፈጠር የለውጥ ዘዴ አይደለም!',
        );
        break;
    }

    return _detailCard(title, focus, trap, const Color(0xFFF59E0B));
  }

  Widget _buildUnit2KinshipDetail() {
    String title = '';
    String focus = '';
    String trap = '';

    switch (_u2Kinship) {
      case 'MARRIAGE':
        title = 'Incest Taboo & Exogamy vs. Endogamy';
        focus = _tr(
          '• Incest Taboo: Universal cultural prohibition against sexual relations and marriage between nuclear family members.\n• Exogamy: Mandates marrying OUTSIDE one\'s defined kin group or clan (extends alliances and political cooperation).\n• Endogamy: Mandates marrying WITHIN one\'s group, caste, or religion.',
          '• Incest Taboo: Lagannaa fira dhihoo fuudhuu (hawaasa hunda keessatti dhowwaadha).\n• Exogamy: Gosa ofiitii ala fuudhuu (hariiroo gosa biraa waliin cimsuf).\n• Endogamy: Gosa ykn garee ofii keessaa qofa fuudhuu.',
          '• የቅርብ ዘመድ ጋብቻ ክልከላ (Incest Taboo)፡ በሁሉም ማኅበረሰብ ውስጥ ያለ ክልከላ ነው።\n• ኤክሶጋሚ (Exogamy)፡ ከራስ ጎሳ ውጭ ብቻ ማግባት (ትብብርን ለማስፋት)።\n• ኤንዶጋሚ (Endogamy)፡ ከራስ ጎሳ ወይም ማኅበረሰብ ውስጥ ብቻ ማግባት።',
        );
        trap = _tr(
          '⚠️ Core Trap: Exogamy creates outward alliances; Endogamy preserves inward property and purity.',
          '⚠️ Qabxii Guddaa: Exogamy tumsa alaatiif; Endogamy qabeenya keessaa eeguuf.',
          '⚠️ ወሳኝ ነጥብ፡ ኤክሶጋሚ የውጭ ትብብርን ሲፈጥር፤ ኤንዶጋሚ የውስጥ ሀብትንና አንድነትን ይጠብቃል።',
        );
        break;
      case 'COUSINS':
        title = 'Cross Cousins vs. Parallel Cousins';
        focus = _tr(
          '• Cross Cousins: Children of siblings of the OPPOSITE sex (Mother\'s Brother\'s children and Father\'s Sister\'s children). Most common preferential marriage globally!\n• Parallel Cousins: Children of siblings of the SAME sex (Mother\'s Sister\'s children and Father\'s Brother\'s children).',
          '• Cross Cousins: Ijoollee eessumaa (obboleessa haadhaa) fi ijoollee adaadaa (obboleettii abbaa) - Gaa\'elaaf baay\'ee jaalatama.\n• Parallel Cousins: Ijoollee haboo (obboleettii haadhaa) fi ijoollee wasiilaa (obboleessa abbaa).',
          '• ክሮስ ካዝንስ (Cross Cousins)፡ የተቃራኒ ጾታ ወንድምና እህት ልጆች (የእናት ወንድም እና የአባት እህት ልጆች)። ለጋብቻ ተመራጭ ናቸው።\n• ፓራላል ካዝንስ (Parallel Cousins)፡ የአንድ ዓይነት ጾታ ወንድምና እህት ልጆች (የእናት እህት እና የአባት ወንድም ልጆች)።',
        );
        trap = _tr(
          '⚠️ HU Exam Question: Cross cousins = children of siblings of the opposite sex!',
          '⚠️ Qabxii Qormaataa: Cross cousins = ijoollee obbolaa saala faallaa ti!',
          '⚠️ የፈተና ጥያቄ፡ ክሮስ ካዝንስ የሚባሉት የተቃራኒ ጾታ ወንድምና እህት ልጆች ናቸው!',
        );
        break;
      case 'LEVIRATE':
        title = 'Levirate, Sororate & Polygamy Types';
        focus = _tr(
          '• Levirate: Custom whereby a widow marries the brother of her deceased husband.\n• Sororate: Custom whereby a widower marries the sister of his deceased wife.\n• Polygyny: Marriage of 1 man to multiple women (Sororal = wives are sisters).\n• Polyandry: Marriage of 1 woman to multiple men.',
          '• Levirate: Niitiin abbaan warraa du\'e obboleessa abbaa warraa du\'e sanaa heerumuu.\n• Sororate: Dhiirri niitiin jalaa duute obboleettii ishee fuudhuu.\n• Polygyny: Dhiira 1 fi dubartoota 2+ (Sororal = dubartoonni obboleettota).\n• Polyandry: Dubartii 1 fi dhiirota 2+.',
          '• ሌቪሬት (Levirate)፡ ባል የሞተባት ሴት የሟች ባሏን ወንድም እንድታገባ የሚደረግ ሥርዓት።\n• ሶሮሬት (Sororate)፡ ሚስቱ የሞተችበት ባል የሟች ሚስቱን እህት እንዲያገባ የሚደረግ ሥርዓት።\n• ፖሊጂኒ፡ የአንድ ወንድና የብዙ ሴቶች ጋብቻ፤ ፖሊአንድሪ፡ የአንዲት ሴትና የብዙ ወንዶች ጋብቻ።',
        );
        trap = _tr(
          '⚠️ HU Exam Match: Levirate = Widow + Deceased Husband\'s Brother; Sororate = Widower + Deceased Wife\'s Sister.',
          '⚠️ Qormaata HU: Levirate = Obboleessa abbaa warraa; Sororate = Obboleettii haadha warraa.',
          '⚠️ የፈተና ጥያቄ፡ ሌቪሬት = የሟች ባል ወንድም፤ ሶሮሬት = የሟች ሚስት እህት።',
        );
        break;
      case 'TRANSACTIONS':
        title = 'Economic Transactions of Marriage';
        focus = _tr(
          '• Bride Price (Bridewealth): Wealth transfer from groom\'s kin to bride\'s kin; legitimizes children and stabilizes marriage by reducing divorce.\n• Bride Service: Groom works physically for bride\'s parents.\n• Dowry: Wealth transfer from bride\'s family to the groom or new conjugal household.',
          '• Gabbara (Bride Price): Horii warri gurbaa warra intalaatiif kennan; seera-qabeessummaa fi ijoollee mirkaneessa.\n• Bride Service: Gurbaan warra intalaatiif hojii humnaa hojjechuu.\n• Dowry: Qabeenya warri intalaa warra gurbaatiif kennani dha.',
          '• ጥሎሽ/የሙሽሪት ዋጋ (Bride Price)፡ ከሙሽራው ቤተሰብ ለሙሽሪት ቤተሰብ የሚሰጥ ከብት/ገንዘብ፤ ፍቺን ይቀንሳል።\n• ብራይድ ሰርቪስ፡ ሙሽራው ለሙሽሪት ወላጆች በጉልበቱ የሚያገለግለው።\n• ዳውሪ (Dowry)፡ ከሙሽሪት ቤተሰብ ለሙሽራው የሚሰጥ ሀብት።',
        );
        trap = _tr(
          '⚠️ High-Yield Trap: Bride price goes from GROOM to BRIDE\'S kin; Dowry goes from BRIDE to GROOM.',
          '⚠️ Qabxii Guddaa: Gabbarri gurbaarraa gara intalaatti; Dowry immoo intalarraa gara gurbaatti.',
          '⚠️ ወሳኝ ነጥብ፡ ብራይድ ፕራይስ ከሙሽራው ወገን ለሙሽሪት ቤተሰብ፤ ዳውሪ ደግሞ ከሙሽሪት ወገን ለሙሽራው ይሰጣል።',
        );
        break;
      case 'RESIDENCE':
      default:
        title = 'Post-Marital Residence & Rules of Descent';
        focus = _tr(
          '• Residence: Patrilocal (with husband\'s father ~70%), Matrilocal (with wife\'s kin), Avunculocal (with husband\'s maternal uncle), Neolocal (independent home, nuclear families).\n• Descent: Patrilineal (male line only), Matrilineal (female line only), Cognatic (bilateral through either sex).',
          '• Jireenya Gaa\'ela Boodaa: Patrilocal (warra abbaa gurbaa ~70%), Matrilocal (warra haadha intalaa), Avunculocal (eessuma bira), Neolocal (of danda\'anii ba\'uu).\n• Hidda Dhalataa: Patrilineal (karaa abbaa qofa), Matrilineal (karaa haadhaa qofa), Cognatic (gama lachuu).',
          '• የድህረ-ጋብቻ መኖሪያ፡ ፓትሪሎካል (ከባል አባት ጋር ~70%)፣ ማትሪሎካል (ከሚስት ወገን ጋር)፣ አቫንኩሎካል (ከአጎት ጋር)፣ ኒዮሎካል (ራሳቸውን ችለው)።\n• የዘር-ሐረግ፡ ፓትሪሊኒያል (በአባት መስመር ብቻ)፣ ማትሪሊኒያል (በእናት መስመር ብቻ)፣ ኮግናቲክ (በሁለቱም ወገን)።',
        );
        trap = _tr(
          '⚠️ Residence Trap: Modern urban nuclear families predominantly adopt Neolocal residence.',
          '⚠️ Qabxii Qormaataa: Maatiin ammayyaa magaalaa keessatti Neolocal filatu.',
          '⚠️ የፈተና ወጥመድ፡ ዘመናዊ የከተማ ኑሮ አዲስ ተጋቢዎች ኒዮሎካል (Neolocal) መኖሪያን ይመርጣሉ።',
        );
        break;
    }

    return _detailCard(title, focus, trap, const Color(0xFFD97706));
  }

  // ===========================================================================
  // UNIT 3: HUMAN DIVERSITY & CULTURE AREAS OF ETHIOPIA
  // ===========================================================================
  Widget _buildUnit3Card() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFF10B981), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.terrain, color: Color(0xFF34D399), size: 22),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _tr(
                    '🌍 ANTH 1012 Unit 3: Human Diversity & Ethiopian Culture Areas',
                    '🌍 ANTH 1012 Kutaa 3: Garaagarummaa Namaa & Naannoolee Aadaa Itoophiyaa',
                    '🌍 ANTH 1012 ክፍል 3፡ የሰው ልጅ ልዩነትና የኢትዮጵያ የባህል ቀጠናዎች',
                  ),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _chip(
                  label: _tr('🧬 Adaptation & Diversity', '🧬 Madaqinsa & Uumama', '🧬 መላመድና ልዩነት'),
                  isSelected: _u3Tab == 'DIVERSITY',
                  onTap: () => setState(() => _u3Tab = 'DIVERSITY'),
                  activeColor: const Color(0xFF10B981),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _chip(
                  label: _tr('🌾 Culture Areas', '🌾 Naannoolee Aadaa', '🌾 የባህል ቀጠናዎች'),
                  isSelected: _u3Tab == 'CULTURE_AREAS',
                  onTap: () => setState(() => _u3Tab = 'CULTURE_AREAS'),
                  activeColor: const Color(0xFF059669),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (_u3Tab == 'DIVERSITY') ...[
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _chip(
                    label: 'Biocultural Animal',
                    isSelected: _u3Diversity == 'BIOCULTURAL',
                    onTap: () => setState(() => _u3Diversity = 'BIOCULTURAL'),
                    activeColor: const Color(0xFF10B981),
                  ),
                  const SizedBox(width: 6),
                  _chip(
                    label: '3 Facts of Evolution',
                    isSelected: _u3Diversity == 'EVOLUTION',
                    onTap: () => setState(() => _u3Diversity = 'EVOLUTION'),
                    activeColor: const Color(0xFF10B981),
                  ),
                  const SizedBox(width: 6),
                  _chip(
                    label: 'Adaptation vs Acclimatization',
                    isSelected: _u3Diversity == 'ADAPTATION',
                    onTap: () => setState(() => _u3Diversity = 'ADAPTATION'),
                    activeColor: const Color(0xFF10B981),
                  ),
                  const SizedBox(width: 6),
                  _chip(
                    label: 'Bergmann\'s Rule & Melanin',
                    isSelected: _u3Diversity == 'BERGMANN',
                    onTap: () => setState(() => _u3Diversity = 'BERGMANN'),
                    activeColor: const Color(0xFF10B981),
                  ),
                  const SizedBox(width: 6),
                  _chip(
                    label: 'Race: Grand Illusion',
                    isSelected: _u3Diversity == 'RACE_MYTH',
                    onTap: () => setState(() => _u3Diversity = 'RACE_MYTH'),
                    activeColor: const Color(0xFF10B981),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _buildUnit3DiversityDetail(),
          ] else ...[
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _chip(
                    label: 'Plough Culture Area',
                    isSelected: _u3Area == 'PLOUGH',
                    onTap: () => setState(() => _u3Area = 'PLOUGH'),
                    activeColor: const Color(0xFF059669),
                  ),
                  const SizedBox(width: 6),
                  _chip(
                    label: 'Enset Culture Area',
                    isSelected: _u3Area == 'ENSET',
                    onTap: () => setState(() => _u3Area = 'ENSET'),
                    activeColor: const Color(0xFF059669),
                  ),
                  const SizedBox(width: 6),
                  _chip(
                    label: 'Pastoral Culture Area',
                    isSelected: _u3Area == 'PASTORAL',
                    onTap: () => setState(() => _u3Area = 'PASTORAL'),
                    activeColor: const Color(0xFF059669),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _buildUnit3AreaDetail(),
          ],
        ],
      ),
    );
  }

  Widget _buildUnit3DiversityDetail() {
    String title = '';
    String focus = '';
    String trap = '';

    switch (_u3Diversity) {
      case 'BIOCULTURAL':
        title = 'The Biocultural Animal & Human Traits';
        focus = _tr(
          '• Biocultural Animal: Humans adapt via dual inheritance—biological capacities and cultural innovations (fire, shelter, clothing in harsh environments).\n• Characteristics: Anatomical (bipedalism, big brain, small teeth) vs. Cultural (symbolic language communication, relying on tools for survival).',
          '• Biocultural Animal: Ilmi namaa baayoloojii fi aadaa isaatiin walfaana madaqee jiraata.\n• Amala Qaamaa (miilaan adeemuu, sammuu bal\'aa) vs Amala Aadaa (afaan mallattooleen walqunnamuu, aadaatti dhimma bahuu).',
          '• ባዮ-ባህላዊ እንስሳ፡ የሰው ልጅ በአካላዊ አወቃቀሩና በባህላዊ መሣሪያዎቹ ተጣምሮ የሚኖር ፍጡር ነው።\n• አካላዊ መገለጫዎች (በእግር መራመድ፣ ትልቅ አንጎል) እና ባህላዊ መገለጫዎች (ረቂቅ ቋንቋን መጠቀም፣ መሣሪያዎችን ማምረት)።',
        );
        trap = _tr(
          '⚠️ HU Exam Question: Symbolic language communication is a CULTURAL characteristic, not anatomical!',
          '⚠️ Qabxii Qormaataa: Afaaniin walqunnamuun amala aadaati malee qaamaa miti!',
          '⚠️ የፈተና ጥያቄ፡ በቋንቋ መግባባት የሰው ልጅ ባህላዊ እንጂ አካላዊ መገለጫ አይደለም!',
        );
        break;
      case 'EVOLUTION':
        title = 'The 3 Independent Facts of Evolution';
        focus = _tr(
          '• 1. Replication: Living organisms reproduce and produce offspring.\n• 2. Variation: Offspring are to some extent dissimilar from siblings and parents.\n• 3. Selection: Environmental pressures select adaptive variants conferring differential reproductive success.',
          '• 1. Replication: Uumamni wal horuu.\n• 2. Variation: Ilmaan dhalatan warra isaaniirraa adda ta\'uu.\n• 3. Selection: Warri qilleensatti madaqan lubbuun hafanii kaan dhabamuu.',
          '• 1. ሬፕሊኬሽን፡ መባዛትና መወለድ።\n• 2. ቫሪዬሽን፡ ልጆች ከወላጆቻቸው በተወሰነ መልኩ የተለዩ መሆናቸው።\n• 3. ሴሌክሽን፡ ከአካባቢ ጋር የተጣጣሙት በሕይወት መትረፋቸው።',
        );
        trap = _tr(
          '⚠️ HU Exam Match: Variation = Offspring dissimilar from parents; Selection = Survival of the fitted.',
          '⚠️ Qormaata HU: Variation = Ilmaan adda ta\'uu; Selection = Warra madaqetu hafa.',
          '⚠️ የፈተና ጥያቄ፡ ቫሪዬሽን = ልጆች ከወላጆች መለያየታቸው፤ ሴሌክሽን = የተጣጣሙት በሕይወት መትረፋቸው።',
        );
        break;
      case 'ADAPTATION':
        title = 'Adaptation vs. Acclimatization vs. Habituation';
        focus = _tr(
          '• Adaptation: Permanent, non-reversible genetic/biological change across generations through natural selection.\n• Acclimatization: Rapid, reversible physiological adjustment within an individual\'s lifetime (e.g. hematocrit elevation at high altitudes in Bale/Simien).\n• Habituation: Psychological/neurological sensory adjustment.',
          '• Adaptation: Jijjiirama jiinii dhaabbataa kan dhalootaa dhalootatti darbu.\n• Acclimatization: Jijjiirama qaamaa yeroo gabaabaa kan namni naannoo haaraa gaara ba\'u dhiigni diimaan dabalu (deebi\'ee kan badu).\n• Habituation: Madaqinsa sammuu.',
          '• አዳፕቴሽን፡ በትውልዶች ሂደት የሚተላለፍ ቋሚ የዘረ-መል ለውጥ።\n• አክላይማታይዜሽን፡ አንድ ሰው በሕይወት ዘመኑ ውስጥ ለአካባቢው የሚሰጠው ጊዜያዊና ተመላሽ የሆነ የፊዚዮሎጂ ለውጥ (ደጋ ሲወጡ የደም ቀይ ሴሎች መጨመር)።',
        );
        trap = _tr(
          '⚠️ High-Altitude Exam Trap: Increased red blood cell count at high altitude is ACCLIMATIZATION, not adaptation!',
          '⚠️ Qabxii Guddaa: Dhiigni diimaan gaaratti dabaluun Acclimatization dha malee adaptation miti!',
          '⚠️ የፈተና ወጥመድ፡ ደጋ ቦታ ሲወጡ የቀይ የደም ሴሎች ቁጥር መጨመር አክላይማታይዜሽን እንጂ አዳፕቴሽን አይደለም!',
        );
        break;
      case 'BERGMANN':
        title = 'Bergmann\'s Rule & Melanin Skin Adaptation';
        focus = _tr(
          '• Bergmann\'s Rule: Cold regions select shorter, stockier bodies with greater mass (Arctic Inuit) to retain heat; hot regions select taller, slender bodies to release heat.\n• Melanin & Skin Color: Tropics require dark melanin to prevent UV radiation damage and skin cancer; northern Europe selects light skin to allow UV-B for Vitamin D synthesis.',
          '• Seera Bergmann: Naannoo qorraatti qaamni gabaabaa fi furdaan hoo\'a qabata; naannoo ho\'aatti qaamni dheeraa fi qalla\'aan hoo\'a baasa.\n• Melanin: Naannoo oowwaatti ifa aduu ittisuuf gurraacha; naannoo qorraatti Vaayitaaminii D oomishuuf adii.',
          '• የበርግማን ሕግ፡ በብርዳማ አካባቢ ሙቀትን ለመጠበቅ አጭርና ወፈር ያለ ሰውነት፤ በሞቃታማ አካባቢ ሙቀትን ለማስወጣት ረጅምና ቀጠን ያለ ሰውነት።\n• ሜላኒን፡ በሞቃት አካባቢ ከፀሐይ ለመከላከል ጥቁር ቆዳ፤ በብርዳማ አካባቢ ቫይታሚን ዲ ለማመንጨት ነጭ ቆዳ።',
        );
        trap = _tr(
          '⚠️ Module Fact: Light skin in high latitudes was favored to synthesize Vitamin D and prevent bone rickets!',
          '⚠️ Qabxii Qormaataa: Gogaan adii Vaayitaaminii D oomishuun dhukkuba lafee (rickets) ittisa!',
          '⚠️ የፈተና ጥያቄ፡ ነጣ ያለ ቆዳ ቫይታሚን ዲን በማመንጨት የአጥንት መሳሳትን (ሪኬትስ) ለመከላከል ያገለግላል!',
        );
        break;
      case 'RACE_MYTH':
      default:
        title = 'Why Race is a "Grand Illusion" / Social Construct';
        focus = _tr(
          '• Race is a social/cultural construction, NOT a biological reality.\n• R.C. Lewontin (1972): >85% of total human genetic variation occurs WITHIN any given local population; only ~6-10% exists between continents.\n• Human traits vary continuously along geographic clines without discrete boundaries.',
          '• Sanyiin (race) wanta hawaasni sammuu isaatiin uume malee baayoloojii miti.\n• Qorannoo Lewontin (1972): Garaagarummaan jiinii %85 ol uummata tokko keessatti argama malee sanyii adda addaa gidduutti miti.',
          '• ዘር ማኅበራዊ ፈጠራ እንጂ ባዮሎጂካዊ እውነታ አይደለም።\n• ሌዎንቲን (1972)፡ ከ85% በላይ የሚሆነው የሰው ልጅ የዘረ-መል ልዩነት የሚገኘው በአንድ ማኅበረሰብ ውስጥ እንጂ በዘሮች መካከል አይደለም።',
        );
        trap = _tr(
          '⚠️ Exam Rule: Anthropologists define biological race as a "scientific myth" and "grand illusion".',
          '⚠️ Qabxii Qormaataa: Antirooppooloojiin sanyii baayoloojii akka sobaatti (illusion) ilaala.',
          '⚠️ የፈተና ወጥመድ፡ አንትሮፖሎጂስቶች ባዮሎጂካዊ ዘርን "ሳይንሳዊ ተረት" እና ማኅበራዊ ፈጠራ ብለው ይጠሩታል።',
        );
        break;
    }

    return _detailCard(title, focus, trap, const Color(0xFF10B981));
  }

  Widget _buildUnit3AreaDetail() {
    String title = '';
    String focus = '';
    String trap = '';

    switch (_u3Area) {
      case 'PLOUGH':
        title = 'Plough Culture Area of Ethiopia';
        focus = _tr(
          '• Geography: Northern and central highlands of Ethiopia (Amhara, Tigray, highland Oromo).\n• Subsistence: Cereal grain agriculture utilizing ox-drawn wooden ard plough (teff, wheat, barley, pulses).\n• Social Organization: Nuclear family farmsteads, stratified land tenancy systems historically.',
          '• Teessuma: Gaarren kaabaa fi giddu-galeessa Itoophiyaa.\n• Qonna: Qonna qotiyyoo fayyadamuun midhaan habbuuqii (xaafii, qamadii, garbuu) oomishu.\n• Gurmaa\'ina: Maatii qonnaa fi qabiyyee lafaa.',
          '• መልክዓ-ምድር፡ የሰሜኑና የመካከለኛው የኢትዮጵያ ደጋማ ክፍል (አማራ፣ ትግራይ፣ የደጋው ኦሮሞ)።\n• የአመራረት ዘዴ፡ በሬ በማረም የሚካሄድ የእህል እርሻ (ጤፍ፣ ስንዴ፣ ገብስ)።',
        );
        trap = _tr(
          '⚠️ Distinction: Plough Culture Area = Ox-drawn grain farming; Enset = False banana; Pastoral = Herd mobility.',
          '⚠️ Garaagarummaa: Plough = Qotiyyoo; Enset = Warqee; Pastoral = Horsiisee bulaa.',
          '⚠️ ልዩነት፡ የበሬ እርሻ = እህል ማምረት፤ የእንሰት ቀጠና = ቆጮ፤ አርብቶ አደር = ተንቀሳቃሽ ከብት እርባታ።',
        );
        break;
      case 'ENSET':
        title = 'Enset Culture Area of Ethiopia';
        focus = _tr(
          '• Geography: Southern and southwestern highlands (Gurage, Sidama, Gedeo, Wolayta, Hadiya, Kafficho).\n• Subsistence: Cultivation of Ensete ventricosum ("false banana") yielding kocho, bulla, and amicho.\n• Ecology: High caloric density per hectare supporting extremely dense sedentary populations and soil conservation.',
          '• Teessuma: Kibba fi kibba-lixa Itoophiyaa (Guraagee, Sidaamaa, Gedeo, Walaayittaa).\n• Qonna: Warqee (Inseet) oomishuun kochoo fi bu\'laa qopheessuu.\n• Haala Qilleensaa: Hawaasa baay\'ee hedduminaan iddoo murtaa\'aatti qubata.',
          '• መልክዓ-ምድር፡ የደቡብና ደቡብ ምዕራብ ኢትዮጵያ ደጋማ ቦታዎች (ጉራጌ፣ ሲዳማ፣ ጌዴኦ፣ ወላይታ)።\n• የአመራረት ዘዴ፡ እንሰትን በማምረት ቆጮ፣ ቡላና አሚቾ ማዘጋጀት፤ ከፍተኛ የሕዝብ ቁጥርን መመገብ ይችላል።',
        );
        trap = _tr(
          '⚠️ Module Fact: Enset supports one of the highest rural population densities in Africa without soil depletion.',
          '⚠️ Qabxii Guddaa: Warqeen biyyoo osoo hin miihin uummata hedduu nyaachisa.',
          '⚠️ ወሳኝ ነጥብ፡ እንሰት አፈር ሳይሸረሸር እጅግ ከፍተኛ የገጠር ሕዝብን የመመገብ አቅም አለው።',
        );
        break;
      case 'PASTORAL':
      default:
        title = 'Pastoral Culture Area of Ethiopia';
        focus = _tr(
          '• Geography: Arid and semi-arid lowland peripheries of Ethiopia (Afar, Somali, Borana Oromo).\n• Subsistence: Pastoral nomadism and transhumance herding camels, cattle, sheep, and goats.\n• Key Trait: High spatial mobility of people and livestock herds; communal rangeland tenure governed by customary assemblies.',
          '• Teessuma: Gammoojjii qilleensa gogaa qabu (Afaar, Somaalee, Oromoo Booranaa).\n• Qonna: Loon, gaala, fi re\'ee horsiisuun bakkaa bakkatti socho\'uu.\n• Amala Isa Guddaa: Sochii olaanaa (high mobility) uummataa fi horii.',
          '• መልክዓ-ምድር፡ የኢትዮጵያ ቆላማና ደረቅ ድንበር አካባቢዎች (አፋር፣ ሶማሌ፣ ቦረና ኦሮሞ)።\n• የአመራረት ዘዴ፡ ግመሎችንና ከብቶችን በማርባት ከቦታ ወደ ቦታ የሚደረግ ከፍተኛ እንቅስቃሴ (High mobility)።',
        );
        trap = _tr(
          '⚠️ Verbatim HU Final Exam Q11: Pastoral culture area is defined by "HIGH MOBILITY of people and livestock herds"!',
          '⚠️ Qormaata HU: Horsiisee bulaan sochii olaanaa (high mobility) horiifi namaatiin beekama!',
          '⚠️ የፈተና ጥያቄ፡ የአርብቶ አደር ቀጠና መገለጫው የሰዎችና የእንስሳት "ከፍተኛ ተንቀሳቃሽነት" (high mobility) ነው!',
        );
        break;
    }

    return _detailCard(title, focus, trap, const Color(0xFF059669));
  }

  // ===========================================================================
  // UNIT 4: MARGINALIZED, MINORITIES, AND VULNERABLE GROUPS
  // ===========================================================================
  Widget _buildUnit4Card() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFA855F7), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.group_off, color: Color(0xFFC084FC), size: 22),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _tr(
                    '🌍 ANTH 1012 Unit 4: Marginalized Groups & Vulnerability',
                    '🌍 ANTH 1012 Kutaa 4: Gareewwan Loogaman & Miidhamoo Ta\'an',
                    '🌍 ANTH 1012 ክፍል 4፡ የተገለሉ ክፍሎችና ተጋላጭ ማኅበረሰቦች',
                  ),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _chip(
                  label: _tr('⚒️ Occupational Marginalization', '⚒️ Loogii Hojii Harkaa', '⚒️ የሥራ መገለል'),
                  isSelected: _u4Tab == 'OCCUPATIONAL',
                  onTap: () => setState(() => _u4Tab = 'OCCUPATIONAL'),
                  activeColor: const Color(0xFFA855F7),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _chip(
                  label: _tr('🛡️ Vulnerability & Gender', '🛡️ Miidhamummaa & Saala', '🛡️ ተጋላጭነትና ጾታ'),
                  isSelected: _u4Tab == 'VULNERABILITY',
                  onTap: () => setState(() => _u4Tab = 'VULNERABILITY'),
                  activeColor: const Color(0xFF8B5CF6),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (_u4Tab == 'OCCUPATIONAL') ...[
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _chip(
                    label: 'Craft Workers & Hunters',
                    isSelected: _u4Occupational == 'CRAFTWORKERS',
                    onTap: () => setState(() => _u4Occupational = 'CRAFTWORKERS'),
                    activeColor: const Color(0xFFA855F7),
                  ),
                  const SizedBox(width: 6),
                  _chip(
                    label: 'Life of Paradoxes',
                    isSelected: _u4Occupational == 'PARADOX',
                    onTap: () => setState(() => _u4Occupational = 'PARADOX'),
                    activeColor: const Color(0xFFA855F7),
                  ),
                  const SizedBox(width: 6),
                  _chip(
                    label: 'Spatial vs Economic',
                    isSelected: _u4Occupational == 'SPATIAL_ECONOMIC',
                    onTap: () => setState(() => _u4Occupational = 'SPATIAL_ECONOMIC'),
                    activeColor: const Color(0xFFA855F7),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _buildUnit4OccupationalDetail(),
          ] else ...[
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _chip(
                    label: 'Gender & Early Marriage',
                    isSelected: _u4Vulnerability == 'GENDER',
                    onTap: () => setState(() => _u4Vulnerability = 'GENDER'),
                    activeColor: const Color(0xFF8B5CF6),
                  ),
                  const SizedBox(width: 6),
                  _chip(
                    label: 'Ageism',
                    isSelected: _u4Vulnerability == 'AGEISM',
                    onTap: () => setState(() => _u4Vulnerability = 'AGEISM'),
                    activeColor: const Color(0xFF8B5CF6),
                  ),
                  const SizedBox(width: 6),
                  _chip(
                    label: 'Vulnerability Concept',
                    isSelected: _u4Vulnerability == 'VULNERABILITY_DEF',
                    onTap: () => setState(() => _u4Vulnerability = 'VULNERABILITY_DEF'),
                    activeColor: const Color(0xFF8B5CF6),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _buildUnit4VulnerabilityDetail(),
          ],
        ],
      ),
    );
  }

  Widget _buildUnit4OccupationalDetail() {
    String title = '';
    String focus = '';
    String trap = '';

    switch (_u4Occupational) {
      case 'CRAFTWORKERS':
        title = 'Craft Workers & Hunters in Ethiopia';
        focus = _tr(
          '• Occupational Groups: Traditional blacksmiths (iron tools), potters (clay vessels), tanners (leather), weavers, and hunters (Wata, Manjo).\n• Social Stigma: Labelled with derogatory stereotypes, viewed as ritual pollutants, and subjected to commensality and marriage prohibitions.',
          '• Ogeeyyii Harkaa: Tumtuu (sibiila), suphee tolchituu, faaqii (gogaa), fi adamsitoota (Wata, Manjo).\n• Loogii Hawaasaa: Tuffatamuu, akka nama xuraawaatti ilaalamuu, fi walitti fuudhuu dhowwamuu.',
          '• የእጅ ጥበብ ባለሙያዎችና አዳኞች፡ አንጥረኞች፣ ሸክላ ሠሪዎች፣ ቆዳ ፋቂዎች፣ እና አዳኞች (ዋታ፣ ማንጆ)።\n• ማኅበራዊ መድሎ፡ እንደ "ርኩስ" ተቆጥረው አብሮ መብላትና ጋብቻ ይከለከላሉ።',
        );
        trap = _tr(
          '⚠️ Module Fact: Occupational marginalization is culturally institutionalized across both agrarian and pastoral communities.',
          '⚠️ Qabxii Guddaa: Loogiin hojii harkaa aadaa qonnaa fi horsiisee bulaa keessatti mul\'ata.',
          '⚠️ ወሳኝ ነጥብ፡ የእጅ ጥበብ ባለሙያዎች መገለል በሁለቱም በእርሻና አርብቶ አደር ማኅበረሰቦች ውስጥ ይስተዋላል።',
        );
        break;
      case 'PARADOX':
        title = 'The "Life of Paradoxes" (Source 1741 Q31)';
        focus = _tr(
          '• The Paradox: Everyone in the society daily relies on and uses their manufactured goods (ploughshares, knives, cooking pots, burial leather, clothing).\n• Yet the producers themselves are despised, socially segregated, barred from holding land, and prohibited from dining with non-artisans.',
          '• Jireenya Walfaallessaa: Meeshaaleen isaan hojjetan (qotiyyoo, bishaa, meeshaa nyaataa) nama hundaaf barbaachisaadha.\n• Garuu ogeeyyiin hojjetan kunneen ni tuffatamu, lafa hin qaban, fi nama waliin hin nyaatan.',
          '• አያዎአዊ ኑሮ (Life of Paradoxes)፡ ሁሉም ሰው በየዕለቱ በሚሠሯቸው መሣሪያዎችና ዕቃዎች ይጠቀማል፤\n• ነገር ግን ሠሪዎቹ ራሳቸው ይናቃሉ፣ ይገለላሉ፣ መሬት ይከለከላሉ፣ እንዲሁም አብሮ መብላት አይፈቀድላቸውም።',
        );
        trap = _tr(
          '⚠️ Verbatim HU Final Exam Q31: Craft workers lead a "life of paradoxes" because their products are essential while they are ostracized!',
          '⚠️ Qormaata HU Q31: Ogeeyyiin harkaa jireenya walfaallessaa (paradox) jiraatu sababiin meeshaan isaanii kan barbaadamu ta\'ee ofii isaanii tuffatamu!',
          '⚠️ የፈተና ጥያቄ Q31፡ የእጅ-ጥበብ ባለሙያዎች "አያዎአዊ ኑሮ" የሚኖሩት ምርቶቻቸው ለሁሉም አስፈላጊ ሆነው ሳለ ራሳቸው ግን ስለሚገለሉ ነው!',
        );
        break;
      case 'SPATIAL_ECONOMIC':
      default:
        title = 'Spatial vs. Economic Marginalization (Source 1744 & 1758)';
        focus = _tr(
          '• Spatial Marginalization: Physical segregation—forced residence on village periphery, selling wares exclusively at the far outskirts/fringes of markets, yielding path right-of-way.\n• Economic Marginalization: Denial of agricultural land ownership, restricted inheritance rights, and exclusion from credit.',
          '• Loogii Bakkaa (Spatial): Qarqara magaalaatti jiraachuu, gabaa keessatti bakka qarqaraa qofa taa\'uu, karaarratti dursa kennuu.\n• Loogii Diinagdee (Economic): Abbaa qabiyyee lafaa dhowwamuu, liqii dhowwamuu.',
          '• የቦታ መገለል (Spatial)፡ በመንደር ዳርቻ መኖር፣ በገበያ ዳር ላይ ብቻ መሸጥ፣ እና በመንገድ ላይ ለሌሎች ቅድሚያ ሰጥቶ ከመንገድ መውጣት።\n• የኢኮኖሚ መገለል (Economic)፡ የመሬት ባለቤትነትንና ሀብት የማፍራት መብትን መከልከል።',
        );
        trap = _tr(
          '⚠️ HU Final Exam Q16: Selling goods at the outskirts of markets and giving way on footpaths is SPATIAL, NOT economic!',
          '⚠️ Qormaata HU Q16: Qarqara gabaatti gurguruu fi karaarratti dursa kennuun SPATIAL dha malee economic miti!',
          '⚠️ የፈተና ጥያቄ Q16፡ በገበያ ዳርቻ መሸጥና በመንገድ ላይ ቅድሚያ መስጠት የቦታ መገለል (Spatial) እንጂ የኢኮኖሚ አይደለም!',
        );
        break;
    }

    return _detailCard(title, focus, trap, const Color(0xFFA855F7));
  }

  Widget _buildUnit4VulnerabilityDetail() {
    String title = '';
    String focus = '';
    String trap = '';

    switch (_u4Vulnerability) {
      case 'GENDER':
        title = 'Gender-Based Marginalization & Early Marriage';
        focus = _tr(
          '• Origin: Arises from socio-cultural patriarchal socialization and gender stereotypes assigning inferior status to women.\n• Human Rights: Harmful traditional practices like early/child marriage directly contradict universal human rights conventions.\n• Global Problem: Gender-based disparity is a pervasive worldwide issue, not confined to single ethnic traditions.',
          '• Madda: Duudhaa abbaa biyyummaa fi ilaalcha saalaatiin uumama.\n• Mirga Namoomaa: Gaa\'elli ijoollummaa mirga namoomaa addunyaa sarba.\n• Rakkoo Addunyaa: Loogiin saalaa rakkoo addunyaa guutuu ti malee kan saba tokkoo qofa miti.',
          '• መነሻ፡ ከማኅበራዊና ባህላዊ አመለካከቶች የሚመነጭ የጾታ መድሎ።\n• ሰብዓዊ መብቶች፡ ያለዕድሜ ጋብቻ ዓለም አቀፍ የሰብዓዊ መብቶችን በግልጽ ይጥሳል።\n• ዓለም አቀፋዊ ችግር፡ የጾታ እኩልነት እጦት በአንድ አካባቢ ብቻ ሳይሆን በዓለም አቀፍ ደረጃ የሚታይ ችግር ነው።',
        );
        trap = _tr(
          '⚠️ HU Exam Sources 1723 & 1759: Early marriage is an egregious human rights violation and a global structural problem!',
          '⚠️ Qormaata HU: Gaa\'elli ijoollummaa sarbama mirga namoomaati!',
          '⚠️ የፈተና ጥያቄ፡ ያለዕድሜ ጋብቻ ዓለም አቀፍ የሰብዓዊ መብት ጥሰትና ዓለም አቀፍ ችግር ነው!',
        );
        break;
      case 'AGEISM':
        title = 'Ageism (Prejudice Based on Age)';
        focus = _tr(
          '• Definition: Systemic prejudice, stereotyping, and discrimination directed against people solely on the basis of chronological age.\n• Victims: Primarily affects the elderly (viewed as economically unproductive) and children/youth (deprived of voice and agency).',
          '• Hiika: Umriirratti hundaa\'uun nama qooduu, tuffachuu, fi miidhuu.\n• Warra Miidhaman: Jaarsolii (akka nama humna hin qabneetti) fi daa\'imman/dargaggoota (sagalee dhowwachuu).',
          '• ትርጓሜ፡ በእድሜ ላይ ተመሥርቶ በሰዎች ላይ የሚፈጸም አድሏዊ አመለካከትና መገለል (Ageism)።\n• ተጎጂዎች፡ አረጋውያን (ምርታማ እንዳልሆኑ በመቁጠር) እና ሕፃናት/ወጣቶች (ውሳኔ የመስጠት መብትን በመከልከል)።',
        );
        trap = _tr(
          '⚠️ Matching Question (Source 1760): Ageism = Discrimination based on age; Vulnerability = Exposure to harm.',
          '⚠️ Qormaata Matching: Ageism = Umriin qooduu; Vulnerability = Balaaf saaxilamuu.',
          '⚠️ የፈተና ጥያቄ፡ ኤጂዝም = በእድሜ መድሎ መፈጸም፤ ተጋላጭነት = ለጥቃትና አደጋ መጋለጥ።',
        );
        break;
      case 'VULNERABILITY_DEF':
      default:
        title = 'Concept of Vulnerability (Source 1756 T/F Q6 & Q7)';
        focus = _tr(
          '• Definition: The state of being exposed to the possibility of being attacked or harmed, either physically or emotionally.\n• Factors: Poverty, physical disability, natural disasters, conflict, displacement, and social exclusion.',
          '• Hiika: Balaa fi miidhaa qaamaa, diinagdee, ykn sammuutiif saaxilamuu.\n• Sababoota: Hiyyummaa, qaama miidhamummaa, balaa uumamaa, fi waraana.',
          '• ትርጓሜ፡ ለአካላዊ፣ ኢኮኖሚያዊ ወይም ማኅበራዊ ጥቃትና ጉዳት የተጋለጡ መሆን (Vulnerability)።\n• ምክንያቶች፡ ድህነት፣ የአካል ጉዳት፣ የተፈጥሮ አደጋ፣ ጦርነትና ማኅበራዊ መገለል።',
        );
        trap = _tr(
          '⚠️ HU Exam T/F Q7 Trap: Stating that vulnerable populations are "free from attack or harm" is completely FALSE!',
          '⚠️ Qormaata T/F Q7: Warri miidhamoon balaa irraa bilisa jechuun SOBA!',
          '⚠️ የፈተና ጥያቄ Q7፡ ተጋላጭ የሆኑ ማኅበረሰቦች ከጥቃትና ጉዳት ነፃ ናቸው የሚለው አባባል ፈጽሞ ሐሰት (FALSE) ነው!',
        );
        break;
    }

    return _detailCard(title, focus, trap, const Color(0xFF8B5CF6));
  }

  // ===========================================================================
  // UNIT 5: IDENTITY, INTER-ETHNIC RELATIONS AND MULTICULTURALISM
  // ===========================================================================
  Widget _buildUnit5Card() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _c.adaptAccent(const Color(0xFF38BDF8)), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.hub, color: _c.adaptAccent(const Color(0xFF38BDF8)), size: 22),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _tr(
                    '🌍 ANTH 1012 Unit 5: Ethnicity & Multiculturalism in Ethiopia',
                    '🌍 ANTH 1012 Kutaa 5: Sabummaa & Baay\'ina Aadaa Itoophiyaa',
                    '🌍 ANTH 1012 ክፍል 5፡ የብሔር ማንነትና ብዝኃ-ባህል በኢትዮጵያ',
                  ),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _chip(
                  label: _tr('📚 3 Theories of Ethnicity', '📚 Tiyooriilee Sabummaa 3', '📚 3ቱ የብሔር ንድፈ-ሐሳቦች'),
                  isSelected: _u5Tab == 'THEORIES',
                  onTap: () => setState(() => _u5Tab = 'THEORIES'),
                  activeColor: _c.adaptAccent(const Color(0xFF38BDF8)),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _chip(
                  label: _tr('🌐 Identity & Diversity', '🌐 Eenyummaa & Qoodiinsa', '🌐 ማንነትና ብዝኃነት'),
                  isSelected: _u5Tab == 'IDENTITY',
                  onTap: () => setState(() => _u5Tab = 'IDENTITY'),
                  activeColor: const Color(0xFF0284C7),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (_u5Tab == 'THEORIES') ...[
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _chip(
                    label: 'Primordialism',
                    isSelected: _u5Theory == 'PRIMORDIALISM',
                    onTap: () => setState(() => _u5Theory = 'PRIMORDIALISM'),
                    activeColor: _c.adaptAccent(const Color(0xFF38BDF8)),
                  ),
                  const SizedBox(width: 6),
                  _chip(
                    label: 'Instrumentalism',
                    isSelected: _u5Theory == 'INSTRUMENTALISM',
                    onTap: () => setState(() => _u5Theory = 'INSTRUMENTALISM'),
                    activeColor: _c.adaptAccent(const Color(0xFF38BDF8)),
                  ),
                  const SizedBox(width: 6),
                  _chip(
                    label: 'Social Constructivism',
                    isSelected: _u5Theory == 'CONSTRUCTIVISM',
                    onTap: () => setState(() => _u5Theory = 'CONSTRUCTIVISM'),
                    activeColor: _c.adaptAccent(const Color(0xFF38BDF8)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _buildUnit5TheoryDetail(),
          ] else ...[
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _chip(
                    label: 'Internal vs External Markers',
                    isSelected: _u5Identity == 'INTERNAL_EXTERNAL',
                    onTap: () => setState(() => _u5Identity = 'INTERNAL_EXTERNAL'),
                    activeColor: const Color(0xFF0284C7),
                  ),
                  const SizedBox(width: 6),
                  _chip(
                    label: 'Multiculturalism in Ethiopia',
                    isSelected: _u5Identity == 'MULTICULTURALISM',
                    onTap: () => setState(() => _u5Identity = 'MULTICULTURALISM'),
                    activeColor: const Color(0xFF0284C7),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _buildUnit5IdentityDetail(),
          ],
        ],
      ),
    );
  }

  Widget _buildUnit5TheoryDetail() {
    String title = '';
    String focus = '';
    String trap = '';

    switch (_u5Theory) {
      case 'PRIMORDIALISM':
        title = 'Primordialism (Geertz, Shils)';
        focus = _tr(
          '• Core Premise: Ethnicity is an innate, birth-ascribed "given" of human existence rooted in perceived common blood, ancestral origins, and shared mother tongue.\n• Nature of Boundaries: Ethnic ties are natural, deep-seated, and immutable (one CANNOT change their ethnicity easily).',
          '• Yaada Bu\'uuraa: Sabummaan uumamaan kan dhalootaan namaa kennamu, dhiigaa fi hidda dhalataatiin kan murtaa\'u dha.\n• Daangaa: Salphumatti kan hin jijjiiramne fi dhaabbataa dha.',
          '• መሠረታዊ ሐሳብ፡ ብሔርተኝነት በተፈጥሮ በትውልድ የሚገኝ፣ ከደም ሐረግና ከቋንቋ ጋር በጥብቅ የተሳሰረ ማኅበራዊ ማንነት ነው።\n• ድንበር፡ በቀላሉ የማይለወጥና የማይናወጥ የተፈጥሮ ድንበር አለው።',
        );
        trap = _tr(
          '⚠️ HU Exam Sources 1742 & 1757: Primordialism assumes common ancestry determines ethnicity and boundaries are immutable!',
          '⚠️ Qormaata HU: Primordialism sabummaan dhiigaan murtaa\'a, hin jijjiiramus jedha!',
          '⚠️ የፈተና ጥያቄ፡ ፕራይሞርዲያሊዝም ብሔር በጋራ ደም ሐረግ እንደሚወሰንና ድንበሩ የማይለወጥ መሆኑን ያስተምራል!',
        );
        break;
      case 'INSTRUMENTALISM':
        title = 'Instrumentalism (Cohen, Brass)';
        focus = _tr(
          '• Core Premise: Ethnicity is a rational calculation of political and economic advantage.\n• Strategic Tool: Ethnicity is an elite-architected weapon mobilized deliberately by politicians to compete for state power, budget allocations, and scarce resources.',
          '• Yaada Bu\'uuraa: Sabummaan meeshaa siyaasaa fi faayidaa diinagdee argachuuf qophaa\'e dha.\n• Meeshaa Hoggantootaa: Hayyoonni fi hoggantoonni siyaasaa taayitaa qabachuuf sabummaa akka meeshaatti fayyadamu.',
          '• መሠረታዊ ሐሳብ፡ ብሔርተኝነት የፖለቲካና የኢኮኖሚ ጥቅም ለማስጠበቅ የሚሠራ ስልታዊ መሣሪያ ነው።\n• የልሂቃን መሣሪያ፡ ፖለቲከኞች ለመንግሥት ሥልጣንና ሀብት ፉክክር ብሔርን እንደ መሣሪያ ይጠቀሙበታል።',
        );
        trap = _tr(
          '⚠️ Verbatim HU Final Exam Q7: Instrumentalism views ethnicity as a "rational calculation of advantage" manipulated by politicians!',
          '⚠️ Qormaata HU Q7: Instrumentalism sabummaa akka meeshaa siyaasaatti ilaala!',
          '⚠️ የፈተና ጥያቄ Q7፡ ኢንስትሩመንታሊዝም ብሔርተኝነትን የፖለቲከኞች የጥቅም መሣሪያ እንደሆነ ይቆጥረዋል!',
        );
        break;
      case 'CONSTRUCTIVISM':
      default:
        title = 'Social Constructivism (Barth)';
        focus = _tr(
          '• Core Premise: Ethnicity is socially constructed, fluid, subjective, and dynamic.\n• Everyday Practice: Continually produced and negotiated through everyday social interaction, categorization, and boundary-maintenance rituals.',
          '• Yaada Bu\'uuraa: Sabummaan wanta hawaasni sammuu isaatiin uume, kan haala wajjin jijjiiramu dha.\n• Walqunnamtii: Guyyaa guyyaan walitti dhufeenya hawaasummaa keessatti ijaarama.',
          '• መሠረታዊ ሐሳብ፡ ብሔርተኝነት በማኅበረሰቡ የሚገነባ፣ ተለዋዋጭና እንደየሁኔታው የሚለካ ማኅበራዊ ፈጠራ ነው።\n• ማኅበራዊ ግንኙነት፡ በዕለት ተዕለት ግንኙነትና በባህል ድንበሮች ውስጥ ይፈጠራል።',
        );
        trap = _tr(
          '⚠️ HU Exam T/F Q5: Social constructivism argues that ethnic identity is subjective, negotiated, and socially constructed in everyday life.',
          '⚠️ Qormaata HU T/F Q5: Constructivism sabummaan walitti dhufeenyaan ijaarama jedha.',
          '⚠️ የፈተና ጥያቄ፡ ሶሻል ኮንስትራክቲቪዝም ብሔርተኝነት በዕለት ተዕለት ግንኙነት ውስጥ የሚገነባ መሆኑን ያትታል።',
        );
        break;
    }

    return _detailCard(title, focus, trap, _c.adaptAccent(const Color(0xFF38BDF8)));
  }

  Widget _buildUnit5IdentityDetail() {
    String title = '';
    String focus = '';
    String trap = '';

    switch (_u5Identity) {
      case 'INTERNAL_EXTERNAL':
        title = 'Internal vs. External Aspects of Ethnic Identity';
        focus = _tr(
          '• Internal Aspects: Subjective states—attitudes, emotional feelings of belonging, psychological pride, moral attachments to the group.\n• External Aspects: Observable behavioral markers—speaking the native tongue, practicing rituals, wearing traditional costumes, and eating ethnic cuisine.',
          '• Qaama Keessoo (Internal): Ilaalcha sammuu, miira eenyummaa, fi jaalala saba ofii.\n• Qaama Alaa (External): Afaan dubbachuu, uffata aadaa uffachuu, fi duudhaalee raawwachuu.',
          '• ውስጣዊ መገለጫዎች (Internal)፡ ሥነ-ልቦናዊ አመለካከቶች፣ የባለቤትነትና የፍቅር ስሜቶች።\n• ውጫዊ መገለጫዎች (External)፡ ቋንቋን መናገር፣ የባህል አልባሳትን መልበስና ሥርዓቶችን ማከናወን።',
        );
        trap = _tr(
          '⚠️ Verbatim HU Final Exam Q19: Internal = Attitudes and feelings; External = Speaking language and practicing traditions.',
          '⚠️ Qormaata HU Q19: Keessoo = Ilaalcha fi miira; Alaa = Afaanii fi aadaa.',
          '⚠️ የፈተና ጥያቄ Q19፡ ውስጣዊ = አመለካከትና ስሜት፤ ውጫዊ = ቋንቋ መናገርና ባህልን መተግበር።',
        );
        break;
      case 'MULTICULTURALISM':
      default:
        title = 'Multiculturalism in Ethiopia';
        focus = _tr(
          '• Principle: Recognition of linguistic and cultural diversity as national strength rather than liability.\n• Constitutional Basis: 1995 FDRE Constitution Article 39 affirms equal rights, languages, and self-governance of nations, nationalities, and peoples.',
          '• Qajeeltoo: Baay\'ina aadaa fi afaanii akka humna biyyaatti ilaaluu.\n• Heera FDRE: Keeyyata 39 mirga qulqulluu saboota, sablammoota, fi ummattootaa mirkaneessa.',
          '• መርህ፡ የቋንቋና የባህል ብዝኃነትን እንደ ሀገራዊ ጥንካሬ መቀበልና ማክበር።\n• የሕገ-መንግሥት መሠረት፡ የ1987ቱ የኢፌዲሪ ሕገ-መንግሥት አንቀጽ 39 የብሔር ብሔረሰቦችን እኩልነት ያረጋግጣል።',
        );
        trap = _tr(
          '⚠️ Policy Alert: Multiculturalism advocates pluralistic integration and tolerance against forced assimilation.',
          '⚠️ Qabxii Guddaa: Multiculturalism aadaa humnaan tokko gochuu morma.',
          '⚠️ ወሳኝ ነጥብ፡ ብዝኃ-ባህል አስገዳጅ ውህደትን በመቃወም እኩልነትንና መከባበርን ያበረታታል።',
        );
        break;
    }

    return _detailCard(title, focus, trap, const Color(0xFF0284C7));
  }

  // ===========================================================================
  // UNIT 6: CUSTOMARY GOVERNANCE SYSTEMS & PEACEMAKING
  // ===========================================================================
  Widget _buildUnit6Card() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFEC4899), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.account_balance, color: Color(0xFFF472B6), size: 22),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _tr(
                    '🌍 ANTH 1012 Unit 6: Customary Governance & Peacemaking',
                    '🌍 ANTH 1012 Kutaa 6: Sirnoota Bulchiinsa Aadaa & Araaraa',
                    '🌍 ANTH 1012 ክፍል 6፡ ባሕላዊ የአስተዳደር ሥርዓቶችና የዕርቅ ተቋማት',
                  ),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _chip(
                  label: _tr('🏛️ Indigenous Governance', '🏛️ Bulchiinsa Aadaa', '🏛️ ባሕላዊ አስተዳደር'),
                  isSelected: _u6Tab == 'GOVERNANCE',
                  onTap: () => setState(() => _u6Tab = 'GOVERNANCE'),
                  activeColor: const Color(0xFFEC4899),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _chip(
                  label: _tr('🕊️ Customary Peacemaking', '🕊️ Araara Aadaa', '🕊️ ባሕላዊ ዕርቅ'),
                  isSelected: _u6Tab == 'PEACEMAKING',
                  onTap: () => setState(() => _u6Tab = 'PEACEMAKING'),
                  activeColor: const Color(0xFFDB2777),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (_u6Tab == 'GOVERNANCE') ...[
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _chip(
                    label: 'Gedeo Baalle System',
                    isSelected: _u6Governance == 'GEDEO',
                    onTap: () => setState(() => _u6Governance = 'GEDEO'),
                    activeColor: const Color(0xFFEC4899),
                  ),
                  const SizedBox(width: 6),
                  _chip(
                    label: 'Gamo Dere Woga',
                    isSelected: _u6Governance == 'GAMO',
                    onTap: () => setState(() => _u6Governance = 'GAMO'),
                    activeColor: const Color(0xFFEC4899),
                  ),
                  const SizedBox(width: 6),
                  _chip(
                    label: 'Oromo Gadaa & Gumi Gaayo',
                    isSelected: _u6Governance == 'OROMO',
                    onTap: () => setState(() => _u6Governance = 'OROMO'),
                    activeColor: const Color(0xFFEC4899),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _buildUnit6GovernanceDetail(),
          ] else ...[
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _chip(
                    label: 'Restorative Justice & CDR',
                    isSelected: _u6Peacemaking == 'RESTORATIVE',
                    onTap: () => setState(() => _u6Peacemaking = 'RESTORATIVE'),
                    activeColor: const Color(0xFFDB2777),
                  ),
                  const SizedBox(width: 6),
                  _chip(
                    label: 'Women\'s Peacemaking',
                    isSelected: _u6Peacemaking == 'WOMEN',
                    onTap: () => setState(() => _u6Peacemaking = 'WOMEN'),
                    activeColor: const Color(0xFFDB2777),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _buildUnit6PeacemakingDetail(),
          ],
        ],
      ),
    );
  }

  Widget _buildUnit6GovernanceDetail() {
    String title = '';
    String focus = '';
    String trap = '';

    switch (_u6Governance) {
      case 'GEDEO':
        title = 'Gedeo Baalle System (Source 1743 & 1754)';
        focus = _tr(
          '• Customary Law: Known as "Seera".\n• Leadership Hierarchy (Ascending Order): Songo Hayyicha (village level council leader) -> Hulla Hayyicha (sub-district level leader) -> Roga (clan level leader) -> Abbaa Gadaa (supreme ritual and political leader).',
          '• Seera Aadaa: "Seera" jedhama.\n• Sadarkaa Hoggansaa (Gadii gara oliitti): Songo Hayyicha (ganda) -> Hulla Hayyicha (aanaa) -> Roga (gosa) -> Abbaa Gadaa (hoggansa olaanaa).',
          '• ባሕላዊ ሕግ፡ "ሴራ" (Seera) ይባላል።\n• የአስተዳደር እርከን (ከታች ወደ ላይ)፡ ሶንጎ ሀዪቻ (መንደር) -> ሁላ ሀዪቻ (ወረዳ) -> ሮጋ (ጎሳ) -> አባ ገዳ (የበላይ መሪ)።',
        );
        trap = _tr(
          '⚠️ Verbatim HU Final Exam Q1: Gedeo law = Seera; Hierarchy = Songo Hayyicha -> Hulla Hayyicha -> Roga -> Abbaa Gadaa!',
          '⚠️ Qormaata HU Q1: Seerri Gedeo = Seera; Hoggansi = Songo -> Hulla -> Roga -> Abbaa Gadaa!',
          '⚠️ የፈተና ጥያቄ Q1፡ የጌዴኦ ሕግ = ሴራ፤ የአስተዳደር እርከን = ሶንጎ ሀዪቻ -> ሁላ ሀዪቻ -> ሮጋ -> አባ ገዳ!',
        );
        break;
      case 'GAMO':
        title = 'Gamo Dere Woga (Source 1744, 1746, 1750, 1754)';
        focus = _tr(
          '• Customary Law: Known as "Dere Woga".\n• Council of Elders: Known as "Dere Cima".\n• Public Assemblies: Convene at sacred open-air communal grounds called "Dubusha".\n• Village Disputes: Minor conflicts adjudicated at the "Sub-Dere dubusha" level.',
          '• Seera Aadaa: "Dere Woga" jedhama.\n• Jaarsolii Aadaa: "Dere Cima" jedhamu.\n• Iddoo Murtee: "Dubusha" irratti walga\'u.\n• Qola Gandaa: "Sub-Dere dubusha" irratti furama.',
          '• ባሕላዊ ሕግ፡ "ደሬ ዎጋ" ይባላል።\n• የሽማግሌዎች ምክር ቤት፡ "ደሬ ጪማ" (Dere Cima)።\n• የመሰብሰቢያ አደባባይ፡ "ዱቡሻ" (Dubusha)።\n• የመንደር ደረጃ ክርክር፡ በ"ሰብ-ደሬ ዱቡሻ" ይፈታል።',
        );
        trap = _tr(
          '⚠️ HU Exam Match: Gamo elders = Dere Cima; Assembly ground = Dubusha; Village court = Sub-Dere dubusha.',
          '⚠️ Qormaata HU: Jaarsoliin = Dere Cima; Iddoon = Dubusha; Ganda = Sub-Dere dubusha.',
          '⚠️ የፈተና ጥያቄ፡ የጋሞ ሽማግሌዎች = ደሬ ጪማ፤ አደባባይ = ዱቡሻ፤ የመንደር ፍርድ = ሰብ-ደሬ ዱቡሻ።',
        );
        break;
      case 'OROMO':
      default:
        title = 'Oromo Gadaa System & Gumi Gaayo';
        focus = _tr(
          '• System: Democratic, egalitarian, age-grade institution where leadership rotates every 8 years across generational classes (Luba).\n• Supreme Legislative Organ: "Gumi Gaayo" (Assembly of the Multitude among the Borana / Caffee across other groups), possessing supreme constitutional and law-making authority.',
          '• Sirna: Sirna dimokiraatawaa taayitaan waggaa 8n naanna\'u (Luba).\n• Qaama Seera Tumuu Olaanaa: "Gumii Gaayoo" (Yaa\'ii Boranaatiin) heera haaromsuu fi seera tumuuf taayitaa olaanaa qaba.',
          '• ሥርዓት፡ በየ8 ዓመቱ ሥልጣን የሚተላለፍበት ዲሞክራሲያዊና የእኩልነት ሥርዓት።\n• የበላይ የሕግ አውጪ አካል፡ "ጉሚ ጋዮ" (Gumi Gaayo) ሕገ-መንግሥትን የሚያሻሽልና የበላይ ውሳኔ ሰጪ ጉባኤ ነው።',
        );
        trap = _tr(
          '⚠️ Verbatim HU Final Exam Q12 & Q18: Gumi Gaayo is the supreme law-making body of the Gadaa system!',
          '⚠️ Qormaata HU: Gumii Gaayoo qaama seera tumuu isa olaanaadha!',
          '⚠️ የፈተና ጥያቄ፡ ጉሚ ጋዮ የገዳ ሥርዓት የበላይ የሕግ አውጪ አካል ነው!',
        );
        break;
    }

    return _detailCard(title, focus, trap, const Color(0xFFEC4899));
  }

  Widget _buildUnit6PeacemakingDetail() {
    String title = '';
    String focus = '';
    String trap = '';

    switch (_u6Peacemaking) {
      case 'RESTORATIVE':
        title = 'Restorative Justice & Customary Dispute Resolution';
        focus = _tr(
          '• Philosophy: Restorative rather than punitive; emphasizes truth-telling, community reconciliation, compensation, and restoring social harmony.\n• Advantages: Accessible, low-cost, conducted in native language, produces win-win resolutions.',
          '• Qajeeltoo: Adabuu osoo hin taane araarsuu, walitti dhufeenya deebisanii ijaaruu, fi safuu eeguu.\n• Faayidaa: Baasii xiqqaadhaan, afaan ofiitiin, fi nagaya waaraa fiduu.',
          '• ፍልስፍና፡ ቅጣትን ሳይሆን ዕርቅን፣ ማካካሻንና ማኅበራዊ ሰላምን ማምጣትን መሠረት ያደረገ ነው።\n• ጠቀሜታ፡ ዝቅተኛ ወጪ የሚጠይቅ፣ በራስ ቋንቋ የሚካሄድና ዘላቂ ሰላም የሚያመጣ።',
        );
        trap = _tr(
          '⚠️ Exam Rule: Customary dispute mechanisms aim for RECONCILIATION and social harmony, NOT retributive incarceration!',
          '⚠️ Qabxii Guddaa: Araarri aadaa mana hidhaa miti, araaraaf xiyyeeffata!',
          '⚠️ የፈተና ጥያቄ፡ ባሕላዊ የዕርቅ ሥርዓት ዓላማው ማስታረቅና ሰላምን መመለስ እንጂ ማሰርና መቅጣት አይደለም!',
        );
        break;
      case 'WOMEN':
      default:
        title = 'Indigenous Women\'s Peacemaking Institutions';
        focus = _tr(
          '• Recognized Institutions: Don Kachel (Anywaa), Yakka (Gurage), Abbogereb (Raya/Tigray and Afar border).\n• Role: Women mobilize symbolic moral and spiritual authority to intervene in deadly clan wars, enforce truces, and arbitrate disputes.',
          '• Dhaabbilee Beekaman: Don Kachel (Anywaa), Yakka (Guraagee), Abbogereb (Raayyaa fi Afaar).\n• Gahee: Dubartoonni aadaa fi safuutti fayyadamuun lola dhiigaa dhaabsisu, araara buusu.',
          '• የታወቁ ተቋማት፡ ዶን ካቸል (በአኝዋክ)፣ ያካ (በጉራጌ)፣ አቦገረብ (በራያና አፋር ወሰን)።\n• ሚና፡ ሴቶች በባህላዊና ሞራላዊ ተሰሚነታቸው ደም አፋሳሽ ጦርነቶችን ያስቆማሉ፣ ዕርቅ ያወርዳሉ።',
        );
        trap = _tr(
          '⚠️ Verbatim HU Final Exam Q13 Exception: "Deberte" is the odd-one-out and NOT an indigenous women\'s peacemaking institution!',
          '⚠️ Qormaata HU Q13: "Deberte" dhaabbata araara dubartootaa miti!',
          '⚠️ የፈተና ጥያቄ Q13፡ "ደበርቴ" (Deberte) የሴቶች ባሕላዊ የዕርቅ ተቋም ውስጥ የማይካተት የተሳሳተ አማራጭ ነው!',
        );
        break;
    }

    return _detailCard(title, focus, trap, const Color(0xFFDB2777));
  }

  // ===========================================================================
  // UNIT 7: INDIGENOUS KNOWLEDGE SYSTEMS (IKS) AND PRACTICES
  // ===========================================================================
  Widget _buildUnit7Card() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFF6366F1), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.psychology_alt, color: Color(0xFF818CF8), size: 22),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _tr(
                    '🌍 ANTH 1012 Unit 7: Indigenous Knowledge Systems (IKS)',
                    '🌍 ANTH 1012 Kutaa 7: Sirnoota Beekumsa Dhalootaa (IKS)',
                    '🌍 ANTH 1012 ክፍል 7፡ የሀገር-በቀል ዕውቀት ሥርዓቶችና ልማዶች',
                  ),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _chip(
                  label: _tr('🌿 Nature & Transmission', '🌿 Amala & Dabarsa', '🌿 መገለጫና ማስተላለፍ'),
                  isSelected: _u7Tab == 'NATURE',
                  onTap: () => setState(() => _u7Tab = 'NATURE'),
                  activeColor: const Color(0xFF6366F1),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _chip(
                  label: _tr('🌱 Development & Erosion', '🌱 Misooma & Qormaata', '🌱 ልማትና ሥጋቶች'),
                  isSelected: _u7Tab == 'DEVELOPMENT',
                  onTap: () => setState(() => _u7Tab = 'DEVELOPMENT'),
                  activeColor: const Color(0xFF4F46E5),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (_u7Tab == 'NATURE') ...[
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _chip(
                    label: 'Characteristics of IK',
                    isSelected: _u7Nature == 'IKS_CONCEPT',
                    onTap: () => setState(() => _u7Nature = 'IKS_CONCEPT'),
                    activeColor: const Color(0xFF6366F1),
                  ),
                  const SizedBox(width: 6),
                  _chip(
                    label: 'Ethnomedicine & Conservation',
                    isSelected: _u7Nature == 'PRACTICES',
                    onTap: () => setState(() => _u7Nature = 'PRACTICES'),
                    activeColor: const Color(0xFF6366F1),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _buildUnit7NatureDetail(),
          ] else ...[
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _chip(
                    label: 'Role in Development',
                    isSelected: _u7Development == 'DEV_ROLE',
                    onTap: () => setState(() => _u7Development = 'DEV_ROLE'),
                    activeColor: const Color(0xFF4F46E5),
                  ),
                  const SizedBox(width: 6),
                  _chip(
                    label: 'Erosion of IKS',
                    isSelected: _u7Development == 'EROSION',
                    onTap: () => setState(() => _u7Development = 'EROSION'),
                    activeColor: const Color(0xFF4F46E5),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _buildUnit7DevelopmentDetail(),
          ],
        ],
      ),
    );
  }

  Widget _buildUnit7NatureDetail() {
    String title = '';
    String focus = '';
    String trap = '';

    switch (_u7Nature) {
      case 'IKS_CONCEPT':
        title = 'Characteristics & Transmission of Indigenous Knowledge (Source 1759 Q17)';
        focus = _tr(
          '• Definition: Local, context-specific knowledge cumulative across generations of community experience.\n• Transmission: Transmitted through oral narration, observation, hands-on demonstration, and practical imitation.\n• Integration: Inextricably intertwined with cultural worldviews, moral values, and social rituals.',
          '• Hiika: Beekumsa dhalootaa naannoo keessatti kan hundaa\'e.\n• Dabarsa: Afaaniin, agarsiisuun (demonstration), fi laalanii shaakaluun (imitation) dhalootaa dhalootatti darba.\n• Walxaxaa: Aadaa, safuu, fi jireenya guyyaa guyyaa wajjin walitti qabamee jiraata.',
          '• ትርጓሜ፡ በአካባቢ ባህልና ተጨባጭ ሁኔታ ውስጥ የበቀለ ሀገር-በቀል ዕውቀት።\n• ማስተላለፍ፡ በቃል፣ በተግባር በማሳየት (demonstration)፣ እና በማየትና በመኮረጅ (imitation) ከትውልድ ወደ ትውልድ ይተላለፋል።',
        );
        trap = _tr(
          '⚠️ Verbatim HU Final Exam Q17: Indigenous Knowledge is rooted in culture and transmitted through DEMONSTRATION and IMITATION!',
          '⚠️ Qormaata HU Q17: Beekumsi dhalootaa gochaan agarsiisuu (demonstration) fi imitation dhaan darba!',
          '⚠️ የፈተና ጥያቄ Q17፡ የሀገር-በቀል ዕውቀት ከትውልድ ወደ ትውልድ የሚተላለፈው በተግባር በማሳየትና በመኮረጅ ነው!',
        );
        break;
      case 'PRACTICES':
      default:
        title = 'Ethnomedicine & Biodiversity Conservation Practices';
        focus = _tr(
          '• Ethnomedicine: Plant-based herbal pharmacology, bonesetters (wogesha), and traditional midwives.\n• Soil & Water Conservation: Konso dry-stone hillside terracing (UNESCO World Heritage Site).\n• Pastoral Resource Stewardship: Borana Oromo customary rangeland enclosures (Kallo) and well management (Tula).',
          '• Yaala Aadaa: Qoricha aadaa biqiltootaa, wogeeshaa (lafee qabduu), fi ogeeyyii deessistuu aadaa.\n• Eegumsa Biyyoo: Daagaa dhagaa Konsoo (UNESCO).\n• Horsiisee Bulaa: Sirna eegumsa lafa dheedichaa Booranaa (Kalloo) fi eela bishaanii (Tuulaa).',
          '• ባሕላዊ ሕክምና፡ የዕፅዋት መድኃኒቶች፣ ወጌሾችና አዋላጆች።\n• የአፈርና ውኃ ጥበቃ፡ የኮንሶ የድንጋይ እርከን (የዩኔስኮ የዓለም ቅርስ)።\n• የአርብቶ አደር ሀብት አያያዝ፡ የቦረና ኦሮሞ የግጦሽ መሬት አያያዝና የውኃ ጉድጓድ አስተዳደር (ቱላ)።',
        );
        trap = _tr(
          '⚠️ Module Example: Konso stone terracing is an internationally celebrated masterpiece of indigenous agricultural engineering.',
          '⚠️ Qabxii Guddaa: Daagaan dhagaa Konsoo beekumsa qonna aadaa addunyaarratti beekamaadha.',
          '⚠️ ወሳኝ ነጥብ፡ የኮንሶ የድንጋይ እርከን በዓለም አቀፍ ደረጃ የሚደነቅ የሀገር-በቀል ምህንድስና ውጤት ነው።',
        );
        break;
    }

    return _detailCard(title, focus, trap, const Color(0xFF6366F1));
  }

  Widget _buildUnit7DevelopmentDetail() {
    String title = '';
    String focus = '';
    String trap = '';

    switch (_u7Development) {
      case 'DEV_ROLE':
        title = 'Role of IKS in Development (Source 1759 Q18)';
        focus = _tr(
          '• Contribution: Identifies cost-effective, culturally acceptable, and ecologically sustainable mechanisms for poverty reduction.\n• Food Security: Utilizes drought-resilient crops (e.g. Enset, Sorghum) suited to micro-climatic shocks.\n• Participatory Planning: Ensures grassroots community ownership of external development projects.',
          '• Gahee: Baasii xiqqaadhaan hiyyummaa hir\'isuuf tooftaa madaqaa ta\'ee tajaajila.\n• Wabii Nyaataa: Midhaan gogiinsa dandamatan kanneen akka warqee fi misingaa oomishuuf gargaara.\n• Hirmaachisummaa: Hawaasni qabeenya isaa akka eeggatu taasisa.',
          '• ሚና፡ ዝቅተኛ ወጪ የሚጠይቅና ለአካባቢ ጥበቃ ተስማሚ የሆኑ ዘዴዎችን በማቅረብ ድህነትን ይቀንሳል።\n• የምግብ ዋስትና፡ ድርቅን የሚቋቋሙ ሰብሎችን (እንሰት፣ ማሽላ) በማምረት የምግብ ዋስትናን ያረጋግጣል።',
        );
        trap = _tr(
          '⚠️ Verbatim HU Final Exam Q18: IKS helps identify cost-effective and sustainable mechanisms for poverty reduction!',
          '⚠️ Qormaata HU Q18: IKS baasii xiqqaadhaan hiyyummaa hir\'isuuf fayyada!',
          '⚠️ የፈተና ጥያቄ Q18፡ የሀገር-በቀል ዕውቀት አነስተኛ ወጪ ባላቸው ዘዴዎች ድህነትን ለመቀነስ ይረዳል!',
        );
        break;
      case 'EROSION':
      default:
        title = 'Erosion & Threats to IKS (Source 1756 T/F Q2)';
        focus = _tr(
          '• Threats: Rapid spread of modernization, industrialization, Western educational curricula, and urban cultural homogenization.\n• Consequences: Disrupts intergenerational oral transmission chains; youth abandon traditional ecological wisdom for commercialized alternatives.',
          '• Qormaata: Babal\'ina ammayyummaa, induustirii, fi aadaa dhihaa.\n• Miidhaa: Dhaloota haaraatti beekumsi osoo hin darbin akka badu godha.',
          '• ሥጋቶች፡ የዘመናዊነት፣ የኢንዱስትሪ መስፋፋትና የከተሜነት ጫና።\n• ውጤቱ፡ የቃል ማስተላለፍ ሰንሰለቱ ተቋርጦ ወጣቶች ባህላዊ ዕውቀቶችን እንዲጥሉ ያደርጋል።',
        );
        trap = _tr(
          '⚠️ HU Final Exam T/F Q2: The spread of modernization and industrialization severely threatens IKS preservation (claiming it has no impact is FALSE!).',
          '⚠️ Qormaata HU T/F Q2: Ammayyummaan beekumsa dhalootaa ni qora (miidhaa hin qabu jechuun SOBA!).',
          '⚠️ የፈተና ጥያቄ T/F Q2፡ የዘመናዊነትና የኢንዱስትሪ መስፋፋት የሀገር-በቀል ዕውቀትን አደጋ ላይ ጥሎታል (ምንም ተጽዕኖ የለውም የሚለው ሐሰት ነው!)።',
        );
        break;
    }

    return _detailCard(title, focus, trap, const Color(0xFF4F46E5));
  }

  // ===========================================================================
  // COMMON UI HELPERS
  // ===========================================================================
  Widget _detailCard(String title, String focus, String trap, Color accentColor) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1B4B).withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: accentColor.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(color: accentColor, fontWeight: FontWeight.bold, fontSize: 13.5)),
          const SizedBox(height: 8),
          Text(focus, style: TextStyle(color: _c.textPrimary, fontSize: 11.5, height: 1.4)),
          Divider(color: _c.borderSubtle, height: 16),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFF7C2D12).withValues(alpha: 0.35),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFEA580C).withValues(alpha: 0.5)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.warning_amber_rounded, color: Color(0xFFF97316), size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    trap,
                    style: TextStyle(color: _c.diagramTrapText, fontSize: 11, height: 1.35, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _chip({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
    Color activeColor = const Color(0xFF14B8A6),
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? activeColor.withValues(alpha: 0.22) : Colors.white10,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? activeColor : Colors.white24,
            width: isSelected ? 1.5 : 1.0,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.white70,
            fontSize: 11,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

// ===========================================================================
// HARAMAYA UNIVERSITY: GEOGRAPHY (GEES 1011)
// ===========================================================================

class GeographyInteractiveReferenceCard extends StatelessWidget {
  final int chapterNumber;
  final int lessonIndex;
  final EagleLang lang;

  const GeographyInteractiveReferenceCard({
    super.key,
    required this.chapterNumber,
    required this.lessonIndex,
    required this.lang,
  });

  String _tr(String en, String om, String am) {
    switch (lang) {
      case EagleLang.om:
        return om;
      case EagleLang.am:
        return am;
      case EagleLang.en:
        return en;
    }
  }

  List<Map<String, String>> _steps() {
    switch (chapterNumber) {
      case 1:
        return [
          {'en': 'Location → Place → Human–Environment Interaction → Movement → Region', 'om': 'Argama → Bakka → Namni fi Naannoo → Sochii → Naannoo', 'am': 'መገኛ → ቦታ → ሰውና አካባቢ → እንቅስቃሴ → ክልል'},
          {'en': 'Map reading: title → scale → direction → legend → coordinates', 'om': 'Kaartaa dubbisuu: mata-duree → safartuu → kallattii → mallattoo → qindoomina', 'am': 'ካርታ ንባብ፦ ርዕስ → ሚዛን → አቅጣጫ → መግለጫ → መጋጠሚያ'},
        ];
      case 2:
        return [
          {'en': 'Continental drift → plate movement → uplift, faulting and volcanism', 'om': 'Socho\'iinsa ardii → socho\'iinsa pilaatotaa → olka\'iinsa, caccabuu fi volkaanoo', 'am': 'የአህጉራት መንሸራተት → የሰሌዳ እንቅስቃሴ → ከፍ ማለት፣ ስንጥቅና እሳተ ገሞራ'},
          {'en': 'Geological time: Precambrian → Paleozoic → Mesozoic → Cenozoic', 'om': 'Yeroo ji\'ooloojii: Prekaambiriyan → Paaleezooyik → Meesozooyik → Seenozooyik', 'am': 'የጂኦሎጂ ዘመን፦ ፕሪካምብሪያን → ፓሊዮዞይክ → ሜሶዞይክ → ሴኖዞይክ'},
        ];
      case 3:
        return [
          {'en': 'Western highlands and lowlands ↔ Southeastern highlands and lowlands', 'om': 'Magaalaa fi lafa gadi-aanaa Lixa ↔ Magaalaa fi lafa gadi-aanaa Kibba-Baha', 'am': 'ምዕራባዊ ከፍተኛና ዝቅተኛ መሬት ↔ ደቡብ-ምሥራቃዊ ከፍተኛና ዝቅተኛ መሬት'},
          {'en': 'Rift Valley: tectonic depression separating major highland blocks', 'om': 'Sulula Rift: gadi-bu\'insa tektoonikaa kan kutaa lafa olka\'aa adda baasu', 'am': 'የሪፍት ሸለቆ፦ ዋና ዋና ከፍተኛ መሬቶችን የሚለይ የቴክቶኒክ ጉድጓድ'},
        ];
      case 4:
        return [
          {'en': 'Rainfall → river basin → tributaries → lake or ocean outlet', 'om': 'Rooba → beelada laga → laggeen → haroo ykn galaana', 'am': 'ዝናብ → የወንዝ ተፋሰስ → ገባር ወንዞች → ሐይቅ ወይም ውቅያኖስ'},
          {'en': 'Water resources → users → shared management → hydro-politics', 'om': 'Qabeenya bishaanii → fayyadamtoota → bulchiinsa waliinii → siyaasaa bishaanii', 'am': 'የውሃ ሀብት → ተጠቃሚዎች → የጋራ አስተዳደር → የውሃ ፖለቲካ'},
        ];
      case 5:
        return [
          {'en': 'Latitude + altitude + relief + winds + distance from water → climate', 'om': 'Latitude + olka\'iinsa + bocaa lafa + qilleensa + fageenya bishaanii → haala qilleensaa', 'am': 'ኬንትሮስ + ከፍታ + የመሬት ቅርጽ + ነፋስ + ከውሃ ርቀት → የአየር ንብረት'},
          {'en': 'ITCZ movement → seasonal rainfall pattern across Ethiopia', 'om': 'Socho\'iinsa ITCZ → rooba waqtii Itoophiyaa keessatti', 'am': 'የITCZ እንቅስቃሴ → በኢትዮጵያ የወቅታዊ ዝናብ ስርዓት'},
        ];
      case 6:
        return [
          {'en': 'Climate + parent material + relief + organisms + time → soil', 'om': 'Haala qilleensaa + madda dhagaa + bocaa lafa + uumamawwan + yeroo → biyyee', 'am': 'የአየር ንብረት + የወላጅ ቁሳቁስ + የመሬት ቅርጽ + ሕያዋን + ጊዜ → አፈር'},
          {'en': 'Soil conservation → vegetation protection → wildlife habitat', 'om': 'Eegumsa biyyee → eegumsa biqiltuu → mana jireenyaa bineensotaa', 'am': 'የአፈር ጥበቃ → የእፅዋት ጥበቃ → የዱር እንስሳት መኖሪያ'},
        ];
      case 7:
        return [
          {'en': 'Births − deaths + migration = population change', 'om': 'Dhaloota − du\'a + godaansa = jijjiirama baay\'ina uummataa', 'am': 'ልደት − ሞት + ፍልሰት = የሕዝብ ለውጥ'},
          {'en': 'Age–sex pyramid → population structure → service and planning needs', 'om': 'Piraamidii umurii-salaa → caasaa uummataa → fedhii tajaajilaa fi karooraa', 'am': 'የዕድሜ-ፆታ ፒራሚድ → የሕዝብ መዋቅር → የአገልግሎትና ዕቅድ ፍላጎት'},
        ];
      case 8:
      default:
        return [
          {'en': 'Primary: agriculture, mining, forestry → raw materials', 'om': 'Sadarkaa 1ffaa: qonna, albuuda, bosona → meeshaalee jalqabaa', 'am': 'ዋና፦ ግብርና፣ ማዕድን፣ ደን → ጥሬ ዕቃ'},
          {'en': 'Secondary: manufacturing → finished goods; Tertiary: trade, tourism, transport → services', 'om': 'Sadarkaa 2ffaa: oomisha → meeshaa xumurame; 3ffaa: daldala, tuurizimii, geejjiba → tajaajila', 'am': 'ሁለተኛ፦ ማምረት → የተጠናቀቀ ዕቃ፤ ሦስተኛ፦ ንግድ፣ ቱሪዝም፣ ትራንስፖርት → አገልግሎት'},
        ];
    }
  }

  @override
  Widget build(BuildContext context) {
    if (lessonIndex != 0) return const SizedBox.shrink();
    final steps = _steps();
    return _GeographyPsychologyVisualCard(
      color: const Color(0xFF22D3EE),
      badge: _tr('🗺️ GEES 1011 • VISUAL STUDY MAP', '🗺️ GEES 1011 • KAARTAA BARNOOTAA', '🗺️ GEES 1011 • የጥናት ካርታ'),
      title: _tr('Geography relationships at a glance', 'Walitti dhufeenya ji\'ograafii gabaabinaan', 'የጂኦግራፊ ግንኙነቶች በአጭሩ'),
      steps: steps.map((step) => _tr(step['en']!, step['om']!, step['am']!)).toList(),
    );
  }
}

class PsychologyInteractiveReferenceCard extends StatelessWidget {
  final int chapterNumber;
  final int lessonIndex;
  final EagleLang lang;

  const PsychologyInteractiveReferenceCard({
    super.key,
    required this.chapterNumber,
    required this.lessonIndex,
    required this.lang,
  });

  String _tr(String en, String om, String am) {
    switch (lang) {
      case EagleLang.om:
        return om;
      case EagleLang.am:
        return am;
      case EagleLang.en:
        return en;
    }
  }

  List<Map<String, String>> _steps() {
    switch (chapterNumber) {
      case 1:
        return [
          {'en': 'Observe behavior → explain causes → predict outcomes → control or change', 'om': 'Amala ilaali → sababoota ibsi → bu\'aa tilmaami → to\'adhu ykn jijjiiri', 'am': 'ባህሪን ተመልከት → ምክንያትን አብራራ → ውጤትን ገምት → ተቆጣጠር ወይም ለውጥ'},
          {'en': 'Question → hypothesis → method → evidence → conclusion', 'om': 'Gaaffii → yaada tilmaamaa → mala → ragaa → xumura', 'am': 'ጥያቄ → መላምት → ዘዴ → ማስረጃ → መደምደሚያ'},
        ];
      case 2:
        return [
          {'en': 'Classical conditioning: stimulus → association → learned response', 'om': 'Barumsa kilaasikii: kaka\'umsa → walitti hidhamuu → deebii baratame', 'am': 'ክላሲካል ኮንዲሽኒንግ፦ አነቃቂ → ግንኙነት → የተማረ ምላሽ'},
          {'en': 'Operant conditioning: behavior → consequence → behavior changes', 'om': 'Barumsa operant: amala → bu\'aa → amala jijjiirama', 'am': 'ኦፔራንት ኮንዲሽኒንግ፦ ባህሪ → ውጤት → ባህሪ ይለወጣል'},
        ];
      case 3:
        return [
          {'en': 'Encoding → storage → retrieval; interference or decay can cause forgetting', 'om': 'Koodii gochuu → kuusuu → deebisanii yaadachuu; gufuun ykn baduun dagachuu fida', 'am': 'ኢንኮዲንግ → ማከማቸት → ማስታወስ፤ ጣልቃ ገብነት ወይም መደብዘዝ መርሳትን ያመጣል'},
          {'en': 'Sensory memory → short-term/working memory → long-term memory', 'om': 'Yaadannoo miiraa → yaadannoo yeroo gabaabaa → yaadannoo yeroo dheeraa', 'am': 'የስሜት ማህደር → የአጭር ጊዜ ማህደር → የረጅም ጊዜ ማህደር'},
        ];
      case 4:
        return [
          {'en': 'Need or goal → arousal → emotion → motivated action', 'om': 'Fedhii ykn galma → kaka\'umsa → miira → gocha kaka\'e', 'am': 'ፍላጎት ወይም ግብ → መነቃቃት → ስሜት → የተነሳሽነት ተግባር'},
          {'en': 'Maslow: physiological → safety → belonging → esteem → self-actualization', 'om': 'Maslow: qaamaa → nageenya → miseensummaa → kabaja → ofiitti dhugoomsuu', 'am': 'ማስሎው፦ ፊዚዮሎጂ → ደህንነት → ባለቤትነት → ክብር → ራስን መገንዘብ'},
        ];
      case 5:
        return [
          {'en': 'Id (pleasure) ↔ Ego (reality) ↔ Superego (morality)', 'om': 'Id (gammachuu) ↔ Ego (dhugaa) ↔ Superego (naamusa)', 'am': 'ኢድ (ደስታ) ↔ ኢጎ (እውነታ) ↔ ሱፐርኢጎ (ሥነ-ምግባር)'},
          {'en': 'Traits + environment + learning → individual personality pattern', 'om': 'Amaloota + naannoo + barumsa → fakkii eenyummaa dhuunfaa', 'am': 'ባሕርያት + አካባቢ + ትምህርት → የግል ስብዕና ንድፍ'},
        ];
      case 6:
        return [
          {'en': 'Symptoms → assessment → diagnosis → treatment plan → follow-up', 'om': 'Mallattoo → madaallii → adda baasuu → karoora yaalaa → hordoffii', 'am': 'ምልክቶች → ግምገማ → ምርመራ → የሕክምና ዕቅድ → ክትትል'},
          {'en': 'Psychotherapy + biomedical treatment + social support', 'om': 'Yaala sammuu + yaala baayoo-medikaalaa + deeggarsa hawaasaa', 'am': 'ሳይኮቴራፒ + ባዮሜዲካል ሕክምና + ማኅበራዊ ድጋፍ'},
        ];
      case 7:
      case 8:
        return [
          {'en': 'Self-awareness → self-esteem → self-confidence → effective action', 'om': 'Of-beekuu → of-kabajuu → ofitti amanamummaa → gocha bu\'a qabeessa', 'am': 'ራስን ማወቅ → ራስን ማክበር → በራስ መተማመን → ውጤታማ ተግባር'},
          {'en': 'Emotional intelligence → assertive communication → constructive conflict management', 'om': 'Intellijensii miiraa → qunnamtii of-eeggannoo → bulchiinsa walitti bu\'iinsa ijaarsaa', 'am': 'ስሜታዊ ብልህነት → ጽኑ ግንኙነት → ገንቢ የግጭት አስተዳደር'},
        ];
      case 9:
      default:
        return [
          {'en': 'Plan time → take structured notes → study actively → manage test anxiety', 'om': 'Yeroo karoorfaci → yaadannoo qindaa\'aa fudhadhu → dammaqinaan qo\'adhu → yaaddoo qormaataa to\'adhu', 'am': 'ጊዜን እቅድ አውጣ → የተደራጀ ማስታወሻ ያዝ → በንቃት አጥና → የፈተና ጭንቀትን ተቆጣጠር'},
          {'en': 'Read critically → retrieve from memory → check understanding', 'om': 'Qeeqaan dubbisi → yaadannoo keessaa deebisi → hubannoo mirkaneessi', 'am': 'በትችት አንብብ → ከማስታወሻ መልስ → ግንዛቤን አረጋግጥ'},
        ];
    }
  }

  @override
  Widget build(BuildContext context) {
    if (lessonIndex != 0) return const SizedBox.shrink();
    final steps = _steps();
    return _GeographyPsychologyVisualCard(
      color: const Color(0xFFA78BFA),
      badge: _tr('🧠 PSYC 1011 • VISUAL STUDY MAP', '🧠 PSYC 1011 • KAARTAA BARNOOTAA', '🧠 PSYC 1011 • የጥናት ካርታ'),
      title: _tr('Psychology process at a glance', 'Adeemsa saayikooloojii gabaabinaan', 'የሥነ-ልቦና ሂደት በአጭሩ'),
      steps: steps.map((step) => _tr(step['en']!, step['om']!, step['am']!)).toList(),
    );
  }
}

class _GeographyPsychologyVisualCard extends StatelessWidget {
  final Color color;
  final String badge;
  final String title;
  final List<String> steps;

  const _GeographyPsychologyVisualCard({
    required this.color,
    required this.badge,
    required this.title,
    required this.steps,
  });

  @override
  Widget build(BuildContext context) {
    final c = EagleColors.of(context);
    final accent = c.adaptAccent(color);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: c.diagramCardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: accent.withValues(alpha: 0.55), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            badge,
            style: TextStyle(color: accent, fontSize: 10, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: TextStyle(color: c.textPrimary, fontSize: 14, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          ...steps.asMap().entries.map(
                (entry) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 24,
                        height: 24,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: accent.withValues(alpha: 0.16),
                          shape: BoxShape.circle,
                          border: Border.all(color: accent.withValues(alpha: 0.7)),
                        ),
                        child: Text(
                          '${entry.key + 1}',
                          style: TextStyle(color: accent, fontSize: 11, fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          entry.value,
                          style: TextStyle(color: c.textSecondary, fontSize: 12, height: 1.35),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
        ],
      ),
    );
  }
}

// ===========================================================================
// HARAMAYA UNIVERSITY: INCLUSIVENESS (SNIE 1012)
// Interactive Visual Reference Cards for All 6 MoSHE Chapters
// ===========================================================================

class InclusivenessInteractiveReferenceCard extends StatefulWidget {
  final int chapterNumber;
  final int lessonIndex;
  final EagleLang lang;

  const InclusivenessInteractiveReferenceCard({
    super.key,
    required this.chapterNumber,
    required this.lessonIndex,
    required this.lang,
  });

  @override
  State<InclusivenessInteractiveReferenceCard> createState() =>
      _InclusivenessInteractiveReferenceCardState();
}

class _InclusivenessInteractiveReferenceCardState
    extends State<InclusivenessInteractiveReferenceCard> {
  // Chapter 1 State (Disabilities & Vulnerabilities)
  String _ch1Tab = 'MODELS'; // 'MODELS' or 'CATEGORIES'
  String _ch1Model = 'MEDICAL'; // 'MEDICAL', 'SOCIAL', 'CAUSES'
  String _ch1Category = 'SLD'; // 'SLD', 'SENSORY', 'EBD_SPEECH'

  // Chapter 2 State (Concept of Inclusion)
  String _ch2Tab = 'SPECTRUM'; // 'SPECTRUM' or 'FOUNDATIONS'
  String _ch2Spectrum = 'INCLUSION'; // 'EXCLUSION', 'SEGREGATION', 'INTEGRATION', 'INCLUSION'
  String _ch2Foundation = 'FOUR_RATIONALES'; // 'FOUR_RATIONALES', 'BENEFITS', 'BARRIERS'

  // Chapter 3 State (Identification, Differentiated Services, CBR & Employment)
  String _ch3Tab = 'PERSON_ECOLOGY'; // 'PERSON_ECOLOGY' or 'CBR_EMPLOYMENT'
  String _ch3Ecology = 'FACTORS_ADL'; // 'FACTORS_ADL', 'BRONFENBRENNER'
  String _ch3Cbr = 'CBR_PILLARS'; // 'CBR_PILLARS', 'EMPLOYMENT_STRATEGIES'

  // Chapter 4 State (Inclusive Culture, Universal Design & 7 Pillars)
  String _ch4Tab = 'CULTURE_UDL'; // 'CULTURE_UDL' or 'PILLARS_LEADERSHIP'
  String _ch4Culture = 'CORE_VALUES'; // 'CORE_VALUES', 'UNIVERSAL_DESIGN', 'ACCESSIBLE_RECRUITMENT'
  String _ch4Pillars = 'SEVEN_PILLARS'; // 'SEVEN_PILLARS', 'LEADERSHIP_4', 'COMMUNITY_INDIGENOUS'

  // Chapter 5 State (Peace, Democracy & Development)
  String _ch5Tab = 'PEACE_CONFLICT'; // 'PEACE_CONFLICT' or 'DEMOCRACY_DEV'
  String _ch5Peace = 'INCLUSION_PEACE'; // 'INCLUSION_PEACE', 'SUSTAINING_PEACE'
  String _ch5Democracy = 'DEMOCRATIC_SCHOOLS'; // 'DEMOCRATIC_SCHOOLS', 'DEVELOPMENT_SDGS', 'VALUING_DIVERSITY'

  // Chapter 6 State (Legal Frameworks)
  String _ch6Tab = 'INTERNATIONAL'; // 'INTERNATIONAL' or 'ETHIOPIAN_POLICY'
  String _ch6Intl = 'UDHR_CRC_JOMTIEN'; // 'UDHR_CRC_JOMTIEN', 'RULES_SALAMANCA_DAKAR', 'UN_CRPD_2006'
  String _ch6Eth = 'ETHIOPIAN_LAWS'; // 'ETHIOPIAN_LAWS', 'MISSING_POLICY_TRAP', 'PARTNERSHIPS'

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

  EagleColors get _c => EagleColors.of(context);

  @override
  Widget build(BuildContext context) {
    if (widget.lessonIndex != 0) return const SizedBox.shrink();
    if (widget.chapterNumber == 1) {
      return _buildCh1Card();
    } else if (widget.chapterNumber == 2) {
      return _buildCh2Card();
    } else if (widget.chapterNumber == 3) {
      return _buildCh3Card();
    } else if (widget.chapterNumber == 4) {
      return _buildCh4Card();
    } else if (widget.chapterNumber == 5) {
      return _buildCh5Card();
    } else if (widget.chapterNumber == 6) {
      return _buildCh6Card();
    } else {
      return _buildCh1Card();
    }
  }

  // ===========================================================================
  // CHAPTER 1: UNDERSTANDING DISABILITIES & VULNERABILITIES
  // ===========================================================================
  Widget _buildCh1Card() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFF6366F1), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.psychology_rounded, color: _c.accentPurple, size: 22),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _tr(
                    '🤝 SNIE 1012 Ch 1: Understanding Disabilities & Vulnerabilities',
                    '🤝 SNIE 1012 Boq 1: Miidhama fi Qophaayummaa Hubachuu',
                    '🤝 SNIE 1012 ምዕ 1፡ የአካል ጉዳትና ተጋላጭነትን መረዳት',
                  ),
                  style: TextStyle(color: _c.textPrimary, fontWeight: FontWeight.bold, fontSize: 13),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _chip(
                  label: _tr('🧬 Models & Causes', '🧬 Moodeloota & Sababoota', '🧬 ሞዴሎችና መንስኤዎች'),
                  isSelected: _ch1Tab == 'MODELS',
                  onTap: () => setState(() => _ch1Tab = 'MODELS'),
                  activeColor: const Color(0xFF6366F1),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _chip(
                  label: _tr('🧠 Impairment Types', '🧠 Gosoota Miidhamaa', '🧠 የጉዳት ዓይነቶች'),
                  isSelected: _ch1Tab == 'CATEGORIES',
                  onTap: () => setState(() => _ch1Tab = 'CATEGORIES'),
                  activeColor: const Color(0xFF8B5CF6),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (_ch1Tab == 'MODELS') ...[
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _chip(
                    label: 'Medical Model',
                    isSelected: _ch1Model == 'MEDICAL',
                    onTap: () => setState(() => _ch1Model = 'MEDICAL'),
                    activeColor: const Color(0xFF6366F1),
                  ),
                  const SizedBox(width: 6),
                  _chip(
                    label: 'Social Model',
                    isSelected: _ch1Model == 'SOCIAL',
                    onTap: () => setState(() => _ch1Model = 'SOCIAL'),
                    activeColor: const Color(0xFF6366F1),
                  ),
                  const SizedBox(width: 6),
                  _chip(
                    label: 'Causes (Genetic vs. Enviro)',
                    isSelected: _ch1Model == 'CAUSES',
                    onTap: () => setState(() => _ch1Model = 'CAUSES'),
                    activeColor: const Color(0xFF6366F1),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _buildCh1ModelDetail(),
          ] else ...[
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _chip(
                    label: 'SLD (Dyslexia / APD)',
                    isSelected: _ch1Category == 'SLD',
                    onTap: () => setState(() => _ch1Category = 'SLD'),
                    activeColor: const Color(0xFF8B5CF6),
                  ),
                  const SizedBox(width: 6),
                  _chip(
                    label: 'Sensory (Visual & Hearing)',
                    isSelected: _ch1Category == 'SENSORY',
                    onTap: () => setState(() => _ch1Category = 'SENSORY'),
                    activeColor: const Color(0xFF8B5CF6),
                  ),
                  const SizedBox(width: 6),
                  _chip(
                    label: 'EBD & Speech Disorders',
                    isSelected: _ch1Category == 'EBD_SPEECH',
                    onTap: () => setState(() => _ch1Category = 'EBD_SPEECH'),
                    activeColor: const Color(0xFF8B5CF6),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _buildCh1CategoryDetail(),
          ],
        ],
      ),
    );
  }

  Widget _buildCh1ModelDetail() {
    String title = '';
    String focus = '';
    String trap = '';

    switch (_ch1Model) {
      case 'MEDICAL':
        title = 'Medical / Individual Deficit Model';
        focus = _tr(
          '• Views disability as an individual pathology, personal tragedy, or biological deficit.\n• Problem is located strictly within the person; aims at medical cure, surgery, or clinical rehabilitation to make the individual fit normal society.\n• The individual is cast as a passive patient needing charity and expert treatment.',
          '• Miidhama akka dhibee dhuunfaa, balaa sammuu/qaamaatti ilaala.\n• Rakkoon qaama namichaa keessa jira jedha; furmaanni yaala saayinsii fayyaan nama sana "sirreessuudha".\n• Namichi akka dhukkubsataa gargaarsa barbaaduutti fudhatama.',
          '• የአካል ጉዳትን የግለሰብ ሕመም፣ ጉድለት ወይም አሳዛኝ ክስተት አድርጎ ይመለከታል።\n• ችግሩ ያለው በግለሰቡ ውስጥ ብቻ እንደሆነ ያምናል፤ መፍትሔውም በሕክምና ግለሰቡን ማከምና ማስተካከል ነው ይላል።\n• ግለሰቡን ተገብሮ የሕክምናና የልገሳ ተቀባይ ያደርገዋል።',
        );
        trap = _tr(
          '⚠️ HULMS Midterm Trap: The Medical model focuses on fixing the INDIVIDUAL, not dismantling societal barriers!',
          '⚠️ Qabxii Qormaataa: Moodelli Meedikaalaa nama sana qofa jijjiiruu yaala malee gufuuwwan naannoo hin furu!',
          '⚠️ የፈተና ወጥመድ፡ የሜዲካል ሞዴል በግለሰቡ ላይ እንጂ ማኅበራዊና አካባቢያዊ እንቅፋቶችን በማስወገድ ላይ አያተኩርም!',
        );
        break;
      case 'SOCIAL':
        title = 'Social Rights / Human Rights Model';
        focus = _tr(
          '• Distinguishes between Impairment (biological/functional loss) and Disability (loss of opportunities caused by societal barriers).\n• Disability is created by inaccessible physical environments, negative attitudes, and exclusionary institutions.\n• Solution: Universal accessibility, legal protections, empowerment, and removing environmental barriers.',
          '• Garaagarummaa Miidhama Qaamaa (Impairment) fi Miidhama Hawaasummaa (Disability) gargar baasa.\n• Miidhamni kan uumamu sababa naannoo hin mijoofne, ilaalcha badaa, fi seera qoodinsaatiini.\n• Furmaanni: Gufuuwwan balleessuu, mirga kabajuu, fi dhaqqabamummaa hundaaf mirkaneessuu.',
          '• በጉዳት (Impairment - አካላዊ/ተግባራዊ ውስንነት) እና በአካል ጉዳተኝነት (Disability - በማኅበራዊ እንቅፋቶች የሚመጣ የመብት እጦት) መካከል ያለውን ልዩነት ይለያል።\n• አካል ጉዳተኝነት የሚፈጠረው በማይመች አካባቢ፣ በአሉታዊ አመለካከትና በአግላይ አሰራር ነው።\n• መፍትሔው፡ እንቅፋቶችን ማስወገድ፣ እኩል ተደራሽነትና የሰብዓዊ መብት ማረጋገጥ ነው።',
        );
        trap = _tr(
          '⚠️ HU Exam Classic: "Impairment" is biological/anatomical; "Disability" is the social barrier preventing full participation!',
          '⚠️ Qabxii Qormaataa: "Impairment" qaamaa/baayoloojikaala; "Disability" immoo gufuu hawaasaa kan hirmaannaa dhowwudha!',
          '⚠️ የፈተና ወጥመድ፡ "Impairment" ባዮሎጂካዊ ውስንነት ሲሆን፤ "Disability" ግን ሙሉ ተሳትፎን የሚከለክል ማኅበራዊ እንቅፋት ነው!',
        );
        break;
      case 'CAUSES':
      default:
        title = 'Causes of Impairment: Genetic vs. Environmental';
        focus = _tr(
          '• Genetic / Biological: Chromosomal abnormalities (Down syndrome), metabolic errors, congenital anomalies.\n• Environmental / Perinatal: Maternal malnutrition, anoxia (oxygen deprivation during birth), infections (rubella, meningitis), toxins, trauma, and poverty.\n• Prevention: Primary (immunization, nutrition), Secondary (early screening), Tertiary (rehabilitation).',
          '• Jiiniitiiksii/Baayoloojikaala: Rakkoo kiroomozoomii (Down syndrome), dhalootaan kan dhufu.\n• Naannoo/Dhaloota dura fi yeroo dhalootaa: Hanqina soorataa, hanqina oksijiinii (anoxia), dhibee daddarboo, fi hiyyummaa.\n• Ittisa: Sadarkaa 1ffaa (talaallii), 2ffaa (qorannoo dafee), 3ffaa (deebisanii dhaabuu).',
          '• ጀነቲካዊ/ባዮሎጂካዊ፡ የክሮሞዞም ችግሮች (Down syndrome)፣ በውልደት የሚመጡ ጉድለቶች።\n• አካባቢያዊና የውልደት ወቅት፡ የእናት የምግብ እጥረት፣ በምጥ ወቅት የኦክስጅን እጥረት (anoxia)፣ ኢንፌክሽኖች፣ መርዞችና ድህነት።\n• መከላከያ ደረጃዎች፡ አንደኛ ደረጃ (ክትባት፣ የተመጣጠነ ምግብ)፣ ሁለተኛ ደረጃ (ቀደም ብሎ መመርመር)፣ ሦስተኛ ደረጃ (መልሶ ማቋቋም)።',
        );
        trap = _tr(
          '⚠️ HULMS Trap: Oxygen deprivation during childbirth (anoxia) is a PERINATAL environmental cause, NOT a genetic defect!',
          '⚠️ Qabxii Qormaataa: Hanqinni oksijiinii yeroo dhalootaa (anoxia) sababa naannooti malee jiiniitiksii miti!',
          '⚠️ የፈተና ወጥመድ፡ በወሊድ ወቅት የሚከሰት የኦክስጅን እጥረት (anoxia) በወሊድ ጊዜ የሚፈጠር አካባቢያዊ መንስኤ እንጂ ጀነቲካዊ አይደለም!',
        );
        break;
    }

    return _detailCard(title, focus, trap);
  }

  Widget _buildCh1CategoryDetail() {
    String title = '';
    String focus = '';
    String trap = '';

    switch (_ch1Category) {
      case 'SLD':
        title = 'Specific Learning Disabilities (SLD) & APD';
        focus = _tr(
          '• Dyslexia: Severe impairment in phonological processing, word recognition, and spelling.\n• Dyscalculia: Difficulty understanding numbers, arithmetic facts, and mathematical symbols.\n• Dysgraphia: Neurologically based motor-visual difficulty with handwriting and written coherence.\n• Auditory Processing Disorder (APD): Difficulty interpreting sounds and speech despite normal hearing acuity.',
          '• Diislaaksisiyaa (Dyslexia): Dubbisuu fi qubeessuu irratti rakkoo cimaa qabaachuu.\n• Diiskaalkuuliyaa (Dyscalculia): Herreega fi shallaggii lakkoofsaa hubachuu dadhabuu.\n• Diisgiraafiyaa (Dysgraphia): Barreeffama harkaatiin yaada ibsachuu irratti rakkoo qabaachuu.\n• APD: Qorqalbii dhageettii; gurri sirriitti dhagaha garuu sammuun sagalee hiikuu dadhaba.',
          '• ዲሴሌክሲያ (Dyslexia)፡ ማንበብና ቃላትን በትክክል መጻፍ ላይ የሚከሰት ከፍተኛ የቋንቋ ማቀነባበር ችግር።\n• ዲካልኩሊያ (Dyscalculia)፡ ቁጥሮችንና የሂሳብ ስሌቶችን ለመረዳት መቸገር።\n• ዲግራፊያ (Dysgraphia)፡ በእጅ ጽሕፈትና ሐሳብን በጽሑፍ በመግለጽ ላይ የሚታይ የሞተር ችግር።\n• APD፡ የመስማት ችሎታው ጤነኛ ሆኖ ሳለ አዕምሮ ድምፆችን የመተርጎም ችግር ሲገጥመው።',
        );
        trap = _tr(
          '⚠️ HU Midterm Trap: SLD is NOT caused by low intelligence or visual impairment; SLD students possess average to above-average IQ!',
          '⚠️ Qabxii Qormaataa: SLD\'n hanqina sammuu ykn ijaa miti; barattoonni SLD qaban dandeettii sammuu (IQ) gaarii qabu!',
          '⚠️ የፈተና ወጥመድ፡ SLD ከአዕምሮ ዝግመት ወይም ከማየት ችግር አይመጣም፤ ተማሪዎቹ መደበኛ ወይም ከፍተኛ የአዕምሮ ብቃት (IQ) አላቸው!',
        );
        break;
      case 'SENSORY':
        title = 'Sensory Impairments: Visual & Hearing';
        focus = _tr(
          '• Hearing Impairment: Conductive (outer/middle ear pathology, medically treatable) vs. Sensorineural (inner ear/cochlea/nerve damage, permanent; requires Sign Language or cochlear implants).\n• Visual Impairment: Low vision (20/70 to 20/200 acuity with best correction) vs. Total blindness (under 20/200 acuity or visual field under 20 degrees; requires Braille and orientation/mobility training).',
          '• Dhageettii: Conductive (gurra alaa/gidduu, yaalaan fayya) vs. Sensorineural (gurra keessaa/nerve, kan hin fayyine; afaan mallattoo barbaada).\n• Argituu: Arginsaa gad-aanaa (Low vision - 20/70 hanga 20/200) vs. Jaamummaa guutuu (Braille fi ulee qajeelchaa barbaada).',
          '• የመስማት ችግር፡ ኮንዳክቲቭ (በመካከለኛው/ውጫዊ ጆሮ - በሕክምና የሚድን) እና ሴንሰሪኒውራል (በውስጠኛው ጆሮ/ነርቭ - ቋሚ፤ የምልክት ቋንቋ ወይም ኮክሊየር ኢምፕላንት የሚሻ)።\n• የማየት ችግር፡ ውስን እይታ (Low vision - ከመነፅር ጋር 20/70 እስከ 20/200) እና ዓይነ-ስውርነት (ሙሉ በሙሉ ማየት አለመቻል፤ ብሬል የሚሻ)።',
        );
        trap = _tr(
          '⚠️ HULMS Classic: Sensorineural hearing loss involves the inner ear or auditory nerve and is IRREVERSIBLE by simple medication!',
          '⚠️ Qabxii Qormaataa: Sensorineural gurra keessaa waan miidhuuf qoricha salphaan hin fayyu!',
          '⚠️ የፈተና ጥያቄ፡ ሴንሰሪኒውራል የመስማት ችግር ውስጠኛውን ጆሮ ስለሚጎዳ በቀላል መድኃኒት አይድንም!',
        );
        break;
      case 'EBD_SPEECH':
      default:
        title = 'Emotional & Behavioral Disorders (EBD) and Speech Impairments';
        focus = _tr(
          '• EBD: Pervasive unhappiness, inability to build social relationships, inappropriate behaviors, and chronic academic underachievement not explained by intellectual deficits.\n• Speech & Language: Articulation (sound substitutions, lisp), Fluency (stuttering, cluttering), Voice (pitch, resonance), and Receptive vs. Expressive language delays.',
          '• EBD: Miira gad-aantummaa, hiriyaa qabaachuu dadhabuu, fi amala daree keessatti hin eegamne agarsiisuu.\n• Dubbii fi Afaan: Sagalee jijjiiruu (articulation), hidhamuu arrabaa (stuttering/fluency), fi sagalee ol-kaasuu/gadi-buusuu (voice).',
          '• EBD፡ ተከታታይ የድብርትና ደስታ ማጣት ስሜት፣ ማኅበራዊ ግንኙነት መመስረት አለመቻል እና ተገቢ ያልሆነ ጠባይ ማሳየት።\n• የንግግርና ቋንቋ ችግር፡ ድምፆችን በአግባቡ አለማውጣት (articulation)፣ የመኮላተፍ ችግር (fluency/stuttering)፣ እና የድምፅ ቃና ችግሮች።',
        );
        trap = _tr(
          '⚠️ Exam Rule: EBD diagnosis requires chronic duration and severe educational impact, not temporary emotional stress!',
          '⚠️ Qabxii Qormaataa: EBD jedhamuuf yeroo dheeraaf turuu fi barnoota irratti dhiibbaa uumuu qaba!',
          '⚠️ የፈተና መመሪያ፡ EBD የሚባለው ለረጅም ጊዜ የዘለቀና በትምህርት ላይ ከፍተኛ ተፅዕኖ ሲያሳድር እንጂ ጊዜያዊ ጭንቀት አይደለም!',
        );
        break;
    }

    return _detailCard(title, focus, trap);
  }

  // ===========================================================================
  // CHAPTER 2: CONCEPT OF INCLUSION
  // ===========================================================================
  Widget _buildCh2Card() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFF10B981), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.hub_rounded, color: _c.accentSuccess, size: 22),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _tr(
                    '🤝 SNIE 1012 Ch 2: Principles, Rationales & Spectrum of Inclusion',
                    '🤝 SNIE 1012 Boq 2: Qajeeltoowwan, Faayidaalee fi Sadarkaalee Hammattummaa',
                    '🤝 SNIE 1012 ምዕ 2፡ የአካታችነት መርሆዎች፣ ጥቅሞችና ደረጃዎች',
                  ),
                  style: TextStyle(color: _c.textPrimary, fontWeight: FontWeight.bold, fontSize: 13),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _chip(
                  label: _tr('🔄 4-Stage Spectrum', '🔄 Sadarkaalee 4n', '🔄 4ቱ ደረጃዎች'),
                  isSelected: _ch2Tab == 'SPECTRUM',
                  onTap: () => setState(() => _ch2Tab = 'SPECTRUM'),
                  activeColor: const Color(0xFF10B981),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _chip(
                  label: _tr('🏛️ 4 Rationales & Benefits', '🏛️ Faayidaalee 4n', '🏛️ 4ቱ ጥቅሞችና መሠረቶች'),
                  isSelected: _ch2Tab == 'FOUNDATIONS',
                  onTap: () => setState(() => _ch2Tab = 'FOUNDATIONS'),
                  activeColor: const Color(0xFF14B8A6),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (_ch2Tab == 'SPECTRUM') ...[
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _chip(
                    label: 'Exclusion',
                    isSelected: _ch2Spectrum == 'EXCLUSION',
                    onTap: () => setState(() => _ch2Spectrum = 'EXCLUSION'),
                    activeColor: const Color(0xFF10B981),
                  ),
                  const SizedBox(width: 6),
                  _chip(
                    label: 'Segregation',
                    isSelected: _ch2Spectrum == 'SEGREGATION',
                    onTap: () => setState(() => _ch2Spectrum = 'SEGREGATION'),
                    activeColor: const Color(0xFF10B981),
                  ),
                  const SizedBox(width: 6),
                  _chip(
                    label: 'Integration',
                    isSelected: _ch2Spectrum == 'INTEGRATION',
                    onTap: () => setState(() => _ch2Spectrum = 'INTEGRATION'),
                    activeColor: const Color(0xFF10B981),
                  ),
                  const SizedBox(width: 6),
                  _chip(
                    label: 'Inclusion',
                    isSelected: _ch2Spectrum == 'INCLUSION',
                    onTap: () => setState(() => _ch2Spectrum = 'INCLUSION'),
                    activeColor: const Color(0xFF10B981),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _buildCh2SpectrumDetail(),
          ] else ...[
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _chip(
                    label: '4 Rationales',
                    isSelected: _ch2Foundation == 'FOUR_RATIONALES',
                    onTap: () => setState(() => _ch2Foundation = 'FOUR_RATIONALES'),
                    activeColor: const Color(0xFF14B8A6),
                  ),
                  const SizedBox(width: 6),
                  _chip(
                    label: 'Benefits (SEN & Non-SEN)',
                    isSelected: _ch2Foundation == 'BENEFITS',
                    onTap: () => setState(() => _ch2Foundation = 'BENEFITS'),
                    activeColor: const Color(0xFF14B8A6),
                  ),
                  const SizedBox(width: 6),
                  _chip(
                    label: 'Barriers to Inclusion',
                    isSelected: _ch2Foundation == 'BARRIERS',
                    onTap: () => setState(() => _ch2Foundation = 'BARRIERS'),
                    activeColor: const Color(0xFF14B8A6),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _buildCh2FoundationDetail(),
          ],
        ],
      ),
    );
  }

  Widget _buildCh2SpectrumDetail() {
    String title = '';
    String focus = '';
    String trap = '';

    switch (_ch2Spectrum) {
      case 'EXCLUSION':
        title = '1. Exclusion (Complete Denial of Education)';
        focus = _tr(
          '• Persons with disabilities are entirely excluded from school access and civil society.\n• Kept hidden at home, institutionalized in asylums, or abandoned due to superstitious stigmas.',
          '• Namoonni miidhama qaban barnoota fi hawaasa irraa guutummaatti qoodamu.\n• Sababa amantii dogoggoraatiin manatti hidhamu ykn dagatamu.',
          '• አካል ጉዳተኞች ከትምህርትና ከማኅበረሰብ ሕይወት ሙሉ በሙሉ ይገለላሉ።\n• በባህላዊ የተሳሳቱ አመለካከቶች የተነሳ ቤት ውስጥ ይደበቃሉ ወይም ይጣላሉ።',
        );
        trap = _tr(
          '⚠️ HULMS Trap: Exclusion denies the very right to enter any school premises.',
          '⚠️ Qabxii Qormaataa: Exclusion jechuun balbala manneen barnootaa hunda cufuu dha.',
          '⚠️ የፈተና ወጥመድ፡ Exclusion ማለት የመማር መብትን ሙሉ በሙሉ መከልከል ነው።',
        );
        break;
      case 'SEGREGATION':
        title = '2. Segregation (Isolated Special Schools)';
        focus = _tr(
          '• Education is provided in separate, specialized facilities isolated from mainstream peers.\n• Reinforces social othering, high per-pupil costs, and prevents mutual socialization with regular communities.',
          '• Barnoonni manneen barnootaa addaa cufamoo ta\'an keessatti kennamee warra kaan irraa fottoqfamu.\n• Baasii guddaa gaafata, hawaasatti makamuu dhowwa.',
          '• ትምህርት በተናጠል ልዩ ት/ቤቶች ውስጥ ብቻ ይሰጣል፤ ከተለመደው ማኅበረሰብ ያርቃል።\n• ከፍተኛ ወጪ የሚጠይቅና ማኅበራዊ መገለልን የሚያጠናክር ነው።',
        );
        trap = _tr(
          '⚠️ Exam Rule: Segregated special education isolates the child from typical societal development.',
          '⚠️ Qabxii Qormaataa: Segregation daa\'ima hawaasa idilee irraa adda baasa.',
          '⚠️ የፈተና ጥያቄ፡ Segregation ሕፃኑን ከመደበኛ ማኅበረሰባዊ ዕድገት ያገልለዋል።',
        );
        break;
      case 'INTEGRATION':
        title = '3. Integration (Assimilation into Unchanged Systems)';
        focus = _tr(
          '• Placing students with disabilities into regular schools, BUT requiring them to fit into existing, unmodified structures.\n• The burden of adaptation falls solely on the student; if the student fails to adapt, they are transferred back to special schools.',
          '• Barattoota daree idilee keessa kaa\'uu; garuu sirnichi osoo hin jijjiiramin barataan akka madaqu dirqisiisuu.\n• Daa\'imichi yoo madaquu dadhabe sababni kan isaati jedhamee ari\'ama.',
          '• ተማሪዎችን በመደበኛ ት/ቤት ማስቀመጥ፤ ነገር ግን የትምህርት ቤቱን አሰራር ሳይቀይሩ ተማሪው ራሱን እንዲያስማማ ማስገደድ።\n• የመላመዱ ጫና የሚወድቀው በተማሪው ላይ ብቻ ነው፤ ካልተላመደ ይሰናበታል።',
        );
        trap = _tr(
          '⚠️ BIGGEST HULMS MIDTERM TRAP: Integration forces the child to fit the school; Inclusion reshapes the school to fit every child!',
          '⚠️ KIYYOO GUDAA HULMS: Integration daa\'imni akka madaqu dirqisiisa; Inclusion immoo manni barumsaa hunda simachuuf of-jijjiira!',
          '⚠️ የHULMS ትልቁ ወጥመድ፡ Integration ተማሪው ከት/ቤቱ ጋር እንዲስማማ ያስገድዳል፤ Inclusion ግን ት/ቤቱ ሁሉንም እንዲያስተናግድ ራሱን ይቀይራል!',
        );
        break;
      case 'INCLUSION':
      default:
        title = '4. Inclusion (Systemic Transformation for All Learners)';
        focus = _tr(
          '• Dynamic process of identifying and removing barriers to presence, participation, and achievement.\n• Restructures pedagogy, curriculum, assessment, and physical environments so that ALL diverse students learn and succeed together.',
          '• Adeemsa gufuuwwan barnootaa, hirmaannaa, fi milkaa\'inaa hunda balleessuu.\n• Sirna baruu-barsiisuu, qormaata, fi naannoo hunda haala barattoonni hundi walin baratanitti jijjiira.',
          '• እንቅፋቶችን በመለየትና በማስወገድ ሁሉም ተማሪዎች እኩል እንዲሳተፉና እንዲማሩ የማድረግ ሂደት።\n• ማስተማሪያውን፣ ሥርዓተ-ትምህርቱንና አካባቢውን ለሁሉም ተማሪዎች ምቹ አድርጎ ይለውጣል።',
        );
        trap = _tr(
          '⚠️ UNESCO Definition: Inclusion is a PROCESS of responding to diversity, not a static destination or physical placement!',
          '⚠️ Qabxii Qormaataa: UNESCO akka jedhutti: Hammattummaan ADEEMSA deebii kennuuti malee iddoo qofa miti!',
          '⚠️ የዩኔስኮ ትርጓሜ፡ አካታችነት ለብዝኃነት ምላሽ የመስጠት ሂደት (Process) እንጂ ቦታ ላይ ማስቀመጥ ብቻ አይደለም!',
        );
        break;
    }

    return _detailCard(title, focus, trap);
  }

  Widget _buildCh2FoundationDetail() {
    String title = '';
    String focus = '';
    String trap = '';

    switch (_ch2Foundation) {
      case 'FOUR_RATIONALES':
        title = 'The 4 Foundations / Rationales of Inclusion';
        focus = _tr(
          '• Educational: Improves teaching methods for all children by creating flexible, learner-centered pedagogy.\n• Social: Fosters peer empathy, tolerance, dismantles prejudice from early childhood, and builds unified communities.\n• Economic: Far less costly to establish inclusive schools than maintaining parallel segregated facilities; enhances long-term workforce productivity.\n• Human Rights: Full participation is a fundamental, inalienable human entitlement (UDHR, UNCRPD).',
          '• Barnootaa: Tooftaa baruu-barsiisuu hundaaf mijaawaa fi barataa giddu-galeessa godhata.\n• Hawaasummaa: Obbolummaa, wal-danda\'uu fi ilaalcha gaarii daa\'imman gidduutti uuma.\n• Diinagdee: Manneen barnootaa wal-dorgommii baasii guddaa qaban ijaaruu caalaa baasii xiqqaa fi oomishitummaa guddaa fida.\n• Mirga Namoomaa: Hammattummaan mirga bu\'uuraa namoomaati.',
          '• የትምህርት መሠረት፡ ተለዋዋጭና ተማሪ-ተኮር የማስተማር ዘዴን በመፍጠር የትምህርት ጥራትን ያሻሽላል።\n• የማኅበራዊ መሠረት፡ መተሳሰብንና መቻቻልን በማሳደግ የጥላቻና አድሏዊ አመለካከትን ከልጅነት ጀምሮ ይሰብራል።\n• የኢኮኖሚ መሠረት፡ የተናጠል ት/ቤቶችን ከመገንባት ያነሰ ወጪ የሚጠይቅና የሰው ኃይል ምርታማነትን የሚጨምር ነው።\n• የሰብዓዊ መብት መሠረት፡ በትምህርት መሳተፍ የማይገፈፍ ሰብዓዊ መብት ነው።',
        );
        trap = _tr(
          '⚠️ HULMS Midterm Question: The Economic rationale proves inclusion is cost-effective compared to separate dual school systems!',
          '⚠️ Qabxii Qormaataa: Ragaa Diinagdee: Hammattummaan manneen barnootaa lameen adda addaa caalaa baasii ni qusata!',
          '⚠️ የፈተና ጥያቄ፡ የኢኮኖሚ መሠረት አካታች ትምህርት ከተናጠል ት/ቤቶች ይልቅ ወጪ ቆጣቢ መሆኑን ያረጋግጣል!',
        );
        break;
      case 'BENEFITS':
        title = 'Benefits of Inclusion for SEN & Non-SEN Peers';
        focus = _tr(
          '• For SEN Students: Improved academic outcomes, enhanced social and communication skills, positive peer role modeling, higher post-school employment.\n• For Non-SEN Students: Increased empathy, appreciation of human diversity, reduced prejudice, superior cooperative learning skills.',
          '• Barattoota SEN: Qabxii barnootaa fooyyeeffachuu, qunnamtii hawaasummaa gabbifachuu, fi carraa hojii argachuu.\n• Barattoota Idilee: Garaagarummaa kabajuu, ilaalcha qajeelaa qabaachuu, fi walin hojjechuu barachuu.',
          '• ለልዩ ፍላጎት ተማሪዎች፡ የተሻለ የትምህርት ውጤት፣ የማኅበራዊ ግንኙነት ብቃትና የተሻለ የሥራ ዕድል ማግኘት።\n• ለመደበኛ ተማሪዎች፡ ሰብዓዊ ብዝኃነትን ማድነቅ፣ አድልዎና ጥላቻን ማስወገድ እና በትብብር የመሥራት ብቃትን ማሳደግ።',
        );
        trap = _tr(
          '⚠️ HULMS True/False: Inclusion benefits BOTH special needs students AND typically developing peers equally!',
          '⚠️ Qabxii Qormaataa: Hammattummaan barattoota fedhii addaa qabaniifis ta\'e barattoota kaaniif faayidaa qaba (Dhugaa)!',
          '⚠️ የፈተና ጥያቄ፡ አካታችነት ለልዩ ፍላጎት ተማሪዎችም ሆነ ለመደበኛ ተማሪዎች እኩል ጥቅም ይሰጣል (እውነት)!',
        );
        break;
      case 'BARRIERS':
      default:
        title = 'Major Barriers to Inclusion';
        focus = _tr(
          '• Attitudinal Barriers (The #1 Barrier): Prejudice, low expectations, stigma, fear, and pity from educators and communities.\n• Environmental / Physical Barriers: Inaccessible school buildings, stairs without ramps, lack of accessible restrooms.\n• Systemic / Curricular Barriers: Rigid exam systems, lack of assistive devices (Braille/audio), and untrained teachers.',
          '• Ilaalcha Badaa (Gufuu #1): Sodaa, tuffii, fi qophaa\'ummaa dhabuu barsiisotaa fi hawaasaa.\n• Gufuu Naannoo: Dhaabbileen gamoo hin mijoofne, riqicha (ramp) dhabuu, manneen fincaanii cufamuu.\n• Sirna Barnootaa: Qormaata cina-tokkee, meeshaalee gargaarsaa dhabuu, fi barsiisota leenjii hin qabne.',
          '• የአመለካከት እንቅፋት (#1 እንቅፋት)፡ የተዛባ አመለካከት፣ ዝቅተኛ ግምት መስጠት፣ ፍርሃትና የኀዘኔታ እይታ።\n• የአካባቢና ቁሳዊ እንቅፋት፡ ደረጃዎች ያለ ራምፕ መገንባት፣ ተደራሽ ያልሆኑ መማሪያ ክፍሎችና መጸዳጃ ቤቶች።\n• የተቋምና ሥርዓተ-ትምህርት እንቅፋት፡ ግትር የፈተና ሥርዓት፣ አጋዥ ቴክኖሎጂ አለመኖርና ያልሰለጠኑ መምህራን።',
        );
        trap = _tr(
          '⚠️ HU Exam Classic: Attitudinal barriers (negative beliefs, stereotypes, and pity) are the GREATEST barrier to inclusion!',
          '⚠️ Qabxii Qormaataa: Gufuun hammattummaa inni guddaan ilaalcha badaadha (Attitudinal Barrier)!',
          '⚠️ የፈተና ጥያቄ፡ የአካታችነት ትልቁ እንቅፋት የአመለካከት ችግር (Attitudinal barrier) ነው!',
        );
        break;
    }

    return _detailCard(title, focus, trap);
  }

  // ===========================================================================
  // CHAPTER 3: IDENTIFICATION, DIFFERENTIATED SERVICES, CBR & EMPLOYMENT
  // ===========================================================================
  Widget _buildCh3Card() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFA855F7), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.handshake_rounded, color: _c.accentPurple, size: 22),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _tr(
                    '🤝 SNIE 1012 Ch 3: Identification, CBR, Assistive Tech & Employment',
                    '🤝 SNIE 1012 Boq 3: Adda Baasuu, CBR, Teeknooloojii fi Hojii Uumuu',
                    '🤝 SNIE 1012 ምዕ 3፡ ለይቶ ማወቅ፣ CBR፣ አጋዥ ቴክኖሎጂ እና የሥራ ስምሪት',
                  ),
                  style: TextStyle(color: _c.textPrimary, fontWeight: FontWeight.bold, fontSize: 13),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _chip(
                  label: _tr('🌱 Person & Ecology', '🌱 Nama & Naannoo', '🌱 ግለሰብና ሥነ-ምህዳር'),
                  isSelected: _ch3Tab == 'PERSON_ECOLOGY',
                  onTap: () => setState(() => _ch3Tab = 'PERSON_ECOLOGY'),
                  activeColor: const Color(0xFFA855F7),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _chip(
                  label: _tr('💼 CBR & Employment', '💼 CBR & Qaxarrii', '💼 CBR እና የሥራ ስምሪት'),
                  isSelected: _ch3Tab == 'CBR_EMPLOYMENT',
                  onTap: () => setState(() => _ch3Tab = 'CBR_EMPLOYMENT'),
                  activeColor: const Color(0xFFC084FC),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (_ch3Tab == 'PERSON_ECOLOGY') ...[
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _chip(
                    label: '5 Person Factors & ADLs',
                    isSelected: _ch3Ecology == 'FACTORS_ADL',
                    onTap: () => setState(() => _ch3Ecology = 'FACTORS_ADL'),
                    activeColor: const Color(0xFFA855F7),
                  ),
                  const SizedBox(width: 6),
                  _chip(
                    label: 'Bronfenbrenner Ecology',
                    isSelected: _ch3Ecology == 'BRONFENBRENNER',
                    onTap: () => setState(() => _ch3Ecology = 'BRONFENBRENNER'),
                    activeColor: const Color(0xFFA855F7),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _buildCh3EcologyDetail(),
          ] else ...[
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _chip(
                    label: 'CBR Principles & Matrix',
                    isSelected: _ch3Cbr == 'CBR_PILLARS',
                    onTap: () => setState(() => _ch3Cbr = 'CBR_PILLARS'),
                    activeColor: const Color(0xFFC084FC),
                  ),
                  const SizedBox(width: 6),
                  _chip(
                    label: 'Quota System & Traps',
                    isSelected: _ch3Cbr == 'EMPLOYMENT_STRATEGIES',
                    onTap: () => setState(() => _ch3Cbr = 'EMPLOYMENT_STRATEGIES'),
                    activeColor: const Color(0xFFC084FC),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _buildCh3CbrDetail(),
          ],
        ],
      ),
    );
  }

  Widget _buildCh3EcologyDetail() {
    String title = '';
    String focus = '';
    String trap = '';

    switch (_ch3Ecology) {
      case 'FACTORS_ADL':
        title = '5 Person-Related Factors & Activities of Daily Living (ADLs)';
        focus = _tr(
          '• 5 Factors determining the subjective impact of disability:\n  1. Nature of disability (congenital vs. acquired)\n  2. Personality and coping style\n  3. Meaning attributed to disability\n  4. Current life circumstances (home support, economic status, education, friends)\n  5. Support system.\n• ADLs: Eating, dressing, hygiene, mobility — limited by restricted environments, NOT impairments!',
          '• Wantoota dhuunfaa 5n dhiibbaa miidhamaa murteessan: Amala miidhamaa, eenyummaa namaa, hiika miidhamichaaf kennamu, haala jireenya ammaa, fi sirna deeggarsaa.\n• ADLs: Dalagaalee guyyuu kan akka soorachuu, uffachuu, fi socho\'uu kan danqu naannoo cufamaadha.',
          '• የአካል ጉዳትን ተፅዕኖ የሚወስኑ 5ቱ ግለሰባዊ ምክንያቶች፡ የጉዳቱ ተፈጥሮ፣ የግለሰቡ ስብዕና፣ ለጉዳቱ የሚሰጠው ትርጉም፣ ወቅታዊ የሕይወት ሁኔታ እና የድጋፍ ሥርዓቱ ናቸው።\n• የዕለት ተዕለት ተግባራት (ADLs)፡ መመገብ፣ መልበስ፣ እንቅስቃሴ - የሚገደቡት በአካባቢው ተደራሽ አለመሆን እንጂ በጉዳቱ አይደለም!',
        );
        trap = _tr(
          '⚠️ HU Final 1 Q17: Current life circumstances (home support, economy, education, friends) is a core Person-Related Factor!',
          '⚠️ Qabxii Qormaataa: Haalli jireenya ammaa (gargaarsa manaa, diinagdee, barumsa) wantoota dhuunfaa murteessoo keessaa isa tokkodha!',
          '⚠️ የፈተና ጥያቄ፡ የግለሰቡ ወቅታዊ የሕይወት ሁኔታ (የቤት ድጋፍ፣ ኢኮኖሚ፣ ትምህርት) የአካል ጉዳትን ተፅዕኖ ከሚወስኑ 5ቱ ዋና ምክንያቶች አንዱ ነው!',
        );
        break;
      case 'BRONFENBRENNER':
      default:
        title = 'Bronfenbrenner\'s Socio-Ecological Systems Model';
        focus = _tr(
          '• Microsystem: Immediate direct settings (home, family, classroom, peers).\n• Mesosystem: Interrelations and interactions between microsystems (school-family partnerships).\n• Exosystem: Settings that indirectly affect the individual (parents\' workplace, community health services).\n• Macrosystem: Overarching cultural values, customs, and national legislation/policies (e.g. National Employment Policy).',
          '• Microsystem: Naannoo dhiyoo kallattiin nama tuqu (mana, daree, maatii).\n• Mesosystem: Walitti dhufeenya naannoolee dhiyoo (qunnamtii mana barumsaa fi maatii).\n• Exosystem: Naannoo al-kallattiin dhiibbaa qabu (bakka hojii maatii).\n• Macrosystem: Heera, seera, aadaa fi imaammata biyyaalessaa (fkn Imaammata Hojii Biyyaalessaa).',
          '• ማይክሮ ሲስተም፡ የግለሰቡ የቅርብ አካባቢ (ቤት፣ ክፍል፣ ቤተሰብ፣ ጓደኞች)።\n• ሜሶ ሲስተም፡ በቅርብ አካባቢዎች መካከል ያለ ግንኙነት (የት/ቤትና የወላጆች ትብብር)።\n• ኤክሶ ሲስተም፡ በተዘዋዋሪ ተፅዕኖ የሚያሳድሩ አካባቢዎች (የወላጆች የሥራ ቦታ)።\n• ማክሮ ሲስተም፡ አጠቃላይ የባህል እሴቶች እና እንደ "ሀገራዊ የሥራ ስምሪት ፖሊሲ" ያሉ ሀገራዊ ሕጎች።',
        );
        trap = _tr(
          '⚠️ HU Final 2 MCQ Q2: National employment policy and federal disability laws operate at the MACROSYSTEM level!',
          '⚠️ Qabxii Qormaataa: Imaammatni hojii biyyaalessaa fi seerotni heeraa sadarkaa MACROSYSTEM irratti argamu!',
          '⚠️ የፈተና ጥያቄ፡ ሀገራዊ የሥራ ስምሪት ፖሊሲና አጠቃላይ ሕጎች በማክሮ ሲስተም (Macrosystem) ደረጃ ላይ ይመደባሉ!',
        );
        break;
    }

    return _detailCard(title, focus, trap);
  }

  Widget _buildCh3CbrDetail() {
    String title = '';
    String focus = '';
    String trap = '';

    switch (_ch3Cbr) {
      case 'CBR_PILLARS':
        title = 'Community-Based Rehabilitation (CBR) Principles & Matrix';
        focus = _tr(
          '• Initiated for developing countries facing high disability prevalence and acute resource constraints.\n• Implemented IN, FOR, and BY the community through multi-sectoral collaboration.\n• 5 CBR Matrix Pillars: (1) Health, (2) Education, (3) Livelihood, (4) Social, (5) Empowerment.\n• Aims to maximize abilities and dismantle community barriers.',
          '• Biyyoota guddachaa jiran kanneen miidhama bal\'aa fi qabeenya xiqqaadhaaf eegalame.\n• Hawaasa keessatti, hawaasaan, fi hawaasaaf gaggeeffama.\n• Utubaalee Matrix 5n: Fayyaa, Barnoota, Jireenya (Livelihood), Hawaasummaa, fi Aangessuu (Empowerment).',
          '• በታዳጊ ሀገራት ያሉ በርካታ የአካል ጉዳተኞችን ፍላጎት በውስን ሀብት ለማሟላት የተጀመረ ነው።\n• በማኅበረሰቡ ውስጥ፣ ለማኅበረሰቡና በማኅበረሰቡ የሚተገበር ሁለገብ ስትራቴጂ ነው።\n• 5ቱ የCBR ማዕቀፍ ምሰሶዎች፡ ጤና፣ ትምህርት፣ ኑሮ (Livelihood)፣ ማኅበራዊ እና ማብቃት (Empowerment) ናቸው።',
        );
        trap = _tr(
          '⚠️ HU Final Exam Classic: CBR was designed for developing nations and operates IN, FOR, and BY the community (Final 2 T/F Q5 & Q12 = True)!',
          '⚠️ Qabxii Qormaataa: CBR\'n biyyoota guddachaa jiranii fi hawaasa keessatti, hawaasaan kan gaggeeffamudha!',
          '⚠️ የፈተና ጥያቄ፡ CBR ለታዳጊ ሀገራት የተነደፈ ሲሆን፤ በማኅበረሰቡ ውስጥ፣ በማኅበረሰቡና ለማኅበረሰቡ የሚተገበር ነው!',
        );
        break;
      case 'EMPLOYMENT_STRATEGIES':
      default:
        title = 'Employment Strategies: Quota Systems & Benefit Traps';
        focus = _tr(
          '• Legislative Quota System: Statutory mandate requiring employers to reserve a designated percentage (e.g. 2% to 5%) of jobs for qualified PWDs.\n• Benefit Trap: Flawed welfare programs where entering employment triggers immediate loss of essential health/disability stipends, discouraging work.\n• Double Discrimination: Women with disabilities experience compounded discrimination (gender + disability), giving them far fewer labor opportunities than men with disabilities.',
          '• Quota System: Seeraan qacartoonni %2-%5 hojjettoota isaanii namoota miidhama qaban akka taasisan dirqisiisuu.\n• Benefit Trap: Deeggarsa mootummaa dhabuu sodaachuun hojii dhiisuu.\n• Loogii Dachaa: Dubartoonni miidhama qaban saalaa fi miidhama qaamaatiin loogiin dachaa irra gaha.',
          '• የኮታ አሰራር (Quota System)፡ አሰሪዎች ከሠራተኞቻቸው ውስጥ የተወሰነውን መቶኛ (ለምሳሌ 2-5%) ለአካል ጉዳተኞች እንዲመድቡ በሕግ ማስገደድ።\n• የጥቅማጥቅም ወጥመድ (Benefit Trap)፡ ወደ ሥራ የገቡ ሰዎች ድጎማና ነፃ ሕክምና ስለሚያጡ በሥራ እንዳይሰማሩ የሚያግድ አሰራር።\n• ድርብ መድልዎ፡ ሴት አካል ጉዳተኞች በፆታቸውም በጉዳታቸውም ምክንያት ከወንድ አካል ጉዳተኞች ያነሰ የሥራ ዕድል ይገጥማቸዋል።',
        );
        trap = _tr(
          '⚠️ HU Final 1 Q31 & Final 2 T/F Q9: Quota system mandates 2-5% workforce allocation; Women with disabilities face DOUBLE discrimination!',
          '⚠️ Qabxii Qormaataa: Quota System qaxarrii %2-%5 dirqisiisa; Dubartoonni miidhama qaban loogii DACHAA qabu!',
          '⚠️ የፈተና ጥያቄ፡ የኮታ ሥርዓት 2-5% የሥራ ድርሻ ያስገድዳል፤ ሴት አካል ጉዳተኞች ደግሞ ድርብ መድልዎ ይደርስባቸዋል!',
        );
        break;
    }

    return _detailCard(title, focus, trap);
  }

  // ===========================================================================
  // CHAPTER 4: PROMOTING INCLUSIVE CULTURE & WORKPLACE
  // ===========================================================================
  Widget _buildCh4Card() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _c.adaptAccent(const Color(0xFF38BDF8)), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.diversity_1_rounded, color: Color(0xFF7DD3FC), size: 22),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _tr(
                    '🤝 SNIE 1012 Ch 4: Promoting Inclusive Culture & Workplace',
                    '🤝 SNIE 1012 Boq 4: Aadaa Hammataa fi Iddoo Hojii Jajjabeessuu',
                    '🤝 SNIE 1012 ምዕ 4፡ አካታች ባሕልንና የሥራ ቦታን ማሳደግ',
                  ),
                  style: TextStyle(color: _c.textPrimary, fontWeight: FontWeight.bold, fontSize: 13),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _chip(
                  label: _tr('🏛️ Values & UDL', '🏛️ Safartuu & UDL', '🏛️ እሴቶችና ሁለንተናዊ ንድፍ'),
                  isSelected: _ch4Tab == 'CULTURE_UDL',
                  onTap: () => setState(() => _ch4Tab = 'CULTURE_UDL'),
                  activeColor: _c.adaptAccent(const Color(0xFF38BDF8)),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _chip(
                  label: _tr('🏛️ 7 Pillars & Leaders', '🏛️ Utubaa 7n & Hoggansa', '🏛️ 7ቱ ምሰሶዎችና አመራር'),
                  isSelected: _ch4Tab == 'PILLARS_LEADERSHIP',
                  onTap: () => setState(() => _ch4Tab = 'PILLARS_LEADERSHIP'),
                  activeColor: const Color(0xFF0284C7),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (_ch4Tab == 'CULTURE_UDL') ...[
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _chip(
                    label: '3 Core Values & 3 Dimensions',
                    isSelected: _ch4Culture == 'CORE_VALUES',
                    onTap: () => setState(() => _ch4Culture = 'CORE_VALUES'),
                    activeColor: _c.adaptAccent(const Color(0xFF38BDF8)),
                  ),
                  const SizedBox(width: 6),
                  _chip(
                    label: 'Universal Design (UDL)',
                    isSelected: _ch4Culture == 'UNIVERSAL_DESIGN',
                    onTap: () => setState(() => _ch4Culture = 'UNIVERSAL_DESIGN'),
                    activeColor: _c.adaptAccent(const Color(0xFF38BDF8)),
                  ),
                  const SizedBox(width: 6),
                  _chip(
                    label: 'Accessible Recruitment',
                    isSelected: _ch4Culture == 'ACCESSIBLE_RECRUITMENT',
                    onTap: () => setState(() => _ch4Culture = 'ACCESSIBLE_RECRUITMENT'),
                    activeColor: _c.adaptAccent(const Color(0xFF38BDF8)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _buildCh4CultureDetail(),
          ] else ...[
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _chip(
                    label: 'The 7 Pillars of Inclusion',
                    isSelected: _ch4Pillars == 'SEVEN_PILLARS',
                    onTap: () => setState(() => _ch4Pillars = 'SEVEN_PILLARS'),
                    activeColor: const Color(0xFF0284C7),
                  ),
                  const SizedBox(width: 6),
                  _chip(
                    label: '4 Leadership Behaviors',
                    isSelected: _ch4Pillars == 'LEADERSHIP_4',
                    onTap: () => setState(() => _ch4Pillars = 'LEADERSHIP_4'),
                    activeColor: const Color(0xFF0284C7),
                  ),
                  const SizedBox(width: 6),
                  _chip(
                    label: 'Indigenous Inclusion',
                    isSelected: _ch4Pillars == 'COMMUNITY_INDIGENOUS',
                    onTap: () => setState(() => _ch4Pillars = 'COMMUNITY_INDIGENOUS'),
                    activeColor: const Color(0xFF0284C7),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _buildCh4PillarsDetail(),
          ],
        ],
      ),
    );
  }

  Widget _buildCh4CultureDetail() {
    String title = '';
    String focus = '';
    String trap = '';

    switch (_ch4Culture) {
      case 'CORE_VALUES':
        title = 'Core Definition, 3 Values & 3 Dimensions of Inclusive Culture';
        focus = _tr(
          '• Definition: Full and successful integration of diverse people into a culture of partnership.\n• 3 Core Values: (1) Representation (diverse people across all ranks), (2) Receptivity (openness to diverse perspectives), (3) Fairness (procedural & interactional equity).\n• 3 Dimensions: (1) Universal Design, (2) Recruitment, Training & Advancement, (3) Workplace Accommodations.',
          '• Hiika: Namoota garaa garaa guutummaatti fi milkaa\'inaan aadaa tumsaa keessatti walitti fiduu.\n• Safartuulee 3n: Bakka-bu\'iinsa (Representation), Fudhatamummaa (Receptivity), fi Wal-qixxummaa/Haqummaa (Fairness).\n• Kallattiiwwan 3n: Universal Design, Qaxarrii/Leenjii/Sadarkaa Guddisuu, fi Haala Hojii Mijeessuu.',
          '• ትርጉም፡ ልዩ ልዩ ሰዎችን በሙሉነትና በስኬታማነት የትብብር ባሕል ውስጥ ማቀናጀት።\n• 3ቱ መሠረታዊ እሴቶች፡ (1) ውክልና (Representation)፣ (2) ተቀባይነት (Receptivity)፣ እና (3) ፍትሐዊነት (Fairness)።\n• 3ቱ ገጽታዎች፡ ሁለንተናዊ ንድፍ፣ ቅጥር/ሥልጠና/ዕድገት እና የሥራ ቦታ ምቹ ሁኔታዎችን ማመቻቸት።',
        );
        trap = _tr(
          '⚠️ HU Final 1 T/F Q9 & MCQ Q35: Inclusive culture rests on Representation, Receptivity, and Fairness!',
          '⚠️ Qabxii Qormaataa: Aadaan hammataan Representation, Receptivity, fi Fairness irratti hundaa\'a!',
          '⚠️ የፈተና ጥያቄ፡ አካታች ባሕል በውክልና፣ በተቀባይነትና በፍትሐዊነት (Representation, Receptivity, Fairness) ላይ የተመሠረተ ነው!',
        );
        break;
      case 'UNIVERSAL_DESIGN':
        title = 'Universal Design for Learning (UDL)';
        focus = _tr(
          '• Designing products, environments, and curricula usable by all people from the outset without needing adaptation.\n• 3 Core UDL Principles:\n  1. Multiple means of Representation (how content is presented)\n  2. Multiple means of Action and Expression (how learners demonstrate knowledge)\n  3. Multiple means of Engagement (how learners are motivated and challenged).',
          '• Naannoo fi meeshaalee hundaaf akka mijatutti dursanii dizayinii gochuu.\n• Qajeeltoowwan UDL 3n: (1) Representation (bifoota garaa garaatiin dhiheessuu), (2) Action & Expression (haala barataan beekumsa isaa agarsiisu), fi (3) Engagement (barattoota kakaasuu).',
          '• ምርቶችን፣ አካባቢዎችንና ሥርዓተ-ትምህርትን መጀመሪያውኑ ለሁሉም በሚመች መልኩ ማዘጋጀት።\n• 3ቱ የUDL መርሆዎች፡ (1) ማቅረቢያ መንገዶች (Representation)፣ (2) የመግለጫና የተግባር መንገዶች (Action & Expression)፣ እና (3) የተነሳሽነት መንገዶች (Engagement)።',
        );
        trap = _tr(
          '⚠️ Exam Classic: Universal Design eliminates physical and instructional barriers BEFORE they exclude learners!',
          '⚠️ Qabxii Qormaataa: Universal Design osoo barattoonni hin qoodamin dura gufuuwwan balleessa!',
          '⚠️ የፈተና ጥያቄ፡ ሁለንተናዊ ንድፍ ተማሪዎች ሳይገለሉ በፊት አስቀድሞ እንቅፋቶችን ያስወግዳል!',
        );
        break;
      case 'ACCESSIBLE_RECRUITMENT':
      default:
        title = 'Accessible Workplace Recruitment Practices';
        focus = _tr(
          '• Multi-modal vacancy announcements: Accessible websites, screen-reader compatible documents, audio announcements, large print, and Braille.\n• Proactive partnerships with Disabled Persons Organizations (DPOs).\n• Accommodated interviews: Accessible physical venues, sign language interpreters, and flexible competency tests.',
          '• Beeksisa hojii karaa hedduun dhiheessuu: Weebsaayitii screen reader qabu, sagalee, qubee guddaa, fi Braille.\n• Dhaabbilee miidhamtootaa (DPOs) wajjin tumsaan hojjechuu.\n• Gaaffii qaxarrii mijeessuu: Bakka mijataa, afaan mallattoo, fi qormaata dandeettii madaqsuu.',
          '• የሥራ ክፍት ቦታዎችን በተደራሽ መንገዶች ማሳወቅ፡ ስክሪን ሪደር በሚያነባቸው ድረ-ገጾች፣ በድምፅ፣ በትልልቅ ፊደላትና በብሬል።\n• ከአካል ጉዳተኞች ማኅበራት (DPOs) ጋር በትብብር መሥራት።\n• ምቹ የቃለ-መጠይቅ ሁኔታ፡ ተደራሽ አዳራሽ፣ የምልክት ቋንቋ አስተርጓሚ እና ተለዋዋጭ የፈተና ዘዴ።',
        );
        trap = _tr(
          '⚠️ VERBATIM HU FINAL 1 Q36 & FINAL 2 Q19: Announcing vacancies ONLY in normal/standard font sizes FAILS to ensure inclusion of visually impaired persons!',
          '⚠️ KIYYOO FINAL HARAMAAYAA: Beeksisa hojii qubee idilee (normal font) qofaan baasuun namoota ijaan hin argine waan qooduuf hammattummaa hin eegu!',
          '⚠️ የሐረማያ ፈተና ጥያቄ፡ ማስታወቂያ በመደበኛ ፊደል (normal font) ብቻ ማውጣት ማየት የተሳናቸውን ስለሚያገል አካታች አይደለም!',
        );
        break;
    }

    return _detailCard(title, focus, trap);
  }

  Widget _buildCh4PillarsDetail() {
    String title = '';
    String focus = '';
    String trap = '';

    switch (_ch4Pillars) {
      case 'SEVEN_PILLARS':
        title = 'The Seven Pillars of Inclusion';
        focus = _tr(
          '• The 7 Pillars:\n  1. Access (physical, social, and economic reach)\n  2. Attitude (respectful and positive mindset)\n  3. Choice (self-determination and genuine options)\n  4. Partnership (collaborative shared power)\n  5. Communication (accessible multi-channel information)\n  6. Policy (formal institutional rules and protections)\n  7. Opportunity (equitable chances to participate and achieve).',
          '• Utubaalee Hammattummaa 7n:\n  1. Access (Dhaqqabamummaa)\n  2. Attitude (Ilaalcha Qajeelaa)\n  3. Choice (Filannoo)\n  4. Partnership (Michummaa/Tumsa)\n  5. Communication (Qunnamtii)\n  6. Policy (Imaammata)\n  7. Opportunity (Carraa).',
          '• 7ቱ የአካታችነት ምሰሶዎች፦\n  1. Access (ተደራሽነት)\n  2. Attitude (አመለካከት)\n  3. Choice (ምርጫ)\n  4. Partnership (አጋርነት)\n  5. Communication (መግባባት)\n  6. Policy (ፖሊሲ)\n  7. Opportunity (ዕድል) ናቸው።',
        );
        trap = _tr(
          '⚠️ HIGHEST FREQUENCY EXAM QUESTION (Final 1 Q34; Final 2 Q15): "EMPLOYMENT" is NOT one of the 7 Pillars of Inclusion! It is the trick distractor!',
          '⚠️ GAAFFII YEROO HUNDA DHUFU: "EMPLOYMENT" (Hojii) Utubaalee 7n keessatti hin lakkaa\'amu; kiyyoo qormaataati!',
          '⚠️ ሁሌም የሚጠየቅ የፈተና ጥያቄ፡ "EMPLOYMENT" (የሥራ ስምሪት) ከ7ቱ የአካታችነት ምሰሶዎች ውስጥ አይካተትም!',
        );
        break;
      case 'LEADERSHIP_4':
        title = '4 Key Inclusive Leadership Behaviors';
        focus = _tr(
          '• Empowerment: Enabling direct reports to grow, make autonomous decisions, and excel.\n• Accountability: Holding team members and self strictly responsible for ethical and equitable outcomes.\n• Courage: Taking personal and professional risks to challenge prejudice and defend equity.\n• Humility: Admitting personal mistakes, overcoming blind spots, and valuing diverse colleagues\' wisdom.',
          '• Aangessuu (Empowerment): Hojjettoonni akka guddatan fi ofiin murteessan dandeessisuu.\n• Itti-gaafatamummaa (Accountability): Bu\'aa hojii fi haqummaaf itti-gaafatamummaa fudhachuu.\n• Gootummaa (Courage): Loogii mormuuf balaa fudhachuu fi mirgaaf falmuu.\n• Gad-of-qabummaa (Humility): Dogoggora ofii amanuu fi warra kaan irraa barachuu.',
          '• ማብቃት (Empowerment)፡ ተከታዮች እንዲያድጉ፣ ራሳቸው እንዲወስኑና ብቁ እንዲሆኑ ማድረግ።\n• ተጠያቂነት (Accountability)፡ ለሥራ ውጤቶችና ለፍትሐዊነት ራስንም ሌሎችንም ተጠያቂ ማድረግ።\n• ድፍረት (Courage)፡ መድልዎ ለመጋፈጥና እኩልነትን ለመጠበቅ አደጋዎችን መጋፈጥ።\n• ትህትና (Humility)፡ ስህተትን አምኖ መቀበልና ከልዩ ልዩ የሥራ ባልደረቦች መማር።',
        );
        trap = _tr(
          '⚠️ MoSHE Chapter 4: Inclusive leaders exhibit Empowerment, Accountability, Courage, and Humility (EACH).',
          '⚠️ Qabxii Qormaataa: Hoggantoonni hammatoon amaloota 4n (Empowerment, Accountability, Courage, Humility) qabu.',
          '⚠️ የፈተና መመሪያ፡ አካታች መሪዎች በ4ቱ ባሕሪያት (ማብቃት፣ ተጠያቂነት፣ ድፍረትና ትህትና) ይገለጻሉ።',
        );
        break;
      case 'COMMUNITY_INDIGENOUS':
      default:
        title = 'Characteristics of Inclusive Community & Indigenous Inclusion';
        focus = _tr(
          '• Inclusive Community: Integrates all citizens in decision-making that affects their lives; celebrates diversity as a societal strength.\n• Non-Assimilation: An inclusive community NEVER demands that minorities melt or assimilate into the dominant culture!\n• Indigenous Inclusion: An organizational state embraced as a cultural norm with enterprise-wide strategies that invite full participation of indigenous people.',
          '• Hawaasa Hammataa: Lammiilee hunda murtee jireenya isaanii tuqu keessatti hirmaachisa; garaagarummaa ni kabaja.\n• Baquu Dhabuu: Hawaasni hammataan namoonni xiqqaan aadaa warra baay\'ee keessatti akka baqan hin dirqisiisu!\n• Indigenous Inclusion: Haala dhaabbanni aadaa isaatti madaqsee hirmaannaa uummata dhalattootaa mirkaneessuudha.',
          '• አካታች ማኅበረሰብ፡ ሁሉንም ዜጎች በሕይወታቸው ላይ ተፅዕኖ ባላቸው ውሳኔዎች ላይ ያሳተፋል፤ ብዝኃነትን ያከብራል።\n• አለመዋጥ፡ አካታች ማኅበረሰብ አናሳዎች በዋናው ባህል ውስጥ እንዲሟሙና እንዲጠፉ በጭራሽ አያስገድድም!\n• አገር በቀል አካታችነት፡ አንድ ድርጅት እንደ ባህል ተቀብሎ አገር በቀል ማኅበረሰቦችን ሙሉ በሙሉ የሚያሳትፍበት ቁመና ነው።',
        );
        trap = _tr(
          '⚠️ HU Final 1 Q32 & Final 2 Q14: Inclusive community does NOT force assimilation; Indigenous inclusion is an organizational state embraced as a cultural norm!',
          '⚠️ Qabxii Qormaataa: Hawaasni hammataan namoonni akka baqan hin dirqisiisu; Indigenous inclusion aadaa dhaabbatichaa ta\'a!',
          '⚠️ የፈተና ጥያቄ፡ አካታች ማኅበረሰብ አናሳዎች እንዲዋጡ አያደርግም፤ Indigenous inclusion ደግሞ በድርጅት ባህል ደረጃ የታቀፈ ነው!',
        );
        break;
    }

    return _detailCard(title, focus, trap);
  }

  // ===========================================================================
  // CHAPTER 5: INCLUSION FOR PEACE, DEMOCRACY AND DEVELOPMENT
  // ===========================================================================
  Widget _buildCh5Card() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFF59E0B), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.volunteer_activism_rounded, color: _c.accentGoldText, size: 22),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _tr(
                    '🤝 SNIE 1012 Ch 5: Inclusion for Peace, Democracy & Development',
                    '🤝 SNIE 1012 Boq 5: Hammattummaa Nagaa, Dimokraasii fi Misoomaaf',
                    '🤝 SNIE 1012 ምዕ 5፡ አካታችነት ለሰላም፣ ለዲሞክራሲ እና ለልማት',
                  ),
                  style: TextStyle(color: _c.textPrimary, fontWeight: FontWeight.bold, fontSize: 13),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _chip(
                  label: _tr('🕊️ Peace & Conflict', '🕊️ Nagaa & Walitti Bu\'iinsa', '🕊️ ሰላምና ግጭት'),
                  isSelected: _ch5Tab == 'PEACE_CONFLICT',
                  onTap: () => setState(() => _ch5Tab = 'PEACE_CONFLICT'),
                  activeColor: const Color(0xFFF59E0B),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _chip(
                  label: _tr('🗳️ Democracy & Diversity', '🗳️ Dimokraasii & Garaagarummaa', '🗳️ ዲሞክራሲና ብዝኃነት'),
                  isSelected: _ch5Tab == 'DEMOCRACY_DEV',
                  onTap: () => setState(() => _ch5Tab = 'DEMOCRACY_DEV'),
                  activeColor: const Color(0xFFD97706),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (_ch5Tab == 'PEACE_CONFLICT') ...[
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _chip(
                    label: 'Inclusion for Peace & Inequalities',
                    isSelected: _ch5Peace == 'INCLUSION_PEACE',
                    onTap: () => setState(() => _ch5Peace = 'INCLUSION_PEACE'),
                    activeColor: const Color(0xFFF59E0B),
                  ),
                  const SizedBox(width: 6),
                  _chip(
                    label: 'Sustaining Peace Framework',
                    isSelected: _ch5Peace == 'SUSTAINING_PEACE',
                    onTap: () => setState(() => _ch5Peace = 'SUSTAINING_PEACE'),
                    activeColor: const Color(0xFFF59E0B),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _buildCh5PeaceDetail(),
          ] else ...[
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _chip(
                    label: 'Democratic Schools',
                    isSelected: _ch5Democracy == 'DEMOCRATIC_SCHOOLS',
                    onTap: () => setState(() => _ch5Democracy = 'DEMOCRATIC_SCHOOLS'),
                    activeColor: const Color(0xFFD97706),
                  ),
                  const SizedBox(width: 6),
                  _chip(
                    label: 'Inclusion for Development',
                    isSelected: _ch5Democracy == 'DEVELOPMENT_SDGS',
                    onTap: () => setState(() => _ch5Democracy = 'DEVELOPMENT_SDGS'),
                    activeColor: const Color(0xFFD97706),
                  ),
                  const SizedBox(width: 6),
                  _chip(
                    label: 'Valuing Diversity',
                    isSelected: _ch5Democracy == 'VALUING_DIVERSITY',
                    onTap: () => setState(() => _ch5Democracy = 'VALUING_DIVERSITY'),
                    activeColor: const Color(0xFFD97706),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _buildCh5DemocracyDetail(),
          ],
        ],
      ),
    );
  }

  Widget _buildCh5PeaceDetail() {
    String title = '';
    String focus = '';
    String trap = '';

    switch (_ch5Peace) {
      case 'INCLUSION_PEACE':
        title = 'Inclusion for Peace & Horizontal Inequalities as Conflict Drivers';
        focus = _tr(
          '• Inclusion for Peace: Building mutual understanding, social harmony, and institutional trust among diverse communities.\n• Horizontal Inequalities: Severe disparities in access to education, economic assets, and political influence between cultural/ethnic groups.\n• When educational exclusion aligns with ethnic lines, grievances are easily mobilized into civil violence and state instability.',
          '• Hammattummaan Nagaaf: Hubannoo waloo fi waldanda\'uu uumuun nagaa waaraa ijaaruu.\n• Horizontal Inequalities: Wal-qixxummaan dhabamuun barnootaa fi diinagdee yeroo saba wajjin wal-qabatu, walitti bu\'iinsa fi jeequmsa fida.',
          '• አካታችነት ለሰላም፡ በተለያዩ ማኅበረሰቦች መካከል መከባበርን፣ መግባባትንና ዘላቂ ሰላምን መገንባት።\n• አግድም አለመመጣጠን (Horizontal Inequalities)፡ የትምህርትና የኢኮኖሚ ዕድል ክፍተቶች ከብሔርና ማንነት ጋር ሲያያዙ ማኅበራዊ ትስስርን ያፈርሳሉ፣ ለግጭትም ያነሳሳሉ።',
        );
        trap = _tr(
          '⚠️ MoSHE Exam Principle: Exclusion in education creates horizontal inequalities that undermine social cohesion and mobilize conflict!',
          '⚠️ Qabxii Qormaataa: Qoodamuu barnootaa wal-qixxummaa dhabuu uumuun walitti bu\'iinsa kakaasa!',
          '⚠️ የፈተና መርህ፡ በትምህርት ላይ የሚታይ መገለል አግድም አለመመጣጠንን በመፍጠር ለግጭትና አለመረጋጋት መነሻ ይሆናል!',
        );
        break;
      case 'SUSTAINING_PEACE':
      default:
        title = 'Sustaining Peace: Structural Pillars & Resilience';
        focus = _tr(
          '• Positive Peace vs. Negative Peace: Negative peace is merely the absence of violent conflict; Positive peace is building justice, human rights, and equitable institutions.\n• 3 Core Actions for Sustaining Peace:\n  1. Reaffirming human rights and equal citizenship\n  2. Fostering social resilience through inclusive public services\n  3. Protecting civil society organizations and community dialogue spaces.',
          '• Nagaa Dhugaa vs. Nagaa Qeenxee: Waraanni dhabamuun qofti nagaa hin ta\'u; haqummaa fi mirgi namoomaa jiraachuu qaba.\n• Tarkaanfilee Nagaa Eeguu 3n: (1) Mirga namoomaa kabajuu, (2) Dhaabbilee mootummaa haqa-qabeessa gochuu, fi (3) Hawaasa siivilii hirmaachisuu.',
          '• አወንታዊ ሰላም (Positive Peace)፡ ጦርነት አለመኖሩ ብቻ ሳይሆን ፍትሕ፣ ሰብዓዊ መብቶችና አካታች ተቋማት ሲኖሩ የሚረጋገጥ ሰላም ነው።\n• ዘላቂ ሰላም የሚገነባባቸው 3 መንገዶች፡ (1) ሰብዓዊ መብቶችን ማረጋገጥ፣ (2) ማኅበራዊ ተቋማትን ፍትሐዊ ማድረግ፣ እና (3) የሲቪል ማኅበራትን ማሳተፍ።',
        );
        trap = _tr(
          '⚠️ Exam Rule: Sustaining peace requires structural human rights protection and empowering civil society, not merely military suppression!',
          '⚠️ Qabxii Qormaataa: Nagaa waaraa ijaaruun mirga namoomaa kabajuu fi hawaasa hirmaachisuu gaafata!',
          '⚠️ የፈተና ጥያቄ፡ ዘላቂ ሰላም የሚረጋገጠው በወታደራዊ ኃይል ብቻ ሳይሆን ሰብዓዊ መብቶችን በማረጋገጥና የሲቪል ማኅበራትን በማብቃት ነው!',
        );
        break;
    }

    return _detailCard(title, focus, trap);
  }

  Widget _buildCh5DemocracyDetail() {
    String title = '';
    String focus = '';
    String trap = '';

    switch (_ch5Democracy) {
      case 'DEMOCRATIC_SCHOOLS':
        title = 'Inclusion for Democracy & Democratic Schools';
        focus = _tr(
          '• Democratic schools treat democracy as both an EDUCATIONAL GOAL and an ACTIVE METHOD of instruction.\n• Students are respected as active co-creators of learning rather than passive recipients of dogma.\n• Cultivates civic agency, collaborative problem-solving, critical inquiry, and classroom rights governance.',
          '• Manneen barnootaa dimokraatawaa dimokraasii akka galmaatti fi tooftaa baruu-barsiisuutti fayyadamu.\n• Barattoonni akka beekumsa uumaniitti (co-creators) ilaalamu malee kan dhagahan qofa miti.\n• Dandeettii yaada bilisaan ibsachuu fi murtee kennuu gabbisa.',
          '• ዲሞክራሲያዊ ት/ቤቶች ዲሞክራሲን እንደ ትምህርታዊ ግብም እንደ ማስተማሪያ ዘዴም (method of instruction) ይጠቀሙበታል።\n• ተማሪዎች የእውቀት ተገብሮ ተቀባዮች ሳይሆኑ እውቀትን አብረው የሚገነቡ (co-creators) አጋሮች ተደርገው ይወሰዳሉ።\n• የዜግነት ተሳትፎን፣ ሂሳዊ አስተሳሰብንና የጋራ ውሳኔ ሰጪነትን ያጎለብታል።',
        );
        trap = _tr(
          '⚠️ Exam Classic: Democratic schools view students as ACTIVE CO-CREATORS of learning and classroom governance!',
          '⚠️ Qabxii Qormaataa: Manneen barnootaa dimokraatawaan barattoota akka uumtoota beekumsaatti hirmaachisu!',
          '⚠️ የፈተና ጥያቄ፡ ዲሞክራሲያዊ ትምህርት ቤቶች ተማሪዎችን የእውቀትና የክፍል አስተዳደር ንቁ አጋሮች (co-creators) ያደርጓቸዋል!',
        );
        break;
      case 'DEVELOPMENT_SDGS':
        title = 'Inclusion for Development & Capabilities Expansion';
        focus = _tr(
          '• Multidimensional Development: Moving beyond raw GDP growth to ensure equitable distribution of social and material benefits.\n• Social inclusion expands human capabilities (Amartya Sen), reinforces solidarity, and mobilizes untapped potential of marginalized groups.\n• Direct alignment with Sustainable Development Goals (SDG 4: Quality Inclusive Education; SDG 10: Reduced Inequalities).',
          '• Misooma Bal\'aa: Guddina dinagdee qofa osoo hin taane qabeenya fi tajaajila wal-qixa qooduu.\n• Dandeettii namootaa gabbisuun bu\'aa guddina biyyaa keessatti akka qooda fudhatan taasisa.\n• SDG 4 (Barnoota Qulqullinaa Hundaaf) fi SDG 10 (Wal-qixxummaa Mirkaneessuu) wajjin deema.',
          '• ሁለገብ ልማት፡ ከጠቅላላ የኢኮኖሚ ዕድገት ባሻገር ማኅበራዊና ቁሳዊ ጥቅሞችን በፍትሐዊነት ማዳረስ።\n• ማኅበራዊ አካታችነት የሰዎችን አቅም (Capabilities) ያሰፋል፣ የተገለሉ ወገኖችም ለሀገር ዕድገት የበኩላቸውን እንዲያበረክቱ ያስችላል።\n• ከዘላቂ የልማት ግቦች (SDG 4፡ ጥራት ያለው አካታች ትምህርት፤ SDG 10፡ እኩልነትን ማረጋገጥ) ጋር በቀጥታ የተሳሰረ ነው።',
        );
        trap = _tr(
          '⚠️ Exam Rule: Development without inclusive distribution fuels resentment; genuine development expands human capabilities!',
          '⚠️ Qabxii Qormaataa: Misoomni hunda hin hammannne mufannaa fida; misoomni dhugaa dandeettii namaa gabbisa!',
          '⚠️ የፈተና መመሪያ፡ ፍትሐዊ ተጠቃሚነት የሌለው ልማት ለቅሬታ ይዳርጋል፤ እውነተኛ ልማት የሰው ልጅ አቅምን ያሳድጋል!',
        );
        break;
      case 'VALUING_DIVERSITY':
      default:
        title = 'Respecting and Valuing Ethnic, Religious & Gender Diversity';
        focus = _tr(
          '• Diversity (Ethnic, Religious, Gender) does NOT cause conflict. Conflict is caused by disrespect, prejudice, discrimination, and poor communication!\n• Pluralism as Asset: Diverse perspectives drive institutional innovation, creative problem solving, and social solidarity.\n• Gender Inclusion: Eliminating structural patriarchal bias, ending gender-based violence, and addressing intersectionality (disability + gender disadvantage).',
          '• Garaagarummaan (Saba, Amantii, Saala) mataan isaa sababa walitti bu\'iinsaa miti; walitti bu\'iinsi kan dhufu tuffii fi loogii irraayi!\n• Garaagarummaan qabeenya: Yaada garaa garaa qabaachuun kalaqa fi guddina fida.\n• Hammattummaa Saalaa: Dhiibbaa saalaa balleessuu fi miidhaa dubartoota miidhama qaban irra gahu furuu.',
          '• ብዝኃነት (ብሔር፣ ሃይማኖት፣ ጾታ) በራሱ የግጭት መንስኤ አይደለም፤ ግጭት የሚመጣው ከአለመከባበር፣ ከተቋማዊ መድልዎና ከመግባባት እጦት ነው!\n• ብዝኃነት እንደ ሀብት፡ የተለያዩ አመለካከቶች ለፈጠራና ለጋራ ዕድገት መሠረት ይሆናሉ።\n• የሥርዓተ-ጾታ አካታችነት፡ ፆታዊ ጥቃቶችን ማስወገድ እና አካል ጉዳተኛ ሴቶች የሚደርስባቸውን ድርብ ጫና መፍታት።',
        );
        trap = _tr(
          '⚠️ MoSHE Exam Classic: Disrespect, stereotyping, and exclusion cause conflict — NOT diversity itself!',
          '⚠️ Qabxii Qormaataa: Tuffii fi loogiitu walitti bu\'iinsa fida malee garaagarummaan mataan isaa miti!',
          '⚠️ የፈተና ጥያቄ፡ የግጭት መንስኤው አለመከባበር፣ ጥላቻና መገለል እንጂ ብዝኃነት በራሱ አይደለም!',
        );
        break;
    }

    return _detailCard(title, focus, trap);
  }

  // ===========================================================================
  // CHAPTER 6: LEGAL FRAMEWORKS, RESOURCES & PARTNERSHIPS
  // ===========================================================================
  Widget _buildCh6Card() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFEC4899), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.gavel_rounded, color: Color(0xFFF472B6), size: 22),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _tr(
                    '🤝 SNIE 1012 Ch 6: International & National Legal Frameworks',
                    '🤝 SNIE 1012 Boq 6: Seerota Idil-Addunyaa fi Biyyaalessaa',
                    '🤝 SNIE 1012 ምዕ 6፡ ዓለም አቀፍና ሀገራዊ የሕግ ማዕቀፎች',
                  ),
                  style: TextStyle(color: _c.textPrimary, fontWeight: FontWeight.bold, fontSize: 13),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _chip(
                  label: _tr('🌐 International Treaties', '🌐 Seerota Idil-Addunyaa', '🌐 ዓለም አቀፍ ስምምነቶች'),
                  isSelected: _ch6Tab == 'INTERNATIONAL',
                  onTap: () => setState(() => _ch6Tab = 'INTERNATIONAL'),
                  activeColor: const Color(0xFFEC4899),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _chip(
                  label: _tr('🇪🇹 Ethiopian Frameworks', '🇪🇹 Seerota Itoophiyaa', '🇪🇹 የኢትዮጵያ ሕጎች'),
                  isSelected: _ch6Tab == 'ETHIOPIAN_POLICY',
                  onTap: () => setState(() => _ch6Tab = 'ETHIOPIAN_POLICY'),
                  activeColor: const Color(0xFFDB2777),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (_ch6Tab == 'INTERNATIONAL') ...[
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _chip(
                    label: 'UDHR 1948 / CRC 1989 / Jomtien',
                    isSelected: _ch6Intl == 'UDHR_CRC_JOMTIEN',
                    onTap: () => setState(() => _ch6Intl = 'UDHR_CRC_JOMTIEN'),
                    activeColor: const Color(0xFFEC4899),
                  ),
                  const SizedBox(width: 6),
                  _chip(
                    label: 'Rules 1993 / Salamanca / Dakar',
                    isSelected: _ch6Intl == 'RULES_SALAMANCA_DAKAR',
                    onTap: () => setState(() => _ch6Intl = 'RULES_SALAMANCA_DAKAR'),
                    activeColor: const Color(0xFFEC4899),
                  ),
                  const SizedBox(width: 6),
                  _chip(
                    label: 'UN CRPD 2006 (Art. 28)',
                    isSelected: _ch6Intl == 'UN_CRPD_2006',
                    onTap: () => setState(() => _ch6Intl = 'UN_CRPD_2006'),
                    activeColor: const Color(0xFFEC4899),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _buildCh6IntlDetail(),
          ] else ...[
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _chip(
                    label: '1995 Constitution (Art. 41)',
                    isSelected: _ch6Eth == 'ETHIOPIAN_LAWS',
                    onTap: () => setState(() => _ch6Eth = 'ETHIOPIAN_LAWS'),
                    activeColor: const Color(0xFFDB2777),
                  ),
                  const SizedBox(width: 6),
                  _chip(
                    label: 'Missing National Policy Trap',
                    isSelected: _ch6Eth == 'MISSING_POLICY_TRAP',
                    onTap: () => setState(() => _ch6Eth = 'MISSING_POLICY_TRAP'),
                    activeColor: const Color(0xFFDB2777),
                  ),
                  const SizedBox(width: 6),
                  _chip(
                    label: 'Partnerships & Resources',
                    isSelected: _ch6Eth == 'PARTNERSHIPS',
                    onTap: () => setState(() => _ch6Eth = 'PARTNERSHIPS'),
                    activeColor: const Color(0xFFDB2777),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _buildCh6EthDetail(),
          ],
        ],
      ),
    );
  }

  Widget _buildCh6IntlDetail() {
    String title = '';
    String focus = '';
    String trap = '';

    switch (_ch6Intl) {
      case 'UDHR_CRC_JOMTIEN':
        title = 'UDHR 1948, CRC 1989 & Jomtien World Declaration 1990';
        focus = _tr(
          '• UDHR 1948 (Art. 26): Right to free, compulsory basic education directed to the full development of human personality.\n• UN CRC 1989 (Art. 23): Children with disabilities have the right to special care, dignity, and active social participation; Arts. 28 & 29 mandate holistic development of the child.\n• Jomtien 1990 (Art. 3.5): The learning needs of disabled persons demand special attention as an integral part of the general education system.',
          '• UDHR 1948 (Kew. 26): Mirga barnoota bu\'uuraa bilisaa fi bilchina guutuu namoomaa mirkaneessuu.\n• UN CRC 1989 (Kew. 23): Daa\'imman miidhama qaban jireenya kabaja qabu akka jiraatan; Kew. 28 & 29 guddina sammuu fi qaamaa mirkaneessu.\n• Jomtien 1990 (Kew. 3): Fedhiin barumsaa namoota miidhama qabanii xiyyeeffannoo addaa akka argatu murteesse.',
          '• UDHR 1948 (አንቀጽ 26)፡ መሠረታዊ ትምህርት ነፃና ግዴታ መሆን እንዳለበትና የሰውን ሁለንተናዊ ስብዕና ለማጎልበት መዋል እንዳለበት ደነገገ።\n• UN CRC 1989 (አንቀጽ 23)፡ አካል ጉዳተኛ ሕፃናት ክብራቸው ተጠብቆ ሙሉ ሕይወት እንዲመሩ፤ አንቀጽ 28 እና 29 ሁለንተናዊ ስብዕናቸውን የሚያጎለብት ትምህርት እንዲያገኙ አረጋገጠ።\n• Jomtien 1990 (አንቀጽ 3)፡ የአካል ጉዳተኞች የትምህርት ፍላጎት ልዩ ትኩረት ተሰጥቶት የጠቅላላው የትምህርት ሥርዓት አካል እንዲሆን ወሰነ።',
        );
        trap = _tr(
          '⚠️ VERBATIM HU FINAL MATCHING: UDHR 1948 = Born free and equal / Art. 26; UN CRC 1989 = Arts. 28 & 29 holistic child development; Jomtien 1990 = Learning needs demand special attention!',
          '⚠️ QORMAATA FINAL HARAMAAYAA: UDHR 1948 (Kew. 26); UN CRC 1989 (Kew. 28 & 29); Jomtien 1990 (Fedhii barumsaa xiyyeeffannoo addaa)!',
          '⚠️ የሐረማያ ፈተና ማዛመጃ ጥያቄ፡ UDHR 1948 = አንቀጽ 26 ነፃ ትምህርት፤ UN CRC 1989 = አንቀጽ 28 እና 29 የሕፃኑ ሁለንተናዊ ስብዕና፤ Jomtien 1990 = የትምህርት ፍላጎት ልዩ ትኩረት የሚሻ!',
        );
        break;
      case 'RULES_SALAMANCA_DAKAR':
        title = 'Standard Rules 1993, Salamanca 1994 & Dakar EFA 2000';
        focus = _tr(
          '• The Standard Rules 1993 (Rule 6): 22 rules governing all rights of PWDs; Rule 6 affirms the State\'s responsibility for the education of PWDs in integrated general schools.\n• Salamanca Statement 1994: The landmark international inclusive education charter: Proclaims that regular schools with an inclusive orientation are the most effective means to combat discrimination and achieve EFA.\n• Dakar Framework 2000: 164 nations\' renewed collective commitment to achieve Education for All (EFA) goals.',
          '• Standard Rules 1993 (Qajeelfama 6): Seerota 22 keessaa Qajeelfamni 6ffaan mootummaan manneen barnootaa idilee keessatti barumsa PWDs akka mirkaneessu dirqisiisa.\n• Labsii Saalamaankaa (1994): Sanada bu\'uuraa barnoota hunda-hammataa: Manneen barnootaa idilee kan ilaalcha hammataa qaban loogii balleessuuf filannoo isa duraati.\n• Dakar 2000: Waadaa barnoota hundaaf (EFA) haareffachuu.',
          '• ስታንዳርድ ሩልስ (1993) ሕግ 6፡ 22 ሕጎች ሲሆኑ፤ ሕግ 6 መንግሥታት አካል ጉዳተኞችን በመደበኛ ት/ቤቶች ውስጥ የማስተማር ኃላፊነት እንዳለባቸው ይደነግጋል።\n• የሳላማንካ ድንጋጌ (1994)፡ ለአካታች ትምህርት ታላቁ ታሪካዊ ሰነድ፦ አካታች አመለካከት ያላቸው መደበኛ ትምህርት ቤቶች አድልዎን ለመዋጋትና ትምህርትን ለሁሉም ለማዳረስ ከሁሉ የተሻሉ መሆናቸውን አወጀ።\n• የዳካር ፎረም (2000)፡ የትምህርት ለሁሉም (EFA) ግቦችን ለማሳካት ቃል የተገባበት ጉባኤ።',
        );
        trap = _tr(
          '⚠️ VERBATIM HU FINAL MATCHING (100% Guaranteed 5 Points): Dakar 2000 = Renewed commitment to EFA (D); Standard Rules 1993 = Rules governing rights of PWDs (E); Salamanca 1994 = Key document on inclusive education (B/C)!',
          '⚠️ QABXII 5 FINAL HARAMAAYAA: Dakar 2000 (Waadaa EFA haareffachuu); Standard Rules 1993 (Seerota mirga PWDs); Salamanca 1994 (Sanada bu\'uuraa barnoota hammataa)!',
          '⚠️ የሐረማያ ፈተና ባለ 5 ነጥብ ማዛመጃ፡ Dakar 2000 = የEFA ቃል ኪዳን ማደስ፤ Standard Rules 1993 = የአካል ጉዳተኞች መብት ሕጎች፤ Salamanca 1994 = የአካታች ትምህርት መሠረታዊ ሰነድ!',
        );
        break;
      case 'UN_CRPD_2006':
      default:
        title = 'UN Convention on the Rights of Persons with Disabilities (CRPD 2006)';
        focus = _tr(
          '• The 21st century\'s landmark, legally binding international human rights treaty for PWDs.\n• Article 24: Inclusive education system at all levels without discrimination.\n• Article 27: Equal right to work and freely chosen employment in open workplaces.\n• Article 28: Right to adequate standard of living (food, clean water, housing) and continuous social protection.',
          '• Sanada seera dirqisiisaa idil-addunyaa jaarraa 21ffaa kan mirga namoota miidhama qabanii.\n• Kewwata 24: Barnoota hammataa sadarkaa hundaatti mirkaneessuu.\n• Kewwata 27: Mirga hojii fi qaxarrii wal-qixa argachuu.\n• Kewwata 28: Sadarkaa jireenyaa madaalawaa (nyaata, bishaan, mana) fi eegumsa hawaasummaa argachuu.',
          '• የ21ኛው ክፍለ-ዘመን አስገዳጅ ዓለም አቀፍ የአካል ጉዳተኞች የሰብዓዊ መብት ስምምነት።\n• አንቀጽ 24፡ በሁሉም ደረጃዎች ያለ መድልዎ አካታች ትምህርት ማረጋገጥ።\n• አንቀጽ 27፡ እኩል የሥራና የቅጥር መብት።\n• አንቀጽ 28፡ በቂ የኑሮ ደረጃ (ምግብ፣ ንፁህ ውኃ፣ መጠለያ) እና ቀጣይነት ያለው ማኅበራዊ ጥበቃ የማግኘት መብት።',
        );
        trap = _tr(
          '⚠️ MoSHE Exam Rule: CRPD Article 24 = Inclusive Education; Article 27 = Employment; Article 28 = Adequate Standard of Living & Social Protection!',
          '⚠️ Qabxii Qormaataa: CRPD Kewwata 24 = Barnoota; Kewwata 27 = Hojii; Kewwata 28 = Sadarkaa Jireenyaa fi Eegumsa Hawaasummaa!',
          '⚠️ የፈተና ጥያቄ፡ CRPD አንቀጽ 24 = አካታች ትምህርት፤ አንቀጽ 27 = የሥራ ስምሪት፤ አንቀጽ 28 = በቂ የኑሮ ደረጃና ማኅበራዊ ጥበቃ!',
        );
        break;
    }

    return _detailCard(title, focus, trap);
  }

  Widget _buildCh6EthDetail() {
    String title = '';
    String focus = '';
    String trap = '';

    switch (_ch6Eth) {
      case 'ETHIOPIAN_LAWS':
        title = 'Ethiopian Legal Frameworks: 1995 Constitution & Higher Education Proclamation';
        focus = _tr(
          '• Historical Context: Ethiopia possessed disability-related legislation well before 1971 (rehabilitation mandates and pension provisions).\n• 1995 FDRE Constitution Article 41(5): Mandates that the State shall allocate resources for the rehabilitation and assistance of the physically and mentally disabled.\n• Article 9(4): All international agreements ratified by Ethiopia are an integral part of the law of the land.\n• Higher Education Proclamation No. 1152/2019: Obligates universities to provide accessible facilities and academic accommodations.',
          '• Seenaa: Itoophiyaan bara 1971 dura seerota miidhama qaamaa qabdi ture.\n• Heera FDRE 1995 Kewwata 41(5): Mootummaan deebisanii dhaabuu fi deeggarsa namoota miidhama qabaniif baajata akka ramadu ajaja.\n• Kewwata 9(4): Waliigalteewwan idil-addunyaa Itoophiyaan mallatteessite qaama seera biyyattiiti.\n• Labsii Barnoota Olaanoo: Dhaabbileen barnootaa tajaajila mijataa fi deeggarsa akka kennan dirqisiisa.',
          '• ታሪካዊ ዳራ፡ ኢትዮጵያ ከ1971 በፊትም ከአካል ጉዳት ጋር የተያያዙ ሕጎች ነበሯት።\n• የ1995 የኢፌዲሪ ሕገ-መንግሥት አንቀጽ 41(5)፡ መንግሥት ለአካል ጉዳተኞች መልሶ ማቋቋሚያና ድጋፍ ሀብት እንዲመድብ ያስገድዳል።\n• አንቀጽ 9(4)፡ ኢትዮጵያ ያፀደቀቻቸው ዓለም አቀፍ ስምምነቶች የሀገሪቱ ሕግ አካል ናቸው።\n• የከፍተኛ ትምህርት አዋጅ ቁጥር 1152/2019፡ ዩኒቨርሲቲዎች ተደራሽ አገልግሎትና የትምህርት ምቹ ሁኔታዎችን እንዲያሟሉ ያስገድዳል።',
        );
        trap = _tr(
          '⚠️ HU Final 2 T/F Q18: Claiming Ethiopia had no disability legal instruments before 1971 is FALSE! Ethiopia had laws before 1971.',
          '⚠️ Qabxii Qormaataa: "Itoophiyaan bara 1971 dura seera miidhamaa hin qabdu ture" jechuun SOBAA dha (Final 2 T/F Q18)!',
          '⚠️ የፈተና ጥያቄ፡ "ኢትዮጵያ ከ1971 በፊት ከአካል ጉዳት ጋር የተያያዘ ሕግ አልነበራትም" የሚለው የተሳሳተ ነው (ሐሰት)!',
        );
        break;
      case 'MISSING_POLICY_TRAP':
        title = 'The Missing National Disability Policy: Number One Exam Trap!';
        focus = _tr(
          '• Critical Exam Fact: Ethiopia has ratified UN CRPD, enacted constitutional clauses (Art. 41), and drafted building accessibility directives.\n• HOWEVER, Ethiopia HAS NOT YET formulated or implemented a single standalone "National Disability Policy"!\n• In both Haramaya Final Exam papers (Final 1 Q33 = C; Final 2 T/F Q11 = False), questions test whether students know that a standalone National Disability Policy is still missing!',
          '• Qabxii Qormaataa Murteessaa: Itoophiyaan CRPD mallatteessitee, heera keessattis keesseerti.\n• HAA TA\'U MALEE: Itoophiyaan imaammata qeenxee miidhama qaamaa qofa irratti xiyyeeffate (**National Disability Policy**) amma dura hin baafne!\n• Qormaata Final Haramaayaa lamaan irrattuu (Final 1 Q33 fi Final 2 T/F Q11) kiyyoon kun irra deddeebi\'ee gaafatama!',
          '• ወሳኝ የፈተና እውነታ፡ ኢትዮጵያ CRPDን አፅድቃለች፣ በሕገ-መንግሥቱም አንቀጽ 41 ላይ አካታለች።\n• ነገር ግን፡ ኢትዮጵያ ራሱን የቻለ ብሔራዊ የአካል ጉዳተኞች ፖሊሲ (**National Disability Policy**) እስካሁን አላወጣችም!\n• በሁለቱም የሐረማያ ፋይናል ፈተናዎች ላይ (Final 1 Q33 እና Final 2 T/F Q11) ይህ ያልወጣ ፖሊሲ ዋነኛ የፈተና ጥያቄ ሆኖ ቀርቧል!',
        );
        trap = _tr(
          '⚠️ HIGHEST WEIGHT TRAP: Question: "Does Ethiopia have a standalone National Disability Policy?" Answer: NO / FALSE! (Final 1 Q33 = C; Final 2 T/F Q11 = False)!',
          '⚠️ KIYYOO ISA GUDDAA: "Itoophiyaan National Disability Policy of danda\'e qabdii?" Deebii: LAKKI / SOBAA (Final 1 Q33 = C; Final 2 T/F Q11 = Sobaa)!',
          '⚠️ ትልቁ የፈተና ወጥመድ፡ ጥያቄ፦ "ኢትዮጵያ ራሱን የቻለ ብሔራዊ የአካል ጉዳተኞች ፖሊሲ አላት?" መልስ፦ የላትም / ሐሰት! (Final 1 Q33 = C; Final 2 T/F Q11 = False)!',
        );
        break;
      case 'PARTNERSHIPS':
      default:
        title = 'Collaborative Partnerships, Inter-Agency Networks & Resources';
        focus = _tr(
          '• Twin-Track Strategy: (1) Mainstreaming disability across all ministerial budgets and services, while (2) Providing targeted disability-specific assistive tools and supports.\n• Multi-Agency Collaboration: Ministry of Education, Health, Labor and Social Affairs, DPOs, and local community elders.\n• Community-level Resource Mobilization: Pooling family support, local NGO funding, and assistive device recycling centers.',
          '• Twin-Track Strategy: (1) Miidhama qaamaa baajata mootummaa hunda keessatti dabalachuu, fi (2) Deeggarsa addaa meeshaalee teeknooloojii kennuu.\n• Tumsan Hojjechuu: Ministeera Barnootaa, Fayyaa, Hojii fi Hawaasummaa, DPOs, fi maanguddoota hawaasaa walitti fiduu.\n• Qabeenya Hawaasaa Qindeessuu: Maatii, NGO, fi meeshaalee gargaarsaa deebisanii fayyadamuu.',
          '• ባለ ሁለት አቅጣጫ ስትራቴጂ (Twin-Track)፡ (1) የአካል ጉዳትን በሁሉም የመንግሥት በጀቶችና አገልግሎቶች ውስጥ ማካተት፣ እና (2) ልዩ አጋዥ ቴክኖሎጂዎችንና ድጋፎችን ማቅረብ።\n• የባለድርሻ አካላት ትብብር፡ የትምህርት ሚኒስቴር፣ ጤና፣ የሥራና ማኅበራዊ ጉዳይ፣ DPOs እና የአገር ሽማግሌዎች።\n• የማኅበረሰብ ሀብት ማሰባሰብ፡ የቤተሰብ ድጋፍ፣ የሀገር ውስጥ ድርጅቶችና የአጋዥ መሣሪያዎች አቅርቦት።',
        );
        trap = _tr(
          '⚠️ Exam Rule: Inclusion succeeds only when institutional mainstreaming is paired with targeted assistive supports (Twin-Track approach)!',
          '⚠️ Qabxii Qormaataa: Hammattummaan kan milkaa\'u tarsiimoo dachaa (Twin-Track Strategy) yoo hordofeedha!',
          '⚠️ የፈተና መመሪያ፡ አካታችነት የሚሳካው አጠቃላይ አካታችነትን ከልዩ አጋዥ ድጋፎች ጋር ሲጣመር (Twin-Track Strategy) ብቻ ነው!',
        );
        break;
    }

    return _detailCard(title, focus, trap);
  }

  // ===========================================================================
  // REUSABLE HELPER WIDGETS
  // ===========================================================================
  Widget _detailCard(String title, String focus, String trap) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1B4B).withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF818CF8).withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Color(0xFFA5B4FC),
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            focus,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFF7C2D12).withValues(alpha: 0.25),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFF97316).withValues(alpha: 0.6)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.warning_amber_rounded, color: Color(0xFFF97316), size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    trap,
                    style: const TextStyle(
                      color: Color(0xFFFED7AA),
                      fontSize: 11,
                      height: 1.35,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _chip({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
    Color activeColor = const Color(0xFF6366F1),
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? activeColor.withValues(alpha: 0.22) : Colors.white10,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? activeColor : Colors.white24,
            width: isSelected ? 1.5 : 1.0,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.white70,
            fontSize: 11,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}





