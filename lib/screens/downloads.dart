import 'package:flutter/material.dart';

import '../data.dart';
import '../main.dart';
import '../ui.dart';
import 'player.dart';
import 'reels.dart';

/// Profile → Downloads: యాప్‌లో సేవ్ చేసిన పాటలు, వీడియోలు
class DownloadsPage extends StatefulWidget {
  const DownloadsPage({super.key});
  @override
  State<DownloadsPage> createState() => _DownloadsPageState();
}

class _DownloadsPageState extends State<DownloadsPage> {
  int _tab = 0; // 0 వీడియోలు, 1 పాటలు

  /// key → (విభాగం, స్థానం, పాటా?)
  static final Map<String, (Section, int, bool)> _where = () {
    final m = <String, (Section, int, bool)>{};
    for (final s in Catalog.audio) {
      for (var i = 0; i < s.items.length; i++) m[s.items[i].key] = (s, i, true);
    }
    for (final s in [...Catalog.videos, ...Catalog.pp1, ...Catalog.pp2, ...Catalog.stories]) {
      for (var i = 0; i < s.items.length; i++) m[s.items[i].key] = (s, i, false);
    }
    return m;
  }();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const PageHead('Downloads', blackTop: false),
      bottomNavigationBar: const BottomBar(),
      body: ListenableBuilder(
        listenable: Store.I,
        builder: (context, _) {
          final all = [for (final k in Store.I.downloads) if (Store.I.downloaded(k) && _where[k] != null) k];
          final videos = [for (final k in all) if (!_where[k]!.$3) k];
          final songs = [for (final k in all) if (_where[k]!.$3) k];
          final list = _tab == 0 ? videos : songs;
          return Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 4, 14, 6),
              child: Container(
                height: 44,
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(color: C.card, borderRadius: BorderRadius.circular(22), border: Border.all(color: Colors.white10)),
                child: Row(children: [
                  _seg(0, Icons.smart_display_rounded, 'వీడియోలు', videos.length),
                  _seg(1, Icons.music_note_rounded, 'పాటలు', songs.length),
                ]),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 2, 18, 8),
              child: Row(children: const [
                Icon(Icons.offline_pin_rounded, size: 15, color: Color(0xFF3FD48F)),
                SizedBox(width: 6),
                Expanded(child: Text('ఇవి యాప్‌లోనే ఉంటాయి — Internet లేకపోయినా play అవుతాయి', style: TextStyle(color: C.sub, fontSize: 12))),
              ]),
            ),
            Expanded(child: list.isEmpty ? _empty() : _list(list)),
          ]);
        },
      ),
    );
  }

  Widget _seg(int i, IconData ic, String t, int n) {
    final on = _tab == i;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _tab = i),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          decoration: BoxDecoration(color: on ? Colors.white : Colors.transparent, borderRadius: BorderRadius.circular(18)),
          alignment: Alignment.center,
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(ic, size: 17, color: on ? C.bg : C.sub),
            const SizedBox(width: 6),
            Text('$t ($n)', style: TextStyle(color: on ? C.bg : C.sub, fontSize: 13.5, fontWeight: FontWeight.w700)),
          ]),
        ),
      ),
    );
  }

  Widget _empty() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 90,
            height: 90,
            decoration: BoxDecoration(color: C.card, shape: BoxShape.circle, border: Border.all(color: Colors.white10)),
            child: const Icon(Icons.download_rounded, size: 42, color: C.sub),
          ),
          const SizedBox(height: 16),
          Text(_tab == 0 ? 'ఇంకా వీడియోలు download చేయలేదు' : 'ఇంకా పాటలు download చేయలేదు',
              textAlign: TextAlign.center, style: const TextStyle(color: C.text, fontSize: 16, fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          Text(_tab == 0 ? 'Reels / వీడియోల్లో ⬇️ Download నొక్కండి' : 'MP3 player పైన ⬇️ నొక్కండి',
              textAlign: TextAlign.center, style: const TextStyle(color: C.sub, fontSize: 13)),
        ]),
      ),
    );
  }

  Widget _list(List<String> keys) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(14, 2, 14, 24),
      children: [
        for (var n = 0; n < keys.length; n++) _row(keys, n),
      ],
    );
  }

  void _open(List<String> keys, int n) {
    final (s, i, audio) = _where[keys[n]]!;
    if (audio) {
      Navigator.push(context, slideRoute(PlayerPage(section: s, start: i)));
    } else {
      final items = [for (final k in keys) _where[k]!.$1.items[_where[k]!.$2]];
      Navigator.push(context, slideRoute(ReelsViewer(title: 'Downloads', items: items, start: n)));
    }
  }

  Widget _row(List<String> keys, int n) {
    final (s, i, audio) = _where[keys[n]]!;
    final it = s.items[i];
    return Dismissible(
      key: ValueKey(it.key),
      direction: DismissDirection.endToStart,
      background: Container(
        margin: const EdgeInsets.only(bottom: 10),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(color: const Color(0x33E53935), borderRadius: BorderRadius.circular(14)),
        child: const Icon(Icons.delete_outline_rounded, color: C.red),
      ),
      onDismissed: (_) => Store.I.removeDownload(it.key),
      child: Pressable(
        onTap: () => _open(keys, n),
        child: Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(color: C.card, borderRadius: BorderRadius.circular(14), border: Border.all(color: Colors.white10)),
          child: Row(children: [
            SizedBox(
              width: audio ? 58 : 50,
              height: audio ? 58 : 70,
              child: ThumbBox(itemKey: it.key, color: it.color, emoji: it.emoji, glyph: it.glyph, emojiSize: 24, radius: 8),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(it.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: C.text, fontSize: 15, fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text(s.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: C.sub, fontSize: 12.5)),
                const SizedBox(height: 5),
                const Row(children: [
                  Icon(Icons.download_done_rounded, size: 14, color: Color(0xFF3FD48F)),
                  SizedBox(width: 4),
                  Text('Offline', style: TextStyle(color: Color(0xFF3FD48F), fontSize: 11.5, fontWeight: FontWeight.w600)),
                ]),
              ]),
            ),
            Container(
              width: 38,
              height: 38,
              decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
              child: Icon(audio ? Icons.music_note_rounded : Icons.play_arrow_rounded, color: C.bg, size: 22),
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline_rounded, color: C.sub, size: 20),
              onPressed: () => Store.I.removeDownload(it.key),
              tooltip: 'తీసేయండి',
            ),
          ]),
        ),
      ),
    );
  }
}
