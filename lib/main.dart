import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

const blue = Color(0xFF3549D8);
const ink = Color(0xFF111218);
const paleBlue = Color(0xFFF2F5FF);
const line = Color(0xFFE5E5E8);
const grey = Color(0xFFBFC1C7);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  runApp(GymAssistantApp(prefs: prefs));
}

class GymAssistantApp extends StatelessWidget {
  const GymAssistantApp({super.key, required this.prefs});
  final SharedPreferences prefs;

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Gym Assistant',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          brightness: Brightness.light,
          scaffoldBackgroundColor: Colors.white,
          colorScheme: ColorScheme.fromSeed(seedColor: blue, brightness: Brightness.light),
          fontFamily: 'Roboto',
        ),
        home: OnboardingFlow(prefs: prefs),
      );
}

class OnboardingFlow extends StatefulWidget {
  const OnboardingFlow({super.key, required this.prefs});
  final SharedPreferences prefs;

  @override
  State<OnboardingFlow> createState() => _OnboardingFlowState();
}

class _OnboardingFlowState extends State<OnboardingFlow> {
  final PageController _controller = PageController();
  int _page = 0;
  String _gender = 'Male';
  String? _goal;
  final Set<String> _areas = <String>{};

  static const goals = <_GoalOption>[
    _GoalOption('Get Stronger', Icons.bolt_outlined),
    _GoalOption('Build Muscle Mass', Icons.fitness_center_outlined),
    _GoalOption('Get Lean and Defined', Icons.accessibility_new_rounded),
    _GoalOption('Reduce Bodyweight', Icons.monitor_weight_outlined),
    _GoalOption('Improve Health and Wellness', Icons.favorite_border_rounded),
    _GoalOption('Boost Sports Performance', Icons.speed_rounded),
  ];

