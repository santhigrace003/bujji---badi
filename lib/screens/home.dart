import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';

import '../data.dart';
import '../ui.dart';
import 'lists.dart';
import 'premium.dart';

class HomeTab extends StatefulWidget {
  const HomeTab({super.key});
  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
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
            Container(height: top, color: Colors.black),
            const BannerCarousel(),
            // పై 4 MP3 బాక్సులు
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 14, 14, 0),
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
  const BannerCarousel({super.key});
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

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final on = _on;
    if (on.isEmpty) return const SizedBox(height: 8);
    return SizedBox(
      height: w * .78 + 26,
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
            return GestureDetector(
              onTap: () => _open(b),
              child: Stack(fit: StackFit.expand, children: [
                Positioned(left: 0, right: 0, top: 0, height: w * .78, child: img),
                Positioned(
                  left: 0,
                  right: 0,
                  top: w * .78 * .55,
                  height: w * .78 * .45 + 2,
                  child: const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x000A0F1E), Color(0xB30A0F1E), C.bg], stops: [0, .6, 1]),
                    ),
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  top: w * .78 - 58,
                  child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    _btn('Play', Icons.play_arrow_rounded, Colors.white, const Color(0xFF0A0F1E), () => _open(b)),
                    const SizedBox(width: 9),
                    _btn('Premium', Icons.workspace_premium_rounded, C.red, Colors.white, () => Navigator.push(context, slideRoute(const PremiumPage()))),
                  ]),
                ),
              ]),
            );
          },
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 4,
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            for (var k = 0; k < on.length; k++)
              AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: k == _i ? 20 : 6,
                height: 4,
                decoration: BoxDecoration(color: k == _i ? C.gold : const Color(0x55FFFFFF), borderRadius: BorderRadius.circular(3)),
              ),
          ]),
        ),
      ]),
    );
  }

  Widget _btn(String t, IconData ic, Color bg, Color fg, VoidCallback onTap) {
    return Pressable(
      onTap: onTap,
      child: Container(
        height: 36,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(7),
          boxShadow: bg == C.red ? [const BoxShadow(color: Color(0x80E53935), blurRadius: 14, offset: Offset(0, 4), spreadRadius: -4)] : null,
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(ic, size: 16, color: fg),
          const SizedBox(width: 5),
          Text(t, style: TextStyle(color: fg, fontSize: 14, fontWeight: FontWeight.w700)),
        ]),
      ),
    );
  }
}
