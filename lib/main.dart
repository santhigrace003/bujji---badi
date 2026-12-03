import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'data.dart';
import 'screens/category.dart';
import 'screens/home.dart';
import 'screens/profile.dart';
import 'screens/reels.dart';
import 'ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Store.I.load();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: C.nav,
    systemNavigationBarIconBrightness: Brightness.light,
  ));
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(const BujjiBadiApp());
}

final shellKey = GlobalKey<ShellState>();

class BujjiBadiApp extends StatelessWidget {
  const BujjiBadiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'బుజ్జి బడి',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: C.bg,
        colorScheme: const ColorScheme.dark(primary: C.blue, secondary: C.gold, surface: C.card),
        fontFamilyFallback: const ['Noto Sans Telugu', 'Noto Color Emoji'],
        splashFactory: NoSplash.splashFactory,
        highlightColor: Colors.transparent,
        pageTransitionsTheme: const PageTransitionsTheme(builders: {
          TargetPlatform.android: ZoomPageTransitionsBuilder(),
        }),
      ),
      home: const SplashGate(),
    );
  }
}

/// తెరవగానే: app icon + పేరు మెల్లగా కనిపించి, ఆ తర్వాత యాప్ (గుండ్రంగా తిరిగే animation లేదు)
class SplashGate extends StatefulWidget {
  const SplashGate({super.key});
  @override
  State<SplashGate> createState() => _SplashGateState();
}

class _SplashGateState extends State<SplashGate> with SingleTickerProviderStateMixin {
  late final AnimationController _a = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..forward();
  bool _done = false;

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 1700), () {
      if (mounted) setState(() => _done = true);
    });
  }

  @override
  void dispose() {
    _a.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 450),
      switchInCurve: Curves.easeOut,
      child: _done ? Shell(key: shellKey) : _splash(),
    );
  }

  Widget _splash() {
    final icon = CurvedAnimation(parent: _a, curve: const Interval(0, .75, curve: Curves.easeOutCubic));
    final text = CurvedAnimation(parent: _a, curve: const Interval(.35, 1, curve: Curves.easeOut));
    return Scaffold(
      key: const ValueKey('splash'),
      backgroundColor: C.bg,
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(center: Alignment(0, -.15), radius: .9, colors: [Color(0xFF14203E), C.bg]),
        ),
        child: Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            FadeTransition(
              opacity: icon,
              child: ScaleTransition(
                scale: Tween(begin: .88, end: 1.0).animate(icon),
                child: Container(
                  width: 112,
                  height: 112,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(28),
                    boxShadow: const [BoxShadow(color: Color(0x66000000), blurRadius: 30, offset: Offset(0, 14), spreadRadius: -6)],
                  ),
                  child: ClipRRect(borderRadius: BorderRadius.circular(28), child: Image.asset('assets/icons/app_icon.png', fit: BoxFit.cover)),
                ),
              ),
            ),
            const SizedBox(height: 22),
            FadeTransition(
              opacity: text,
              child: SlideTransition(
                position: Tween(begin: const Offset(0, .25), end: Offset.zero).animate(text),
                child: const Column(children: [
                  Text('బుజ్జి బడి', style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w600, letterSpacing: .3)),
                  SizedBox(height: 6),
                  Text('ఆడుతూ పాడుతూ నేర్చుకుందాం', style: TextStyle(color: Color(0xFF9FB0D0), fontSize: 13.5, fontWeight: FontWeight.w400)),
                ]),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

class Shell extends StatefulWidget {
  const Shell({super.key});
  @override
  State<Shell> createState() => ShellState();
}

class ShellState extends State<Shell> {
  int tab = 0;
  final _reelsKey = GlobalKey<ReelsTabState>();

  void goTab(BuildContext context, int i) {
    Navigator.of(context).popUntil((r) => r.isFirst);
    setState(() => tab = i);
    _reelsKey.currentState?.setActive(i == 1);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: tab == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) goTab(context, 0);
      },
      child: Scaffold(
        body: IndexedStack(index: tab, children: [
          const HomeTab(),
          ReelsTab(key: _reelsKey),
          const CategoryTab(),
          const ProfileTab(),
        ]),
        bottomNavigationBar: BottomBar(current: tab),
      ),
    );
  }
}