  static const areas = <String>[
    'Back', 'Shoulder', 'Arm', 'Chest', 'Abs', 'Butt', 'Leg', 'Full Body',
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _goTo(int value) {
    setState(() => _page = value);
    _controller.animateToPage(value, duration: const Duration(milliseconds: 260), curve: Curves.easeOutCubic);
  }

  void _toggleArea(String value) {
    setState(() {
      if (value == 'Full Body') {
        if (_areas.contains('Full Body')) {
          _areas.clear();
        } else {
          _areas
            ..clear()
            ..add('Full Body');
        }
      } else {
        _areas.remove('Full Body');
        if (_areas.contains(value)) {
          _areas.remove(value);
        } else {
          _areas.add(value);
        }
      }
    });
  }

  Future<void> _finishSelection() async {
    await widget.prefs.setString('gender', _gender);
    await widget.prefs.setString('main_goal', _goal ?? '');
    await widget.prefs.setStringList('focus_areas', _areas.toList());
    if (!mounted) return;
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Selections saved'),
        content: const Text('The first three Gym Assistant setup steps are complete. The next screen will be added after you share its design.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _ProgressHeader(
              page: _page,
              onBack: _page == 0 ? null : () => _goTo(_page - 1),
            ),
            Expanded(
              child: PageView(
                controller: _controller,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  _GenderPage(
                    selected: _gender,
                    onChanged: (value) => setState(() => _gender = value),
                  ),
                  _GoalPage(
                    options: goals,
                    selected: _goal,
                    onChanged: (value) => setState(() => _goal = value),
                  ),
                  _AreaPage(
                    options: areas,
                    selected: _areas,
                    onToggle: _toggleArea,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(24, 10, 24, bottom > 0 ? 8 : 18),
          child: SizedBox(
            height: 58,
            child: FilledButton(
              onPressed: _page == 1 && _goal == null
                  ? null
                  : _page == 2 && _areas.isEmpty
                      ? null
                      : _page == 2
                          ? _finishSelection
                          : () => _goTo(_page + 1),
              style: FilledButton.styleFrom(
                backgroundColor: blue,
                disabledBackgroundColor: const Color(0xFF3549D8),
                disabledForegroundColor: const Color(0xFFB8C1FF),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
                textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
              ),
              child: const Text('Next'),
            ),
          ),
        ),
      ),
    );
  }
}

class _ProgressHeader extends StatelessWidget {
  const _ProgressHeader({required this.page, required this.onBack});
  final int page;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 64,
      child: Row(
        children: [
          SizedBox(
            width: 72,
            child: onBack == null
                ? const SizedBox.shrink()
                : IconButton(
                    onPressed: onBack,
                    icon: const Icon(Icons.arrow_back, color: Colors.black, size: 29),
                  ),
          ),
          Expanded(
            child: Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: SizedBox(
                  width: 270,
                  height: 9,
                  child: Stack(
                    children: [
                      Container(color: const Color(0xFFEAEAEA)),
                      FractionallySizedBox(
                        widthFactor: (page + 1) / 3,
                        child: Container(
                          decoration: BoxDecoration(color: blue, borderRadius: BorderRadius.circular(20)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 72),
        ],
      ),
    );
  }
}

class _GenderPage extends StatelessWidget {
  const _GenderPage({required this.selected, required this.onChanged});
  final String selected;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 18),
      child: Column(
        children: [
          const Text(
            "What's your gender?",
            textAlign: TextAlign.center,
            style: TextStyle(color: ink, fontSize: 30, fontWeight: FontWeight.w900, height: 1.2),
          ),
          const SizedBox(height: 28),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
            decoration: BoxDecoration(color: const Color(0xFFF2F3FF), borderRadius: BorderRadius.circular(18)),
            child: const Row(
              children: [
                Icon(Icons.smart_toy_rounded, color: blue, size: 34),
                SizedBox(width: 14),
                Expanded(
                  child: Text(
                    'Knowing your gender can help us tailor the intensity for you based on different training needs.',
                    style: TextStyle(color: ink, fontSize: 15, height: 1.35, fontWeight: FontWeight.w500),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _GenderCard(
                    label: 'Male',
                    asset: 'assets/images/gender_male.jpg',
                    selected: selected == 'Male',
                    onTap: () => onChanged('Male'),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _GenderCard(
                    label: 'Female',
                    asset: 'assets/images/gender_female.jpg',
                    selected: selected == 'Female',
                    onTap: () => onChanged('Female'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GenderCard extends StatelessWidget {
  const _GenderCard({required this.label, required this.asset, required this.selected, required this.onTap});
  final String label, asset;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFF4F8FF) : Colors.white,
          border: Border.all(color: selected ? const Color(0xFF1475E8) : const Color(0xFFE6E6E8), width: selected ? 2.2 : 1),
          borderRadius: BorderRadius.circular(20),
          boxShadow: const [BoxShadow(color: Color(0x18000000), blurRadius: 5, offset: Offset(0, 3))],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(6, 4, 6, 0),
                child: Image.asset(asset, fit: BoxFit.contain, alignment: Alignment.bottomCenter),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 10, 8, 22),
              child: Text(label, style: const TextStyle(color: ink, fontSize: 22, fontWeight: FontWeight.w900)),
            ),
          ],
        ),
      ),
    );
  }
}

class _GoalOption {
  const _GoalOption(this.label, this.icon);
  final String label;
  final IconData icon;
}

class _GoalPage extends StatelessWidget {
  const _GoalPage({required this.options, required this.selected, required this.onChanged});
  final List<_GoalOption> options;
  final String? selected;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 8, 22, 16),
      child: Column(
        children: [
          const Text(
            "What's your main goal?",
            textAlign: TextAlign.center,
            style: TextStyle(color: ink, fontSize: 30, fontWeight: FontWeight.w900, height: 1.2),
          ),
          const SizedBox(height: 30),
          Expanded(
            child: ListView.separated(
              itemCount: options.length,
              separatorBuilder: (_, __) => const SizedBox(height: 14),
              itemBuilder: (context, index) {
                final option = options[index];
                final isSelected = selected == option.label;
                return InkWell(
                  borderRadius: BorderRadius.circular(17),
                  onTap: () => onChanged(option.label),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 140),
                    height: 82,
                    padding: const EdgeInsets.symmetric(horizontal: 26),
                    decoration: BoxDecoration(
                      color: isSelected ? paleBlue : Colors.white,
                      borderRadius: BorderRadius.circular(17),
                      border: Border.all(color: isSelected ? blue : line, width: isSelected ? 2 : 1),
                      boxShadow: const [BoxShadow(color: Color(0x10000000), blurRadius: 3, offset: Offset(0, 2))],
                    ),
                    child: Row(
                      children: [
                        Icon(option.icon, color: Colors.black, size: 30),
                        const SizedBox(width: 24),
                        Expanded(child: Text(option.label, style: const TextStyle(color: ink, fontSize: 19, fontWeight: FontWeight.w800))),
                        if (isSelected) const Icon(Icons.check_circle, color: blue),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _AreaPage extends StatelessWidget {
  const _AreaPage({required this.options, required this.selected, required this.onToggle});
  final List<String> options;
  final Set<String> selected;
  final ValueChanged<String> onToggle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
      child: Column(
        children: [
          const Text(
            'Select the areas you want to focus on',
            textAlign: TextAlign.center,
            style: TextStyle(color: ink, fontSize: 28, fontWeight: FontWeight.w900, height: 1.2),
          ),
          const SizedBox(height: 18),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 10,
            runSpacing: 10,
            children: options.map((area) {
              final isSelected = selected.contains(area) || (area != 'Full Body' && selected.contains('Full Body'));
              return ChoiceChip(
                label: Text(area),
                selected: isSelected,
                showCheckmark: false,
                backgroundColor: Colors.white,
                selectedColor: blue,
                side: BorderSide(color: isSelected ? blue : const Color(0xFFDCDDE1)),
                shape: const StadiumBorder(),
                labelStyle: TextStyle(
                  color: isSelected ? Colors.white : ink,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
                padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
                onSelected: (_) => onToggle(area),
              );
            }).toList(),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(child: CustomPaint(size: const Size(165, 420), painter: _BodyFigurePainter(selected: selected, backView: false))),
                Expanded(child: CustomPaint(size: const Size(165, 420), painter: _BodyFigurePainter(selected: selected, backView: true))),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BodyFigurePainter extends CustomPainter {
  const _BodyFigurePainter({required this.selected, required this.backView});
  final Set<String> selected;
  final bool backView;

  bool active(String name) => selected.contains('Full Body') || selected.contains(name);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 165, size.height / 420);

    final base = Paint()..color = grey;
    final accent = Paint()..color = blue.withValues(alpha: .95);
    final pale = Paint()..color = const Color(0xFF8797FF);
    final lineBase = Paint()
      ..color = grey
      ..strokeWidth = 19
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final lineAccent = Paint()
      ..color = blue
      ..strokeWidth = 13
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    void segment(Offset a, Offset b, double width, Paint paint) {
      final p = Paint()..color = paint.color..strokeWidth = width..strokeCap = StrokeCap.round..style = PaintingStyle.stroke;
      canvas.drawLine(a, b, p);
    }

    // Base human silhouette: head, torso, arms and legs.
    canvas.drawOval(const Rect.fromLTWH(64, 8, 37, 44), base);
    canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(72, 44, 21, 32), const Radius.circular(7)), base);

    final torso = Path()
      ..moveTo(61, 65)
      ..quadraticBezierTo(82, 55, 104, 65)
      ..lineTo(120, 91)
      ..lineTo(109, 161)
      ..lineTo(101, 190)
      ..lineTo(64, 190)
      ..lineTo(55, 160)
      ..lineTo(44, 91)
      ..close();
    canvas.drawPath(torso, base);

    segment(const Offset(49, 78), const Offset(27, 132), 21, lineBase);
    segment(const Offset(27, 132), const Offset(19, 190), 15, lineBase);
    segment(const Offset(116, 78), const Offset(138, 132), 21, lineBase);
    segment(const Offset(138, 132), const Offset(146, 190), 15, lineBase);
    canvas.drawOval(const Rect.fromLTWH(7, 183, 22, 26), base);
    canvas.drawOval(const Rect.fromLTWH(136, 183, 22, 26), base);

    segment(const Offset(69, 178), const Offset(62, 267), 27, lineBase);
    segment(const Offset(62, 267), const Offset(57, 367), 20, lineBase);
    segment(const Offset(96, 178), const Offset(103, 267), 27, lineBase);
    segment(const Offset(103, 267), const Offset(108, 367), 20, lineBase);
    canvas.drawOval(const Rect.fromLTWH(42, 359, 27, 35), base);
    canvas.drawOval(const Rect.fromLTWH(97, 359, 27, 35), base);

    // Selected muscle groups are highlighted in blue, matching the reference screen.
    if (active('Shoulder')) {
      canvas.drawOval(const Rect.fromLTWH(39, 65, 31, 34), accent);
      canvas.drawOval(const Rect.fromLTWH(96, 65, 31, 34), accent);
    }
    if (active('Arm')) {
      segment(const Offset(48, 86), const Offset(27, 132), 15, lineAccent);
      segment(const Offset(27, 132), const Offset(20, 185), 11, lineAccent);
      segment(const Offset(117, 86), const Offset(138, 132), 15, lineAccent);
      segment(const Offset(138, 132), const Offset(145, 185), 11, lineAccent);
    }
    if (backView && active('Back')) {
      canvas.drawOval(const Rect.fromLTWH(52, 76, 61, 80), accent);
      canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(68, 138, 30, 47), const Radius.circular(14)), pale);
    }
    if (!backView && active('Chest')) {
      canvas.drawOval(const Rect.fromLTWH(53, 83, 31, 38), accent);
      canvas.drawOval(const Rect.fromLTWH(82, 83, 31, 38), accent);
    }
    if (!backView && active('Abs')) {
      canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(68, 119, 29, 57), const Radius.circular(11)), accent);
      for (int i = 0; i < 3; i++) {
        segment(Offset(71, 132 + i * 13), Offset(94, 132 + i * 13), 2.2, Paint()..color = Colors.white.withValues(alpha: .85));
      }
    }
    if (backView && active('Butt')) {
      canvas.drawOval(const Rect.fromLTWH(54, 161, 31, 38), accent);
      canvas.drawOval(const Rect.fromLTWH(82, 161, 31, 38), accent);
    }
    if (active('Leg')) {
      segment(const Offset(68, 190), const Offset(62, 267), 20, accent);
      segment(const Offset(62, 267), const Offset(57, 361), 14, pale);
      segment(const Offset(97, 190), const Offset(103, 267), 20, accent);
      segment(const Offset(103, 267), const Offset(108, 361), 14, pale);
    }
    if (selected.contains('Full Body')) {
      // Full-body emphasis adds a blue wash to the torso and the remaining muscle groups.
      final fullTorso = Path()
        ..moveTo(61, 65)..quadraticBezierTo(82, 55, 104, 65)
        ..lineTo(120, 91)..lineTo(109, 161)..lineTo(101, 190)
        ..lineTo(64, 190)..lineTo(55, 160)..lineTo(44, 91)..close();
      canvas.drawPath(fullTorso, Paint()..color = blue.withValues(alpha: .72));
      canvas.drawOval(const Rect.fromLTWH(39, 65, 31, 34), accent);
      canvas.drawOval(const Rect.fromLTWH(96, 65, 31, 34), accent);
      segment(const Offset(48, 86), const Offset(27, 132), 15, lineAccent);
      segment(const Offset(27, 132), const Offset(20, 185), 11, lineAccent);
      segment(const Offset(117, 86), const Offset(138, 132), 15, lineAccent);
      segment(const Offset(138, 132), const Offset(145, 185), 11, lineAccent);
      segment(const Offset(68, 190), const Offset(62, 267), 20, accent);
      segment(const Offset(62, 267), const Offset(57, 361), 14, pale);
      segment(const Offset(97, 190), const Offset(103, 267), 20, accent);
      segment(const Offset(103, 267), const Offset(108, 361), 14, pale);
    }

    // Thin central detail lines keep the anatomy readable.
    final detail = Paint()
      ..color = Colors.white.withValues(alpha: .9)
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    if (!backView) {
      canvas.drawLine(const Offset(82, 90), const Offset(82, 178), detail);
    } else {
      canvas.drawLine(const Offset(82, 70), const Offset(82, 180), detail);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _BodyFigurePainter oldDelegate) =>
      oldDelegate.backView != backView || oldDelegate.selected.length != selected.length || !oldDelegate.selected.containsAll(selected);
}
