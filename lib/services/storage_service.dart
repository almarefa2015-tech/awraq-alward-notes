import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../models/note_model.dart';
import '../models/diary_model.dart';
import '../models/task_model.dart';

class StorageService {
  static const String _notesKey = 'awraq_notes_v2';
  static const String _diariesKey = 'awraq_diaries_v2';
  static const String _tasksKey = 'awraq_tasks_v1';

  static Future<List<TaskModel>> loadTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_tasksKey) ?? [];
    return list.map((e) => TaskModel.fromJson(e)).toList();
  }

  static Future<void> saveTasks(List<TaskModel> tasks) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_tasksKey, tasks.map((t) => t.toJson()).toList());
  }

  static Future<List<NoteModel>> loadNotes() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String>? savedList = prefs.getStringList(_notesKey);
    if (savedList == null || savedList.isEmpty) {
      final welcome = NoteModel(
        id: const Uuid().v4(),
        title: 'مهامي اليومية 🌿',
        content: 'مثال: الساعة 5 هاخد الدوا\n• اضغط على زرار المنبه فوق لضبط وقت التذكير\n• اضغط على الدبوس لتثبيت الملاحظة في أعلى شاشة الموبايل',
        date: '${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}',
        paperId: 'rose_pink',
      );
      await saveNotes([welcome]);
      return [welcome];
    }
    return savedList.map((e) => NoteModel.fromJson(e)).toList();
  }

  static Future<void> saveNotes(List<NoteModel> notes) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_notesKey, notes.map((n) => n.toJson()).toList());
  }

  static Future<NoteModel?> findNoteById(String id) async {
    final notes = await loadNotes();
    try {
      return notes.firstWhere((n) => n.id == id);
    } catch (_) {
      return null;
    }
  }

  static Future<List<DiaryBook>> loadDiaries() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String>? savedList = prefs.getStringList(_diariesKey);
    if (savedList == null || savedList.isEmpty) {
      final today = '${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}';
      final sampleBook = DiaryBook(
        id: const Uuid().v4(),
        title: 'مذكراتي الوردية',
        subtitle: 'لحظات جميلة لا تُنسى',
        coverId: 'cover_pinkbouquet',
        createdAt: today,
        pages: [
          DiaryPage(
            id: const Uuid().v4(),
            title: 'الصفحة الأولى • بداية جديدة',
            content: 'اسحب الشاشة بصباعك لليمين أو اليسار لتقليب صفحات الكتاب وكأنك تمسك دفتراً حقيقياً...\n\nيمكنك إضافة صفحات جديدة وتغيير شكل الورق في أي وقت.',
            date: today,
            paperId: 'rose_pink',
          ),
          DiaryPage(
            id: const Uuid().v4(),
            title: 'الصفحة الثانية • خواطر المساء',
            content: 'فنجان قهوة دافئ، وهدوء جميل لكتابة أفكار اليوم.',
            date: today,
            paperId: 'full_pink_vintage_12',
          ),
        ],
      );
      await saveDiaries([sampleBook]);
      return [sampleBook];
    }
    return savedList.map((e) => DiaryBook.fromJson(e)).toList();
  }

  static Future<void> saveDiaries(List<DiaryBook> diaries) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
        _diariesKey, diaries.map((d) => d.toJson()).toList());
  }
}
