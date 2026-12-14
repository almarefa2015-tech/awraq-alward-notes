import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../models/note_model.dart';
import '../data/papers_catalog.dart';
import '../services/storage_service.dart';
import '../services/notification_service.dart';
import 'editor_screen.dart';

class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  List<NoteModel> _notes = [];
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final loaded = await StorageService.loadNotes();
    if (mounted) setState(() => _notes = loaded);
  }

  Future<void> _openEditor({NoteModel? existingNote}) async {
    final noteToEdit = existingNote ??
        NoteModel(
          id: const Uuid().v4(),
          title: '',
          content: '',
          date:
              '${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}',
          paperId: 'corners_rose_1',
        );

    final NoteModel? result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => EditorScreen(note: noteToEdit)),
    );

    if (result != null) {
      setState(() {
        final idx = _notes.indexWhere((n) => n.id == result.id);
        if (idx >= 0) {
          _notes[idx] = result;
        } else {
          _notes.insert(0, result);
        }
      });
      await StorageService.saveNotes(_notes);
    }
  }

  Future<void> _deleteNote(NoteModel note) async {
    await NotificationService.cancelNoteAlarm(note.id);
    await NotificationService.unpinNoteFromTopBar(note.id);
    setState(() => _notes.removeWhere((n) => n.id == note.id));
    await StorageService.saveNotes(_notes);
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _notes.where((n) {
      final q = _searchQuery.trim().toLowerCase();
      if (q.isEmpty) return true;
      return n.title.toLowerCase().contains(q) ||
          n.content.toLowerCase().contains(q);
    }).toList();

    // ترتيب المثبتة والمنبهات في البداية
    filtered.sort((a, b) {
      if (a.isPinnedTop != b.isPinnedTop) return a.isPinnedTop ? -1 : 1;
      return 0;
    });

    return Scaffold(
      backgroundColor: const Color(0xFFFDF6F0),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF7A5638)),
        centerTitle: true,
        title: const Text(
          'ملاحظاتي والمنبّه',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Color(0xFF7A5638),
          ),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: TextField(
              onChanged: (val) => setState(() => _searchQuery = val),
              decoration: InputDecoration(
                hintText: 'ابحث في ملاحظاتك أو مواعيدك...',
                prefixIcon: const Icon(Icons.search, color: Color(0xFFB08968)),
                filled: true,
                fillColor: Colors.white,
                contentPadding:
                    const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: const BorderSide(color: Color(0xFFEAD7C5)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: const BorderSide(color: Color(0xFFEAD7C5)),
                ),
              ),
            ),
          ),
          Expanded(
            child: filtered.isEmpty
                ? const Center(
                    child: Text(
                      'اضغط على القلم الذهبي لإضافة ملاحظة أو تنبيه ✨',
                      style: TextStyle(color: Color(0xFF8D6E63), fontSize: 15),
                    ),
                  )
                : GridView.builder(
                    padding: const EdgeInsets.all(16),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 14,
                      mainAxisSpacing: 14,
                      childAspectRatio: 0.76,
                    ),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final note = filtered[index];
                      final paper = PapersCatalog.getById(note.paperId);
                      return GestureDetector(
                        onTap: () => _openEditor(existingNote: note),
                        onLongPress: () {
                          showDialog(
                            context: context,
                            builder: (_) => AlertDialog(
                              title: const Text('حذف الملاحظة؟'),
                              content: const Text(
                                  'سيتم حذف الملاحظة وإلغاء أي منبه مرتبط بها.'),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context),
                                  child: const Text('إلغاء'),
                                ),
                                TextButton(
                                  onPressed: () {
                                    Navigator.pop(context);
                                    _deleteNote(note);
                                  },
                                  child: const Text('حذف',
                                      style: TextStyle(color: Colors.red)),
                                ),
                              ],
                            ),
                          );
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            color: paper.baseColor,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: paper.accentColor.withOpacity(0.45),
                              width: 1.5,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: paper.accentColor.withOpacity(0.14),
                                blurRadius: 10,
                                offset: const Offset(0, 5),
                              ),
                            ],
                          ),
                          child: Stack(
                            children: [
                              Positioned(
                                top: 8,
                                left: 8,
                                child: Text(paper.cornerEmoji,
                                    style: const TextStyle(fontSize: 20)),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(12),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // شارة التثبيت أو المنبه
                                    Row(
                                      children: [
                                        if (note.isPinnedTop)
                                          const Padding(
                                            padding: EdgeInsets.only(left: 4),
                                            child: Text('📌',
                                                style: TextStyle(fontSize: 14)),
                                          ),
                                        if (note.reminderTime != null)
                                          Expanded(
                                            child: Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 6,
                                                      vertical: 2),
                                              decoration: BoxDecoration(
                                                color: const Color(0xFFC59B27)
                                                    .withOpacity(0.18),
                                                borderRadius:
                                                    BorderRadius.circular(10),
                                              ),
                                              child: Text(
                                                '⏰ ${DateFormat('hh:mm a', 'ar').format(note.reminderTime!)}',
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: const TextStyle(
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.bold,
                                                  color: Color(0xFF8A650B),
                                                ),
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      note.title.isEmpty
                                          ? 'بدون عنوان'
                                          : note.title,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 15,
                                        color: Color(note.textColorValue),
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Expanded(
                                      child: Text(
                                        note.content,
                                        maxLines: 5,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 12.5,
                                          color: Color(note.textColorValue)
                                              .withOpacity(0.8),
                                          height: 1.45,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      note.date,
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: paper.accentColor,
                                        fontWeight: FontWeight.w600,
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
          ),
        ],
      ),
      floatingActionButton: Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const LinearGradient(
            colors: [Color(0xFFF3D58D), Color(0xFFC59B27), Color(0xFF9C7614)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFC59B27).withOpacity(0.45),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: FloatingActionButton(
          onPressed: () => _openEditor(),
          backgroundColor: Colors.transparent,
          elevation: 0,
          child: const Icon(Icons.edit_rounded, color: Colors.white, size: 28),
        ),
      ),
    );
  }
}
