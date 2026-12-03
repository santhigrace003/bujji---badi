import 'dart:io';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../data.dart';
import '../ui.dart';

/// Admin Panel: బ్యానర్లు, బొమ్మలు (thumbnails), MP3 / వీడియో ఫైల్స్
class AdminPage extends StatelessWidget {
  const AdminPage({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: C.bg,
          surfaceTintColor: Colors.transparent,
          titleSpacing: 0,
          flexibleSpace: Align(
            alignment: Alignment.topCenter,
            child: SizedBox(height: MediaQuery.of(context).padding.top, width: double.infinity, child: const ColoredBox(color: Colors.black)),
          ),
          leading: IconButton(icon: const Icon(Icons.arrow_back_rounded, size: 23), onPressed: () => Navigator.maybePop(context)),
          title: const Text('Admin Panel', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
          bottom: const TabBar(
            indicatorColor: C.blue,
            labelColor: Colors.white,
            unselectedLabelColor: C.sub,
            dividerColor: C.line,
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: [Tab(text: 'బ్యానర్లు'), Tab(text: 'బొమ్మలు'), Tab(text: 'ఫైల్స్'), Tab(text: 'Notifications')],
          ),
        ),
        body: ListenableBuilder(
          listenable: Store.I,
          builder: (context, _) => const TabBarView(children: [_Banners(), _Thumbs(), _Files(), _Notes()]),
        ),
      ),
    );
  }
}

Future<String?> _pickImage(int maxW) async {
  final x = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: maxW.toDouble(), imageQuality: 92);
  if (x == null) return null;
  return Store.I.keepFile(x.path);
}

enum Kind { audio, video }

Future<String?> _pickFile(Kind kind) async {
  final group = kind == Kind.audio
      ? const XTypeGroup(label: 'audio', mimeTypes: ['audio/*'], extensions: ['mp3', 'm4a', 'aac', 'wav', 'ogg'])
      : const XTypeGroup(label: 'video', mimeTypes: ['video/*'], extensions: ['mp4', 'mkv', 'webm', '3gp', 'mov']);
  final XFile? x = await openFile(acceptedTypeGroups: [group]);
  if (x == null) return null;
  return Store.I.keepXFile(x);
}

class _Banners extends StatelessWidget {
  const _Banners();
  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        const _Hint('హోమ్ పైన బ్యానర్లు. బొమ్మ మార్చండి, ఆన్/ఆఫ్ చేయండి. సరైన size: 1080 × 1080.'),
        for (var i = 0; i < Catalog.banners.length; i++)
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(color: C.card, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.white10)),
            child: Column(children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                child: AspectRatio(
                  aspectRatio: 16 / 9,
                  child: () {
                    final c = Store.I.bannerImg['$i'] as String?;
                    return (c != null && File(c).existsSync())
                        ? Image.file(File(c), fit: BoxFit.cover, alignment: Alignment.topCenter)
                        : Image.asset(Catalog.banners[i].asset, fit: BoxFit.cover, alignment: Alignment.topCenter);
                  }(),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 6, 6, 6),
                child: Row(children: [
                  Expanded(child: Text('${i + 1}. ${Catalog.banners[i].title}', style: const TextStyle(color: C.text, fontWeight: FontWeight.w600))),
                  Switch(
                    value: Store.I.bannerOn[i],
                    activeColor: C.blue,
                    onChanged: (v) {
                      Store.I.bannerOn[i] = v;
                      Store.I.save();
                    },
                  ),
                  IconButton(
                    tooltip: 'బొమ్మ మార్చండి',
                    icon: const Icon(Icons.image_outlined, color: C.text),
                    onPressed: () async {
                      final p = await _pickImage(1440);
                      if (p == null) return;
                      Store.I.bannerImg['$i'] = p;
                      Store.I.save();
                    },
                  ),
                  if (Store.I.bannerImg['$i'] != null)
                    IconButton(
                      tooltip: 'అసలు బొమ్మ',
                      icon: const Icon(Icons.restore_rounded, color: C.sub),
                      onPressed: () {
                        Store.I.bannerImg.remove('$i');
                        Store.I.save();
                      },
                    ),
                ]),
              ),
            ]),
          ),
      ],
    );
  }
}

