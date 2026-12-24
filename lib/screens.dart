import 'package:flutter/cupertino.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'data.dart';
import 'main.dart';

const _card = Color(0xFF151515);
const _line = Color(0xFF2A2A2A);
const _grey = TextStyle(color: CupertinoColors.systemGrey, fontSize: 14);

/// المادة: (اسم ملف الرسم، رمز بديل)
const _subjects = {
  'الرياضيات': ('math', '∑'),
  'اللغة العربية': ('arabic', 'ع'),
  'اللغة الإنكليزية': ('english', 'ABC'),
  'الحاسوب': ('computer', '</>'),
  'الكيمياء': ('chemistry', '⚗'),
  'الفيزياء': ('physics', '⚛'),
  'الأحياء': ('biology', '✿'),
  'التربية الإسلامية': ('islamic', '☾'),
};

void _push(BuildContext c, Widget w) => Navigator.push(c, CupertinoPageRoute(builder: (_) => w));

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeState();
}

class _HomeState extends State<HomeScreen> {
  late Future<List<Doc>> index = loadIndex();
  String section = '';

  @override
  Widget build(BuildContext context) => CupertinoPageScaffold(
        child: FutureBuilder<List<Doc>>(
          future: index,
          builder: (context, snap) {
            final all = snap.data ?? [];
            final sections = {for (final d in all) if (d.section.isNotEmpty) d.section};
            final docs = all.where((d) => section.isEmpty || d.section == section).toList();
            final subjects = {for (final d in docs) if (d.subject.isNotEmpty) d.subject};
            return CustomScrollView(
              physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
              slivers: [
                CupertinoSliverNavigationBar(
                  largeTitle: const Text(appName),
                  trailing: CupertinoButton(
                    padding: EdgeInsets.zero,
                    onPressed: signOut,
                    child: Text(user == null ? 'تسجيل الدخول' : 'خروج'),
                  ),
                ),
                CupertinoSliverRefreshControl(onRefresh: () async {
                  final next = loadIndex();
                  await next;
                  if (mounted) setState(() => index = next);
                }),
                if (snap.hasError)
                  _message('تعذّر قراءة weo.json. تحقق من صيغته ثم اسحب للتحديث.\n${snap.error}')
                else if (!snap.hasData)
                  const SliverToBoxAdapter(child: CupertinoActivityIndicator())
                else if (all.isEmpty)
                  _message('لا توجد ملفات بعد. أضفها إلى weo.json.'),
                if (sections.isNotEmpty)
                  SliverToBoxAdapter(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.all(16),
                      child: Row(children: [
                        for (final s in ['', ...sections])
                          Padding(
                            padding: const EdgeInsetsDirectional.only(end: 8),
                            child: CupertinoButton(
                              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
                              color: s == section ? CupertinoColors.white : _card,
                              borderRadius: BorderRadius.circular(30),
                              onPressed: () => setState(() => section = s),
                              child: Text(s.isEmpty ? 'الكل' : s,
                                  style: TextStyle(
                                      fontSize: 15,
                                      color: s == section ? CupertinoColors.black : CupertinoColors.white)),
                            ),
                          ),
                      ]),
                    ),
                  ),
                SliverPadding(
                  padding: const EdgeInsets.all(16),
                  sliver: SliverGrid.count(
                    crossAxisCount: 2,
                    mainAxisSpacing: 14,
                    crossAxisSpacing: 14,
                    childAspectRatio: 1.28,
                    children: [
                      for (final s in subjects)
                        SubjectCard(s, () => _push(context,
                            FilesScreen(s, docs.where((d) => d.subject == s).toList()))),
                    ],
                  ),
                ),
                SliverList.list(children: [
                  for (final d in docs.where((d) => d.subject.isEmpty)) DocTile(d),
                  const SizedBox(height: 40),
                ]),
              ],
            );
          },
        ),
      );

  Widget _message(String t) => SliverToBoxAdapter(
      child: Padding(padding: const EdgeInsets.all(32), child: Text(t, textAlign: TextAlign.center, style: _grey)));
}

/// زر ينكمش عند اللمس مثل iOS.
class Pressable extends StatefulWidget {
  final Widget child;
  final VoidCallback onTap;
  const Pressable({super.key, required this.child, required this.onTap});
  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool down = false;
  @override
  Widget build(BuildContext context) => GestureDetector(
        onTapDown: (_) => setState(() => down = true),
        onTapUp: (_) => setState(() => down = false),
        onTapCancel: () => setState(() => down = false),
        onTap: widget.onTap,
        child: AnimatedScale(
            scale: down ? .95 : 1,
            duration: const Duration(milliseconds: 140),
            curve: Curves.easeOut,
            child: widget.child),
      );
}

