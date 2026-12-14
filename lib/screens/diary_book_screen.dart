import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/diary_model.dart';
import '../models/note_model.dart';
import '../data/covers_catalog.dart';
import '../data/papers_catalog.dart';
import '../widgets/paper_background.dart';

class DiaryBookScreen extends StatefulWidget {
  final DiaryBook book;
  const DiaryBookScreen({super.key, required this.book});

  @override
  State<DiaryBookScreen> createState() => _DiaryBookScreenState();
}

class _DiaryBookScreenState extends State<DiaryBookScreen> {
  late PageController _pageController;
  late DiaryBook _book;
  double _currentPageValue = 0.0;
  int _currentIndex = 0; // 0 = الغلاف، 1..N = الصفحات

  final Map<String, TextEditingController> _titleCtrls = {};
  final Map<String, TextEditingController> _contentCtrls = {};

  @override
  void initState() {
    super.initState();
    _book = widget.book;
    if (_book.pages.isEmpty) {
      _book.pages.add(_createEmptyPage(1));
    }
    _initControllers();
    _pageController = PageController();
    _pageController.addListener(() {
      setState(() {
        _currentPageValue = _pageController.page ?? 0.0;
      });
    });
  }

  void _initControllers() {
    for (final p in _book.pages) {
      _titleCtrls.putIfAbsent(p.id, () => TextEditingController(text: p.title));
      _contentCtrls.putIfAbsent(
          p.id, () => TextEditingController(text: p.content));
    }
  }

  DiaryPage _createEmptyPage(int num) {
    final today =
        '${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}';
    return DiaryPage(
      id: const Uuid().v4(),
      title: 'صفحة $num',
      content: '',
      date: today,
      paperId: 'corners_rose_1',
    );
  }

  void _syncControllersToModel() {
    for (final p in _book.pages) {
      if (_titleCtrls.containsKey(p.id)) p.title = _titleCtrls[p.id]!.text;
      if (_contentCtrls.containsKey(p.id)) {
        p.content = _contentCtrls[p.id]!.text;
      }
    }
  }

  void _addNewPage() {
    _syncControllersToModel();
    final newPage = _createEmptyPage(_book.pages.length + 1);
    setState(() {
      _book.pages.add(newPage);
      _initControllers();
    });
    _pageController.animateToPage(
      _book.pages.length, // آخر صفحة (لأن 0 هو الغلاف)
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOutCubic,
    );
  }

  DiaryPage? get _activePage {
    if (_currentIndex == 0 || _currentIndex > _book.pages.length) return null;
    return _book.pages[_currentIndex - 1];
  }

