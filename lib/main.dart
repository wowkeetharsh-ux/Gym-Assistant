import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:shared_preferences/shared_preferences.dart';

const lime = Color(0xFFC7F36B);
const ink = Color(0xFF11130F);
const panel = Color(0xFF1B1E18);
const muted = Color(0xFF9CA394);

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
      brightness: Brightness.dark,
      scaffoldBackgroundColor: ink,
      colorScheme: ColorScheme.fromSeed(seedColor: lime, brightness: Brightness.dark),
      useMaterial3: true,
      cardTheme: CardThemeData(color: panel, elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))),
    ),
    home: prefs.getBool('setup_done') == true ? MainShell(prefs: prefs) : SetupPage(prefs: prefs),
  );
}

class SetupPage extends StatefulWidget {
  const SetupPage({super.key, required this.prefs});
  final SharedPreferences prefs;
  @override
  State<SetupPage> createState() => _SetupPageState();
}

class _SetupPageState extends State<SetupPage> {
  String goal = 'Six-pack / Abs';
  String level = 'Beginner';
  String equipment = 'Home / no equipment';
  String unit = 'kg';
  int days = 4;

  Future<void> save() async {
    await widget.prefs.setString('goal', goal);
    await widget.prefs.setString('level', level);
    await widget.prefs.setString('equipment', equipment);
    await widget.prefs.setString('unit', unit);
    await widget.prefs.setInt('days', days);
    await widget.prefs.setBool('setup_done', true);
    if (!mounted) return;
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => MainShell(prefs: widget.prefs)));
  }

  Widget select(String title, String value, List<String> options, ValueChanged<String> change) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
      const SizedBox(height: 7),
      DropdownButtonFormField<String>(
        value: value,
        dropdownColor: panel,
        decoration: InputDecoration(filled: true, fillColor: panel, border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none)),
        items: options.map((x) => DropdownMenuItem(value: x, child: Text(x))).toList(),
        onChanged: (x) { if (x != null) change(x); },
      ),
    ]),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(child: ListView(padding: const EdgeInsets.all(22), children: [
      const Brand(),
      const SizedBox(height: 28),
      const Text('BUILD YOUR PLAN', style: TextStyle(color: lime, fontWeight: FontWeight.w900, letterSpacing: 2)),
      const SizedBox(height: 8),
      const Text('Let’s set your target.', style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900)),
      const SizedBox(height: 8),
      const Text('Your choices and progress stay on this device.', style: TextStyle(color: muted)),
      const SizedBox(height: 24),
      select('Your goal', goal, ['Six-pack / Abs', 'Chest growth', 'Muscle gain', 'Fat loss', 'General fitness'], (v) => setState(() => goal = v)),
      select('Experience level', level, ['Beginner', 'Intermediate', 'Advanced'], (v) => setState(() => level = v)),
      select('Equipment', equipment, ['Home / no equipment', 'Dumbbells', 'Full gym'], (v) => setState(() => equipment = v)),
      select('Weight unit', unit, ['kg', 'lb'], (v) => setState(() => unit = v)),
      const Text('Workout days per week', style: TextStyle(fontWeight: FontWeight.w800)),
      Row(children: [
        Expanded(child: Slider(value: days.toDouble(), min: 2, max: 7, divisions: 5, activeColor: lime, onChanged: (v) => setState(() => days = v.round()))),
        Text(days.toString() + ' days', style: const TextStyle(color: lime, fontWeight: FontWeight.w900)),
      ]),
      const SizedBox(height: 16),
      FilledButton(onPressed: save, style: FilledButton.styleFrom(backgroundColor: lime, foregroundColor: ink, padding: const EdgeInsets.all(17)), child: const Text('CREATE MY PLAN', style: TextStyle(fontWeight: FontWeight.w900))),
    ])),
  );
}