class SubjectCard extends StatelessWidget {
  final String name;
  final VoidCallback onTap;
  const SubjectCard(this.name, this.onTap, {super.key});
  @override
  Widget build(BuildContext context) {
    final art = _subjects[name];
    final title = Text(name,
        textAlign: TextAlign.center, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700));
    return Pressable(
      onTap: onTap,
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
            color: _card, borderRadius: BorderRadius.circular(30), border: Border.all(color: _line)),
        child: art == null
            ? Center(child: title)
            : Stack(children: [
                Positioned(
                  left: 4,
                  bottom: -8,
                  width: 100,
                  height: 90,
                  child: Image.asset('assets/icons_with_s/${art.$1}.png',
                      fit: BoxFit.contain,
                      alignment: Alignment.bottomLeft,
                      errorBuilder: (_, __, ___) => FittedBox(
                          child: Text(art.$2,
                              textDirection: TextDirection.ltr,
                              style: const TextStyle(color: Color(0xFFBBBBBB))))),
                ),
                Positioned(top: 18, right: 18, left: 10, child: Align(alignment: Alignment.centerRight, child: title)),
              ]),
      ),
    );
  }
}

class FilesScreen extends StatelessWidget {
  final String title;
  final List<Doc> docs;
  const FilesScreen(this.title, this.docs, {super.key});
  @override
  Widget build(BuildContext context) => CupertinoPageScaffold(
        navigationBar: CupertinoNavigationBar(middle: Text(title)),
        child: SafeArea(child: ListView(children: [for (final d in docs) DocTile(d)])),
      );
}

class DocTile extends StatelessWidget {
  final Doc doc;
  const DocTile(this.doc, {super.key});

  void open(BuildContext context) {
    if (user != null) return _push(context, Reader(doc));
    showCupertinoDialog(
      context: context,
      builder: (d) => CupertinoAlertDialog(
        title: const Text('المحتوى مقفل'),
        content: const Text('سجّل الدخول بحساب Google لقراءة هذا الملف.'),
        actions: [
          CupertinoDialogAction(onPressed: () => Navigator.pop(d), child: const Text('لاحقاً')),
          CupertinoDialogAction(
            isDefaultAction: true,
            onPressed: () {
              Navigator.of(context).popUntil((r) => r.isFirst);
              guest.value = false;
            },
            child: const Text('تسجيل الدخول'),
          ),
        ],
      ),
    );
  }

  Widget cover() {
    Widget none() => const Icon(CupertinoIcons.doc_text_fill, size: 30, color: CupertinoColors.systemGrey);
    if (doc.cover.isEmpty) return none();
    return Image.asset(doc.cover,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => rawBase.isEmpty
            ? none()
            : Image.network('$rawBase${doc.cover}', fit: BoxFit.cover, errorBuilder: (_, __, ___) => none()));
  }

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
        child: Pressable(
          onTap: () => open(context),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: _card, borderRadius: BorderRadius.circular(20)),
            child: Row(children: [
              ClipRRect(
                  borderRadius: BorderRadius.circular(12), child: SizedBox(width: 54, height: 66, child: cover())),
              const SizedBox(width: 14),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(doc.title, style: const TextStyle(fontWeight: FontWeight.w600)),
                  if (doc.description.isNotEmpty) Text(doc.description, style: _grey),
                  if (doc.grade.isNotEmpty)
                    Text(doc.grade, style: _grey.copyWith(color: CupertinoColors.systemBlue)),
                ]),
              ),
              Icon(user == null ? CupertinoIcons.lock_fill : CupertinoIcons.chevron_back,
                  size: 18, color: CupertinoColors.systemGrey),
            ]),
          ),
        ),
      );
}

class Reader extends StatefulWidget {
  final Doc doc;
  const Reader(this.doc, {super.key});
  @override
  State<Reader> createState() => _ReaderState();
}

class _ReaderState extends State<Reader> {
  late final text = load(widget.doc.path);
  @override
  Widget build(BuildContext context) => CupertinoPageScaffold(
        navigationBar: CupertinoNavigationBar(middle: Text(widget.doc.title)),
        child: SafeArea(
          child: FutureBuilder<String>(
            future: text,
            builder: (_, s) {
              if (s.hasError) return const Center(child: Text('الملف غير موجود. تحقق من path في weo.json.'));
              if (!s.hasData) return const Center(child: CupertinoActivityIndicator());
              return SingleChildScrollView(
                padding: const EdgeInsets.all(18),
                child: SizedBox(
                  width: double.infinity,
                  child: MarkdownBody(
                    data: widget.doc.format.startsWith('telegram') ? telegram(s.data!) : s.data!,
                    softLineBreak: true,
                    imageDirectory: rawBase.isEmpty ? null : '${rawBase}lib/contact/',
                  ),
                ),
              );
            },
          ),
        ),
      );
}