class _Thumbs extends StatelessWidget {
  const _Thumbs();
  @override
  Widget build(BuildContext context) {
    final groups = <String, List<Section>>{
      'Pre Primary 1': Catalog.pp1,
      'Pre Primary 2': Catalog.pp2,
      'Entertainment': Catalog.videos,
      'Story World': Catalog.stories,
      'MP3 పాటలు': Catalog.audio,
    };
    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        const _Hint('బాక్సులకు మీ బొమ్మలు పెట్టండి. సరైన size: 700 × 1000.'),
        for (final g in groups.entries) ...[
          Padding(padding: const EdgeInsets.fromLTRB(2, 14, 2, 8), child: Text(g.key, style: const TextStyle(color: C.text, fontSize: 16, fontWeight: FontWeight.w700))),
          for (final s in g.value)
            Theme(
              data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
              child: Container(
                margin: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(color: C.card, borderRadius: BorderRadius.circular(12)),
                child: ExpansionTile(
                  leading: SizedBox(width: 34, height: 48, child: ThumbBox(itemKey: s.key, color: s.color, emoji: s.emoji, emojiSize: 18, radius: 5)),
                  title: Text(s.name, style: const TextStyle(color: C.text, fontSize: 14.5)),
                  subtitle: Text('${s.items.length} బాక్సులు', style: const TextStyle(color: C.sub, fontSize: 11.5)),
                  children: [
                    _ThumbRow(itemKey: s.key, title: '${s.name} (బయటి బాక్సు)', color: s.color, emoji: s.emoji),
                    for (final it in s.items.take(9)) _ThumbRow(itemKey: it.key, title: it.title, color: it.color, emoji: it.emoji, glyph: it.glyph),
                  ],
                ),
              ),
            ),
        ],
      ],
    );
  }
}

class _ThumbRow extends StatelessWidget {
  final String itemKey, title, color, emoji, glyph;
  const _ThumbRow({required this.itemKey, required this.title, required this.color, this.emoji = '', this.glyph = ''});
  @override
  Widget build(BuildContext context) {
    final has = Store.I.thumb(itemKey) != null;
    return ListTile(
      dense: true,
      leading: SizedBox(width: 30, height: 42, child: ThumbBox(itemKey: itemKey, color: color, emoji: emoji, glyph: glyph, emojiSize: 16, radius: 4)),
      title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: C.text, fontSize: 13.5)),
      trailing: Row(mainAxisSize: MainAxisSize.min, children: [
        if (has)
          IconButton(
            icon: const Icon(Icons.delete_outline_rounded, color: C.sub, size: 20),
            onPressed: () => Store.I.setMeta(itemKey, 'thumb', null),
          ),
        IconButton(
          icon: Icon(has ? Icons.edit_outlined : Icons.add_photo_alternate_outlined, color: C.blue, size: 21),
          onPressed: () async {
            final p = await _pickImage(1100);
            if (p != null) Store.I.setMeta(itemKey, 'thumb', p);
          },
        ),
      ]),
    );
  }
}

