import 'dart:ui' show FontFeature;
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

const ink = Color(0xFF07130F);
const deep = Color(0xFF0D211A);
const emerald = Color(0xFF174333);
const gold = Color(0xFFD2B477);
const ivory = Color(0xFFF1E8D5);
const muted = Color(0xFFAFB9AE);

void main() => runApp(const SakinaApp());

class SakinaApp extends StatelessWidget {
  const SakinaApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'SAKINA | سكينة',
    builder: (context, child) => Directionality(textDirection: TextDirection.rtl, child: child ?? const SizedBox.shrink()),
    theme: ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: ink,
      colorScheme: const ColorScheme.dark(primary: gold, secondary: emerald, surface: deep),
      useMaterial3: true,
      fontFamily: 'sans-serif',
    ),
    home: const SakinaShell(),
  );
}

class Dhikr {
  final String title, subtitle, source;
  final int suggestedGoal;
  const Dhikr(this.title, this.subtitle, this.source, this.suggestedGoal);
}

const dhikrItems = <Dhikr>[
  Dhikr('سُبْحَانَ اللَّهِ', 'تنزيه الله تعالى عن كل نقص', 'ذكر مطلق', 33),
  Dhikr('الْحَمْدُ لِلَّهِ', 'الثناء على الله وحمده', 'ذكر مطلق', 33),
  Dhikr('اللَّهُ أَكْبَرُ', 'الله أكبر من كل شيء', 'ذكر مطلق', 34),
  Dhikr('أَسْتَغْفِرُ اللَّهَ', 'طلب المغفرة من الله', 'صحيح مسلم: كان النبي ﷺ يستغفر الله ويتوب إليه في اليوم مائة مرة', 100),
  Dhikr('لَا إِلَهَ إِلَّا اللَّهُ', 'إفراد الله بالعبادة', 'ذكر مطلق', 100),
  Dhikr('لَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ', 'تفويض الأمر والاستعانة بالله', 'متفق عليه: كنز من كنوز الجنة', 100),
];

class SakinaShell extends StatefulWidget {
  const SakinaShell({super.key});
  @override
  State<SakinaShell> createState() => _SakinaShellState();
}

class _SakinaShellState extends State<SakinaShell> with TickerProviderStateMixin {
  int tab = 0, count = 0, total = 0, today = 0, goal = 33, selectedDhikr = 0;
  bool haptics = true;
  late final AnimationController ambience = AnimationController(vsync: this, duration: const Duration(seconds: 18))..repeat();
  late final AnimationController pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 850), lowerBound: .96, upperBound: 1)..repeat(reverse: true);

  @override
  void initState() { super.initState(); _load(); }
  @override
  void dispose() { ambience.dispose(); pulse.dispose(); super.dispose(); }
  String get _todayKey { final d = DateTime.now(); return 'today_${d.year}_${d.month}_${d.day}'; }

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    final savedDay = p.getString('day_key');
    if (!mounted) return;
    setState(() {
      count = p.getInt('count') ?? 0;
      total = p.getInt('total') ?? 0;
      goal = p.getInt('goal') ?? 33;
      selectedDhikr = (p.getInt('dhikr') ?? 0).clamp(0, dhikrItems.length - 1).toInt();
      haptics = p.getBool('haptics') ?? true;
      today = savedDay == _todayKey ? (p.getInt(_todayKey) ?? 0) : 0;
    });
  }
  Future<void> _save() async {
    final p = await SharedPreferences.getInstance();
    await p.setInt('count', count); await p.setInt('total', total); await p.setInt('goal', goal);
    await p.setInt('dhikr', selectedDhikr); await p.setBool('haptics', haptics);
    await p.setString('day_key', _todayKey); await p.setInt(_todayKey, today);
  }
  void _tapDhikr() {
    setState(() { count++; total++; today++; });
    if (haptics) HapticFeedback.selectionClick();
    _save();
  }
  void _reset() { setState(() => count = 0); _save(); }
  void _chooseDhikr(int i) { setState(() { selectedDhikr = i; goal = dhikrItems[i].suggestedGoal; count = 0; }); _save(); }

  @override
  Widget build(BuildContext context) {
    final pages = [
      _HomePage(total: total, today: today, ambience: ambience, onStart: () => setState(() => tab = 1)),
      _TasbeehPage(count: count, goal: goal, dhikr: dhikrItems[selectedDhikr], pulse: pulse, onTap: _tapDhikr, onReset: _reset, onGoal: (v) { setState(() => goal = v); _save(); }, onChoose: () => _showDhikrPicker()),
      _LibraryPage(onChoose: (i) { _chooseDhikr(i); setState(() => tab = 1); }),
      _StatsPage(total: total, today: today, count: count, goal: goal),
      _SettingsPage(haptics: haptics, onHaptics: (v) { setState(() => haptics = v); _save(); }),
    ];
    return Scaffold(
      body: SafeArea(child: Stack(children: [
        Positioned.fill(child: AnimatedBuilder(animation: ambience, builder: (_, __) => CustomPaint(painter: StarFieldPainter(ambience.value)))),
        IndexedStack(index: tab, children: pages),
      ])),
      bottomNavigationBar: NavigationBar(
        height: 70, backgroundColor: const Color(0xFF0B1C15), indicatorColor: gold.withOpacity(.16),
        selectedIndex: tab, onDestinationSelected: (v) => setState(() => tab = v),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.nightlight_round), label: 'الرئيسية'),
          NavigationDestination(icon: Icon(Icons.radio_button_checked), label: 'السبحة'),
          NavigationDestination(icon: Icon(Icons.auto_awesome), label: 'الأذكار'),
          NavigationDestination(icon: Icon(Icons.insights_rounded), label: 'إنجازي'),
          NavigationDestination(icon: Icon(Icons.tune_rounded), label: 'الإعدادات'),
        ],
      ),
    );
  }

  void _showDhikrPicker() => showModalBottomSheet<void>(context: context, backgroundColor: deep, builder: (ctx) => SafeArea(child: ListView(shrinkWrap: true, padding: const EdgeInsets.all(18), children: [
    const Text('اختر الذكر', textAlign: TextAlign.center, style: TextStyle(color: ivory, fontSize: 20, fontWeight: FontWeight.bold)),
    const SizedBox(height: 12),
    for (var i = 0; i < dhikrItems.length; i++) ListTile(title: Text(dhikrItems[i].title, textAlign: TextAlign.right, style: const TextStyle(color: ivory, fontSize: 19)), subtitle: Text('الهدف المقترح: ${dhikrItems[i].suggestedGoal}', textAlign: TextAlign.right, style: const TextStyle(color: muted)), onTap: () { _chooseDhikr(i); Navigator.pop(ctx); }),
  ])));
}