class MainShell extends StatefulWidget {
  const MainShell({super.key, required this.prefs});
  final SharedPreferences prefs;
  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int tab = 0;
  int sessions = 0;
  @override
  Widget build(BuildContext context) {
    final pages = [
      HomePage(prefs: widget.prefs, sessions: sessions, start: () => setState(() => tab = 2)),
      const LibraryPage(),
      WorkoutPage(prefs: widget.prefs, finished: () => setState(() => sessions++)),
      SettingsPage(prefs: widget.prefs),
    ];
    return Scaffold(
      body: SafeArea(child: IndexedStack(index: tab, children: pages)),
      bottomNavigationBar: NavigationBar(
        backgroundColor: panel,
        indicatorColor: lime.withValues(alpha: .18),
        selectedIndex: tab,
        onDestinationSelected: (v) => setState(() => tab = v),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_rounded), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.fitness_center_rounded), label: 'Exercises'),
          NavigationDestination(icon: Icon(Icons.play_circle_fill_rounded), label: 'Workout'),
          NavigationDestination(icon: Icon(Icons.tune_rounded), label: 'Settings'),
        ],
      ),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key, required this.prefs, required this.sessions, required this.start});
  final SharedPreferences prefs;
  final int sessions;
  final VoidCallback start;
  @override
  Widget build(BuildContext context) {
    final goal = prefs.getString('goal') ?? 'Six-pack / Abs';
    final level = prefs.getString('level') ?? 'Beginner';
    return ListView(padding: const EdgeInsets.all(20), children: [
      const Brand(),
      const SizedBox(height: 28),
      const Text('READY WHEN YOU ARE', style: TextStyle(color: lime, fontWeight: FontWeight.w900, letterSpacing: 2)),
      const SizedBox(height: 8),
      const Text('Today is a\nstrong day.', style: TextStyle(fontSize: 38, fontWeight: FontWeight.w900, height: 1.05)),
      const SizedBox(height: 20),
      Container(
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(color: lime, borderRadius: BorderRadius.circular(24)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('YOUR FITNESS GOAL', style: TextStyle(color: ink, fontWeight: FontWeight.w900, letterSpacing: 1)),
          const SizedBox(height: 8),
          Text(goal, style: const TextStyle(color: ink, fontWeight: FontWeight.w900, fontSize: 27)),
          Text(level + '  •  ' + (prefs.getInt('days') ?? 4).toString() + ' days per week', style: TextStyle(color: ink.withValues(alpha: .7))),
          const SizedBox(height: 18),
          SizedBox(width: double.infinity, child: FilledButton(
            onPressed: start,
            style: FilledButton.styleFrom(backgroundColor: ink, foregroundColor: Colors.white, padding: const EdgeInsets.all(16)),
            child: const Text('START TODAY’S WORKOUT  →', style: TextStyle(fontWeight: FontWeight.w900)),
          )),
        ]),
      ),
      const SizedBox(height: 14),
      Row(children: [
        Expanded(child: StatCard(label: 'SESSIONS', value: sessions.toString(), icon: Icons.local_fire_department_rounded)),
        const SizedBox(width: 12),
        Expanded(child: StatCard(label: 'EXERCISES', value: exerciseList.length.toString(), icon: Icons.fitness_center_rounded)),
      ]),
      const SizedBox(height: 22),
      const Text('TODAY’S FLOW', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.3)),
      const SizedBox(height: 10),
      const MoveTile(name: 'Warm-up', note: 'Get your body ready', time: '5 min'),
      const MoveTile(name: 'Main workout', note: 'Follow the voice coach', time: '20 min'),
      const MoveTile(name: 'Cool down', note: 'Stretch and recover gently', time: '5 min'),
    ]);
  }
}

class StatCard extends StatelessWidget {
  const StatCard({super.key, required this.label, required this.value, required this.icon});
  final String label, value;
  final IconData icon;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(18)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(icon, color: lime),
      const SizedBox(height: 12),
      Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
      Text(label, style: const TextStyle(color: muted, fontSize: 10, fontWeight: FontWeight.w800)),
    ]),
  );
}

class Exercise {
  const Exercise(this.name, this.muscle, this.description, this.reps);
  final String name, muscle, description, reps;
}

