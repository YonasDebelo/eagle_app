import 'dart:async';
import 'package:flutter/material.dart';
import '../main.dart' show EagleLang;

class LogicCramAndMockScreen extends StatefulWidget {
  final EagleLang lang;
  final ValueChanged<int> onEarnEis;
  final int initialTab; // 0 = Cram Sheet, 1 = Timed Mock Exam

  const LogicCramAndMockScreen({
    super.key,
    required this.lang,
    required this.onEarnEis,
    this.initialTab = 0,
  });

  @override
  State<LogicCramAndMockScreen> createState() => _LogicCramAndMockScreenState();
}

class _LogicCramAndMockScreenState extends State<LogicCramAndMockScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // 'MID' = Ch 1-3 Only | 'FINAL' = Ch 4-6 Only | 'COC' = Ch 1-6 Full Course
  String _selectedTrack = 'MID';

  bool _examStarted = false;
  bool _examSubmitted = false;
  int _remainingSeconds = 900; // 15 minutes
  Timer? _timer;
  final Map<int, int> _userAnswers = {};

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 2,
      vsync: this,
      initialIndex: widget.initialTab,
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _tabController.dispose();
    super.dispose();
  }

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

  void _switchTrack(String track) {
    _timer?.cancel();
    setState(() {
      _selectedTrack = track;
      _examStarted = false;
      _examSubmitted = false;
      _userAnswers.clear();
    });
  }

  void _startTimedExam() {
    _timer?.cancel();
    setState(() {
      _examStarted = true;
      _examSubmitted = false;
      _userAnswers.clear();
      _remainingSeconds = 900; // 15 mins
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds <= 1) {
        timer.cancel();
        _submitExam();
      } else {
        setState(() => _remainingSeconds--);
      }
    });
  }

  void _submitExam() {
    _timer?.cancel();
    final questions = _getTrackQuestions();
    int correct = 0;
    for (int i = 0; i < questions.length; i++) {
      if (_userAnswers[i] == questions[i]['ans']) {
        correct++;
      }
    }
    if (!_examSubmitted && correct > 0) {
      widget.onEarnEis(correct * 15);
    }
    setState(() => _examSubmitted = true);
  }

  String _formatTime(int totalSeconds) {
    final mins = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final secs = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  List<Map<String, dynamic>> _getTrackCramCards() {
    final all = _allCramCards();
    if (_selectedTrack == 'MID') {
      return all.where((c) => c['track'] == 'MID').toList();
    } else if (_selectedTrack == 'FINAL') {
      return all.where((c) => c['track'] == 'FINAL').toList();
    }
    return all; // COC shows all 6 chapters
  }

  List<Map<String, dynamic>> _getTrackQuestions() {
    if (_selectedTrack == 'MID') {
      return _midtermQuestionsCh1To3;
    } else if (_selectedTrack == 'FINAL') {
      return _finalQuestionsCh4To6;
    }
    return _cocQuestionsCh1To6;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF080B1A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F172A),
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text(
          _tr(
            '🔥 HU Exam Cram & Timed Simulator',
            '🔥 Cuunfaa Qormaataa fi Shaakala Sa\'aatii',
            '🔥 የፈተና ማጠቃለያ እና ሰዓት ያለው ፈተና',
          ),
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
        ),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: const Color(0xFF00F0FF),
          labelColor: const Color(0xFF00F0FF),
          unselectedLabelColor: Colors.white60,
          tabs: [
            Tab(
              text: _tr(
                '🔥 Short Cram Notes',
                '🔥 Cuunfaa Gabaabaa',
                '🔥 አጭር ማስታወሻ (Cram)',
              ),
            ),
            Tab(
              text: _tr(
                '⏱️ Timed Mock Exam',
                '⏱️ Qormaata Shaakalaa',
                '⏱️ የሙከራ ፈተና (Mock)',
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          // 3-Track Selector Banner (Midterm Ch 1-3 | Final Ch 4-6 | COC Ch 1-6)
          Container(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
            decoration: BoxDecoration(
              color: const Color(0xFF0F172A),
              border: Border(
                bottom: BorderSide(
                  color: const Color(0xFF00F0FF).withValues(alpha: 0.25),
                ),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _tr(
                    '🎯 SELECT YOUR TARGET HARAMAYA EXAM TRACK:',
                    '🎯 GOSA QORMAATA QO\'ACHAA JIRTUU FILADHU:',
                    '🎯 የሚዘጋጁበትን የፈተና ዓይነት ይምረጡ፦',
                  ),
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _trackButton(
                      'MID',
                      _tr('🏛️ Mid (Ch 1–3)', '🏛️ Mid (Boq 1–3)', '🏛️ ሚድ (ምዕ 1–3)'),
                      const Color(0xFF00F0FF),
                    ),
                    const SizedBox(width: 8),
                    _trackButton(
                      'FINAL',
                      _tr('🎓 Final (Ch 4–6)', '🎓 Final (Boq 4–6)', '🎓 ፋይናል (ምዕ 4–6)'),
                      const Color(0xFF4ADE80),
                    ),
                    const SizedBox(width: 8),
                    _trackButton(
                      'COC',
                      _tr('🎯 COC (Ch 1–6)', '🎯 COC (Boq 1–6)', '🎯 COC (ምዕ 1–6)'),
                      const Color(0xFFA855F7),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Active Tab Content
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildCramSheetTab(),
                _buildMockSimulatorTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _trackButton(String key, String label, Color activeColor) {
    final isSelected = _selectedTrack == key;
    return Expanded(
      child: InkWell(
        onTap: () => _switchTrack(key),
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            color: isSelected ? activeColor : const Color(0xFF1E293B),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isSelected ? activeColor : Colors.white24,
              width: 1.5,
            ),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: isSelected ? Colors.black : Colors.white,
              fontSize: 11.5,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ),
    );
  }

  // ===========================================================================
  // TAB 1: CRAM SHEET (STRICTLY FILTERED BY MID Ch 1-3, FINAL Ch 4-6, OR COC)
  // ===========================================================================
  Widget _buildCramSheetTab() {
    final cards = _getTrackCramCards();
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: cards.length,
      itemBuilder: (context, index) {
        final card = cards[index];
        final Color color = card['color'] as Color;
        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF151B4A),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: color.withValues(alpha: 0.55), width: 1.4),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: color),
                ),
                child: Text(
                  card['badge'] as String,
                  style: TextStyle(
                    color: color,
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                card['title'] as String,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                card['body'] as String,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  height: 1.5,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ===========================================================================
  // TAB 2: TIMED MOCK EXAM SIMULATOR (MID Ch 1-3, FINAL Ch 4-6, OR COC Ch 1-6)
  // ===========================================================================
  Widget _buildMockSimulatorTab() {
    final questions = _getTrackQuestions();
    final trackTitle = _selectedTrack == 'MID'
        ? _tr(
            '🏛️ HU Midterm Mock Exam (Chapters 1–3 Only)',
            '🏛️ Qormaata Shaakalaa Mid HU (Boqonnaa 1–3 Qofa)',
            '🏛️ የሐረማያ ሚድ የሙከራ ፈተና (ምዕራፍ 1–3 ብቻ)',
          )
        : (_selectedTrack == 'FINAL'
            ? _tr(
                '🎓 HU Final Mock Exam (Chapters 4–6 Only)',
                '🎓 Qormaata Shaakalaa Final HU (Boqonnaa 4–6 Qofa)',
                '🎓 የሐረማያ ፋይናል የሙከራ ፈተና (ምዕራፍ 4–6 ብቻ)',
              )
            : _tr(
                '🎯 HU COC / Department Placement Exam (Chapters 1–6)',
                '🎯 Qormaata COC / Ramaddii Muummee HU (Boqonnaa 1–6)',
                '🎯 የሐረማያ COC / የዲፓርትመንት መግቢያ ፈተና (ምዕራፍ 1–6)',
              ));

    if (!_examStarted) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: const Color(0xFF151B4A),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFF00F0FF).withValues(alpha: 0.5)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.timer_outlined, color: Color(0xFF00F0FF), size: 52),
                const SizedBox(height: 14),
                Text(
                  trackTitle,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  _selectedTrack == 'MID'
                      ? _tr(
                          '• Strictly Chapters 1, 2 & 3 (Zero Final Exam clutter!).\n• ${questions.length} High-Yield Verified HU Midterm Questions.\n• 15:00 Countdown Timer + Instant Grading.',
                          '• Boqonnaa 1, 2 fi 3 QOFA of keessaa qaba!\n• Gaaffilee Qormaata Mid HU ${questions.length}.\n• Sa\'aatii Daqiiqaa 15:00.',
                          '• ከምዕራፍ 1፣ 2 እና 3 ብቻ የተውጣጡ ${questions.length} ጥያቄዎች!\n• የ15 ደቂቃ ሰዓት መቁጠሪያ።',
                        )
                      : (_selectedTrack == 'FINAL'
                          ? _tr(
                              '• Strictly Chapters 4, 5 & 6 (Critical Thinking, Fallacies & Categorical Logic).\n• ${questions.length} High-Yield HU Final Exam Questions.\n• 15:00 Countdown Timer + Instant Grading.',
                              '• Boqonnaa 4, 5 fi 6 QOFA irratti xiyyeeffata!\n• Gaaffilee Final Exam ${questions.length}.\n• Sa\'aatii Daqiiqaa 15:00.',
                              '• ከምዕራፍ 4፣ 5 እና 6 ብቻ የተውጣጡ ${questions.length} የፋይናል ጥያቄዎች!\n• የ15 ደቂቃ ሰዓት መቁጠሪያ።',
                            )
                          : _tr(
                              '• Full Course Chapters 1–6 for HU 30% Entrance / Exit COC.\n• ${questions.length} Official Past COC & Model Questions.\n• 15:00 Countdown Timer + Instant Grading.',
                              '• Guutummaa Boqonnaa 1–6 قormaata COC fi Seensa Muummeetiif.\n• Gaaffilee ${questions.length} + Sa\'aatii 15:00.',
                              '• ለCOC እና ለዲፓርትመንት መግቢያ ከምዕራፍ 1–6 የተውጣጡ ${questions.length} ጥያቄዎች።',
                            )),
                  style: const TextStyle(color: Colors.white70, fontSize: 13, height: 1.5),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _startTimedExam,
                    icon: const Icon(Icons.play_arrow_rounded, color: Colors.black),
                    label: Text(
                      _tr('START TIMED EXAM NOW', 'QORMAATA JALQABI', 'ፈተናውን አሁን ጀምር'),
                      style: const TextStyle(color: Colors.black, fontWeight: FontWeight.w900),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF00F0FF),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    int score = 0;
    for (int i = 0; i < questions.length; i++) {
      if (_userAnswers[i] == questions[i]['ans']) score++;
    }

    return Column(
      children: [
        // Sticky Timer & Submit Bar
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          color: const Color(0xFF1E293B),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.timer_rounded,
                    color: _remainingSeconds < 120 ? const Color(0xFFF87171) : const Color(0xFF00F0FF),
                    size: 20,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    _examSubmitted
                        ? _tr('🏆 Score: $score / ${questions.length}', '🏆 Qabxii: $score / ${questions.length}', '🏆 ውጤት፦ $score / ${questions.length}')
                        : '⏱️ ${_formatTime(_remainingSeconds)}',
                    style: TextStyle(
                      color: _examSubmitted ? const Color(0xFF4ADE80) : Colors.white,
                      fontWeight: FontWeight.w900,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
              ElevatedButton(
                onPressed: _examSubmitted ? _startTimedExam : _submitExam,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _examSubmitted ? const Color(0xFF38BDF8) : const Color(0xFF4ADE80),
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                ),
                child: Text(
                  _examSubmitted
                      ? _tr('🔄 Retake', '🔄 Irra Deebi\'i', '🔄 እንደገና ሞክር')
                      : _tr('✅ Submit Exam', '✅ Xumuri', '✅ ፈተናውን አስረክብ'),
                  style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 12),
                ),
              ),
            ],
          ),
        ),

        // Questions List
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: questions.length,
            itemBuilder: (context, qIdx) {
              final q = questions[qIdx];
              final opts = q['options'] as List<String>;
              final correctIdx = q['ans'] as int;
              final userPick = _userAnswers[qIdx];

              return Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF151B4A),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: _examSubmitted
                        ? (userPick == correctIdx ? const Color(0xFF4ADE80) : const Color(0xFFF87171))
                        : Colors.white24,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Q${qIdx + 1} • ${q['tag']}',
                      style: const TextStyle(color: Color(0xFF00F0FF), fontSize: 11, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      q['q'] as String,
                      style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 10),
                    ...List.generate(opts.length, (optIdx) {
                      final isSelected = userPick == optIdx;
                      final isCorrect = optIdx == correctIdx;
                      Color bg = const Color(0xFF0F172A);
                      Color border = Colors.white24;

                      if (_examSubmitted) {
                        if (isCorrect) {
                          bg = const Color(0xFF4ADE80).withValues(alpha: 0.2);
                          border = const Color(0xFF4ADE80);
                        } else if (isSelected) {
                          bg = const Color(0xFFF87171).withValues(alpha: 0.2);
                          border = const Color(0xFFF87171);
                        }
                      } else if (isSelected) {
                        bg = const Color(0xFF00F0FF).withValues(alpha: 0.18);
                        border = const Color(0xFF00F0FF);
                      }

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 7),
                        child: InkWell(
                          onTap: _examSubmitted
                              ? null
                              : () => setState(() => _userAnswers[qIdx] = optIdx),
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                            decoration: BoxDecoration(
                              color: bg,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: border),
                            ),
                            child: Text(
                              opts[optIdx],
                              style: const TextStyle(color: Colors.white, fontSize: 13),
                            ),
                          ),
                        ),
                      );
                    }),
                    if (_examSubmitted) ...[
                      const SizedBox(height: 6),
                      Text(
                        q['exp'] as String,
                        style: const TextStyle(color: Color(0xFFFBBF24), fontSize: 12, height: 1.4),
                      ),
                    ],
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  // ===========================================================================
  // CRAM CARDS DATA (3 MIDTERM CARDS Ch 1-3 + 3 FINAL EXAM CARDS Ch 4-6)
  // ===========================================================================
  List<Map<String, dynamic>> _allCramCards() {
    return [
      {
        'track': 'MID',
        'color': const Color(0xFF38BDF8),
        'badge': '🏛️ MIDTERM • CHAPTER 1 (10% OF HU MID)',
        'title': _tr(
          'Ch. 1: 4 Core Branches & 5 Sources of Knowledge',
          'Boq. 1: Dameewwan Falaasamaa 4n fi Maddoota Beekumsaa 5n',
          'ምዕራፍ 1፦ 4ቱ የፍልስፍና ዘርፎች እና 5ቱ የዕውቀት ምንጮች',
        ),
        'body': _tr(
          '• Metaphysics (Reality): Cosmological (universe), Theological (God), Anthropological (human mind/free will), Ontological (existence).\n'
          '• Epistemology (Knowledge): Skepticism = doubts reliable knowledge (2022 COC Q26). 5 Sources: Empiricism (Senses), Rationalism (Reason), Intuition (Flash of insight), Revelation (God/Supernatural — 2016 Mid Q24), Authority (Experts).\n'
          '• Axiology (Value): Ethics (Normative = rules; Meta-ethics = foundation/meaning of morality [2016 Mid Q5]; Applied = specific cases), Aesthetics (Beauty), Social/Political.\n'
          '• 2014 Mid Q5 Trap: Studying the specific physical/empirical world belongs to Natural Sciences, NOT Philosophy!',
          '• Metaphysics: Cosmological, Theological, Anthropological, Ontological.\n'
          '• Epistemology: Skepticism = beekumsa shakkisiisuu (2022 COC Q26). Maddoota 5n: Empiricism (miira), Rationalism (sababa), Intuition, Revelation (mul\'ata Waaqaa — 2016 Q24), Authority.\n'
          '• Axiology: Ethics (Normative = seera; Meta-ethics = bu\'uura naamusaa [2016 Q5]; Applied), Aesthetics, Social/Political.\n'
          '• Kiyyoo 2014 Q5: Addunyaa fiizikaalaa qorachuun hojii Saayinsii Uumamaati!',
          '• Metaphysics፦ Cosmological, Theological, Anthropological, Ontological.\n'
          '• Epistemology፦ Skepticism (2022 COC Q26)። 5 ምንጮች፦ Empiricism፣ Rationalism፣ Intuition፣ Revelation (2016 Q24)፣ Authority።\n'
          '• Axiology፦ Ethics (Normative, Meta-ethics [2016 Q5], Applied)፣ Aesthetics፣ Social/Political።',
        ),
      },
      {
        'track': 'MID',
        'color': const Color(0xFF00F0FF),
        'badge': '🏛️ MIDTERM • CHAPTER 2 (40% OF HU MID)',
        'title': _tr(
          'Ch. 2: Indicators, Non-Arguments, M-D-C-H-D vs. P-A-G-A-S-C & Evaluation',
          'Boq. 2: Agarsiistota, Non-Arguments, M-D-C-H-D vs. P-A-G-A-S-C fi Madaallii',
          'ምዕራፍ 2፦ ጠቋሚ ቃላት፣ ሙግት ያልሆኑ ምንባቦች እና ምዘና',
        ),
        'body': _tr(
          '• Indicator Traps: "Implies that" & "For this reason" = CONCLUSION indicators! "Seeing that", "Owing to", "Inasmuch as" = PREMISE indicators (2014 Mid Q26)!\n'
          '• Non-Arguments: Explanation (Explanandum = accepted fact [dinosaurs extinct 2016 Q17]; Explanans = cause), Illustration (whole numbers as fractions 2016 Q16; prime numbers 2014 Q6), Expository (2021 COC Q12), Report (2014 Q20), Conditional ("If A then B" -> A is Sufficient for B; B is Necessary for A).\n'
          '• 5 Deductive Forms (M-D-C-H-D): Math, Definition ("honest/truthful" 2016 Q6; "omniscient" 2014 Q11), Categorical, Hypothetical, Disjunctive ("Either Lake Haramaya or Lake Tana" 2016 Q11).\n'
          '• 6 Inductive Forms (P-A-G-A-S-C): Prediction ("next lemon" 2016 Q14), Analogy ("china plate" 2014 Q17), Generalization ("all birds fly" 2014 Q19 & 2022 COC Q27), Authority ("Flew\'s Dictionary" 2016 Q15), Signs, Causal.\n'
          '• Evaluation: Sound = Valid + True Premises | Cogent = Strong + True Premises (2016 Mid Q4).',
          '• Kiyyoo Indicator: "Implies that" fi "For this reason" = Conclusion indicators! (2014 Q26).\n'
          '• Non-Arguments: Explanation (داይኖሰር 2016 Q17), Illustration (2016 Q16, 2014 Q6), Report (2014 Q20).\n'
          '• 5 Deductive (M-D-C-H-D) vs. 6 Inductive (P-A-G-A-S-C).\n'
          '• Foormulaa: Sound = Valid + Ragaa Dhugaa | Cogent = Strong + Ragaa Dhugaa (2016 Q4).',
          '• ጠቋሚ ቃላት፦ "Implies that" እና "For this reason" = የመደምደሚያ ጠቋሚዎች! (2014 Q26)።\n'
          '• 5 Deductive (M-D-C-H-D) እና 6 Inductive (P-A-G-A-S-C)።\n'
          '• ቀመር፦ Sound = Valid + እውነተኛ መነሻ | Cogent = Strong + እውነተኛ መነሻ (2016 Q4)።',
        ),
      },
      {
        'track': 'MID',
        'color': const Color(0xFFA855F7),
        'badge': '🏛️ MIDTERM • CHAPTER 3 (50% OF HU MID!)',
        'title': _tr(
          'Ch. 3: Ambiguity, Intension/Extension & 5 Types / 7 Techniques of Definition',
          'Boq. 3: Ambiguity, Intension/Extension fi Gosoota 5 / Maloota Hiikaa 7n',
          'ምዕራፍ 3፦ ብዥታ፣ ድርብ ትርጉም፣ ኢንቴንሽን/ኤክስቴንሽን እና ትርጉሞች',
        ),
        'body': _tr(
          '• Cognitive vs. Emotive: Cognitive conveys info ("humans" 2014 Q10); Emotive evokes feeling ("horror, cruelty").\n'
          '• Vague vs. Ambiguous: Vague = blurry borderline cases ("elderly, poor" -> fixed by Précising). Ambiguous = 2 distinct meanings ("pride" 2016 Q2, "picture taking" 2016 Q3, "crazy" 2014 Q4 -> fixed by Lexical).\n'
          '• Intension vs. Extension: Intension (attributes) determines Extension (members) (2014 Q27). Inverse relation (2016 Q25)! Increasing Intension = Decreasing Extension ("African -> Sub-Saharan -> Ethiopian -> Haramaya students" 2016 Q22). Empty extension = Unicorn, Dodo (NOT Red Fox 2016 Q21!).\n'
          '• 5 Types (2016 Matching Q26–30): Stipulative ("grellow"), Lexical ("immanent"), Précising ("velocity", "elderly >92"), Theoretical ("gravity"), Persuasive ("liberal").\n'
          '• 3 Extensional Techniques: Demonstrative (pointing), Enumerative (INDIVIDUALS: "Planet = Mercury, Venus, Earth" 2016 Q12; "Regional state = Afar, Oromia" 2014 Q24), Subclass (GROUPS: "Professional = engineers, doctors" 2016 Q8; "Feline = tigers, lions" 2014 Q1 & 2016 Q20).\n'
          '• 4 Intensional Techniques: Synonymous ("demolish = destroy" 2014 Q21), Etymological ("angel < angelos" 2014 Q25; "tale < talu" 2021 COC Q13), Operational ("if and only if... translucent" 2014 Q23), Genus & Difference ("Puppy = young + dog" 2016 Q19).',
          '• Vague (daangaa hin qabne) vs. Ambiguous (hiika 2: "pride" 2016 Q2, "picture taking" 2016 Q3, "crazy" 2014 Q4).\n'
          '• Intension\'tu Extension murteessa (2014 Q27). "African -> Ethiopian -> Haramaya students" = Decreasing Extension / Increasing Intension (2016 Q22).\n'
          '• Gosoota 5n (2016 Q26–30): Stipulative ("grellow"), Lexical ("immanent"), Précising ("velocity", "elderly >92"), Theoretical ("gravity"), Persuasive ("liberal").\n'
          '• Enumerative (maqaa dhuunfaa: Mercury, Venus; Oromia, Afar) vs. Subclass (garee: engineers, doctors; tigers, lions).',
          '• Vague (ብዥታ) እና Ambiguous (ድርብ ትርጉም፦ "pride" 2016 Q2, "picture taking" 2016 Q3, "crazy" 2014 Q4)።\n'
          '• Intension የExtensionን ምንነት ይወስናል (2014 Q27)።\n'
          '• 5ቱ የትርጉም ዓይነቶች (2016 Q26–30) እና Enumerative (የግል ስም) vs. Subclass (የቡድን ስም)።',
        ),
      },
      {
        'track': 'FINAL',
        'color': const Color(0xFF4ADE80),
        'badge': '🎓 FINAL EXAM • CHAPTER 4 (CRITICAL THINKING)',
        'title': _tr(
          'Ch. 4: 5 Philosophers, 8 Standards, Conduct Principles & 5 Barriers',
          'Boq. 4: Hayyoota 5n, Ulaagaalee 8n, Qajeelfamootaa fi Gufuuwwan 5n',
          'ምዕራፍ 4፦ 5ቱ ፈላስፎች፣ 8ቱ መስፈርቶች እና 5ቱ እንቅፋቶች',
        ),
        'body': _tr(
          '• 5 Philosophers: Dewey (ACTIVE process, grounds & conclusions — 2021 COC Q14), Glaser (attitude + knowledge + skill), Ennis (DECIDING what to believe or do), Paul (meta-cognition / thinking about thinking), Scriven (interpretation & evaluation).\n'
          '• 8 Standards: Clarity (Gateway standard!), Precision, Accuracy, Relevance, Consistency (Logical = contradictory beliefs vs. Practical = words conflict with deeds), Logical Correctness, Completeness, Fairness.\n'
          '• 5 Good Argument Principles: Structural, Relevance, Acceptability, Sufficiency, Rebuttal.\n'
          '• 7 CT Principles: Fallibility, Truth Seeking, Clarity, Burden of Proof (shifting it = arguing from ignorance), Charity (strongest version of opponent\'s view), Suspension of Judgment, Resolution.\n'
          '• 5 Major Barriers:\n'
          '  1. Egocentrism = Self-Interested Thinking + Superiority Bias.\n'
          '  2. Sociocentrism = Group Bias + CONFORMISM (2022 COC Q29!).\n'
          '  3. Unwarranted Assumptions & Stereotypes (via Hasty Generalization).\n'
          '  4. Relativistic Thinking (Subjectivism vs. Cultural/Moral Relativism).\n'
          '  5. Wishful Thinking.',
          '• Hayyoota 5n: Dewey (Active — 2021 COC Q14), Glaser (attitude+knowledge+skill), Ennis (deciding what to believe/do), Paul (meta-cognition), Scriven (interpretation & evaluation).\n'
          '• Consistency: Logical (yaada wal-faalleessu) vs. Practical (jechaa fi gochi wal-dhabuu).\n'
          '• Gufuuwwan 5n: Egocentrism (Self-interested + Superiority bias), Sociocentrism (Group bias + CONFORMISM [2022 COC Q29!]), Stereotypes, Relativism, Wishful Thinking.',
          '• 5ቱ ፈላስፎች፦ Dewey (Active — 2021 COC Q14)፣ Glaser፣ Ennis (Deciding)፣ Paul (Meta-cognition)፣ Scriven።\n'
          '• 5ቱ እንቅፋቶች፦ Egocentrism (Self-interested + Superiority bias)፣ Sociocentrism (Group bias + CONFORMISM [2022 COC Q29!])፣ Stereotypes፣ Relativism፣ Wishful Thinking።',
        ),
      },
      {
        'track': 'FINAL',
        'color': const Color(0xFFFBBF24),
        'badge': '🎓 FINAL EXAM • CHAPTER 5 (50% OF HU FINAL!)',
        'title': _tr(
          'Ch. 5: All 22 Informal Fallacies Rapid Identification Key',
          'Boq. 5: Furtuu Informal Fallacies 22n Adda Baasuu',
          'ምዕራፍ 5፦ 22ቱን ኢንፎርማል ፋላሲዎች በፍጥነት መለያ ቁልፍ',
        ),
        'body': _tr(
          '• Formal (Deductive structure only) vs. Informal (Content/context).\n'
          '• 1. Relevance (8): Force (Ad Baculum), Pity (Ad Misericordiam), People (Ad Populum: Direct Mob vs. Indirect Bandwagon [2021 COC Q15], Vanity, Snobbery), Ad Hominem (Abusive, Circumstantial, Tu Quoque), Accident (General rule -> Atypical case), Straw Man (Distorts opponent\'s view — 2022 COC Q30!), Missing the Point (Good premises -> Wrong conclusion), Red Herring (Changes topic).\n'
          '• 2. Weak Induction (6): Unqualified Authority, Appeal to Ignorance (Exceptions: Courtroom & Qualified Science), Hasty Generalization (Converse Accident: Tiny sample -> Whole group), False Cause (Post hoc, Non causa, Oversimplified), Slippery Slope, Weak Analogy.\n'
          '• 3. Presumption (4): Begging the Question (Circular), Complex Question ("Have you stopped cheating?"), False Dichotomy ("Either-Or"), Suppressed Evidence.\n'
          '• 4. Ambiguity (2): Equivocation (1 word shifts meaning), Amphiboly (bad grammar).\n'
          '• 5. Grammatical Analogy (2): Composition (Parts -> Whole) vs. Division (Whole -> Parts).',
          '• 1. Relevance (8): Force, Pity, People (Bandwagon — 2021 COC Q15), Ad Hominem (Abusive, Circumstantial, Tu Quoque), Accident, Straw Man (2022 COC Q30), Missing the Point, Red Herring.\n'
          '• 2. Weak Induction (6): Authority, Ignorance, Hasty Generalization (Converse Accident), False Cause, Slippery Slope, Weak Analogy.\n'
          '• 3. Presumption (4): Begging Question, Complex Question, False Dichotomy, Suppressed Evidence.\n'
          '• 4. Ambiguity (Equivocation vs. Amphiboly) & 5. Grammar (Composition [Parts->Whole] vs. Division [Whole->Parts]).',
          '• 1. Relevance (8)፦ Force, Pity, People (2021 COC Q15), Ad Hominem, Accident, Straw Man (2022 COC Q30), Missing the Point, Red Herring.\n'
          '• 2. Weak Induction (6)፦ Authority, Ignorance, Hasty Gen., False Cause, Slippery Slope, Weak Analogy.\n'
          '• 3. Presumption (4)፣ 4. Ambiguity (Equivocation/Amphiboly) እና 5. Grammar (Composition/Division)።',
        ),
      },
      {
        'track': 'FINAL',
        'color': const Color(0xFFF87171),
        'badge': '🎓 FINAL EXAM • CHAPTER 6 (CATEGORICAL LOGIC)',
        'title': _tr(
          'Ch. 6: A-E-I-O Distribution (S-B-N-P), Squares & 3 Operations',
          'Boq. 6: A-E-I-O Distribution (S-B-N-P), Square fi Hojiiwwan 3n',
          'ምዕራፍ 6፦ A-E-I-O ዲስትሪবিውሽን (S-B-N-P)፣ Square እና 3ቱ ስሌቶች',
        ),
        'body': _tr(
          '• Distribution Code (S-B-N-P):\n'
          '  - A ("All S are P"): Universal Affirmative -> Distributes SUBJECT (S) only.\n'
          '  - E ("No S are P"): Universal Negative -> Distributes BOTH (S & P).\n'
          '  - I ("Some S are P"): Particular Affirmative -> Distributes NEITHER.\n'
          '  - O ("Some S are not P"): Particular Negative -> Distributes PREDICATE (P) only.\n'
          '• Modern (Boolean) Square: Universal (A, E) has NO existential import! Only diagonal Contradictories (A↔O, E↔I) hold. Inferring I from A or O from E commits the EXISTENTIAL FALLACY!\n'
          '• Traditional (Aristotelian) Square: Contraries (A-E: cannot both be True), Subcontraries (I-O: cannot both be False), Subalternation (Truth flows DOWN A->I, E->O; Falsity flows UP).\n'
          '• 3 Logical Operations:\n'
          '  1. Conversion (Switch S & P): Valid ONLY for E and I!\n'
          '  2. Obversion (Flip quality + non-P): Valid for ALL FOUR (A, E, I, O)!\n'
          '  3. Contraposition (Switch & negate both: non-P, non-S): Valid ONLY for A and O!',
          '• Distribution (S-B-N-P): A = Subject (S), E = Lamaanuu (Both), I = Homaa (Neither), O = Predicate (P).\n'
          '• Modern Square: Contradictories (A↔O, E↔I) qofatu hojjeta; A->I ykn E->O = Existential Fallacy!\n'
          '• Traditional Square: Contraries (A-E altokkotti True hin ta\'an), Subcontraries (I-O altokkotti False hin ta\'an), Subalternation (Dhugaan gadi bu\'a, Sobni ol ba\'a).\n'
          '• Hojiiwwan 3n: Conversion (E & I qofa), Obversion (A, E, I, O hunda!), Contraposition (A & O qofa).',
          '• Distribution (S-B-N-P)፦ A = Subject (S)፣ E = ሁለቱም (Both)፣ I = ምንም (Neither)፣ O = Predicate (P)።\n'
          '• Modern Square፦ Contradictories ብቻ ይሠራሉ፤ ከA->I ወይም E->O መሄድ Existential Fallacy ነው!\n'
          '• 3ቱ ስሌቶች፦ Conversion (ለE እና I ብቻ)፣ Obversion (ለአራቱም A, E, I, O!)፣ Contraposition (ለA እና O ብቻ)።',
        ),
      },
    ];
  }

  // ===========================================================================
  // TRACK 1: MIDTERM MOCK QUESTIONS (STRICTLY CHAPTERS 1, 2 & 3 ONLY!)
  // ===========================================================================
  static final List<Map<String, dynamic>> _midtermQuestionsCh1To3 = [
    {
      'tag': '💻 HU HULMS Midterm 2018 • Q1 (HULMS Key Alert!)',
      'q': '"Authoritarian states are characterized by strong central governments... More often than not, they are one-party states, which means that only one party... is allowed to engage in political activity..." What type of passage is it on HULMS?',
      'options': [
        'A. Report.',
        'B. Exposition.',
        'C. Explanation.',
        'D. Argument.',
      ],
      'ans': 2,
      'exp': '🚨 C (Explanation) is the official HULMS answer key! Make sure to pick Explanation if this passage appears on your HULMS exam.',
    },
    {
      'tag': '💻 HU HULMS Midterm 2018 • Q15 (Chapter 2)',
      'q': 'Which of the following arguments is unsound but valid?',
      'options': [
        'A. If it rains, then the streets get wet. It is not raining. Therefore, the streets are not wet.',
        'B. All Ethiopians are Muslim. All Kenyans are Muslims. Therefore, all Kenyans are Ethiopians.',
        'C. All squares have four sides. This figure is four sided. Therefore, it is square.',
        'D. All birds can fly. Penguins are birds. Therefore, penguins can fly.',
      ],
      'ans': 3,
      'exp': '✅ D is correct! "All birds can fly; Penguins are birds; Therefore penguins can fly" is 100% Valid in structure, but Unsound because Premise 1 is false.',
    },
    {
      'tag': '💻 HU HULMS Midterm 2018 • Q17 (Chapter 2)',
      'q': 'Which one of the following statements is FALSE?',
      'options': [
        'A. Every statement has a truth value.',
        'B. A sound argument must be valid.',
        'C. There are varying degrees of validity.',
        'D. All arguments make inferential claims.',
      ],
      'ans': 2,
      'exp': '✅ C is false! Deductive validity is all-or-nothing (no varying degrees), whereas inductive strength has degrees.',
    },
    {
      'tag': '💻 HU HULMS Midterm 2018 • Q28 (Chapter 3)',
      'q': 'What technique is used in: "A \'smartphone\' is a mobile phone with advanced computing capabilities and internet access"?',
      'options': [
        'A. Genus and difference.',
        'B. Operational definition.',
        'C. Subclass definition.',
        'D. Enumerative definition.',
      ],
      'ans': 0,
      'exp': '✅ A (Genus and difference) is correct! Genus = mobile phone; Specific difference = with advanced computing capabilities and internet access.',
    },
    {
      'tag': '💻 HU HULMS Midterm 2018 • Q29 (Chapter 3)',
      'q': 'Which rule of lexical definition is violated by: "\'Women\' means female"?',
      'options': [
        'A. It is too narrow.',
        'B. It is negative.',
        'C. It uses affective terminology.',
        'D. It is too broad.',
      ],
      'ans': 3,
      'exp': '✅ D (It is too broad) is correct! "Female" includes infant girls and female animals, so it is much broader than "women".',
    },
    {
      'tag': '🏛️ HU Midterm 2016 • Q5 (Chapter 1)',
      'q': 'Which of the following statements is true about meta-ethics?',
      'options': [
        'A. It aims at constructing moral rules and principles.',
        'B. It puts into practice moral principles to solve real life problems.',
        'C. It studies the fairness of resource distribution.',
        'D. It studies the foundation of morality and meaning of ethical terms.',
      ],
      'ans': 3,
      'exp': '✅ D is correct! Normative ethics constructs rules (A), Applied ethics applies them (B), while Meta-ethics studies the foundation of morality and ethical terms.',
    },
    {
      'tag': '🏛️ HU Midterm 2014 • Q5 (Chapter 1)',
      'q': 'Philosophy as a field of study CANNOT be described as:',
      'options': [
        'A. A study of all things in their ultimate reasons, causes and principles.',
        'B. A critical and rational examination of concepts.',
        'C. Searching for truth about the physical/empirical world.',
        'D. Using the method of logical reasoning.',
      ],
      'ans': 2,
      'exp': '✅ C is correct! Searching for truth about the specific physical/empirical world is the task of natural sciences (Physics, Chemistry), not Philosophy.',
    },
    {
      'tag': '🏛️ HU Midterm 2016 • Q1 (Chapter 2)',
      'q': 'Which factor does NOT influence whether an argument is inductive or deductive?',
      'options': [
        'A. The presence of special indicator words.',
        'B. The actual strength of the inferential link between premises and conclusion.',
        'C. The form of the argumentation the arguer uses.',
        'D. The nature of the words used in the argument.',
      ],
      'ans': 3,
      'exp': '✅ D is correct! Only A, B, and C are the 3 criteria in Chapter 2 Lesson 3.3.',
    },
    {
      'tag': '🏛️ HU Midterm 2016 • Q13 (Chapter 2)',
      'q': '"If Chaltu is a wife, then she is a woman. But Chaltu is not a wife. Thus, she is not a woman." What is the nature of this reasoning?',
      'options': [
        'A. Strong.',
        'B. Valid.',
        'C. Invalid.',
        'D. Sound.',
      ],
      'ans': 2,
      'exp': '✅ C (Invalid) is correct! Chaltu can be an unmarried woman (True premises + False conclusion = Always Invalid!).',
    },
    {
      'tag': '🏛️ HU Midterm 2014 • Q19 (Chapter 2)',
      'q': '"All of the birds that have been observed in the history of the world can fly. Therefore, all birds can fly." What kind of argument is it?',
      'options': [
        'A. Prediction.',
        'B. Argument from definition.',
        'C. Inductive generalization.',
        'D. Causal inference.',
      ],
      'ans': 2,
      'exp': '✅ C (Inductive generalization) is correct! It moves from a sample of observed birds to the whole population ("all birds").',
    },
    {
      'tag': '🏛️ HU Midterm 2016 • Q17 (Chapter 2)',
      'q': '"The dinosaurs became extinct because a large comet or asteroid struck the earth some 65 million years ago..." What kind of passage is it?',
      'options': [
        'A. Argument.',
        'B. Explanation.',
        'C. Illustration.',
        'D. Exposition.',
      ],
      'ans': 1,
      'exp': '✅ B (Explanation) is correct! Everyone accepts dinosaurs are extinct; the passage explains WHY they went extinct.',
    },
    {
      'tag': '🏛️ HU Midterm 2016 • Q3 (Chapter 3)',
      'q': '"I phoned the museum and the curator said that picture taking is permitted. So I should be allowed to take some of George\'s pictures home." Which phrase is ambiguous?',
      'options': [
        'A. "Phoned the museum"',
        'B. "The curator said"',
        'C. "Picture taking"',
        'D. "Taking is permitted"',
      ],
      'ans': 2,
      'exp': '✅ C ("Picture taking") is correct! Ambiguous between photographing vs. physically taking paintings home.',
    },
    {
      'tag': '🏛️ HU Midterm 2016 • Q8 & Q12 (Chapter 3)',
      'q': 'Compare: (1) "Planet means Mercury, Venus, Earth" vs. (2) "Professional means engineers, doctors, teachers." What techniques are used?',
      'options': [
        'A. (1) Subclass, (2) Enumerative.',
        'B. (1) Enumerative, (2) Subclass.',
        'C. (1) Genus and difference, (2) Operational.',
        'D. Both are Enumerative.',
      ],
      'ans': 1,
      'exp': '✅ B is correct! Mercury, Venus, Earth are individual members (Enumerative), whereas engineers, doctors, teachers are groups/subclasses (Subclass).',
    },
    {
      'tag': '🏛️ HU Midterm 2016 • Q22 (Chapter 3)',
      'q': '"African Students, Sub-Sahara African students, Ethiopian students, Haramaya town students." This series is in order of:',
      'options': [
        'A. Increasing extension.',
        'B. Decreasing extension (and Increasing intension).',
        'C. Decreasing intension.',
        'D. Empty extension.',
      ],
      'ans': 1,
      'exp': '✅ B is correct! The class size gets smaller at each step (Decreasing extension) while attributes get more specific (Increasing intension).',
    },
    {
      'tag': '🏛️ HU Midterm 2014 • Q3 (Chapter 3)',
      'q': '"The elderly shall receive subsidized health care; \'the elderly\' means citizens over 92 years of age." What type of definition is this?',
      'options': [
        'A. Stipulative definition.',
        'B. Lexical definition.',
        'C. Précising definition.',
        'D. Persuasive definition.',
      ],
      'ans': 2,
      'exp': '✅ C (Précising definition) is correct! It reduces the vagueness of "elderly" for a legal/policy context.',
    },
  ];

  // ===========================================================================
  // TRACK 2: FINAL EXAM MOCK QUESTIONS (STRICTLY CHAPTERS 4, 5 & 6 ONLY!)
  // ===========================================================================
  static final List<Map<String, dynamic>> _finalQuestionsCh4To6 = [
    {
      'tag': '🎓 HU Final / Module (Chapter 4)',
      'q': 'Which philosopher defined critical thinking as "reasonable, reflective thinking that is focused on deciding what to believe or do"?',
      'options': [
        'A. John Dewey.',
        'B. Robert Ennis.',
        'C. Richard Paul.',
        'D. Michael Scriven.',
      ],
      'ans': 1,
      'exp': '✅ B (Robert Ennis) is correct! "Deciding what to believe or do" is Ennis\'s signature definition.',
    },
    {
      'tag': '🎓 HU Final / Module (Chapter 4)',
      'q': 'Saying "family is more important than money" while spending all your time chasing money and ignoring your family is an example of:',
      'options': [
        'A. Logical inconsistency.',
        'B. Practical inconsistency.',
        'C. Cultural relativism.',
        'D. Principle of charity.',
      ],
      'ans': 1,
      'exp': '✅ B (Practical inconsistency) is correct! Words conflicting with deeds/actions is practical inconsistency.',
    },
    {
      'tag': '🎓 HU Final / COC 2022 Q29 (Chapter 4)',
      'q': 'In which barrier to critical thinking are Group Bias and Conformism categorized?',
      'options': [
        'A. Egocentrism.',
        'B. Sociocentrism.',
        'C. Wishful thinking.',
        'D. Relativistic thinking.',
      ],
      'ans': 1,
      'exp': '✅ B (Sociocentrism) is correct! Sociocentrism consists of Group Bias and Conformism.',
    },
    {
      'tag': '🎓 HU Final / COC 2022 Q30 (Chapter 5)',
      'q': '"Susan advocates legalizing cocaine. But I cannot agree with any position assuming cocaine is good for you and a society of addicts can flourish." Which fallacy is committed?',
      'options': [
        'A. Red Herring.',
        'B. Straw Man.',
        'C. Missing the Point.',
        'D. False Dichotomy.',
      ],
      'ans': 1,
      'exp': '✅ B (Straw Man) is correct! It distorts and exaggerates Susan\'s position into an easy-to-attack caricature.',
    },
    {
      'tag': '🎓 HU Final Exam (Chapter 5)',
      'q': '"Cutting people with knives is a crime. Surgeons cut people with knives. Therefore, surgeons are criminals." Which fallacy is committed?',
      'options': [
        'A. Hasty Generalization (Converse Accident).',
        'B. Accident.',
        'C. Division.',
        'D. Tu Quoque.',
      ],
      'ans': 1,
      'exp': '✅ B (Accident) is correct! Applying a general rule to an obvious atypical exception (surgeons operating) is Accident.',
    },
    {
      'tag': '🎓 HU Final Exam (Chapter 5)',
      'q': '"Each atom in this desk is invisible to the naked eye. Therefore, this desk is invisible to the naked eye." Which fallacy is committed?',
      'options': [
        'A. Division.',
        'B. Composition.',
        'C. Equivocation.',
        'D. Amphiboly.',
      ],
      'ans': 1,
      'exp': '✅ B (Composition) is correct! It illegitimately transfers an attribute from the PARTS (atoms) onto the WHOLE (desk).',
    },
    {
      'tag': '🎓 HU Final Exam (Chapter 6)',
      'q': 'In the proposition "Some Haramaya students are not athletes" (O-proposition), which term(s) are distributed?',
      'options': [
        'A. Subject only.',
        'B. Predicate ("athletes") only.',
        'C. Both Subject and Predicate.',
        'D. Neither.',
      ],
      'ans': 1,
      'exp': '✅ B (Predicate only) is correct! By the S-B-N-P rule, O-propositions distribute only their Predicate term.',
    },
    {
      'tag': '🎓 HU Final Exam (Chapter 6)',
      'q': 'Which logical operation is valid (logically equivalent) for ALL FOUR categorical propositions (A, E, I, and O)?',
      'options': [
        'A. Conversion.',
        'B. Obversion.',
        'C. Contraposition.',
        'D. Subalternation.',
      ],
      'ans': 1,
      'exp': '✅ B (Obversion) is correct! Conversion works only for E & I; Contraposition works only for A & O; Obversion works for ALL FOUR!',
    },
    {
      'tag': '🎓 HU Final Exam (Chapter 6)',
      'q': 'What is the valid CONTRAPOSITIVE of "All engineers are mathematicians"?',
      'options': [
        'A. All mathematicians are engineers.',
        'B. No engineers are non-mathematicians.',
        'C. All non-mathematicians are non-engineers.',
        'D. All non-engineers are non-mathematicians.',
      ],
      'ans': 2,
      'exp': '✅ C ("All non-mathematicians are non-engineers") is correct! Contraposition switches S and P and replaces both with "non-P" and "non-S".',
    },
    {
      'tag': '🎓 HU Final Exam (Chapter 6)',
      'q': 'On the Modern (Boolean) Square of Opposition, inferring "Some unicorns are animals" (I) from "All unicorns are animals" (A) commits which formal fallacy?',
      'options': [
        'A. Illicit Conversion.',
        'B. The Existential Fallacy.',
        'C. Illicit Contraposition.',
        'D. Begging the Question.',
      ],
      'ans': 1,
      'exp': '✅ B (The Existential Fallacy) is correct! On the Modern Square, Universal statements (A, E) have no existential import.',
    },
  ];

  // ===========================================================================
  // TRACK 3: HU COC / PLACEMENT EXAM (2021 & 2022 OFFICIAL HU ENTRANCE EXAMS)
  // ===========================================================================
  static final List<Map<String, dynamic>> _cocQuestionsCh1To6 = [
    {
      'tag': '🎯 HU COC Entrance 2021 • Q11 (Ch. 1)',
      'q': 'Which one of the following is NOT the benefit of learning philosophy?',
      'options': ['A. Rigidity.', 'B. Open-mindedness.', 'C. Reasonableness.', 'D. Critical reflection.'],
      'ans': 0,
      'exp': '✅ A (Rigidity) is NOT a benefit of philosophy! Philosophy cultivates flexibility and open-mindedness.',
    },
    {
      'tag': '🎯 HU COC Entrance 2022 • Q26 (Ch. 1)',
      'q': 'What is scepticism?',
      'options': [
        'A. It doubts the existence or possibility of reliable knowledge.',
        'B. It applies moral principles to moral problems.',
        'C. It argues that authority is the only source of knowledge.',
        'D. It assumes knowledge is acquired through sense organs.',
      ],
      'ans': 0,
      'exp': '✅ A is correct! Skepticism doubts the possibility of acquiring reliable knowledge.',
    },
    {
      'tag': '🎯 HU COC Entrance 2021 • Q12 (Ch. 2)',
      'q': '"Water is a good solvent for many different substances, and it picks them up as it moves through the environment. For example, rain water dissolves limestone." What kind of passage is it?',
      'options': ['A. Report.', 'B. Expository passage.', 'C. Explanatory passage.', 'D. Argumentative passage.'],
      'ans': 1,
      'exp': '✅ B (Expository passage) is correct! Topic sentence elaborated with an example.',
    },
    {
      'tag': '🎯 HU COC Entrance 2022 • Q27 (Ch. 2)',
      'q': 'What is inductive generalization?',
      'options': [
        'A. It reasons from sample to population.',
        'B. It reasons from knowledge of the past into the future.',
        'C. It accepts an idea based on a knowledgeable person.',
        'D. It argues from symbols into things.',
      ],
      'ans': 0,
      'exp': '✅ A is correct! Inductive generalization proceeds from a sample to the whole population.',
    },
    {
      'tag': '🎯 HU COC Entrance 2021 • Q13 (Ch. 3)',
      'q': '"Tale" is a word that derives from the Old English word talu, which means talk. What kind of definition is it?',
      'options': ['A. Etymological definition.', 'B. Enumerative definition.', 'C. Subclass definition.', 'D. Demonstrative definition.'],
      'ans': 0,
      'exp': '✅ A (Etymological definition) is correct! It discloses the historical root/ancestry of the word.',
    },
    {
      'tag': '🎯 HU COC Entrance 2022 • Q28 (Ch. 3)',
      'q': 'What is enumerative definition?',
      'options': [
        'A. It defines by listing individual members.',
        'B. It defines by providing similar meaning.',
        'C. It defines by referring to ancestral meaning.',
        'D. It defines by listing sub-classes.',
      ],
      'ans': 0,
      'exp': '✅ A is correct! Enumerative definitions assign meaning by listing individual members.',
    },
    {
      'tag': '🎯 HU COC Entrance 2021 • Q14 (Ch. 4)',
      'q': 'Which one of the following is NOT an essential feature of critical thinking?',
      'options': [
        'A. It requires skills in applying methods of critical thinking.',
        'B. It is an active process in the sense that students are expected to be passive and depend on their teacher.',
        'C. It involves persistence and reflection.',
        'D. It is concerned with the grounds behind beliefs.',
      ],
      'ans': 1,
      'exp': '✅ B is correct! Critical thinking is an ACTIVE process—students are NOT passive!',
    },
    {
      'tag': '🎯 HU COC Entrance 2022 • Q29 (Ch. 4)',
      'q': 'In which barrier of critical thinking is conformism a part?',
      'options': ['A. Stereotype.', 'B. Relativism.', 'C. Egocentrism.', 'D. Socio-centrism.'],
      'ans': 3,
      'exp': '✅ D (Socio-centrism) is correct! Sociocentrism includes Group Bias and Conformism.',
    },
    {
      'tag': '🎯 HU COC Entrance 2021 • Q15 (Ch. 5)',
      'q': '"The school needs a football team... If you want to fit in around here, you\'ll see this issue the way the rest of us do." What fallacy is committed?',
      'options': ['A. Red herring.', 'B. Appeal to pity.', 'C. Appeal to force.', 'D. Appeal to people.'],
      'ans': 3,
      'exp': '✅ D (Appeal to people — Bandwagon) is correct!',
    },
    {
      'tag': '🎯 HU COC Entrance 2022 • Q30 (Ch. 5)',
      'q': '"Susan advocates the legalization of cocaine. But I cannot agree with any position based on the assumption that cocaine is good for you and a society of drug addicts can flourish." What fallacy is it?',
      'options': ['A. Straw man.', 'B. Red-herring.', 'C. Composition.', 'D. False dichotomy.'],
      'ans': 0,
      'exp': '✅ A (Straw man) is correct!',
    },
  ];
}