class PageFrame extends StatelessWidget {
  final String title; final Widget child;
  const PageFrame({super.key, required this.title, required this.child});
  @override
  Widget build(BuildContext context) => Container(
    decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF11291F), ink, Color(0xFF050B08)])),
    child: Padding(padding: const EdgeInsets.fromLTRB(22, 20, 22, 14), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text(title, textAlign: TextAlign.right, style: const TextStyle(color: ivory, fontSize: 23, fontWeight: FontWeight.w600, letterSpacing: .3)),
      const SizedBox(height: 14), Expanded(child: child),
    ])),
  );
}

class _HomePage extends StatelessWidget {
  final int total, today; final AnimationController ambience; final VoidCallback onStart;
  const _HomePage({required this.total, required this.today, required this.ambience, required this.onStart});
  @override
  Widget build(BuildContext context) => PageFrame(title: 'سَكِينَة', child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
    const Spacer(),
    AnimatedBuilder(animation: ambience, builder: (_, __) => Transform.rotate(angle: math.sin(ambience.value * math.pi * 2) * .035, child: const Icon(Icons.nightlight_round, color: gold, size: 72))),
    const SizedBox(height: 22),
    const Text('وَاذْكُر رَبَّكَ كَثِيرًا', textAlign: TextAlign.center, style: TextStyle(color: ivory, fontSize: 27, height: 1.8)),
    const SizedBox(height: 8), const Text('لحظة هدوء… ابدأها بذكر الله', style: TextStyle(color: muted, fontSize: 14)),
    const SizedBox(height: 38),
    Row(children: [Expanded(child: _MetricCard(label: 'ذكر اليوم', value: '$today')), const SizedBox(width: 12), Expanded(child: _MetricCard(label: 'الإجمالي', value: '$total'))]),
    const SizedBox(height: 28),
    SizedBox(width: double.infinity, child: FilledButton.icon(onPressed: onStart, icon: const Icon(Icons.spa_outlined), label: const Text('ابدأ التسبيح'), style: FilledButton.styleFrom(backgroundColor: gold, foregroundColor: ink, padding: const EdgeInsets.symmetric(vertical: 16), textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)))),
    const Spacer(), const Text('SAKINA  •  سكينة', style: TextStyle(color: Color(0x99D2B477), letterSpacing: 2, fontSize: 11)),
  ]));
}