const exerciseList = [
  Exercise('Push-ups', 'Chest', 'Keep your body straight and lower with control.', '10–12 reps'),
  Exercise('Incline push-ups', 'Chest', 'Use a stable raised surface and brace your core.', '12 reps'),
  Exercise('Dumbbell floor press', 'Chest', 'Press above the chest without locking elbows.', '10 reps'),
  Exercise('Bodyweight squats', 'Legs', 'Keep heels grounded and knees tracking over toes.', '15 reps'),
  Exercise('Reverse lunges', 'Legs', 'Step back softly and lower with control.', '10 each leg'),
  Exercise('Plank', 'Abs', 'Keep shoulders above elbows and hips level.', '30 sec'),
  Exercise('Dead bug', 'Core', 'Move opposite arm and leg while keeping back steady.', '10 each side'),
  Exercise('Crunches', 'Abs', 'Curl shoulders gently; do not pull your neck.', '15 reps'),
  Exercise('Leg raises', 'Abs', 'Keep your lower back supported.', '10 reps'),
  Exercise('Mountain climbers', 'Cardio', 'Keep hands under shoulders and alternate knees.', '30 sec'),
  Exercise('Glute bridges', 'Glutes', 'Drive through heels and squeeze at the top.', '15 reps'),
  Exercise('Superman hold', 'Back', 'Lift gently and keep your neck neutral.', '20 sec'),
  Exercise('Dumbbell rows', 'Back', 'Pull elbows toward your ribs.', '12 reps'),
  Exercise('Biceps curls', 'Arms', 'Keep elbows near your sides.', '12 reps'),
  Exercise('Overhead press', 'Shoulders', 'Brace your middle and press overhead.', '10 reps'),
  Exercise('Calf raises', 'Legs', 'Rise onto toes and pause at the top.', '20 reps'),
  Exercise('Bird dog', 'Core', 'Extend opposite arm and leg without rotating.', '10 each side'),
  Exercise('Side plank', 'Abs', 'Keep your body long and hips lifted.', '20 sec each'),
  Exercise('Wall sit', 'Legs', 'Keep your back against the wall.', '30 sec'),
  Exercise('Jumping jacks', 'Cardio', 'Land softly and stay in control.', '30 sec'),
  Exercise('Shoulder taps', 'Core', 'Tap opposite shoulder without swaying hips.', '20 taps'),
  Exercise('Hip hinge', 'Glutes', 'Push hips back with a neutral spine.', '12 reps'),
  Exercise('Arm circles', 'Warm-up', 'Circle forward, then reverse direction.', '30 sec'),
  Exercise('Standing quad stretch', 'Mobility', 'Hold support and stretch gently without pain.', '20 sec each'),
];

class LibraryPage extends StatefulWidget {
  const LibraryPage({super.key});
  @override
  State<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends State<LibraryPage> {
  String query = '';
  String filter = 'All';
  @override
  Widget build(BuildContext context) {
    final cats = ['All', 'Chest', 'Abs', 'Core', 'Legs', 'Back', 'Arms', 'Cardio'];
    final items = exerciseList.where((e) => (filter == 'All' || e.muscle == filter) && e.name.toLowerCase().contains(query.toLowerCase())).toList();
    return ListView(padding: const EdgeInsets.all(20), children: [
      const Text('EXERCISE LIBRARY', style: TextStyle(color: lime, fontWeight: FontWeight.w900, letterSpacing: 2)),
      const SizedBox(height: 8),
      const Text('Move with good form.', style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900)),
      const SizedBox(height: 16),
      TextField(decoration: InputDecoration(hintText: 'Search exercises', prefixIcon: const Icon(Icons.search), filled: true, fillColor: panel, border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none)), onChanged: (v) => setState(() => query = v)),
      const SizedBox(height: 12),
      Wrap(spacing: 7, children: cats.map((c) => ChoiceChip(label: Text(c), selected: filter == c, selectedColor: lime, onSelected: (_) => setState(() => filter = c))).toList()),
      const SizedBox(height: 12),
      ...items.map((e) => Card(child: ListTile(
        leading: const CircleAvatar(backgroundColor: Color(0xFF30372A), child: Icon(Icons.fitness_center, color: lime)),
        title: Text(e.name, style: const TextStyle(fontWeight: FontWeight.w900)),
        subtitle: Text(e.muscle + ' • ' + e.reps, style: const TextStyle(color: muted)),
        onTap: () => showModalBottomSheet(context: context, backgroundColor: panel, builder: (_) => Padding(
          padding: const EdgeInsets.all(22),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(e.name, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
            const SizedBox(height: 8),
            Text(e.muscle + ' • ' + e.reps, style: const TextStyle(color: lime)),
            const SizedBox(height: 12),
            Text(e.description, style: const TextStyle(height: 1.5)),
            const SizedBox(height: 25),
          ]),
        )),
      ))),
      if (items.isEmpty) const Text('No matching exercises.', style: TextStyle(color: muted)),
    ]);
  }
}

enum Phase { idle, prepare, exercise, rest, done }

class WorkoutPage extends StatefulWidget {
  const WorkoutPage({super.key, required this.prefs, required this.finished});
  final SharedPreferences prefs;
  final VoidCallback finished;
  @override
  State<WorkoutPage> createState() => _WorkoutPageState();
}

