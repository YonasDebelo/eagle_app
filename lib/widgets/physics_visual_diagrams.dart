import 'package:flutter/material.dart';
import '../main.dart' show EagleLang;
import '../theme/eagle_theme.dart';

/// Interactive Physics Reference Cards for Haramaya University PHYS 1011: General Physics.
/// Co-Authored for HU Physics Department scope (Midterm Ch 1-3 & Final Exam Ch 4-7).
class PhysicsInteractiveReferenceCard extends StatefulWidget {
  final int chapterNumber;
  final int lessonIndex;
  final EagleLang lang;

  const PhysicsInteractiveReferenceCard({
    super.key,
    required this.chapterNumber,
    required this.lessonIndex,
    required this.lang,
  });

  @override
  State<PhysicsInteractiveReferenceCard> createState() => _PhysicsInteractiveReferenceCardState();
}

class _PhysicsInteractiveReferenceCardState extends State<PhysicsInteractiveReferenceCard> {
  // Chapter 1 State
  String _ch1Tab = 'SI_UNITS'; // 'SI_UNITS' or 'SIG_FIGS'
  String _selectedDerivedUnit = 'PRESSURE'; // 'FORCE', 'PRESSURE', 'WORK', 'POWER', 'FREQ', 'CHARGE'

  // Chapter 2 State
  String _ch2Tab = 'KINEMATICS'; // 'KINEMATICS', 'PROJECTILE', 'COLLISIONS'
  double _projectileAngle = 45.0; // 30, 45, 60

  // Chapter 3 State
  String _ch3Tab = 'MODULI'; // 'MODULI', 'STATICS', 'BERNOULLI'
   // 'YOUNG', 'SHEAR', 'BULK'

  // Chapter 4 State
  String _ch4Tab = 'SIX_PROCESSES'; // 'SIX_PROCESSES', 'HEAT_EXPANSION', 'TRANSFER'
  String _selectedProcess = 'ISOCHORIC'; // 'ISOCHORIC', 'ISOBARIC', 'ISOTHERMAL', 'ADIABATIC', 'CYCLIC', 'ISOLATED'

  // Chapter 5 State
  String _ch5Tab = 'SHM_PENDULUM'; // 'SHM_PENDULUM', 'WAVES_DOPPLER', 'LENSES'
  String _selectedLensPos = 'AT_2F'; // 'BEYOND_2F', 'AT_2F', 'BETWEEN_F_2F', 'INSIDE_F'

  // Chapter 6 State
  String _ch6Tab = 'ELECTROSTATICS'; // 'ELECTROSTATICS', 'MAGNETISM_FARADAY', 'SEMICONDUCTORS'
  String _selectedGate = 'AND'; // 'AND', 'OR', 'NOT', 'NAND'