  void _openPaperPicker() {
    final page = _activePage;
    if (page == null) return;
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFFFFFAF5),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) {
        return DefaultTabController(
          length: 2,
          child: SizedBox(
            height: 360,
            child: Column(
              children: [
                const SizedBox(height: 12),
                const Text('اختر ورق هذه الصفحة',
                    style:
                        TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                const TabBar(
                  labelColor: Color(0xFF9C7614),
                  indicatorColor: Color(0xFFC59B27),
                  tabs: [
                    Tab(text: 'ورود في الأركان'),
                    Tab(text: 'أرضية ورود خفيفة'),
                  ],
                ),
                Expanded(
                  child: TabBarView(
                    children: [
                      _paperGrid(page, PaperStyleType.corners),
                      _paperGrid(page, PaperStyleType.fullLight),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _paperGrid(DiaryPage page, PaperStyleType type) {
    final items = PapersCatalog.papers.where((p) => p.type == type).toList();
    return GridView.builder(
      padding: const EdgeInsets.all(14),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final paper = items[index];
        return GestureDetector(
          onTap: () {
            setState(() => page.paperId = paper.id);
            Navigator.pop(context);
          },
          child: Container(
            decoration: BoxDecoration(
              color: paper.baseColor,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: page.paperId == paper.id
                    ? const Color(0xFFC59B27)
                    : paper.accentColor.withOpacity(0.4),
                width: page.paperId == paper.id ? 2.5 : 1,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(paper.cornerEmoji, style: const TextStyle(fontSize: 26)),
                const SizedBox(height: 4),
                Text(
                  paper.name,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  style: const TextStyle(fontSize: 10),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _openStickerPicker() {
    final page = _activePage;
    if (page == null) return;
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFFFFFAF5),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) {
        return SizedBox(
          height: 260,
          child: GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: PapersCatalog.availableStickers.length,
            itemBuilder: (context, index) {
              final emoji = PapersCatalog.availableStickers[index];
              return GestureDetector(
                onTap: () {
                  setState(() {
                    page.stickers.add(StickerItem(
                      id: const Uuid().v4(),
                      emojiOrAsset: emoji,
                      x: 110,
                      y: 160,
                    ));
                  });
                  Navigator.pop(context);
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFEAD7C5)),
                  ),
                  child: Center(
                    child: Text(emoji, style: const TextStyle(fontSize: 30)),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  void _saveAndExit() {
    _syncControllersToModel();
    Navigator.pop(context, _book);
  }

  @override
  void dispose() {
    _pageController.dispose();
    for (final c in _titleCtrls.values) {
      c.dispose();
    }
    for (final c in _contentCtrls.values) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cover = CoversCatalog.getById(_book.coverId);
    final totalItems = _book.pages.length + 1; // الغلاف + الصفحات

    return WillPopScope(
      onWillPop: () async {
        _saveAndExit();
        return false;
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFEDE0D4),
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          iconTheme: const IconThemeData(color: Color(0xFF6D4C41)),
          centerTitle: true,
          title: Text(
            _currentIndex == 0
                ? _book.title
                : 'صفحة $_currentIndex من ${_book.pages.length}',
            style: const TextStyle(
              color: Color(0xFF6D4C41),
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
          actions: [
            IconButton(
              tooltip: 'إضافة صفحة جديدة',
              onPressed: _addNewPage,
              icon: const Icon(Icons.note_add_outlined),
            ),
          ],
        ),
        body: Column(
          children: [
            // تقليب صفحات الكتاب بصباعك مع حركة 3D
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: totalItems,
                onPageChanged: (idx) => setState(() => _currentIndex = idx),
                itemBuilder: (context, index) {
                  final delta = index - _currentPageValue;
                  final transform = Matrix4.identity()
                    ..setEntry(3, 2, 0.0014)
                    ..rotateY(delta * -0.85);

                  Widget pageContent;
                  if (index == 0) {
                    // صفحة الغلاف
                    pageContent = _buildCoverPage(cover);
                  } else {
                    // صفحة كتابة داخلية
                    final page = _book.pages[index - 1];
                    pageContent = _buildWritingPage(page);
                  }

                  return Transform(
                    alignment: delta >= 0
                        ? Alignment.centerRight
                        : Alignment.centerLeft,
                    transform: transform,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 8),
                      child: pageContent,
                    ),
                  );
                },
              ),
            ),

            // الشريط السفلي
            Container(
              margin: const EdgeInsets.fromLTRB(14, 4, 14, 14),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFFFFFAF4),
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: const Color(0xFFEAD7C5)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  if (_currentIndex == 0)
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFC59B27),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      onPressed: () {
                        _pageController.animateToPage(
                          1,
                          duration: const Duration(milliseconds: 500),
                          curve: Curves.easeInOutCubic,
                        );
                      },
                      icon: const Icon(Icons.auto_stories),
                      label: const Text('افتح الدفتر (أو اسحب بصباعك)'),
                    )
                  else ...[
                    _BookToolBtn(
                      icon: Icons.add_box_outlined,
                      label: 'صفحة +',
                      onTap: _addNewPage,
                    ),
                    _BookToolBtn(
                      icon: Icons.palette_outlined,
                      label: 'الورق',
                      onTap: _openPaperPicker,
                    ),
                    _BookToolBtn(
                      icon: Icons.emoji_emotions_outlined,
                      label: 'ملصقات',
                      onTap: _openStickerPicker,
                    ),
                    // الزرار الذهبي بالقلم للحفظ
                    GestureDetector(
                      onTap: _saveAndExit,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 10),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(24),
                          gradient: const LinearGradient(
                            colors: [
                              Color(0xFFF3D58D),
                              Color(0xFFC59B27),
                              Color(0xFF9C7614)
                            ],
                          ),
                        ),
                        child: const Row(
                          children: [
                            Icon(Icons.edit_rounded,
                                color: Colors.white, size: 19),
                            SizedBox(width: 5),
                            Text('حفظ',
                                style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCoverPage(BookCoverTheme cover) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: cover.gradientColors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(24),
          bottomLeft: Radius.circular(24),
          topRight: Radius.circular(8),
          bottomRight: Radius.circular(8),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.28),
            blurRadius: 18,
            offset: const Offset(6, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: 0,
            top: 0,
            bottom: 0,
            width: 22,
            child: Container(
              color: Colors.black.withOpacity(0.2),
            ),
          ),
          Container(
            margin: const EdgeInsets.fromLTRB(22, 24, 38, 24),
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              border: Border.all(color: cover.borderColor, width: 2.2),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(cover.emblemEmoji, style: const TextStyle(fontSize: 72)),
                const SizedBox(height: 24),
                Text(
                  _book.title,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                    color: cover.textColor,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  _book.subtitle,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    color: cover.textColor.withOpacity(0.85),
                  ),
                ),
                const SizedBox(height: 40),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.22),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '👈 اسحب بصباعك لقلب الصفحة',
                    style: TextStyle(
                      color: cover.textColor,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWritingPage(DiaryPage page) {
    final paper = PapersCatalog.getById(page.paperId);
    return PaperBackgroundWidget(
      paper: paper,
      showLines: page.showLines,
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 46, 22, 46),
            child: Column(
              children: [
                TextField(
                  controller: _titleCtrls[page.id],
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: page.fontSize + 3,
                    fontWeight: FontWeight.bold,
                    color: Color(page.textColorValue),
                  ),
                  decoration: const InputDecoration(
                    hintText: 'عنوان الصفحة...',
                    border: InputBorder.none,
                  ),
                ),
                Text(
                  page.date,
                  style: TextStyle(fontSize: 12, color: paper.accentColor),
                ),
                Divider(color: paper.accentColor.withOpacity(0.35)),
                Expanded(
                  child: TextField(
                    controller: _contentCtrls[page.id],
                    maxLines: null,
                    expands: true,
                    style: TextStyle(
                      fontSize: page.fontSize,
                      height: 1.8,
                      color: Color(page.textColorValue),
                    ),
                    decoration: const InputDecoration(
                      hintText: 'اكتب ذكرياتك في هذه الصفحة...',
                      border: InputBorder.none,
                    ),
                  ),
                ),
              ],
            ),
          ),
          ...page.stickers.map((sticker) {
            return Positioned(
              left: sticker.x,
              top: sticker.y,
              child: GestureDetector(
                onPanUpdate: (details) {
                  setState(() {
                    sticker.x += details.delta.dx;
                    sticker.y += details.delta.dy;
                  });
                },
                onDoubleTap: () {
                  setState(() =>
                      page.stickers.removeWhere((s) => s.id == sticker.id));
                },
                child: Text(
                  sticker.emojiOrAsset,
                  style: const TextStyle(fontSize: 42),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _BookToolBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _BookToolBtn(
      {required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: const Color(0xFF7A5638), size: 23),
          const SizedBox(height: 3),
          Text(label,
              style: const TextStyle(
                  fontSize: 11,
                  color: Color(0xFF7A5638),
                  fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
