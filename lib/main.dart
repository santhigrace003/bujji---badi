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
    statusBarColor: Colors.black,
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
      home: Shell(key: shellKey),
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

  static const _items = [
    [Icons.home_rounded, Icons.home_outlined, 'Home'],
    [Icons.smart_display_rounded, Icons.smart_display_outlined, 'Reels'],
    [Icons.grid_view_rounded, Icons.grid_view_outlined, 'Category'],
    [Icons.person_rounded, Icons.person_outline_rounded, 'Profile'],
  ];

  @override
  Widget build(BuildContext context) {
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
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        (i == current ? _items[i][0] : _items[i][1]) as IconData,
                        size: 24,
                        color: i == current ? const Color(0xFFCFE0FF) : const Color(0xFF8C96AA),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(_items[i][2] as String,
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