class _WorkoutPageState extends State<WorkoutPage> {
  final tts = FlutterTts();
  Timer? timer;
  Phase phase = Phase.idle;
  int remaining = 30;
  int index = 0;
  int set = 1;
  bool voice = true;

  @override
  void initState() {
    super.initState();
    voice = widget.prefs.getBool('voice_on') ?? true;
    tts.setSpeechRate(.48);
    tts.setPitch(.95);
    tts.setLanguage((widget.prefs.getString('language') ?? 'English') == 'Hindi' ? 'hi-IN' : 'en-US');
  }

  @override
  void dispose() {
    timer?.cancel();
    tts.stop();
    super.dispose();
  }

  Future<void> speak(String text) async { if (voice) await tts.speak(text); }

  void start() {
    timer?.cancel();
    setState(() { phase = Phase.prepare; remaining = 30; index = 0; set = 1; });
    speak('Boss, get ready. Your workout begins in thirty seconds.');
    countTo(Phase.exercise, 'Start ' + exerciseList[index].name);
  }

  void countTo(Phase next, String prompt) {
    timer?.cancel();
    timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      if (remaining <= 1) {
        t.cancel();
        setState(() { phase = next; remaining = next == Phase.rest ? 30 : 0; });
        speak(prompt);
      } else {
        setState(() => remaining--);
      }
    });
  }

  void completeSet() {
    if (phase != Phase.exercise) return;
    if (set < 3) {
      setState(() { phase = Phase.rest; remaining = 30; });
      speak('Good work. Rest for thirty seconds.');
      countTo(Phase.exercise, 'Start set ' + (set + 1).toString() + ' of ' + exerciseList[index].name);
      setState(() => set++);
    } else if (index < 4) {
      setState(() { index++; set = 1; phase = Phase.rest; remaining = 30; });
      speak('Next exercise is ' + exerciseList[index].name + '. Rest for thirty seconds.');
      countTo(Phase.exercise, 'Start ' + exerciseList[index].name);
    } else {
      timer?.cancel();
      setState(() => phase = Phase.done);
      speak('Workout complete. Great job, boss.');
      widget.finished();
    }
  }

  @override
  Widget build(BuildContext context) {
    final e = exerciseList[index];
    final title = phase == Phase.prepare ? 'GET READY' : phase == Phase.exercise ? 'DO THE WORK' : phase == Phase.rest ? 'RECOVER' : phase == Phase.done ? 'SESSION COMPLETE' : 'YOUR SESSION';
    return ListView(padding: const EdgeInsets.all(20), children: [
      const Text('WORKOUT COACH', style: TextStyle(color: lime, fontWeight: FontWeight.w900, letterSpacing: 2)),
      const SizedBox(height: 8),
      const Text('One rep at a time.', style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900)),
      const SizedBox(height: 20),
      Container(
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(24)),
        child: Column(children: [
          Text(title, style: const TextStyle(color: lime, fontWeight: FontWeight.w900, letterSpacing: 2)),
          const SizedBox(height: 18),
          if (phase == Phase.idle) ...[
            const Icon(Icons.timer_outlined, size: 70, color: lime),
            const Text('30-second preparation countdown', textAlign: TextAlign.center, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
            const SizedBox(height: 14),
            FilledButton(onPressed: start, style: FilledButton.styleFrom(backgroundColor: lime, foregroundColor: ink), child: const Text('START WORKOUT')),
          ] else if (phase == Phase.done) ...[
            const Icon(Icons.verified_rounded, size: 70, color: lime),
            const Text('You showed up. Great job!', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
            FilledButton(onPressed: start, child: const Text('START AGAIN')),
          ] else ...[
            Text(phase == Phase.exercise ? 'SET ' + set.toString() + ' / 3' : remaining.toString(), style: const TextStyle(fontSize: 62, color: lime, fontWeight: FontWeight.w900)),
            Text(phase == Phase.prepare ? 'seconds to begin' : phase == Phase.rest ? 'seconds rest' : e.name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
            const SizedBox(height: 8),
            Text(phase == Phase.exercise ? e.description : 'Breathe, prepare and listen to your coach.', textAlign: TextAlign.center, style: const TextStyle(color: muted, height: 1.5)),
            const SizedBox(height: 18),
            if (phase == Phase.exercise)
              SizedBox(width: double.infinity, child: FilledButton(onPressed: completeSet, style: FilledButton.styleFrom(backgroundColor: lime, foregroundColor: ink, padding: const EdgeInsets.all(16)), child: const Text('SET COMPLETE'))),
            if (phase == Phase.prepare) OutlinedButton(onPressed: start, child: const Text('RESTART COUNTDOWN')),
            if (phase == Phase.rest) const Text('Rest timer is running…', style: TextStyle(color: muted)),
          ],
        ]),
      ),
      const SizedBox(height: 18),
      const Text('TODAY’S MOVEMENTS', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.2)),
      const SizedBox(height: 10),
      for (int i = 0; i < 5; i++) MoveTile(name: exerciseList[i].name, note: exerciseList[i].muscle, time: exerciseList[i].reps, selected: i == index),
      OutlinedButton.icon(onPressed: () async {
        setState(() => voice = !voice);
        await widget.prefs.setBool('voice_on', voice);
        if (!voice) await tts.stop();
      }, icon: Icon(voice ? Icons.volume_up : Icons.volume_off), label: Text(voice ? 'Voice coach ON' : 'Voice coach OFF')),
    ]);
  }
}

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key, required this.prefs});
  final SharedPreferences prefs;
  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late bool voice;
  late String language;
  @override
  void initState() {
    super.initState();
    voice = widget.prefs.getBool('voice_on') ?? true;
    language = widget.prefs.getString('language') ?? 'English';
  }
  Future<void> save() async {
    await widget.prefs.setBool('voice_on', voice);
    await widget.prefs.setString('language', language);
  }
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(20), children: [
    const Text('PREFERENCES', style: TextStyle(color: lime, fontWeight: FontWeight.w900, letterSpacing: 2)),
    const SizedBox(height: 8),
    const Text('Make it yours.', style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900)),
    const SizedBox(height: 18),
    SwitchListTile(value: voice, activeColor: lime, tileColor: panel, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)), title: const Text('Voice coach'), subtitle: const Text('Spoken exercise cues and workout prompts'), onChanged: (v) { setState(() => voice = v); save(); }),
    const SizedBox(height: 12),
    Card(child: ListTile(title: const Text('Voice language'), trailing: DropdownButton<String>(value: language, dropdownColor: panel, items: const [DropdownMenuItem(value: 'English', child: Text('English')), DropdownMenuItem(value: 'Hindi', child: Text('Hindi'))], onChanged: (v) { if (v != null) { setState(() => language = v); save(); } }))),
    const SizedBox(height: 12),
    Card(child: ListTile(leading: const Icon(Icons.edit, color: lime), title: const Text('Edit workout goal'), subtitle: Text(widget.prefs.getString('goal') ?? 'Six-pack / Abs'), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => SetupPage(prefs: widget.prefs))))),
    const SizedBox(height: 12),
    const Card(child: ListTile(leading: Icon(Icons.phone_android, color: lime), title: Text('Offline storage'), subtitle: Text('Your settings stay on this phone. No cloud database or login.'))),
    const Padding(padding: EdgeInsets.only(top: 18), child: Text('Morning alarm and custom ElevenLabs audio files are planned for a follow-up build. Actual MP3 recordings must be supplied before they can be bundled.', style: TextStyle(color: muted, height: 1.5))),
  ]);
}

