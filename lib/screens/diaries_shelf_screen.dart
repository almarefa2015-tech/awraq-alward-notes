import 'package:flutter/material.dart';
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
                            width: 86,
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: cover.gradientColors,
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: isSelected
                                    ? const Color(0xFFC59B27)
                                    : cover.borderColor,
                                width: isSelected ? 3 : 1.5,
                              ),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(cover.emblemEmoji,
                                    style: const TextStyle(fontSize: 28)),
                                const SizedBox(height: 6),
                                Text(
                                  cover.name,
                                  textAlign: TextAlign.center,
                                  maxLines: 2,
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: cover.textColor,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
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
                              paperId: 'corners_rose_1',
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
            onLongPress: () {
              showDialog(
                context: context,
                builder: (_) => AlertDialog(
                  title: const Text('حذف الدفتر؟'),
                  content: const Text('هل تريد حذف هذا الدفتر بكل صفحاته؟'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('إلغاء'),
                    ),
                    TextButton(
                      onPressed: () async {
                        Navigator.pop(context);
                        setState(() =>
                            _diaries.removeWhere((b) => b.id == book.id));
                        await StorageService.saveDiaries(_diaries);
                      },
                      child:
                          const Text('حذف', style: TextStyle(color: Colors.red)),
                    ),
                  ],
                ),
              );
            },
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: cover.gradientColors,
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(18),
                  bottomLeft: Radius.circular(18),
                  topRight: Radius.circular(6),
                  bottomRight: Radius.circular(6),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.22),
                    blurRadius: 12,
                    offset: const Offset(4, 6),
                  ),
                ],
              ),
              child: Stack(
                children: [
                  // كعب الكتاب من اليمين
                  Positioned(
                    right: 0,
                    top: 0,
                    bottom: 0,
                    width: 14,
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.18),
                        borderRadius: const BorderRadius.only(
                          topRight: Radius.circular(6),
                          bottomRight: Radius.circular(6),
                        ),
                      ),
                    ),
                  ),
                  // الإطار المزخرف للغلاف
                  Container(
                    margin: const EdgeInsets.fromLTRB(12, 12, 22, 12),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      border: Border.all(color: cover.borderColor, width: 1.5),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(cover.emblemEmoji,
                            style: const TextStyle(fontSize: 38)),
                        Text(
                          book.title,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: cover.textColor,
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '${book.pages.length} صفحة',
                            style: TextStyle(
                              color: cover.textColor,
                              fontSize: 11,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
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