class _MetricCard extends StatelessWidget { final String label, value; const _MetricCard({required this.label, required this.value});
  @override Widget build(BuildContext context) => Container(padding: const EdgeInsets.symmetric(vertical: 17), decoration: BoxDecoration(color: Colors.white.withOpacity(.035), borderRadius: BorderRadius.circular(18), border: Border.all(color: gold.withOpacity(.22))), child: Column(children: [Text(value, style: const TextStyle(color: gold, fontSize: 30, fontWeight: FontWeight.w300)), const SizedBox(height: 4), Text(label, style: const TextStyle(color: muted, fontSize: 12))])); }

class _TasbeehPage extends StatelessWidget {
  final int count, goal; final Dhikr dhikr; final AnimationController pulse; final VoidCallback onTap, onReset, onChoose; final ValueChanged<int> onGoal;
  const _TasbeehPage({required this.count, required this.goal, required this.dhikr, required this.pulse, required this.onTap, required this.onReset, required this.onGoal, required this.onChoose});
  @override
  Widget build(BuildContext context) => PageFrame(title: 'السبحة الإلكترونية', child: Column(children: [
    const SizedBox(height: 4),
    Text(dhikr.title, textAlign: TextAlign.center, style: const TextStyle(color: ivory, fontSize: 27, height: 1.8, fontWeight: FontWeight.w500)),
    TextButton.icon(onPressed: onChoose, icon: const Icon(Icons.keyboard_arrow_down, size: 18), label: const Text('تغيير الذكر'), style: TextButton.styleFrom(foregroundColor: gold)),
    const Spacer(),
    Text('$count', style: const TextStyle(color: gold, fontSize: 76, fontWeight: FontWeight.w200, height: 1.1, fontFeatures: [FontFeature.tabularFigures()])),
    Text('من $goal', style: const TextStyle(color: muted, fontSize: 14)),
    const SizedBox(height: 25),
    AnimatedBuilder(animation: pulse, builder: (_, child) => Transform.scale(scale: pulse.value, child: child), child: GestureDetector(
      onTap: onTap,
      child: Container(width: 218, height: 218, decoration: BoxDecoration(shape: BoxShape.circle, gradient: const RadialGradient(colors: [Color(0xFF37634D), Color(0xFF153527), Color(0xFF08150F)]), border: Border.all(color: gold.withOpacity(.9), width: 1.4), boxShadow: [BoxShadow(color: gold.withOpacity(.15), blurRadius: 42, spreadRadius: 5), BoxShadow(color: emerald.withOpacity(.7), blurRadius: 25, spreadRadius: -4)]), child: Stack(alignment: Alignment.center, children: [
        CustomPaint(size: const Size(194, 194), painter: BeadRingPainter()),
        const Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.touch_app_rounded, color: gold, size: 43), SizedBox(height: 9), Text('اضغط للتسبيح', style: TextStyle(color: ivory, fontSize: 15, fontWeight: FontWeight.w500))]),
      ])),
    )),
    const Spacer(),
    Wrap(alignment: WrapAlignment.center, spacing: 9, children: [for (final v in [33, 100, 1000]) ChoiceChip(label: Text('$v'), selected: goal == v, onSelected: (_) => onGoal(v), selectedColor: gold.withOpacity(.24), labelStyle: TextStyle(color: goal == v ? gold : ivory))]),
    const SizedBox(height: 9),
    TextButton.icon(onPressed: onReset, icon: const Icon(Icons.refresh, size: 18), label: const Text('تصفير عداد الجلسة'), style: TextButton.styleFrom(foregroundColor: muted)),
  ]));
}

class _LibraryPage extends StatelessWidget {
  final ValueChanged<int> onChoose; const _LibraryPage({required this.onChoose});
  @override
  Widget build(BuildContext context) => PageFrame(title: 'مكتبة الأذكار', child: ListView(padding: const EdgeInsets.only(bottom: 12), children: [
    const Text('اختر ذكرًا لبدء جلسة جديدة. الأعداد أهداف اختيارية وليست شرطًا لصحة الذكر.', textAlign: TextAlign.right, style: TextStyle(color: muted, height: 1.8)),
    const SizedBox(height: 12),
    for (var i = 0; i < dhikrItems.length; i++) Card(color: Colors.white.withOpacity(.045), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(17), side: BorderSide(color: gold.withOpacity(.12))), child: ListTile(contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 7), leading: const Icon(Icons.spa_outlined, color: gold), title: Text(dhikrItems[i].title, textAlign: TextAlign.right, style: const TextStyle(color: ivory, fontSize: 19)), subtitle: Text('${dhikrItems[i].subtitle}\n${dhikrItems[i].source}', textAlign: TextAlign.right, style: const TextStyle(color: muted, height: 1.6, fontSize: 11)), isThreeLine: true, trailing: const Icon(Icons.chevron_left, color: gold), onTap: () => onChoose(i))),
    const SizedBox(height: 8), const Text('تنبيه: الأذكار المعروضة هنا أذكار عامة، وعند ذكر فضل أو عدد مخصوص نحرص على إظهار مصدره. راجع المصادر الشرعية عند التوسع في المكتبة.', textAlign: TextAlign.right, style: TextStyle(color: gold, fontSize: 11, height: 1.7)),
  ]));
}

