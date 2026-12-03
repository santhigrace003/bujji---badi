import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';

import '../data.dart';
import '../main.dart';
import '../ui.dart';

/// Premium Audio Player
class PlayerPage extends StatefulWidget {
  final Section section;
  final int start;
  const PlayerPage({super.key, required this.section, required this.start});
  @override
  State<PlayerPage> createState() => _PlayerPageState();
}

class _PlayerPageState extends State<PlayerPage> {
  final _ap = AudioPlayer();
  final _sug = ScrollController();
  late int _idx = widget.start;
  bool _playing = false;
  Duration _pos = Duration.zero;
  Duration _dur = const Duration(seconds: 48);
  Timer? _sim; // ఫైల్ లేనప్పుడు demo progress
  final List<StreamSubscription> _subs = [];

  List<Item> get _items => widget.section.items.take(9).toList();
  Item get _cur => _items[_idx];

  @override
  void initState() {
    super.initState();
    _subs.add(_ap.onPositionChanged.listen((p) => setState(() => _pos = p)));
    _subs.add(_ap.onDurationChanged.listen((d) => setState(() => _dur = d)));
    _subs.add(_ap.onPlayerComplete.listen((_) => _step(1)));
    WidgetsBinding.instance.addPostFrameCallback((_) => _play(_idx));
  }

  @override
  void dispose() {
    for (final s in _subs) {
      s.cancel();
    }
    _sim?.cancel();
    _ap.dispose();
    _sug.dispose();
    super.dispose();
  }

  Future<void> _play(int i) async {
    _sim?.cancel();
    await _ap.stop();
    setState(() {
      _idx = i;
      _pos = Duration.zero;
      _dur = const Duration(seconds: 48);
      _playing = true;
    });
    Store.I.addView(_cur.key);
    final f = Store.I.media(_cur.key);
    if (f != null) {
      await _ap.play(DeviceFileSource(f));
    } else {
      _sim = Timer.periodic(const Duration(milliseconds: 250), (_) {
        if (!_playing) return;
        setState(() => _pos += const Duration(milliseconds: 250));
        if (_pos >= _dur) _step(1);
      });
    }
    _scrollToCur();
  }