  // Chapter 7 State
  String _ch7Tab = 'SOIL_PHYSICS'; // 'SOIL_PHYSICS', 'MOTORS_ENERGY', 'RADIATION_MEDICINE'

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
    if (widget.lessonIndex != 0) {
      return const SizedBox.shrink();
    }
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
    } else if (widget.chapterNumber == 7) {
      return _buildChapter7Card();
    }
    return const SizedBox.shrink();
  }

  // ===========================================================================
  // CHAPTER 1: SI BASE/DERIVED UNITS & SIG FIGS/UNCERTAINTY TABLE
  // ===========================================================================
  Widget _buildChapter1Card() {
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
          _buildHeaderBadge(
            badge: '⚡ PHYS 1011 • CH 1 PRELIMINARIES',
            title: _tr(
              'SI Units, Uncertainty & Sig Figs Master Card',
              'Yuunitii SI, Uncertainty fi Sig Figs',
              'የSI አሃዶች፣ እርግጠኝነት ማጣትና የቁጥር ትክክለኛነት',
            ),
          ),
          const SizedBox(height: 12),

          // Tab Switcher
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
              _buildTabPill(
                label: _tr('SI Base & Derived', 'SI Bu\'uuraa & Derived', 'መሠረታዊና ተወላጅ የSI አሃዶች'),
                isSelected: _ch1Tab == 'SI_UNITS',
                onTap: () => setState(() => _ch1Tab = 'SI_UNITS'),
              ),
              const SizedBox(width: 8),
              _buildTabPill(
                label: _tr('Sig Figs & Uncertainty', 'Sig Figs & Dogoggora', 'የቁጥር ትክክለኛነትና እርግጠኝነት ማጣት'),
                isSelected: _ch1Tab == 'SIG_FIGS',
                onTap: () => setState(() => _ch1Tab = 'SIG_FIGS'),
              ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          if (_ch1Tab == 'SI_UNITS') ...[
            Text(
              _tr(
                '7 Fundamental SI Base Units (Table 1.1):',
                'Yuunitiiwwan Bu\'uuraa SI 7n (Gabatee 1.1):',
                '7ቱ መሠረታዊ የSI አሃዶች (ሠንጠረዥ 1.1)፦',
              ),
              style: TextStyle(color: c.accentCyan, fontSize: 13, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            _buildBaseUnitsTable(),
            const SizedBox(height: 14),

            Text(
              _tr(
                'Derived Units Inspector (Breakdown into Base SI):',
                'Qorannoo Yuunitiiwwan Derived (Gara Bu\'uuraatti):',
                'የተወላጅ አሃዶች መተንተኛ (ወደ መሠረታዊ አሃዶች ሲዘረዘሩ)፦',
              ),
              style: TextStyle(color: c.accentGoldText, fontSize: 13, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildUnitChip('PRESSURE', 'Pressure (Pa)', 'P = F / A'),
                  _buildUnitChip('FORCE', 'Force (N)', 'F = m·a'),
                  _buildUnitChip('WORK', 'Work / Energy (J)', 'W = F·d'),
                  _buildUnitChip('POWER', 'Power (W)', 'P = W / t'),
                  _buildUnitChip('FREQ', 'Frequency (Hz)', 'f = 1 / T'),
                  _buildUnitChip('CHARGE', 'Charge (C)', 'q = I·t'),
                ],
              ),
            ),
            const SizedBox(height: 10),
            _buildDerivedUnitDetail(),
          ] else ...[
            _buildSigFigsAndUncertaintySection(),
          ],
        ],
      ),
    );
  }

  Widget _buildBaseUnitsTable() {
    final c = EagleColors.of(context);
    final units = [
      {'qty': 'Length (l)', 'unit': 'meter', 'sym': 'm', 'dim': '[L]'},
      {'qty': 'Mass (m)', 'unit': 'kilogram', 'sym': 'kg', 'dim': '[M]'},
      {'qty': 'Time (t)', 'unit': 'second', 'sym': 's', 'dim': '[T]'},
      {'qty': 'Electric Current (I)', 'unit': 'ampere', 'sym': 'A', 'dim': '[I]'},
      {'qty': 'Temperature (T)', 'unit': 'kelvin', 'sym': 'K', 'dim': '[Θ]'},
      {'qty': 'Amount of Substance (n)', 'unit': 'mole', 'sym': 'mol', 'dim': '[N]'},
      {'qty': 'Luminous Intensity (I_v)', 'unit': 'candela', 'sym': 'cd', 'dim': '[J]'},
    ];

    return Container(
      decoration: BoxDecoration(
        color: c.diagramInnerBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: c.borderSubtle),
      ),
      child: Table(
        columnWidths: const {
          0: FlexColumnWidth(2.3),
          1: FlexColumnWidth(1.8),
          2: FlexColumnWidth(1.0),
          3: FlexColumnWidth(1.1),
        },
        children: [
          TableRow(
            decoration: BoxDecoration(
              color: c.diagramHeaderBg,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(11)),
            ),
            children: [
              _tableCell('Physical Quantity', isHeader: true),
              _tableCell('SI Unit', isHeader: true),
              _tableCell('Sym', isHeader: true),
              _tableCell('Dim', isHeader: true),
            ],
          ),
          ...units.map((u) => TableRow(
                children: [
                  _tableCell(u['qty']!),
                  _tableCell(u['unit']!),
                  _tableCell(u['sym']!, isCode: true),
                  _tableCell(u['dim']!, isCode: true, color: c.accentCyan),
                ],
              )),
        ],
      ),
    );
  }

  Widget _buildUnitChip(String key, String label, String formula) {
    final c = EagleColors.of(context);
    final isSelected = _selectedDerivedUnit == key;
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: ChoiceChip(
        label: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: TextStyle(color: isSelected ? (c.isLight ? Colors.white : Colors.black) : c.textPrimary, fontSize: 11, fontWeight: FontWeight.bold)),
            Text(formula, style: TextStyle(color: isSelected ? (c.isLight ? Colors.white70 : Colors.black87) : c.accentCyan, fontSize: 9.5)),
          ],
        ),
        selected: isSelected,
        selectedColor: c.accentCyan,
        backgroundColor: c.diagramInnerBg,
        onSelected: (_) => setState(() => _selectedDerivedUnit = key),
      ),
    );
  }

  Widget _buildDerivedUnitDetail() {
    final c = EagleColors.of(context);
    String name = '';
    String symbol = '';
    String formula = '';
    String baseBreakdown = '';
    String dimensions = '';
    String huTip = '';

    switch (_selectedDerivedUnit) {
      case 'PRESSURE':
        name = 'Pressure (Pascal)';
        symbol = '1 Pa = 1 N/m²';
        formula = 'P = Force / Area = (m · a) / A';
        baseBreakdown = 'kg · m · s⁻² / m² = kg · m⁻¹ · s⁻²';
        dimensions = '[M L⁻¹ T⁻²]';
        huTip = 'HU Trap: Note the negative exponent m⁻¹ on meter! Energy has m² while pressure has m⁻¹!';
        break;
      case 'FORCE':
        name = 'Force (Newton)';
        symbol = '1 N = 1 kg·m/s²';
        formula = 'F = mass · acceleration = m · a';
        baseBreakdown = 'kg · (m / s²) = kg · m · s⁻²';
        dimensions = '[M L T⁻²]';
        huTip = 'Weight W = m·g shares the exact same base SI units and dimensions as force!';
        break;
      case 'WORK':
        name = 'Work / Energy (Joule)';
        symbol = '1 J = 1 N·m';
        formula = 'W = Force · displacement = F · d';
        baseBreakdown = '(kg · m · s⁻²) · m = kg · m² · s⁻²';
        dimensions = '[M L² T⁻²]';
        huTip = 'Torque (τ = r × F) also has units N·m, but Torque is a vector while Work/Energy is a scalar!';
        break;
      case 'POWER':
        name = 'Power (Watt)';
        symbol = '1 W = 1 J/s';
        formula = 'P = Work / time = W / t';
        baseBreakdown = '(kg · m² · s⁻²) / s = kg · m² · s⁻³';
        dimensions = '[M L² T⁻³]';
        huTip = '1 horsepower (hp) = 746 Watts; in electricity: P = V · I = I² R = V² / R.';
        break;
      case 'FREQ':
        name = 'Frequency (Hertz)';
        symbol = '1 Hz = 1 cycle/s';
        formula = 'f = 1 / Period = 1 / T';
        baseBreakdown = '1 / s = s⁻¹';
        dimensions = '[T⁻¹]';
        huTip = 'Angular frequency ω = 2π f has units rad/s; since radians are dimensionless, dimensions are still [T⁻¹]!';
        break;
      case 'CHARGE':
        name = 'Electric Charge (Coulomb)';
        symbol = '1 C = 1 A·s';
        formula = 'q = current · time = I · t';
        baseBreakdown = 'A · s (Ampere is the base unit, Coulomb is derived!)';
        dimensions = '[I T]';
        huTip = 'HU Exam Trap: Current (Ampere) is the base SI quantity, NOT electric charge (Coulomb)!';
        break;
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: c.diagramInnerBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: c.accentCyan.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(name, style: TextStyle(color: c.accentCyan, fontSize: 13, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(color: c.accentCyan.withValues(alpha: 0.16), borderRadius: BorderRadius.circular(6)),
                  child: Text(symbol, style: TextStyle(color: c.accentCyan, fontSize: 11, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text('Formula: $formula', style: TextStyle(color: c.textSecondary, fontSize: 12)),
          const SizedBox(height: 2),
          Text('Base Units: $baseBreakdown', style: TextStyle(color: c.accentSuccess, fontSize: 12, fontWeight: FontWeight.bold)),
          const SizedBox(height: 2),
          Text('Dimensional Formula: $dimensions', style: TextStyle(color: c.accentGoldText, fontSize: 12, fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Text('💡 $huTip', style: TextStyle(color: c.textMuted, fontSize: 11, fontStyle: FontStyle.italic)),
        ],
      ),
    );
  }

  Widget _buildSigFigsAndUncertaintySection() {
    final c = EagleColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: c.diagramInnerBg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: c.accentGold.withValues(alpha: 0.4)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('🎯 Significant Figures Master Counting Rules:', style: TextStyle(color: c.accentGoldText, fontSize: 13, fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              _bulletPoint('1. Non-zero digits: ALWAYS significant (e.g. 48.7 has 3 sig figs).'),
              _bulletPoint('2. Trapped zeros: ALWAYS significant (e.g. 1.0005 has 5 sig figs).'),
              _bulletPoint('3. Leading zeros: NEVER significant! They are place-holders (e.g. 0.0005 has 1 sig fig; 0.0062 has 2 sig figs).'),
              _bulletPoint('4. Trailing zeros: Significant ONLY if a decimal point is present (e.g. 5.00 has 3 sig figs; 4.0500 has 5 sig figs; 4,000 without decimal is ambiguous, written as 4 × 10³ for 1 sig fig).'),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: c.diagramInnerBg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: c.accentSuccess.withValues(alpha: 0.4)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('🔬 Measurement Reading Uncertainty (σ_x):', style: TextStyle(color: c.accentSuccess, fontSize: 13, fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              _bulletPoint('• Analog / Scale device (e.g. ruler, meter stick): Uncertainty σ = (Smallest division) / 2. (e.g. 1 mm markings ⇒ σ = ±0.5 mm = ±0.05 cm).'),
              _bulletPoint('• Digital device (e.g. analytical balance displaying 5.7513 kg): Uncertainty σ = Smallest increment = ±0.0001 kg.'),
              _bulletPoint('• Addition / Subtraction (z = x ± y): Absolute errors add: Δz = Δx + Δy (or σ_z = √(σ_x² + σ_y²)).'),
              _bulletPoint('• Multiplication / Division (z = x·y or x/y): Relative errors add: (Δz / z) = (Δx / x) + (Δy / y).'),
            ],
          ),
        ),
      ],
    );
  }

  // ===========================================================================
  // CHAPTER 2: KINEMATICS, PROJECTILE & COLLISION MASTER EQUATIONS
  // ===========================================================================
  Widget _buildChapter2Card() {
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
          _buildHeaderBadge(
            badge: '⚡ PHYS 1011 • CH 2 KINEMATICS & DYNAMICS',
            title: _tr(
              'Kinematics, Projectile & Collision Master Card',
              'Kinematics, Projectile & Collision Master',
              'የኪነማቲክስ፣ የፕሮጀክታይል እና የግጭት ማስተር ካርድ',
            ),
          ),
          const SizedBox(height: 12),

          // Tabs
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
              _buildTabPill(
                label: '1D Kinematics',
                isSelected: _ch2Tab == 'KINEMATICS',
                onTap: () => setState(() => _ch2Tab = 'KINEMATICS'),
              ),
              const SizedBox(width: 8),
              _buildTabPill(
                label: '2D Projectile',
                isSelected: _ch2Tab == 'PROJECTILE',
                onTap: () => setState(() => _ch2Tab = 'PROJECTILE'),
              ),
              const SizedBox(width: 8),
              _buildTabPill(
                label: 'Collisions & Momentum',
                isSelected: _ch2Tab == 'COLLISIONS',
                onTap: () => setState(() => _ch2Tab = 'COLLISIONS'),
              ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          if (_ch2Tab == 'KINEMATICS') ...[
            _build1DKinematicsSection(),
          ] else if (_ch2Tab == 'PROJECTILE') ...[
            _build2DProjectileSection(),
          ] else ...[
            _buildCollisionsSection(),
          ],
        ],
      ),
    );
  }

  Widget _build1DKinematicsSection() {
    final c = EagleColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _tr('The Big 4 Kinematic Equations (Constant Acceleration a = const):', 'Seerota Kinematics Gurguddoo 4n (a = const):', '4ቱ ዋና የኪነማቲክስ ቀመሮች (ቋሚ አክስለሬሽን a = const)፦'),
          style: TextStyle(color: c.accentSuccess, fontSize: 13, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        _formulaTile('1. Velocity-Time:', 'v = v₀ + a·t', 'Missing: displacement Δx'),
        _formulaTile('2. Position-Time:', 'Δx = v₀·t + ½·a·t²', 'Missing: final velocity v'),
        _formulaTile('3. Timeless Formula:', 'v² = v₀² + 2·a·Δx', 'Missing: time t (Crucial for stopping distance!)'),
        _formulaTile('4. Average Velocity:', 'Δx = ½ (v₀ + v) · t', 'Missing: acceleration a'),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: c.diagramInnerBg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: c.accentDanger.withValues(alpha: 0.5)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.warning_amber_rounded, color: c.accentDanger, size: 18),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'HU Midterm #1 Trap: Average Speed vs. Velocity',
                      style: TextStyle(color: c.accentDanger, fontSize: 12.5, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                '• Round-Trip Average Velocity: Since Δx = 0 m returning to start, v_avg = Δx / Δt = 0.0 m/s ALWAYS!\n'
                '• Round-Trip Average Speed: s_avg = Total Distance / Total Time = 2d / (d/v₁ + d/v₂) = (2·v₁·v₂) / (v₁ + v₂). (Harmonic mean, NEVER simple arithmetic mean (v₁+v₂)/2!). E.g., 5 m/s & 3 m/s ⇒ s_avg = 3.75 m/s (NOT 4.0 m/s)!',
                style: TextStyle(color: c.textSecondary, fontSize: 11.5, height: 1.4),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _build2DProjectileSection() {
    final c = EagleColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _tr('2D Projectile Motion Decomposition (Level Launch):', 'Sochii Projectile 2D:', 'የ2D ፕሮጀክታይል እንቅስቃሴ መተንተኛ፦'),
          style: TextStyle(color: c.accentCyan, fontSize: 13, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        _formulaTile('Horizontal (a_x = 0):', 'x(t) = (v₀ cosθ) · t  |  v_x = v₀ cosθ = const', 'Independent of vertical motion!'),
        _formulaTile('Vertical (a_y = -g):', 'y(t) = (v₀ sinθ)·t - ½·g·t²  |  v_y = v₀ sinθ - g·t', 'At peak height: v_y = 0 m/s!'),
        _formulaTile('Max Height (H):', 'H = (v₀² sin²θ) / (2g)', 'Reaches maximum when θ = 90°'),
        _formulaTile('Time of Flight (T):', 'T = (2 v₀ sinθ) / g', 'Time to peak t_top = T / 2 = (v₀ sinθ) / g'),
        _formulaTile('Horizontal Range (R):', 'R = (v₀² sin 2θ) / g', 'Max Range at θ = 45°; Complementary angles θ and (90°-θ) give EQUAL range!'),
        const SizedBox(height: 10),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
            Text('Test Launch Angle:', style: TextStyle(color: c.textSecondary, fontSize: 11.5, fontWeight: FontWeight.bold)),
            const SizedBox(width: 8),
            ...[30.0, 45.0, 60.0].map((angle) {
              final isSel = _projectileAngle == angle;
              return Padding(
                padding: const EdgeInsets.only(right: 6),
                child: ChoiceChip(
                  label: Text('${angle.toInt()}°', style: TextStyle(color: isSel ? (c.isLight ? Colors.white : Colors.black) : c.textPrimary, fontSize: 11, fontWeight: FontWeight.bold)),
                  selected: isSel,
                  selectedColor: c.accentCyan,
                  backgroundColor: c.diagramInnerBg,
                  onSelected: (_) => setState(() => _projectileAngle = angle),
                ),
              );
            }),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: c.diagramInnerBg, borderRadius: BorderRadius.circular(10), border: Border.all(color: c.borderSubtle)),
          child: Text(
            _projectileAngle == 45.0
                ? '🏆 45° Launch: Maximizes horizontal range R = v₀²/g! sin(2·45°) = sin(90°) = 1.0.'
                : (_projectileAngle == 30.0
                    ? '📐 30° Launch: Equal range to 60° [sin(60°) = sin(120°) = 0.866 R_max], but lower peak height H!'
                    : '📐 60° Launch: Equal range to 30°, but travels much higher into the air (H is 3× higher than 30°)!'),
            style: TextStyle(color: c.accentCyan, fontSize: 11.5, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }

  Widget _buildCollisionsSection() {
    final c = EagleColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _tr('Momentum, Impulse & Collision Master Equations:', 'Momentum, Impulse & Wal-itti Bu\'iinsa:', 'ሞመንተም፣ ኢምፐልስ እና የግጭት ቀመሮች፦'),
          style: TextStyle(color: c.accentGoldText, fontSize: 13, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        _formulaTile('Impulse-Momentum:', 'I = Δp = m·(v_f - v_i) = F_avg · Δt', 'Vector quantity! Rebound reverses sign: [v_f - (-v_i)]!'),
        _formulaTile('Perfect Inelastic:', 'm₁·v₁ + m₂·v₂ = (m₁ + m₂) · v_f', 'Objects stick together; Maximum kinetic energy lost!'),
        _formulaTile('1D Elastic Collision (v₁_f):', 'v₁_f = [(m₁ - m₂)·v₁ᵢ + 2m₂·v₂ᵢ] / (m₁ + m₂)', 'Kinetic energy AND momentum conserved!'),
        _formulaTile('1D Elastic Collision (v₂_f):', 'v₂_f = [(m₂ - m₁)·v₂ᵢ + 2m₁·v₁ᵢ] / (m₁ + m₂)', 'If m₁ = m₂ and v₂ᵢ = 0, objects exchange velocities!'),
        _formulaTile('Center of Mass (CM):', 'x_CM = Σ(m_i · x_i) / Σ m_i  |  y_CM = Σ(m_i · y_i) / Σ m_i', 'System moves as if all mass is concentrated at CM.'),
      ],
    );
  }

  // ===========================================================================
  // CHAPTER 3: ELASTICITY MODULI, ARCHIMEDES & BERNOULLI CARD
  // ===========================================================================
  Widget _buildChapter3Card() {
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
          _buildHeaderBadge(
            badge: '⚡ PHYS 1011 • CH 3 FLUID MECHANICS',
            title: _tr(
              'Elasticity Moduli, Archimedes & Bernoulli Card',
              'Moduli Elasticity, Archimedes & Bernoulli',
              'የኤላስቲክ ሞዱለስ፣ አርኪሜድስና በርኑሊ ማስተር ካርድ',
            ),
          ),
          const SizedBox(height: 12),

          // Tabs
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
              _buildTabPill(
                label: 'Elasticity Moduli',
                isSelected: _ch3Tab == 'MODULI',
                onTap: () => setState(() => _ch3Tab = 'MODULI'),
              ),
              const SizedBox(width: 8),
              _buildTabPill(
                label: 'Fluid Statics',
                isSelected: _ch3Tab == 'STATICS',
                onTap: () => setState(() => _ch3Tab = 'STATICS'),
              ),
              const SizedBox(width: 8),
              _buildTabPill(
                label: 'Fluid Dynamics',
                isSelected: _ch3Tab == 'BERNOULLI',
                onTap: () => setState(() => _ch3Tab = 'BERNOULLI'),
              ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          if (_ch3Tab == 'MODULI') ...[
            _buildElasticityModuliSection(),
          ] else if (_ch3Tab == 'STATICS') ...[
            _buildFluidStaticsSection(),
          ] else ...[
            _buildFluidDynamicsSection(),
          ],
        ],
      ),
    );
  }

  Widget _buildElasticityModuliSection() {
    final c = EagleColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _tr('The 3 Elastic Moduli (Stress / Strain = Constant):', 'Moduli Elasticity Sadanuu (Stress / Strain):', '3ቱ የኤላስቲክ ሞዱለሶች (Stress / Strain = ቋሚ)፦'),
          style: TextStyle(color: c.accentCyan, fontSize: 13, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        _formulaTile('1. Young\'s Modulus (Y):', 'Y = (F / A) / (Δl / l₀) = (F · l₀) / (A · Δl)', 'Tensile / compressive length change in SOLIDS only!'),
        _formulaTile('2. Shear Modulus (S):', 'S = (F / A) / (Δx / h)', 'Shear deformation / shape change in SOLIDS only!'),
        _formulaTile('3. Bulk Modulus (B):', 'B = -ΔP / (ΔV / V₀) ⇒ ΔP = B · |ΔV / V₀|', 'Volume compression; Applies to SOLIDS, LIQUIDS, and GASES!'),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: c.diagramInnerBg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: c.accentGold.withValues(alpha: 0.5)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.lightbulb_outline, color: c.accentGoldText, size: 18),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'HU Exam Secret: Liquid Moduli Trap',
                      style: TextStyle(color: c.accentGoldText, fontSize: 12.5, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                '• Liquids have a Bulk Modulus (B_water ≈ 2.2 × 10⁹ Pa) because liquids resist volume compression.\n'
                '• Liquids have NO Young\'s Modulus (Y = 0) and NO Shear Modulus (S = 0) because static liquids flow and cannot sustain tensile or shearing stress!\n'
                '• Wire Scaling: Since Tension F ∝ d², supporting 100× the tension requires √100 = 10× the wire diameter!',
                style: TextStyle(color: c.textSecondary, fontSize: 11.5, height: 1.4),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFluidStaticsSection() {
    final c = EagleColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _tr('Fluid Statics, Pascal & Archimedes Principles:', 'Seerota Dhangala\'oo Boqonnaa, Pascal & Archimedes:', 'የፈሳሽ ግፊት፣ የፓስካል እና የአርኪሜድስ ሕጎች፦'),
          style: TextStyle(color: c.accentSuccess, fontSize: 13, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        _formulaTile('Hydrostatic Pressure:', 'P_gauge = ρ·g·h  |  P_abs = P_atm + ρ·g·h', 'P_atm = 1.013 × 10⁵ Pa (101.3 kPa ≈ 1 atm)'),
        _formulaTile('Pascal\'s Principle:', 'F₁ / A₁ = F₂ / A₂ ⇒ F₁ = F₂ · (A₁ / A₂)', 'Pressure applied to enclosed fluid is transmitted undiminished!'),
        _formulaTile('Archimedes\' Principle:', 'F_B = ρ_fluid · V_displaced · g = W_air - W_apparent', 'Buoyant force equals the weight of displaced fluid!'),
        _formulaTile('Unknown Density from F_B:', 'ρ_object = ρ_fluid · (W_air / F_B)', 'e.g. 300 N in air, 200 N in alcohol ⇒ ρ = 700 × (300/100) = 2,100 kg/m³'),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: c.diagramInnerBg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: c.accentCyan.withValues(alpha: 0.4)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('⚠️ Equal-Volume Lead vs. Iron Buoyancy Trap:', style: TextStyle(color: c.accentCyan, fontSize: 12.5, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(
                'Because F_B = ρ_fluid · V · g depends ONLY on fluid density and displaced volume, a lead block and an iron block of the SAME VOLUME submerged in water experience the EXACT SAME buoyant force, even though lead is much heavier!',
                style: TextStyle(color: c.textSecondary, fontSize: 11.5, height: 1.35),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFluidDynamicsSection() {
    final c = EagleColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _tr('Fluid Dynamics (Continuity & Bernoulli Equations):', 'Sochii Dhangala\'oo (Continuity & Bernoulli):', 'የፈሳሽ እንቅስቃሴ (ኮንቲኒዩቲ እና በርኑሊ እኩልዮሾች)፦'),
          style: TextStyle(color: c.accentCyan, fontSize: 13, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        _formulaTile('4 Ideal Fluid Assumptions:', 'Non-viscous | Steady/laminar | Incompressible (ρ=const) | Irrotational', 'Essential prerequisites for classical streamline flow!'),
        _formulaTile('Equation of Continuity:', 'A₁ · v₁ = A₂ · v₂ ⇒ v₂ = v₁ · (d₁ / d₂)² = constant Q', 'Expresses CONSERVATION OF MASS! (Narrower pipe = faster flow)'),
        _formulaTile('Bernoulli\'s Equation:', 'P + ½·ρ·v² + ρ·g·y = constant', 'Expresses CONSERVATION OF ENERGY (Work-Energy theorem on fluid)!'),
        _formulaTile('Two-Point Pressure Relation:', 'P₂ = P₁ + ½·ρ·(v₁² - v₂²) - ρ·g·(y₂ - y₁)', 'Calculates pressure difference across elevation and constriction!'),
      ],
    );
  }

  // ===========================================================================
  // CHAPTER 4: FIRST LAW OF THERMODYNAMICS 6-PROCESS MATRIX (ΔU = Q + W)
  // ===========================================================================
  Widget _buildChapter4Card() {
    final c = EagleColors.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: c.diagramCardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: c.accentGold.withValues(alpha: 0.45), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeaderBadge(
            badge: '⚡ PHYS 1011 • CH 4 HEAT & THERMODYNAMICS',
            title: _tr(
              'First Law 6-Process Matrix & Expansion Card',
              'Matrix Adeemsota 6n Seera 1ffaa & Dhiitina Ho\'aa',
              'የ1ኛው ሕግ 6 ሂደቶች ማትሪክስ እና የሙቀት መስፋፋት ካርድ',
            ),
          ),
          const SizedBox(height: 12),

          // Tabs
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
              _buildTabPill(
                label: '6 Thermodynamic Processes',
                isSelected: _ch4Tab == 'SIX_PROCESSES',
                onTap: () => setState(() => _ch4Tab = 'SIX_PROCESSES'),
              ),
              const SizedBox(width: 8),
              _buildTabPill(
                label: 'Expansion & Heat',
                isSelected: _ch4Tab == 'HEAT_EXPANSION',
                onTap: () => setState(() => _ch4Tab = 'HEAT_EXPANSION'),
              ),
              const SizedBox(width: 8),
              _buildTabPill(
                label: 'Heat Transfer',
                isSelected: _ch4Tab == 'TRANSFER',
                onTap: () => setState(() => _ch4Tab = 'TRANSFER'),
              ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          if (_ch4Tab == 'SIX_PROCESSES') ...[
            _build6ProcessesSection(),
          ] else if (_ch4Tab == 'HEAT_EXPANSION') ...[
            _buildHeatAndExpansionSection(),
          ] else ...[
            _buildHeatTransferSection(),
          ],
        ],
      ),
    );
  }

  Widget _build6ProcessesSection() {
    final c = EagleColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: c.diagramInnerBg,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: c.accentGold.withValues(alpha: 0.35)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'First Law Equation: ΔU = Q + W_on = Q - W_by',
                  style: TextStyle(color: c.accentGoldText, fontSize: 12.5, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(child: Text('ΔU is a state function!', style: TextStyle(color: c.textSecondary, fontSize: 11))),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Text(
          _tr('Select a Thermodynamic Process to Inspect:', 'Adeemsa qorachuu barbaaddu filadhu:', 'ለመመርመር የቴርሞዳይናሚክስ ሂደቱን ይምረጡ፦'),
          style: TextStyle(color: c.textSecondary, fontSize: 12),
        ),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _buildProcessChip('ISOCHORIC', 'Isochoric (ΔV=0)'),
              _buildProcessChip('ISOBARIC', 'Isobaric (P=const)'),
              _buildProcessChip('ISOTHERMAL', 'Isothermal (ΔT=0)'),
              _buildProcessChip('ADIABATIC', 'Adiabatic (Q=0)'),
              _buildProcessChip('CYCLIC', 'Cyclic (Closed Loop)'),
              _buildProcessChip('ISOLATED', 'Isolated System'),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _buildProcessDetailCard(),
      ],
    );
  }

  Widget _buildProcessChip(String key, String label) {
    final c = EagleColors.of(context);
    final isSelected = _selectedProcess == key;
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: ChoiceChip(
        label: Text(label, style: TextStyle(color: isSelected ? (c.isLight ? Colors.white : Colors.black) : c.textPrimary, fontSize: 11, fontWeight: FontWeight.bold)),
        selected: isSelected,
        selectedColor: c.accentGold,
        backgroundColor: c.diagramInnerBg,
        onSelected: (_) => setState(() => _selectedProcess = key),
      ),
    );
  }

  Widget _buildProcessDetailCard() {
    String title = '';
    String condition = '';
    String workFormula = '';
    String firstLawFormula = '';
    String notes = '';

    switch (_selectedProcess) {
      case 'ISOCHORIC':
        title = '1. Isochoric (Isovolumetric) Process';
        condition = 'Constant Volume: ΔV = 0';
        workFormula = 'W_on = -∫ P dV = 0 J (No boundary work!)';
        firstLawFormula = 'ΔU = Q = n · C_v · ΔT';
        notes = 'All heat absorbed directly increases internal energy and temperature. Since W = 0, Q and ΔU are identical!';
        break;
      case 'ISOBARIC':
        title = '2. Isobaric Process';
        condition = 'Constant Pressure: P = constant';
        workFormula = 'W_on = -P · ΔV = -P · (V_f - V_i)';
        firstLawFormula = 'ΔU = Q + W_on = Q - P · ΔV';
        notes = 'Heat added Q = n · C_p · ΔT. For an ideal gas: C_p - C_v = R (universal gas constant).';
        break;
      case 'ISOTHERMAL':
        title = '3. Isothermal Process';
        condition = 'Constant Temperature: ΔT = 0';
        workFormula = 'W_by = n · R · T · ln(V_f / V_i)  |  W_on = -W_by';
        firstLawFormula = 'ΔU = 0  ⇒  Q = -W_on = W_by';
        notes = 'For ideal gas, U depends ONLY on temperature. Since ΔT = 0, ΔU = 0! All heat absorbed is converted into mechanical work!';
        break;
      case 'ADIABATIC':
        title = '4. Adiabatic Process';
        condition = 'No Heat Transfer: Q = 0 (perfect thermal insulation)';
        workFormula = 'W_on = ΔU  |  W_by = -ΔU';
        firstLawFormula = 'ΔU = W_on = -W_by = (P₁·V₁ - P₂·V₂) / (γ - 1)';
        notes = 'Governed by P·V^γ = constant (where γ = C_p / C_v). Adiabatic expansion cools the gas; compression heats it. In adiabatic free expansion into vacuum: Q = W = ΔU = 0!';
        break;
      case 'CYCLIC':
        title = '5. Cyclic Process (Closed PV Loop)';
        condition = 'System returns to initial state (U_final = U_initial)';
        workFormula = 'W_net = Enclosed geometric area of the PV diagram loop';
        firstLawFormula = 'ΔU = 0  ⇒  Q_net = W_by';
        notes = 'Clockwise cycle: W_net > 0 (heat engine, absorbs heat and produces work). Counterclockwise: W_net < 0 (refrigerator / heat pump).';
        break;
      case 'ISOLATED':
        title = '6. Isolated System';
        condition = 'Zero interaction with environment: Q = 0 and W = 0';
        workFormula = 'W = 0';
        firstLawFormula = 'ΔU = 0  ⇒  U = constant';
        notes = 'The internal energy of an isolated system remains strictly constant over all time (Conservation of Energy).';
        break;
    }

    final c = EagleColors.of(context);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: c.diagramInnerBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: c.accentGold.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(color: c.accentGoldText, fontSize: 13.5, fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          _detailRow('Condition:', condition),
          _detailRow('Work (W):', workFormula),
          _detailRow('First Law Form:', firstLawFormula, isHighlight: true),
          const SizedBox(height: 6),
          Text('📌 $notes', style: TextStyle(color: c.textSecondary, fontSize: 11.5, height: 1.35)),
        ],
      ),
    );
  }

  Widget _buildHeatAndExpansionSection() {
    final c = EagleColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _formulaTile('Zeroth Law Scaling:', 'T_X = T_X,ice + [(T_X,steam - T_X,ice) / 100] · T_C', 'e.g. 50°X to 200°X ⇒ 60°C = 50 + 0.6(150) = 140°X!'),
        _formulaTile('Linear, Areal & Volume:', 'ΔL = α·L₀·ΔT  |  ΔA = 2α·A₀·ΔT  |  ΔV = 3α·V₀·ΔT', 'β = 2α and γ = 3α. If α_A = 3α_B, then β_A = 3β_B!'),
        _formulaTile('Bimetallic Strip Rule:', 'Bends toward metal with SMALLER α when heated', 'Curves with longer metal on outer arc; curls toward larger α when cooled!'),
        _formulaTile('Calorimetry & Latent Heat:', 'Q = m·c·ΔT  |  Q_phase = ± m·L', 'L_f = latent heat of fusion (80 cal/g); L_v = vaporization (540 cal/g)'),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: c.diagramInnerBg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: c.accentDanger.withValues(alpha: 0.5)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('🚨 HU Master Trap: Matter NEVER Contains "Heat"!', style: TextStyle(color: c.accentDanger, fontSize: 12.5, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(
                'Heat (Q) and Work (W) are strictly energy IN TRANSIT across system boundaries. Once inside, energy becomes Internal Energy (U). Lake Alemaya at 10°C contains vastly more internal energy than a boiling cup of tea at 100°C because of its enormous mass!',
                style: TextStyle(color: c.textSecondary, fontSize: 11.5, height: 1.35),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildHeatTransferSection() {
    final c = EagleColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _tr('3 Mechanisms of Heat Transfer (Conduction, Convection, Radiation):', 'Mala Daddarbina Ho\'aa 3n:', '3ቱ የሙቀት ማስተላለፊያ መንገዶች፦'),
          style: TextStyle(color: c.accentGoldText, fontSize: 13, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        _formulaTile('1. Conduction (Solids):', 'dQ / dt = -k · A · (dT / dx)', 'Direct atomic collisions without bulk motion. Mercury is the ONLY liquid metal conductor!'),
        _formulaTile('2. Convection (Fluids):', 'Density-driven buoyant circulation currents', 'Warm fluid expands, becomes less dense, and rises.'),
        _formulaTile('3. Radiation (Vacuum):', 'P = ε · σ · A · T⁴  (Stefan-Boltzmann Law)', 'σ = 5.67 × 10⁻⁸ W/(m²·K⁴); Requires no material medium!'),
        _formulaTile('Inverse-Square Law:', 'I ∝ 1 / d²  ⇒  At 2d, radiant intensity drops to ¼', 'Dull black surfaces are ideal absorbers (ε ≈ 1); shiny silver surfaces reflect (ε ≈ 0)!'),
      ],
    );
  }

  // ===========================================================================
  // CHAPTER 5: OSCILLATIONS, WAVES & OPTICS
  // ===========================================================================
  Widget _buildChapter5Card() {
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
          _buildHeaderBadge(
            badge: '⚡ PHYS 1011 • CH 5 OSCILLATIONS, WAVES & OPTICS',
            title: _tr(
              'SHM, Pendulum, Doppler & Lens Master Card',
              'SHM, Pendulum, Doppler & Lens Master',
              'የSHM፣ ፔንዱለም፣ ዶፕለር እና የሌንስ ማስተር ካርድ',
            ),
          ),
          const SizedBox(height: 12),

          // Tab Switcher
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
              _buildTabPill(
                label: 'SHM & Pendulum',
                isSelected: _ch5Tab == 'SHM_PENDULUM',
                onTap: () => setState(() => _ch5Tab = 'SHM_PENDULUM'),
              ),
              const SizedBox(width: 8),
              _buildTabPill(
                label: 'Waves & Doppler',
                isSelected: _ch5Tab == 'WAVES_DOPPLER',
                onTap: () => setState(() => _ch5Tab = 'WAVES_DOPPLER'),
              ),
              const SizedBox(width: 8),
              _buildTabPill(
                label: 'Optics & Lenses',
                isSelected: _ch5Tab == 'LENSES',
                onTap: () => setState(() => _ch5Tab = 'LENSES'),
              ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          if (_ch5Tab == 'SHM_PENDULUM') ...[
            _buildSHMAndPendulumSection(),
          ] else if (_ch5Tab == 'WAVES_DOPPLER') ...[
            _buildWavesAndDopplerSection(),
          ] else ...[
            _buildOpticsAndLensesSection(),
          ],
        ],
      ),
    );
  }

  Widget _buildSHMAndPendulumSection() {
    final c = EagleColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _tr('Simple Harmonic Motion & Pendulum Master Formulas:', 'Seerota SHM fi Pendulum:', 'የSHM እና የፔንዱለም ዋና ቀመሮች፦'),
          style: TextStyle(color: c.accentPurple, fontSize: 13, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        _formulaTile('SHM Kinematics:', 'x(t) = A cos(ωt + φ)  |  v_max = ωA (at x=0)  |  a_max = ω²A (at x=±A)', 'Crucial: a = -ω²x means x⃗ and a⃗ are ALWAYS in opposite directions!'),
        _formulaTile('Mass-Spring Oscillator:', 'T = 2π √(m / k)  |  ω = √(k / m)  |  E = ½ k A² = const', 'Period T depends on mass m and spring constant k; independent of g!'),
        _formulaTile('Simple Pendulum:', 'T = 2π √(L / g)  |  T vs. √L slope = 2π / √g', 'Independent of mass! Wood, steel, or lead bobs swing with IDENTICAL period!'),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: c.diagramInnerBg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: c.accentGold.withValues(alpha: 0.4)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('⚠️ HU Exam Traps (Moon & Temperature):', style: TextStyle(color: c.accentGoldText, fontSize: 12.5, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(
                '• Pendulum on the Moon: Since g_moon = g/6, T_moon = √6 · T_earth ≈ 2.45 T_earth (swings 2.45× slower!)\n'
                '• Temperature on Clock: Rising temperature thermally expands pendulum rod (L increases) ⇒ period T increases ⇒ clock takes more time per tick and RUNS SLOW (loses time)!',
                style: TextStyle(color: c.textSecondary, fontSize: 11.5, height: 1.35),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildWavesAndDopplerSection() {
    final c = EagleColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _tr('Wave Motion & Doppler Effect Master Equations:', 'Sochii Dambalii & Doppler Effect:', 'የሞገድ እንቅስቃሴ እና የዶፕለር ኢፌክት ቀመሮች፦'),
          style: TextStyle(color: c.accentCyan, fontSize: 13, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        _formulaTile('Wave Speed & Relation:', 'v = f · λ = λ / T', 'Sound is mechanical longitudinal; Light is electromagnetic transverse (c = 3.0×10⁸ m/s).'),
        _formulaTile('Wave Refraction Rule:', 'v_deep > v_shallow (water)  |  v_warm > v_cold (sound in air)', 'Sound refracts downward over cool lakes at night, carrying voices far across water!'),
        _formulaTile('Resonance Condition:', 'f_driving = f_natural (f_d = f_0)', 'Maximum rate of energy transfer; builds maximum oscillation amplitude!'),
        _formulaTile('Doppler Effect Master:', 'f_o = f_s [(v ± v_o) / (v ∓ v_s)]', 'Upper signs (+v_o, -v_s) for motion TOWARD (f_o > f_s); Lower signs (-v_o, +v_s) for AWAY!'),
      ],
    );
  }

  Widget _buildOpticsAndLensesSection() {
    final c = EagleColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _formulaTile('Plane Flat Mirror:', 's_i = -s_o  |  Magnification M = +1', 'ALWAYS forms a Virtual, Erect, Same-Size image behind mirror.'),
        _formulaTile('Concave (Diverging) Lens:', 'f < 0  |  1/s_i = 1/f - 1/s_o < 0', 'ALWAYS forms a Virtual, Erect, Diminished image for all real objects!'),
        const SizedBox(height: 8),
        Text(
          _tr('Convex (Converging) Lens Image Table (Table 5.1):', 'Gabatee Fakkii Convex Lens (Gabatee 5.1):', 'የኮንቬክስ ሌንስ ምስል አፈጣጠር ሠንጠረዥ (ሠንጠረዥ 5.1)፦'),
          style: TextStyle(color: c.accentPurple, fontSize: 12.5, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 6),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _buildLensChip('BEYOND_2F', 'Beyond 2F₁ (s_o > 2f)'),
              _buildLensChip('AT_2F', 'At 2F₁ (s_o = 2f)'),
              _buildLensChip('BETWEEN_F_2F', 'Between F₁ & 2F₁'),
              _buildLensChip('INSIDE_F', 'Inside F₁ (s_o < f)'),
            ],
          ),
        ),
        const SizedBox(height: 10),
        _buildLensDetailCard(),
      ],
    );
  }

  Widget _buildLensChip(String key, String label) {
    final c = EagleColors.of(context);
    final isSel = _selectedLensPos == key;
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: ChoiceChip(
        label: Text(label, style: TextStyle(color: isSel ? Colors.white : c.textPrimary, fontSize: 11, fontWeight: FontWeight.bold)),
        selected: isSel,
        selectedColor: c.accentPurple,
        backgroundColor: c.diagramInnerBg,
        onSelected: (_) => setState(() => _selectedLensPos = key),
      ),
    );
  }

  Widget _buildLensDetailCard() {
    final c = EagleColors.of(context);
    String imagePos = '';
    String nature = '';
    String size = '';
    String app = '';

    switch (_selectedLensPos) {
      case 'BEYOND_2F':
        imagePos = 'Between F₂ and 2F₂ (f < s_i < 2f)';
        nature = 'Real and Inverted';
        size = 'Diminished (|M| < 1)';
        app = 'Camera, Human Eye';
        break;
      case 'AT_2F':
        imagePos = 'Exactly at 2F₂ (s_i = 2f)';
        nature = 'Real and Inverted';
        size = 'Same Size (|M| = 1.0)';
        app = 'Photocopier (1:1 copy)';
        break;
      case 'BETWEEN_F_2F':
        imagePos = 'Beyond 2F₂ (s_i > 2f)';
        nature = 'Real and Inverted';
        size = 'Enlarged / Magnified (|M| > 1)';
        app = 'Projector, Microscope Objective';
        break;
      case 'INSIDE_F':
        imagePos = 'Same side as object (s_i < 0)';
        nature = 'Virtual and Erect (Upright)';
        size = 'Magnified (M > +1)';
        app = 'Simple Magnifying Glass, Eyepiece';
        break;
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: c.diagramInnerBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: c.accentPurple.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _detailRow('Image Position:', imagePos),
          _detailRow('Nature / Orientation:', nature, isHighlight: true),
          _detailRow('Image Size:', size),
          _detailRow('Typical Application:', app),
        ],
      ),
    );
  }

  // ===========================================================================
  // CHAPTER 6: ELECTROMAGNETISM & ELECTRONICS
  // ===========================================================================
  Widget _buildChapter6Card() {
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
          _buildHeaderBadge(
            badge: '⚡ PHYS 1011 • CH 6 ELECTROMAGNETISM & ELECTRONICS',
            title: _tr(
              'Circuit Laws, Induction & Semiconductor Matrix',
              'Seerota Sararaa, Induction & Semiconductor',
              'የሰርኪዩት ሕጎች፣ ኢንዳክሽንና ሴሚኮንዳክተር ማትሪክስ',
            ),
          ),
          const SizedBox(height: 12),

          // Tabs
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
              _buildTabPill(
                label: 'Circuits & Kirchhoff',
                isSelected: _ch6Tab == 'ELECTROSTATICS',
                onTap: () => setState(() => _ch6Tab = 'ELECTROSTATICS'),
              ),
              const SizedBox(width: 8),
              _buildTabPill(
                label: 'Magnetism & Faraday',
                isSelected: _ch6Tab == 'MAGNETISM_FARADAY',
                onTap: () => setState(() => _ch6Tab = 'MAGNETISM_FARADAY'),
              ),
              const SizedBox(width: 8),
              _buildTabPill(
                label: 'Semiconductors & Logic',
                isSelected: _ch6Tab == 'SEMICONDUCTORS',
                onTap: () => setState(() => _ch6Tab = 'SEMICONDUCTORS'),
              ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          if (_ch6Tab == 'ELECTROSTATICS') ...[
            _buildCircuitsAndKirchhoffSection(),
          ] else if (_ch6Tab == 'MAGNETISM_FARADAY') ...[
            _buildMagnetismAndFaradaySection(),
          ] else ...[
            _buildSemiconductorsAndLogicSection(),
          ],
        ],
      ),
    );
  }

  Widget _buildCircuitsAndKirchhoffSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _formulaTile('Coulomb\'s Law:', 'F = k · |q₁ · q₂| / r²', 'k = 8.99 × 10⁹ N·m²/C²; Like charges repel, opposite attract.'),
        _formulaTile('Electric Field & Potential:', 'E = F / q₀ = V / d  |  U = q · V  |  I = Δq / Δt', 'Parallel plates: E = V/d (uniform field). 1 A = 6.24 × 10¹⁸ electrons/s.'),
        _formulaTile('Kirchhoff\'s 1st Rule (Junction):', '∑ I_in = ∑ I_out  (or ∑ I = 0)', 'Direct consequence of CONSERVATION OF ELECTRIC CHARGE!'),
        _formulaTile('Kirchhoff\'s 2nd Rule (Loop):', '∑ ΔV = 0 around any closed mesh', 'Direct consequence of CONSERVATION OF ENERGY!'),
      ],
    );
  }

  Widget _buildMagnetismAndFaradaySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _formulaTile('Magnetic Lorentz Force:', 'F_B = q · v · B · sinθ', 'F_B is maximum when θ = 90°; Zero when moving parallel (θ = 0°)!'),
        _formulaTile('Cyclotron Radius & Speed:', 'r = (m · v) / (q · B)  ⇒  v = (q · B · r) / m', 'Centripetal force equals magnetic force (m v² / r = q v B).'),
        _formulaTile('Magnetic Flux & Parallel Trap:', 'Φ = B · A · cosθ  (in Weber, Wb)', '⚠️ Trap: When B is PARALLEL to loop plane, θ = 90° ⇒ Φ = 0 Wb!'),
        _formulaTile('Faraday\'s & Lenz\'s Laws:', 'ε = -N · (ΔΦ / Δt)', 'Induced emf depends on RATE OF CHANGE of flux. Stationary coil in B has ε = 0 V!'),
      ],
    );
  }

  Widget _buildSemiconductorsAndLogicSection() {
    final c = EagleColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _formulaTile('Energy Band Gaps:', 'Conductor: E_g = 0  |  Semiconductor: E_g < 3 eV  |  Insulator: E_g > 3 eV', 'Silicon E_g = 1.1 eV; Diamond E_g ≈ 6 eV. Metals have dR/dT > 0; Semiconductors have dR/dT < 0!'),
        _formulaTile('N-Type vs. P-Type Doping:', 'N-type: Group V donors (As, Sb) | P-type: Group III acceptors (B, In)', 'Both N-type and P-type remain 100% electrically NEUTRAL overall!'),
        _formulaTile('P-N Junction & Transistor:', 'Barrier: 0.7 V (Si), 0.3 V (Ge) | I_E = I_B + I_C | β = I_C / I_B', 'Common Emitter (CE) amplifier has 180° phase inversion!'),
        const SizedBox(height: 8),
        Text('Digital Logic Gate Inspector:', style: TextStyle(color: c.accentSuccess, fontSize: 12.5, fontWeight: FontWeight.bold)),
        const SizedBox(height: 6),
        Row(
          children: ['AND', 'OR', 'NOT', 'NAND'].map((gate) {
            final isSel = _selectedGate == gate;
            return Padding(
              padding: const EdgeInsets.only(right: 6),
              child: ChoiceChip(
                label: Text(gate, style: TextStyle(color: isSel ? (c.isLight ? Colors.white : Colors.black) : c.textPrimary, fontSize: 11, fontWeight: FontWeight.bold)),
                selected: isSel,
                selectedColor: c.accentSuccess,
                backgroundColor: c.diagramInnerBg,
                onSelected: (_) => setState(() => _selectedGate = gate),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: c.diagramInnerBg, borderRadius: BorderRadius.circular(10), border: Border.all(color: c.borderSubtle)),
          child: Text(
            _selectedGate == 'AND'
                ? '🟢 AND Gate: Y = A · B. Output is 1 ONLY when both A=1 and B=1 (1·0=0, 1·1=1).'
                : (_selectedGate == 'OR'
                    ? '🟢 OR Gate: Y = A + B. Output is 1 if either A=1 or B=1 (0+1=1, 0+0=0).'
                    : (_selectedGate == 'NOT'
                        ? '🟢 NOT Gate (Inverter): Y = Ā. Inverts input (0 → 1, 1 → 0).'
                        : '🟢 NAND Gate: Y = (A · B)̄. Universal gate; output is 0 ONLY when both inputs are 1.')),
            style: TextStyle(color: c.accentSuccess, fontSize: 11.5, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }

  // ===========================================================================
  // CHAPTER 7: CROSS-CUTTING APPLICATIONS OF PHYSICS
  // ===========================================================================
  Widget _buildChapter7Card() {
    final c = EagleColors.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: c.diagramCardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: c.accentPink.withValues(alpha: 0.45), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeaderBadge(
            badge: '⚡ PHYS 1011 • CH 7 CROSS-CUTTING APPLICATIONS',
            title: _tr(
              'Agrophysics, Energy & Medical Imaging Card',
              'Agrophysics, Annisaa & Yaala Suuraa',
              'የአግሮፊዚክስ፣ ታዳሽ ኃይል እና የህክምና ምስል ማስተር ካርድ',
            ),
          ),
          const SizedBox(height: 12),

          // Tabs
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
              _buildTabPill(
                label: 'Agrophysics & Soil',
                isSelected: _ch7Tab == 'SOIL_PHYSICS',
                onTap: () => setState(() => _ch7Tab = 'SOIL_PHYSICS'),
              ),
              const SizedBox(width: 8),
              _buildTabPill(
                label: 'Motors & Energy',
                isSelected: _ch7Tab == 'MOTORS_ENERGY',
                onTap: () => setState(() => _ch7Tab = 'MOTORS_ENERGY'),
              ),
              const SizedBox(width: 8),
              _buildTabPill(
                label: 'Radiation & Medicine',
                isSelected: _ch7Tab == 'RADIATION_MEDICINE',
                onTap: () => setState(() => _ch7Tab = 'RADIATION_MEDICINE'),
              ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          if (_ch7Tab == 'SOIL_PHYSICS') ...[
            _buildAgrophysicsSection(),
          ] else if (_ch7Tab == 'MOTORS_ENERGY') ...[
            _buildMotorsAndEnergySection(),
          ] else ...[
            _buildRadiationAndMedicineSection(),
          ],
        ],
      ),
    );
  }

  Widget _buildAgrophysicsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _formulaTile('3-Phase Soil Volume Composition:', '50% Solid (45% mineral + 5% organic) | 25% Water | 25% Air', 'Total porosity = 50%. Compaction drops air porosity < 10%, causing root hypoxia!'),
        _formulaTile('The Fertilizer Myth:', 'Nutrients alone cannot compensate for poor soil physics!', 'Compacted or waterlogged soil prevents root respiration and nutrient uptake.'),
        _formulaTile('4×3 Soil Physics Parameters:', '4 Densities (ρ_s, ρ_b, SG, v) | 4 Porosities (f, f_a, e, a_r) | 4 Moistures (w, θ, θ_r, S)', 'Core indices defining soil physical quality and irrigation requirements.'),
        _formulaTile('Surface Energy Balance:', '0 = R_n + G + LE + H  (or R_n = G + H + LE)', 'R_n = Net radiation, G = Ground heat flux, LE = Evaporation, H = Sensible heat to air.'),
      ],
    );
  }

  Widget _buildMotorsAndEnergySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _formulaTile('DC Motor vs. Generator:', 'Motor: Electrical → Mechanical | Generator: Mechanical → Electrical', 'Motor operates on Lorentz force (I L × B); Generator on Faraday induction (dΦ/dt).'),
        _formulaTile('4 Induced Voltage Factors:', 'ε = B · L · v · sinθ', 'Depends on: (1) Field strength B, (2) Angle θ, (3) Velocity v, (4) Conductor length L.'),
        _formulaTile('Hydroelectric Power:', 'P = η · ρ · Q · g · h', 'Converts Gravitational PE (mgh) → Kinetic Energy → Turbine → Electricity.'),
        _formulaTile('Wind Power Cubic Law:', 'P = ½ ρ A v³  (Power ∝ v³)', '⚠️ Doubling wind speed multiplies power by 2³ = 8 times!'),
      ],
    );
  }

  Widget _buildRadiationAndMedicineSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _formulaTile('Ionizing vs. Non-Ionizing Threshold:', 'Threshold E ≈ 10–12 eV', 'Non-ionizing (radio, microwave, light) warms molecules; Ionizing (UV-C, X-ray, γ) breaks DNA!'),
        _formulaTile('Direct vs. Indirect Ionization:', 'Direct: Fast charged particles (e⁻, p, α) | Indirect: Uncharged (X-rays, γ, neutrons)', 'Indirect photons liberate secondary electrons via photoelectric/Compton interactions.'),
        _formulaTile('Medical Imaging Safety:', 'X-ray / CT: Ionizing (bone) | MRI: Non-ionizing (protons NMR, soft tissue) | Ultrasound: Non-ionizing acoustic waves', 'MRI and Ultrasound deliver zero ionizing radiation and are 100% safe!'),
        _formulaTile('Radiocarbon (C-14) Dating:', 'N(t) = N₀ · (½)^(t / 5730)', '25% C-14 remaining corresponds to exactly 2 half-lives = 2 × 5,730 = 11,460 years old!'),
      ],
    );
  }

  // ===========================================================================
  // UI HELPER WIDGETS
  // ===========================================================================
  Widget _buildHeaderBadge({required String badge, required String title}) {
    final c = EagleColors.of(context);
    return Row(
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
              badge,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: c.accentCyan, fontSize: 10, fontWeight: FontWeight.bold),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            title,
            style: TextStyle(color: c.textPrimary, fontSize: 13.5, fontWeight: FontWeight.bold),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildTabPill({required String label, required bool isSelected, required VoidCallback onTap}) {
    final c = EagleColors.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? c.accentCyan : c.diagramInnerBg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: isSelected ? c.accentCyan : c.borderSubtle),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? (c.isLight ? Colors.white : Colors.black) : c.textSecondary,
            fontSize: 11,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _formulaTile(String title, String formula, String subtitle) {
    final c = EagleColors.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: c.diagramInnerBg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: c.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(color: c.textSecondary, fontSize: 11, fontWeight: FontWeight.w600)),
          const SizedBox(height: 3),
          Text(formula, style: TextStyle(color: c.accentCyan, fontSize: 12.5, fontWeight: FontWeight.bold, fontFamily: 'monospace')),
          const SizedBox(height: 2),
          Text(subtitle, style: TextStyle(color: c.textMuted, fontSize: 10.5, fontStyle: FontStyle.italic)),
        ],
      ),
    );
  }

  Widget _detailRow(String label, String value, {bool isHighlight = false}) {
    final c = EagleColors.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$label ', style: TextStyle(color: c.textMuted, fontSize: 11.5, fontWeight: FontWeight.w600)),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                color: isHighlight ? c.accentSuccess : c.textPrimary,
                fontSize: 11.5,
                fontWeight: isHighlight ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _bulletPoint(String text) {
    final c = EagleColors.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 3),
      child: Text(text, style: TextStyle(color: c.textSecondary, fontSize: 11.5, height: 1.35)),
    );
  }

  Widget _tableCell(String text, {bool isHeader = false, bool isCode = false, Color? color}) {
    final c = EagleColors.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
      child: Text(
        text,
        style: TextStyle(
          color: color ?? (isHeader ? c.textPrimary : c.textSecondary),
          fontSize: isHeader ? 11 : 10.5,
          fontWeight: isHeader ? FontWeight.bold : (isCode ? FontWeight.w600 : FontWeight.normal),
          fontFamily: isCode ? 'monospace' : null,
        ),
      ),
    );
  }
}