class _StatsPage extends StatelessWidget {
  final int total, today, count, goal; const _StatsPage({required this.total, required this.today, required this.count, required this.goal});
  @override
  Widget build(BuildContext context) => PageFrame(title: 'إنجازك في الذكر', child: ListView(children: [
    _StatCard(label: 'إجمالي التسبيحات المحفوظة', value: '$total'), const SizedBox(height: 12),
    _StatCard(label: 'تسبيحات اليوم', value: '$today'), const SizedBox(height: 12),
    _StatCard(label: 'الجلسة الحالية', value: '$count / $goal'), const SizedBox(height: 25),
    const Text('الأرقام وسيلة للمتابعة فقط؛ وليست مقياسًا لقبول العبادة أو الإخلاص.', textAlign: TextAlign.center, style: TextStyle(color: muted, height: 1.9)),
  ]));
}
class _StatCard extends StatelessWidget { final String label, value; const _StatCard({required this.label, required this.value}); @override Widget build(BuildContext context) => Container(width: double.infinity, padding: const EdgeInsets.all(21), decoration: BoxDecoration(color: emerald.withOpacity(.45), borderRadius: BorderRadius.circular(19), border: Border.all(color: gold.withOpacity(.2))), child: Column(children: [Text(value, style: const TextStyle(color: gold, fontSize: 34, fontWeight: FontWeight.w300)), const SizedBox(height: 5), Text(label, style: const TextStyle(color: ivory, fontSize: 13))])); }

class _SettingsPage extends StatelessWidget {
  final bool haptics; final ValueChanged<bool> onHaptics;
  const _SettingsPage({required this.haptics, required this.onHaptics});
  @override
  Widget build(BuildContext context) => PageFrame(title: 'الإعدادات', child: ListView(children: [
    SwitchListTile(value: haptics, onChanged: onHaptics, activeColor: gold, secondary: const Icon(Icons.vibration, color: gold), title: const Text('اهتزاز عند التسبيح', textAlign: TextAlign.right, style: TextStyle(color: ivory))),
    const Divider(color: Color(0x334D6959)),
    const ListTile(leading: Icon(Icons.dark_mode_outlined, color: gold), title: Text('المظهر السينمائي الداكن', textAlign: TextAlign.right, style: TextStyle(color: ivory)), subtitle: Text('الأخضر الزمردي والذهبي الهادئ', textAlign: TextAlign.right, style: TextStyle(color: muted))),
    const ListTile(leading: Icon(Icons.info_outline, color: gold), title: Text('عن سكينة', textAlign: TextAlign.right, style: TextStyle(color: ivory)), subtitle: Text('رفيق بسيط يعينك على ذكر الله. يعمل محليًا دون حساب.', textAlign: TextAlign.right, style: TextStyle(color: muted))),
    const Padding(padding: EdgeInsets.all(15), child: Text('لا توجد إعلانات أو عناصر تنافس الذكر داخل التجربة.', textAlign: TextAlign.center, style: TextStyle(color: gold, fontSize: 12))),
  ]));
}

class StarFieldPainter extends CustomPainter {
  final double phase; StarFieldPainter(this.phase);
  @override void paint(Canvas canvas, Size size) {
    final p = Paint()..color = const Color(0x55D2B477);
    for (int i = 0; i < 34; i++) { final x = ((i * 73.7) % size.width); final baseY = ((i * 47.3) % size.height); final y = (baseY + phase * (i.isEven ? 9 : -7) + size.height) % size.height; final r = 0.5 + (i % 3) * .35; canvas.drawCircle(Offset(x, y), r, p); }
  }
  @override bool shouldRepaint(covariant StarFieldPainter old) => old.phase != phase;
}

class BeadRingPainter extends CustomPainter {
  @override void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2); final radius = size.width * .43;
    final bead = Paint()..color = const Color(0x88D2B477);
    final glow = Paint()..color = const Color(0x22F1D59A);
    for (int i = 0; i < 36; i++) { final a = (i / 36) * math.pi * 2 - math.pi / 2; final pos = center + Offset(math.cos(a) * radius, math.sin(a) * radius); canvas.drawCircle(pos, 3.3, glow..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4)); canvas.drawCircle(pos, 2.1, bead..maskFilter = null); }
  }
  @override bool shouldRepaint(covariant BeadRingPainter old) => false;
}
