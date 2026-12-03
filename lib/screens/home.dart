import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';

import '../data.dart';
import '../ui.dart';
import 'lists.dart';
import 'premium.dart';
import 'search.dart';
import 'downloads.dart';

class HomeTab extends StatefulWidget {
  const HomeTab({super.key});
  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  /// బ్యానర్ కింద నుంచి Pre Primary 1 వరకు ఉన్న భాగం
  final _firstKey = GlobalKey();
  double? _firstH;

  void _measure() {
    final box = _firstKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return;
    final h = box.size.height;
    if (_firstH == null || (h - _firstH!).abs() > .5) setState(() => _firstH = h);
  }

  @override
  void initState() {
    super.initState();
    Store.I.addListener(_r);
  }

  void _r() => mounted ? setState(() {}) : null;

  @override
  void dispose() {
    Store.I.removeListener(_r);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;
    final w = MediaQuery.of(context).size.width;
    final rowW = (w - 28 - 10) / 3;
    WidgetsBinding.instance.addPostFrameCallback((_) => _measure());
    return LayoutBuilder(builder: (context, box) {
    // తెరవగానే Pre Primary 1 వరకు సరిగ్గా కనిపించాలి; మిగతావి scroll లో
    double? bannerH;
    if (_firstH != null && box.maxHeight.isFinite) {
      bannerH = (box.maxHeight - _firstH! - 14).clamp(w * .55 + top, w * 1.35 + top);
    }
    return ColoredBox(
      color: C.bg,
      child: RefreshIndicator(
        color: C.deepBlue,
        backgroundColor: Colors.white,
        edgeOffset: top,
        displacement: top + 30,
        onRefresh: () async {
          await Future.delayed(const Duration(milliseconds: 700));
          Store.I.touch();
        },
        child: ListView(
          padding: EdgeInsets.zero,
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            BannerCarousel(top: top, height: bannerH),
            Column(key: _firstKey, mainAxisSize: MainAxisSize.min, children: [
              // పై 4 MP3 బాక్సులు
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 8, 14, 0),
                child: Row(children: [
                  for (var i = 0; i < Catalog.audio.length; i++) ...[
                    if (i > 0) const SizedBox(width: 5),
                    Expanded(child: Mp3Tile(Catalog.audio[i], onTap: () => openAudioList(context, i))),
                  ],
                ]),
              ),
              const DiamondDivider(),
              RowHeader('Pre Primary 1', onAll: () => openSections(context, 'Pre Primary 1', Catalog.pp1)),
              _row3(context, Catalog.pp1, rowW, (i) => openSection(context, Catalog.pp1[i])),
            ]),
            RowHeader('Pre Primary 2', onAll: () => openSections(context, 'Pre Primary 2', Catalog.pp2)),
            _row3(context, Catalog.pp2, rowW, (i) => openSection(context, Catalog.pp2[i])),
            RowHeader('Entertainment', onAll: () => openSections(context, 'Entertainment', Catalog.videos)),
            _scrollRow(context, Catalog.videos, rowW, 'వీడియో'),
            RowHeader('Story World', onAll: () => openSections(context, 'Story World', Catalog.stories)),
            _scrollRow(context, Catalog.stories, rowW, null),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
    });
  }

  Widget _row3(BuildContext context, List<Section> list, double w, void Function(int) onTap) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Row(children: [
        for (var i = 0; i < list.length && i < 3; i++) ...[
          if (i > 0) const SizedBox(width: 5),
          SizedBox(
            width: w,
            child: Tile(
              itemKey: list[i].key,
              title: list[i].name,
              color: list[i].color,
              emoji: list[i].emoji,
              lock: list[i].lock && !Store.I.premium,
              play: !list[i].lock,
              emojiSize: 46,
              onTap: () => onTap(i),
            ),
          ),
        ],
      ]),
    );
  }

  Widget _scrollRow(BuildContext context, List<Section> list, double w, String? tag) {
    return SizedBox(
      height: w * 10 / 7,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        itemCount: list.length,
        separatorBuilder: (_, __) => const SizedBox(width: 5),
        itemBuilder: (_, i) => SizedBox(
          width: w,
          child: Tile(
            itemKey: list[i].key,
            title: list[i].name,
            color: list[i].color,
            emoji: list[i].emoji,
            tag: tag,
            emojiSize: 46,
            onTap: () => openSection(context, list[i]),
          ),
        ),
      ),
    );
  }
}

