import 'package:flutter/material.dart';
import '../widgets/paper_background.dart';
import 'package:uuid/uuid.dart';
import '../models/diary_model.dart';
import '../data/covers_catalog.dart';
import '../services/storage_service.dart';
import 'diary_book_screen.dart';

class DiariesShelfScreen extends StatefulWidget {
  const DiariesShelfScreen({super.key});

  @override
  State<DiariesShelfScreen> createState() => _DiariesShelfScreenState();
}

class _DiariesShelfScreenState extends State<DiariesShelfScreen> {
  List<DiaryBook> _diaries = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final loaded = await StorageService.loadDiaries();
    if (mounted) setState(() => _diaries = loaded);
  }

  Future<void> _bookOptions(DiaryBook book) async {
    final choice = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: const Color(0xFFFFF8F8),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 12),
            Text(book.title,
                style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF5D4037))),
            ListTile(
              leading: const Icon(Icons.auto_awesome_rounded,
                  color: Color(0xFFC59B27)),
              title: const Text('تغيير الغلاف'),
              onTap: () => Navigator.pop(ctx, 'cover'),
            ),
            ListTile(
              leading: const Icon(Icons.edit_rounded, color: Color(0xFF9C7B63)),
              title: const Text('تغيير الاسم'),
              onTap: () => Navigator.pop(ctx, 'rename'),
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline, color: Colors.red),
              title: const Text('حذف الدفتر',
                  style: TextStyle(color: Colors.red)),
              onTap: () => Navigator.pop(ctx, 'delete'),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (!mounted || choice == null) return;

    if (choice == 'cover') {
      final id = await showModalBottomSheet<String>(
        context: context,
        isScrollControlled: true,
        backgroundColor: const Color(0xFFFFF8F8),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        builder: (ctx) => SizedBox(
          height: MediaQuery.of(ctx).size.height * 0.75,
          child: Column(
            children: [
              const Padding(
                padding: EdgeInsets.all(14),
                child: Text('اختار الغلاف',
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
              Expanded(
                child: GridView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.6,
                  ),
                  itemCount: CoversCatalog.covers.length,
                  itemBuilder: (_, i) {
                    final c = CoversCatalog.covers[i];
                    final sel = c.id == book.coverId;
                    return GestureDetector(
                      onTap: () => Navigator.pop(ctx, c.id),
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: sel
                                ? const Color(0xFFC59B27)
                                : Colors.black12,
                            width: sel ? 3 : 1,
                          ),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.asset(c.imageAsset,
                              fit: BoxFit.cover, cacheWidth: 240),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      );
      if (id == null) return;
      setState(() => book.coverId = id);
      await StorageService.saveDiaries(_diaries);
    } else if (choice == 'rename') {
      final ctrl = TextEditingController(text: book.title);
      final name = await showDialog<String>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('اسم الدفتر'),
          content: TextField(controller: ctrl, autofocus: true),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('إلغاء')),
            TextButton(
                onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
                child: const Text('حفظ')),
          ],
        ),
      );
      if (name == null || name.isEmpty) return;
      setState(() => book.title = name);
      await StorageService.saveDiaries(_diaries);
    } else if (choice == 'delete') {
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('حذف الدفتر؟'),
          content: const Text('هل تريد حذف هذا الدفتر بكل صفحاته؟'),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('إلغاء')),
            TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('حذف', style: TextStyle(color: Colors.red)),
            ),
          ],
        ),
      );
      if (ok != true) return;
      setState(() => _diaries.removeWhere((b) => b.id == book.id));
      await StorageService.saveDiaries(_diaries);
    }
  }

  Future<void> _openBook(DiaryBook book) async {
    final DiaryBook? updated = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => DiaryBookScreen(book: book)),
    );
    if (updated != null) {
      setState(() {
        final idx = _diaries.indexWhere((b) => b.id == updated.id);
        if (idx >= 0) _diaries[idx] = updated;
      });
      await StorageService.saveDiaries(_diaries);
    }
  }

  void _showCreateBookDialog() {
    final titleController = TextEditingController();
    String selectedCoverId = CoversCatalog.covers.first.id;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFFFFFAF5),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (_) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                20,
                20,
                MediaQuery.of(context).viewInsets.bottom + 20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'إنشاء دفتر مذكرات جديد 📖',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF6D4C41),
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: titleController,
                    decoration: InputDecoration(
                      hintText: 'اسم الدفتر (مثلاً: يومياتي 2027)...',
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      'اختر غلاف الدفتر:',
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF7A5638)),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 120,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: CoversCatalog.covers.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 10),
                      itemBuilder: (context, index) {
                        final cover = CoversCatalog.covers[index];
                        final isSelected = cover.id == selectedCoverId;
                        return GestureDetector(
                          onTap: () =>
                              setModalState(() => selectedCoverId = cover.id),
                          child: Container(
                            width: 70,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: isSelected
                                    ? const Color(0xFFC59B27)
                                    : Colors.black12,
                                width: isSelected ? 3 : 1,
                              ),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.asset(cover.imageAsset,
                                  fit: BoxFit.cover, cacheWidth: 200),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFC59B27),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                      onPressed: () async {
                        final today =
                            '${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}';
                        final newBook = DiaryBook(
                          id: const Uuid().v4(),
                          title: titleController.text.trim().isEmpty
                              ? 'مذكراتي الجديدة'
                              : titleController.text.trim(),
                          coverId: selectedCoverId,
                          createdAt: today,
                          pages: [
                            DiaryPage(
                              id: const Uuid().v4(),
                              title: 'الصفحة الأولى',
                              content: '',
                              date: today,
                              paperId: 'rose_pink',
                            ),
                          ],
                        );
                        setState(() => _diaries.insert(0, newBook));
                        await StorageService.saveDiaries(_diaries);
                        if (mounted) {
                          Navigator.pop(context);
                          _openBook(newBook);
                        }
                      },
                      child: const Text('إنشاء وفتح الدفتر',
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF6F0),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF7A5638)),
        centerTitle: true,
        title: const Text(
          'مكتبة مذكراتي',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Color(0xFF7A5638),
          ),
        ),
      ),
      body: GridView.builder(
        padding: const EdgeInsets.all(18),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 16,
          mainAxisSpacing: 18,
          childAspectRatio: 0.72,
        ),
        itemCount: _diaries.length,
        itemBuilder: (context, index) {
          final book = _diaries[index];
          final cover = CoversCatalog.getById(book.coverId);
          return GestureDetector(
            onTap: () => _openBook(book),
            onLongPress: () => _bookOptions(book),
            child: CoverArt(
              cover: cover,
              title: book.title,
              titleSize: 15,
              cacheWidth: 400,
              bottom: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.45),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${book.pages.length} صفحة',
                  style: const TextStyle(color: Colors.white, fontSize: 11),
                ),
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showCreateBookDialog,
        backgroundColor: const Color(0xFFC59B27),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.menu_book_rounded),
        label: const Text('دفتر جديد',
            style: TextStyle(fontWeight: FontWeight.bold)),
      ),
    );
  }
}