  void _scrollToCur() {
    if (!_sug.hasClients) return;
    final w = (MediaQuery.of(context).size.width - 28 - 4 * 8) / 4.5;
    final target = (_idx * (w + 8)).clamp(0.0, _sug.position.maxScrollExtent);
    _sug.animateTo(target, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
  }

  void _step(int d) => _play((_idx + d + _items.length) % _items.length);

  Future<void> _toggle() async {
    final hasFile = Store.I.media(_cur.key) != null;
    if (_playing) {
      if (hasFile) await _ap.pause();
      setState(() => _playing = false);
    } else {
      if (hasFile) await _ap.resume();
      setState(() => _playing = true);
    }
  }

  Future<void> _seek(int sec) async {
    var p = _pos + Duration(seconds: sec);
    if (p < Duration.zero) p = Duration.zero;
    if (p > _dur) p = _dur - const Duration(milliseconds: 300);
    if (Store.I.media(_cur.key) != null) await _ap.seek(p);
    setState(() => _pos = p);
  }

  String _t(Duration d) => '${d.inMinutes}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final artW = (w * .56).clamp(160.0, 240.0);
    final pc = (kPal[_cur.color] ?? kPal['teal']!);
    final frac = _dur.inMilliseconds == 0 ? 0.0 : (_pos.inMilliseconds / _dur.inMilliseconds).clamp(0.0, 1.0);
    final sw = (w - 28 - 4 * 8) / 4.5;
    return Scaffold(
      appBar: PageHead(widget.section.name, actions: [DownloadButton(key: ValueKey('dl${_cur.key}'), itemKey: _cur.key, reel: false)]),
      bottomNavigationBar: const BottomBar(),
      body: Stack(children: [
        // వెనుక మెత్తని రంగు వెలుగు
        Positioned(
          top: -60,
          left: -40,
          right: -40,
          height: 420,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(colors: [pc[0].withOpacity(.32), pc[1].withOpacity(.12), Colors.transparent], stops: const [0, .45, 1]),
            ),
          ),
        ),
        ListView(
          padding: const EdgeInsets.only(top: 20, bottom: 24),
          children: [
            Center(
              child: SizedBox(
                width: artW,
                child: AspectRatio(
                  aspectRatio: 6 / 7,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(kRadius),
                      boxShadow: const [BoxShadow(color: Colors.black87, blurRadius: 40, offset: Offset(0, 24), spreadRadius: -18)],
                    ),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      child: ThumbBox(key: ValueKey(_cur.key), itemKey: _cur.key, color: _cur.color, emoji: _cur.emoji, glyph: _cur.glyph, emojiSize: 80),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 22),
              child: Column(children: [
                Text('${widget.section.name} · MP3'.toUpperCase(),
                    style: const TextStyle(color: C.gold, fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: .8)),
                const SizedBox(height: 5),
                Text(_cur.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: C.text, fontSize: 22, fontWeight: FontWeight.w700)),
                const SizedBox(height: 16),
                SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    trackHeight: 4,
                    activeTrackColor: C.gold,
                    inactiveTrackColor: Colors.white24,
                    thumbColor: Colors.white,
                    overlayShape: SliderComponentShape.noOverlay,
                    thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                  ),
                  child: Slider(
                    value: frac,
                    onChanged: (v) {
                      final p = Duration(milliseconds: (v * _dur.inMilliseconds).round());
                      if (Store.I.media(_cur.key) != null) _ap.seek(p);
                      setState(() => _pos = p);
                    },
                  ),
                ),
                const SizedBox(height: 8),
                Row(children: [
                  Text(_t(_pos), style: const TextStyle(color: C.sub, fontSize: 11)),
                  const Spacer(),
                  Text('${_idx + 1} / ${_items.length}', style: const TextStyle(color: C.sub, fontSize: 11)),
                  const Spacer(),
                  Text(_t(_dur), style: const TextStyle(color: C.sub, fontSize: 11)),
                ]),
                const SizedBox(height: 14),
                Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  _seekBtn(false),
                  const SizedBox(width: 30),
                  Pressable(
                    onTap: _toggle,
                    child: Container(
                      width: 72,
                      height: 72,
                      decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle, boxShadow: [BoxShadow(color: Colors.black54, blurRadius: 26, offset: Offset(0, 12), spreadRadius: -8)]),
                      child: Icon(_playing ? Icons.pause_rounded : Icons.play_arrow_rounded, size: 38, color: C.bg),
                    ),
                  ),
                  const SizedBox(width: 30),
                  _seekBtn(true),
                ]),
              ]),
            ),
            if (Store.I.media(_cur.key) == null)
              const Padding(
                padding: EdgeInsets.only(top: 10),
                child: Center(child: Text('MP3 ఫైల్ Admin Panel లో జోడించండి', style: TextStyle(color: C.dim, fontSize: 11.5))),
              ),
            RowHeader('Suggestions', onAll: () => Navigator.maybePop(context)),
            SizedBox(
              height: sw * 10 / 7,
              child: ListView.separated(
                controller: _sug,
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                itemCount: _items.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (_, i) => SizedBox(
                  width: sw,
                  child: Stack(children: [
                    Tile(
                      itemKey: _items[i].key,
                      title: _items[i].title,
                      color: _items[i].color,
                      emoji: _items[i].emoji,
                      glyph: _items[i].glyph,
                      emojiSize: 30,
                      play: i != _idx,
                      onTap: () => _play(i),
                    ),
                    if (i == _idx)
                      Positioned.fill(
                        child: IgnorePointer(
                          child: DecoratedBox(
                            decoration: BoxDecoration(borderRadius: BorderRadius.circular(kRadius), border: Border.all(color: C.gold, width: 2)),
                          ),
                        ),
                      ),
                  ]),
                ),
              ),
            ),
          ],
        ),
      ]),
    );
  }

  Widget _seekBtn(bool fwd) {
    return Pressable(
      onTap: () => _seek(fwd ? 10 : -10),
      child: SizedBox(
        width: 48,
        height: 48,
        child: Stack(alignment: Alignment.center, children: [
          Icon(fwd ? Icons.rotate_right_rounded : Icons.rotate_left_rounded, size: 40, color: C.text),
          const Padding(
            padding: EdgeInsets.only(top: 2),
            child: Text('10', style: TextStyle(color: C.text, fontSize: 10, fontWeight: FontWeight.w700)),
          ),
        ]),
      ),
    );
  }
}