/// పైన బ్యానర్లు — దానంతట అదే మారుతాయి
class BannerCarousel extends StatefulWidget {
  /// పైన time line ఎత్తు — బ్యానర్ దాని కిందకి కూడా వెళ్తుంది
  final double top;
  /// మొత్తం ఎత్తు (పైన time line తో కలిపి); లేకపోతే సాధారణ సైజు
  final double? height;
  const BannerCarousel({super.key, this.top = 0, this.height});
  @override
  State<BannerCarousel> createState() => _BannerCarouselState();
}

class _BannerCarouselState extends State<BannerCarousel> {
  final _pc = PageController();
  int _i = 0;
  Timer? _t;

  List<int> get _on => [for (var i = 0; i < Catalog.banners.length; i++) if (Store.I.bannerOn[i]) i];

  @override
  void initState() {
    super.initState();
    _t = Timer.periodic(const Duration(seconds: 5), (_) {
      final n = _on.length;
      if (n < 2 || !_pc.hasClients) return;
      _pc.animateToPage((_i + 1) % n, duration: const Duration(milliseconds: 450), curve: Curves.easeInOutCubic);
    });
  }

  @override
  void dispose() {
    _t?.cancel();
    _pc.dispose();
    super.dispose();
  }

  void _open(BannerData b) {
    final p = b.go.split(':');
    final n = int.tryParse(p.length > 1 ? p[1] : '0') ?? 0;
    if (p[0] == 'audio') openAudioList(context, n);
    if (p[0] == 'story') openSection(context, Catalog.stories[n]);
  }

  /// బ్యానర్ పేరు కింద చిన్న వివరం (ఏ విభాగం)
  String _subOf(BannerData b) {
    final p = b.go.split(':');
    final n = int.tryParse(p.length > 1 ? p[1] : '0') ?? 0;
    if (p[0] == 'audio' && n < Catalog.audio.length) {
      final a = Catalog.audio[n];
      return '${a.name}  •  ${a.label}';
    }
    if (p[0] == 'story' && n < Catalog.stories.length) return '${Catalog.stories[n].name}  •  కథ';
    return 'బుజ్జి బడి';
  }