class MoveTile extends StatelessWidget {
  const MoveTile({super.key, required this.name, required this.note, required this.time, this.selected = false});
  final String name, note, time;
  final bool selected;
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 9),
    padding: const EdgeInsets.all(13),
    decoration: BoxDecoration(color: selected ? const Color(0xFF283020) : panel, borderRadius: BorderRadius.circular(15), border: selected ? Border.all(color: lime.withValues(alpha: .5)) : null),
    child: Row(children: [
      const CircleAvatar(backgroundColor: Color(0xFF30372A), child: Icon(Icons.fitness_center, color: lime, size: 19)),
      const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(name, style: const TextStyle(fontWeight: FontWeight.w900)), Text(note, style: const TextStyle(color: muted, fontSize: 12))])),
      Text(time, style: const TextStyle(color: lime, fontWeight: FontWeight.w800, fontSize: 12)),
    ]),
  );
}

class Brand extends StatelessWidget {
  const Brand({super.key});
  @override
  Widget build(BuildContext context) => Row(children: [
    Container(width: 48, height: 48, decoration: BoxDecoration(color: lime, borderRadius: BorderRadius.circular(14)), child: const Icon(Icons.fitness_center_rounded, color: ink, size: 28)),
    const SizedBox(width: 12),
    const Text('GYM ASSISTANT', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 2)),
  ]);
}