/// కింద Navigation bar — అన్ని పేజీల్లో ఒకేలా
class BottomBar extends StatelessWidget {
  final int current;
  const BottomBar({super.key, this.current = -1});

  static const _items = ['Home', 'Reels', 'Category', 'Profile'];

  @override
  Widget build(BuildContext context) {
    // లోపలి పేజీల్లో కూడా ఏ tab నుంచి వచ్చామో అది select అయి ఉంటుంది
    final current = this.current >= 0 ? this.current : (shellKey.currentState?.tab ?? 0);
    return Container(
      decoration: const BoxDecoration(color: C.nav, border: Border(top: BorderSide(color: Color(0x14FFFFFF)))),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 62,
          child: Row(children: [
            for (var i = 0; i < _items.length; i++)
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => shellKey.currentState?.goTab(context, i),
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      curve: Curves.easeOut,
                      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 2),
                      decoration: BoxDecoration(
                        color: i == current ? const Color(0x296E96EB) : Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: i == 0
                          // Home: ఇంతకుముందు ఉన్న icon
                          ? Icon(i == current ? Icons.home_rounded : Icons.home_outlined,
                              size: 24, color: i == current ? const Color(0xFFCFE0FF) : const Color(0xFF8C96AA))
                          : CustomPaint(
                              size: const Size(24, 24),
                              painter: NavIconPainter(i, i == current ? const Color(0xFFCFE0FF) : const Color(0xFF8C96AA)),
                            ),
                    ),
                    const SizedBox(height: 3),
                    Text(_items[i],
                        style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w400, color: i == current ? Colors.white : const Color(0xFF8C96AA))),
                  ]),
                ),
              ),
          ]),
        ),
      ),
    );
  }
}


/// పాత యాప్‌లోని Navigation icons (అదే ఆకారాలు)
class NavIconPainter extends CustomPainter {
  final int kind;
  final Color color;
  NavIconPainter(this.kind, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24, size.height / 24);
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final fill = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    switch (kind) {
      case 0: // Home
        canvas.drawPath(Path()
          ..moveTo(3, 10)
          ..lineTo(12, 4)
          ..lineTo(21, 10)
          ..lineTo(21, 20)
          ..lineTo(3, 20)
          ..close(), fill);
        break;
      case 1: // Reels
        canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(3, 3, 18, 18), const Radius.circular(5)), stroke);
        canvas.drawLine(const Offset(3, 8.5), const Offset(21, 8.5), stroke);
        canvas.drawLine(const Offset(8.5, 3), const Offset(11, 8.5), stroke);
        canvas.drawLine(const Offset(14, 3), const Offset(16.5, 8.5), stroke);
        canvas.drawPath(Path()
          ..moveTo(10.2, 11.6)
          ..lineTo(10.2, 16.9)
          ..lineTo(14.8, 14.25)
          ..close(), fill);
        break;
      case 2: // Category
        for (final o in const [Offset(3, 3), Offset(14, 3), Offset(3, 14), Offset(14, 14)]) {
          canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(o.dx, o.dy, 7, 7), const Radius.circular(2)), stroke);
        }
        break;
      default: // Profile
        canvas.drawCircle(const Offset(12, 8), 4, stroke);
        canvas.drawPath(Path()
          ..moveTo(4, 21)
          ..cubicTo(5.5, 17, 8.5, 15, 12, 15)
          ..cubicTo(15.5, 15, 18.5, 17, 20, 21), stroke);
    }
  }

  @override
  bool shouldRepaint(covariant NavIconPainter old) => old.color != color || old.kind != kind;
}