class _Files extends StatelessWidget {
  const _Files();
  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        const _Hint('పాటలకు MP3, మిగతా వాటికి వీడియో (MP4) జోడించండి. ఫైల్ ఫోన్‌లోనే సేవ్ అవుతుంది.'),
        _group(context, 'MP3 పాటలు', Catalog.audio, Kind.audio),
        _group(context, 'Entertainment వీడియోలు', Catalog.videos, Kind.video),
        _group(context, 'Pre Primary 1 వీడియోలు', Catalog.pp1, Kind.video),
        _group(context, 'Pre Primary 2 వీడియోలు', Catalog.pp2, Kind.video),
        _group(context, 'Story World వీడియోలు', Catalog.stories, Kind.video),
      ],
    );
  }

  Widget _group(BuildContext context, String title, List<Section> list, Kind type) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(padding: const EdgeInsets.fromLTRB(2, 14, 2, 8), child: Text(title, style: const TextStyle(color: C.text, fontSize: 16, fontWeight: FontWeight.w700))),
      for (final s in list)
        Theme(
          data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
          child: Container(
            margin: const EdgeInsets.only(bottom: 8),
            decoration: BoxDecoration(color: C.card, borderRadius: BorderRadius.circular(12)),
            child: ExpansionTile(
              title: Text(s.name, style: const TextStyle(color: C.text, fontSize: 14.5)),
              subtitle: Text('${s.items.take(9).where((i) => Store.I.media(i.key) != null).length} / ${s.items.take(9).length} ఫైల్స్',
                  style: const TextStyle(color: C.sub, fontSize: 11.5)),
              children: [
                for (final it in s.items.take(9))
                  ListTile(
                    dense: true,
                    leading: Icon(
                      Store.I.media(it.key) != null ? Icons.check_circle_rounded : (type == Kind.audio ? Icons.music_note_outlined : Icons.movie_outlined),
                      color: Store.I.media(it.key) != null ? const Color(0xFF3FD48F) : C.sub,
                    ),
                    title: Text(it.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: C.text, fontSize: 13.5)),
                    trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                      if (Store.I.media(it.key) != null)
                        IconButton(icon: const Icon(Icons.delete_outline_rounded, color: C.sub, size: 20), onPressed: () => Store.I.setMeta(it.key, 'media', null)),
                      IconButton(
                        icon: const Icon(Icons.upload_file_rounded, color: C.blue, size: 21),
                        onPressed: () async {
                          toast(context, 'ఫైల్ ఎంచుకోండి…');
                          final p = await _pickFile(type);
                          if (p != null) {
                            Store.I.setMeta(it.key, 'media', p);
                            toast(context, 'సేవ్ అయింది ✓');
                          }
                        },
                      ),
                    ]),
                  ),
              ],
            ),
          ),
        ),
    ]);
  }
}

class _Hint extends StatelessWidget {
  final String t;
  const _Hint(this.t);
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: const Color(0x1A4C7BEA), borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0x334C7BEA))),
      child: Text(t, style: const TextStyle(color: Color(0xFFCFE0FF), fontSize: 12.5, height: 1.4)),
    );
  }
}


/// Admin: Notifications పంపడం / తీసేయడం
class _Notes extends StatefulWidget {
  const _Notes();
  @override
  State<_Notes> createState() => _NotesState();
}

class _NotesState extends State<_Notes> {
  final _t = TextEditingController();
  final _b = TextEditingController();

  @override
  void dispose() {
    _t.dispose();
    _b.dispose();
    super.dispose();
  }

  InputDecoration _dec(String h) => InputDecoration(
        hintText: h,
        hintStyle: const TextStyle(color: C.dim),
        filled: true,
        fillColor: C.card,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Colors.white12)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Colors.white12)),
      );

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        const _Hint('ఇక్కడ రాసినది యాప్ పైన గంట (🔔) లో కనిపిస్తుంది.'),
        TextField(controller: _t, style: const TextStyle(color: C.text), decoration: _dec('శీర్షిక (Title)')),
        const SizedBox(height: 10),
        TextField(controller: _b, minLines: 2, maxLines: 4, style: const TextStyle(color: C.text), decoration: _dec('వివరం')),
        const SizedBox(height: 10),
        FilledButton.icon(
          style: FilledButton.styleFrom(backgroundColor: C.blue, minimumSize: const Size.fromHeight(46), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
          icon: const Icon(Icons.send_rounded, size: 18),
          label: const Text('Notification పెట్టండి'),
          onPressed: () {
            if (_t.text.trim().isEmpty) return;
            Store.I.addNote(_t.text.trim(), _b.text.trim());
            _t.clear();
            _b.clear();
            FocusScope.of(context).unfocus();
            toast(context, 'Notification పెట్టబడింది');
          },
        ),
        const SizedBox(height: 18),
        for (final n in Store.I.notes)
          Card(
            color: C.card,
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              title: Text(n['title'] as String? ?? '', style: const TextStyle(color: C.text, fontSize: 14.5, fontWeight: FontWeight.w600)),
              subtitle: Text(n['body'] as String? ?? '', maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: C.sub, fontSize: 12.5)),
              trailing: IconButton(
                icon: const Icon(Icons.delete_outline_rounded, color: C.sub),
                onPressed: () => Store.I.removeNote(n['id'] as String),
              ),
            ),
          ),
      ],
    );
  }
}