  static bool _isTelugu(String t) => t.runes.any((c) => c >= 0x0C00 && c <= 0x0C7F);

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final on = _on;
    final top = widget.top;
    if (on.isEmpty) {
      return Container(color: Colors.black, padding: EdgeInsets.only(top: top), child: const _TopBar());
    }
    if (_i >= on.length) _i = 0;
    final h = widget.height ?? (w * .64 + top);
    final cur = Catalog.banners[on[_i]];
    final te = _isTelugu(cur.title);
    return SizedBox(
      height: h,
      child: Stack(children: [
        PageView.builder(
          controller: _pc,
          itemCount: on.length,
          onPageChanged: (i) => setState(() => _i = i),
          itemBuilder: (_, k) {
            final idx = on[k];
            final b = Catalog.banners[idx];
            final custom = Store.I.bannerImg['$idx'] as String?;
            final img = (custom != null && File(custom).existsSync())
                ? Image.file(File(custom), fit: BoxFit.cover, alignment: Alignment.topCenter)
                : Image.asset(b.asset, fit: BoxFit.cover, alignment: Alignment.topCenter);
            return GestureDetector(onTap: () => _open(b), child: img);
          },
        ),
        // పైన నలుపు → బ్యానర్‌లోకి మెత్తగా కలిసిపోతుంది
        IgnorePointer(
          child: Align(
            alignment: Alignment.topCenter,
            child: SizedBox(
              height: top + 150,
              width: double.infinity,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: const [Colors.black, Color(0xE6000000), Color(0x80000000), Color(0x33000000), Color(0x00000000)],
                    stops: [0, top / (top + 150) * .7, top / (top + 150) + .18, top / (top + 150) + .45, 1],
                  ),
                ),
              ),
            ),
          ),
        ),
        // కింద చీకటి → పేరు, buttons స్పష్టంగా కనిపిస్తాయి
        IgnorePointer(
          child: Align(
            alignment: Alignment.bottomCenter,
            child: SizedBox(
              height: h * .6,
              width: double.infinity,
              child: const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0x000A0F1E), Color(0x990A0F1E), Color(0xE60A0F1E), C.bg],
                    stops: [0, .45, .8, 1],
                  ),
                ),
              ),
            ),
          ),
        ),
        // పైన: పేరు + search + notification
        Positioned(left: 0, right: 0, top: top, child: const _TopBar()),
        // కింద: పేరు, వివరం, buttons, dots
        Positioned(
          left: 18,
          right: 16,
          bottom: 10,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 350),
              child: Column(
                key: ValueKey(on[_i]),
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    cur.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: te ? 19 : 20,
                      fontWeight: te ? FontWeight.w500 : FontWeight.w600,
                      height: te ? 1.2 : 1.15,
                      letterSpacing: te ? 0 : -.3,
                      shadows: const [Shadow(color: Colors.black54, blurRadius: 12, offset: Offset(0, 2))],
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(_subOf(cur), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Color(0xFFB8C0CE), fontSize: 12, fontWeight: FontWeight.w400)),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Row(children: [
              _btn('Play', Icons.play_arrow_rounded, Colors.white, const Color(0xFF0A0F1E), () => _open(cur)),
              const SizedBox(width: 10),
              _btn('Premium', Icons.workspace_premium_rounded, C.red, Colors.white, () => Navigator.push(context, slideRoute(const PremiumPage()))),
              const Spacer(),
              for (var k = 0; k < on.length; k++)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  margin: const EdgeInsets.only(left: 5),
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(shape: BoxShape.circle, color: k == _i ? C.red : const Color(0x66FFFFFF)),
                ),
            ]),
          ]),
        ),
      ]),
    );
  }

  Widget _btn(String t, IconData ic, Color bg, Color fg, VoidCallback onTap) {
    final prem = bg == C.red;
    return Pressable(
      onTap: onTap,
      child: Container(
        height: 36,
        padding: EdgeInsets.only(left: prem ? 14 : 20, right: prem ? 16 : 26),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(10),
          boxShadow: bg == C.red ? [const BoxShadow(color: Color(0x80E53935), blurRadius: 14, offset: Offset(0, 4), spreadRadius: -4)] : null,
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(ic, size: 18, color: fg),
          const SizedBox(width: 5),
          Text(t, style: TextStyle(color: fg, fontSize: 14, fontWeight: FontWeight.w700)),
        ]),
      ),
    );
  }
}

/// హోమ్ పైభాగం: యాప్ పేరు + search + notification
class _TopBar extends StatelessWidget {
  const _TopBar();
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 50,
      child: Padding(
        padding: const EdgeInsets.only(left: 18, right: 6),
        child: Row(children: [
          const Spacer(),
          IconButton(
            icon: const Icon(Icons.file_download_outlined, size: 27, color: Colors.white, shadows: [Shadow(color: Colors.black54, blurRadius: 8)]),
            onPressed: () => Navigator.push(context, slideRoute(const DownloadsPage())),
          ),
          ListenableBuilder(
            listenable: Store.I,
            builder: (context, _) => IconButton(
              icon: Stack(clipBehavior: Clip.none, children: [
                const Icon(Icons.notifications_none_rounded, size: 27, color: Colors.white, shadows: [Shadow(color: Colors.black54, blurRadius: 8)]),
                if (Store.I.unreadNotes > 0)
                  Positioned(
                    right: 1,
                    top: 1,
                    child: Container(width: 9, height: 9, decoration: BoxDecoration(color: C.red, shape: BoxShape.circle, border: Border.all(color: Colors.black, width: 1.5))),
                  ),
              ]),
              onPressed: () => Navigator.push(context, slideRoute(const NotificationsPage())),
            ),
          ),
        ]),
      ),
    );
  }
}
