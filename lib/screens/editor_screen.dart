import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../models/note_model.dart';
import '../data/papers_catalog.dart';
import '../services/notification_service.dart';
import '../widgets/paper_background.dart';

class EditorScreen extends StatefulWidget {
  final NoteModel note;
  const EditorScreen({super.key, required this.note});

  @override
  State<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends State<EditorScreen> {
  late TextEditingController _titleController;
  late TextEditingController _contentController;
  late String _paperId;
  late double _fontSize;
  late int _textColorValue;
  late bool _showLines;
  late bool _isPinnedTop;
  DateTime? _reminderTime;
  late List<StickerItem> _stickers;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.note.title);
    _contentController = TextEditingController(text: widget.note.content);
    _paperId = widget.note.paperId;
    _fontSize = widget.note.fontSize;
    _textColorValue = widget.note.textColorValue;
    _showLines = widget.note.showLines;
    _isPinnedTop = widget.note.isPinnedTop;
    _reminderTime = widget.note.reminderTime;
    _stickers = List<StickerItem>.from(widget.note.stickers);
  }

  Future<void> _pickReminderDateTime() async {
    final now = DateTime.now();
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _reminderTime != null && _reminderTime!.isAfter(now)
          ? _reminderTime!
          : now,
      firstDate: now,
      lastDate: DateTime(now.year + 3),
    );
    if (pickedDate == null || !mounted) return;

    final pickedTime = await showTimePicker(
      context: context,
      initialTime: _reminderTime != null
          ? TimeOfDay.fromDateTime(_reminderTime!)
          : TimeOfDay.fromDateTime(now.add(const Duration(minutes: 10))),
    );
    if (pickedTime == null || !mounted) return;

    final combined = DateTime(
      pickedDate.year,
      pickedDate.month,
      pickedDate.day,
      pickedTime.hour,
      pickedTime.minute,
    );

    if (combined.isBefore(DateTime.now())) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('اختر وقتاً في المستقبل لضبط المنبّه ⏰')),
      );
      return;
    }

    setState(() => _reminderTime = combined);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'تم ضبط المنبّه على ${DateFormat('d/M • hh:mm a', 'ar').format(combined)} — اضغط حفظ للتفعيل',
        ),
      ),
    );
  }

  Future<void> _saveAndExit() async {
    final updated = NoteModel(
      id: widget.note.id,
      title: _titleController.text.trim(),
      content: _contentController.text,
      date: widget.note.date,
      paperId: _paperId,
      fontFamily: widget.note.fontFamily,
      fontSize: _fontSize,
      textColorValue: _textColorValue,
      showLines: _showLines,
      reminderTime: _reminderTime,
      isPinnedTop: _isPinnedTop,
      stickers: _stickers,
    );

    // تفعيل أو إلغاء المنبّه
    if (_reminderTime != null && _reminderTime!.isAfter(DateTime.now())) {
      await NotificationService.scheduleNoteAlarm(updated);
    } else {
      await NotificationService.cancelNoteAlarm(updated.id);
    }

    // تفعيل أو إلغاء التثبيت في أعلى شاشة الموبايل
    if (_isPinnedTop) {
      await NotificationService.pinNoteToTopBar(updated);
    } else {
      await NotificationService.unpinNoteFromTopBar(updated.id);
    }

    if (mounted) Navigator.pop(context, updated);
  }

  void _openPaperPicker() {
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
            height: 380,
            child: Column(
              children: [
                const SizedBox(height: 12),
                const Text(
                  'اختر شكل الورقة',
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF6D4C41)),
                ),
                const TabBar(
                  labelColor: Color(0xFF9C7614),
                  unselectedLabelColor: Colors.grey,
                  indicatorColor: Color(0xFFC59B27),
                  tabs: [
                    Tab(text: 'ورود في الأركان الأربعة'),
                    Tab(text: 'أرضية ورود خفيفة كاملة'),
                  ],
                ),
                Expanded(
                  child: TabBarView(
                    children: [
                      _buildPaperGrid(PaperStyleType.corners),
                      _buildPaperGrid(PaperStyleType.fullLight),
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

  Widget _buildPaperGrid(PaperStyleType type) {
    final items = PapersCatalog.papers.where((p) => p.type == type).toList();
    return GridView.builder(
      padding: const EdgeInsets.all(14),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 0.85,
      ),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final paper = items[index];
        final isSelected = paper.id == _paperId;
        return GestureDetector(
          onTap: () {
            setState(() => _paperId = paper.id);
            Navigator.pop(context);
          },
          child: Container(
            decoration: BoxDecoration(
              color: paper.baseColor,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isSelected
                    ? const Color(0xFFC59B27)
                    : paper.accentColor.withOpacity(0.4),
                width: isSelected ? 2.5 : 1.2,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(paper.cornerEmoji, style: const TextStyle(fontSize: 28)),
                const SizedBox(height: 6),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    paper.name,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    style: const TextStyle(
                        fontSize: 11, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _openStickerPicker() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFFFFFAF5),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) {
        return SizedBox(
          height: 280,
          child: Column(
            children: [
              const SizedBox(height: 12),
              const Text(
                'إضافة ملصق تفاعلي (اسحبه بصباعك في أي مكان)',
                style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF6D4C41)),
              ),
              Expanded(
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
                          _stickers.add(StickerItem(
                            id: const Uuid().v4(),
                            emojiOrAsset: emoji,
                            x: 100,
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
              ),
            ],
          ),
        );
      },
    );
  }

  void _openFontPicker() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFFFFFAF5),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('تنسيق الخط والورقة',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      const Text('حجم الخط:'),
                      Expanded(
                        child: Slider(
                          value: _fontSize,
                          min: 14,
                          max: 28,
                          activeColor: const Color(0xFFC59B27),
                          onChanged: (v) {
                            setModalState(() {});
                            setState(() => _fontSize = v);
                          },
                        ),
                      ),
                      Text('${_fontSize.toInt()}'),
                    ],
                  ),
                  SwitchListTile(
                    title: const Text('إظهار سطور الورقة'),
                    value: _showLines,
                    activeColor: const Color(0xFFC59B27),
                    onChanged: (v) {
                      setModalState(() {});
                      setState(() => _showLines = v);
                    },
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
    final paper = PapersCatalog.getById(_paperId);

    return Scaffold(
      backgroundColor: const Color(0xFFF6ECE2),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF7A5638)),
        title: const Text(
          'ملاحظة',
          style:
              TextStyle(color: Color(0xFF7A5638), fontWeight: FontWeight.bold),
        ),
        actions: [
          // زرار تثبيت الملاحظة أعلى شاشة الموبايل
          IconButton(
            tooltip: 'تثبيت أعلى شاشة الموبايل',
            onPressed: () {
              setState(() => _isPinnedTop = !_isPinnedTop);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(_isPinnedTop
                      ? '📌 سيتم تثبيت الملاحظة في أعلى شاشة الموبايل بعد الحفظ'
                      : 'تم إلغاء التثبيت من أعلى الشاشة'),
                ),
              );
            },
            icon: Icon(
              _isPinnedTop ? Icons.push_pin : Icons.push_pin_outlined,
              color: _isPinnedTop
                  ? const Color(0xFFC59B27)
                  : const Color(0xFF7A5638),
            ),
          ),
          // زرار إضافة منبّه / تنبيه بالوقت
          IconButton(
            tooltip: 'إضافة تنبيه (منبّه)',
            onPressed: _pickReminderDateTime,
            icon: Icon(
              _reminderTime != null
                  ? Icons.alarm_on_rounded
                  : Icons.alarm_add_rounded,
              color: _reminderTime != null
                  ? const Color(0xFFC59B27)
                  : const Color(0xFF7A5638),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // شريط يوضح وقت المنبه لو مضبوط
          if (_reminderTime != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF4D6),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFC59B27)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.alarm, color: Color(0xFF9C7614), size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'منبّه مضبوط: ${DateFormat('d/M/y • hh:mm a', 'ar').format(_reminderTime!)}',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF6D4C41),
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: () => setState(() => _reminderTime = null),
                      child: const Icon(Icons.close,
                          size: 18, color: Color(0xFF9C7614)),
                    ),
                  ],
                ),
              ),
            ),

          // ورقة الكتابة
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              child: PaperBackgroundWidget(
                paper: paper,
                showLines: _showLines,
                child: Stack(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(22, 46, 22, 46),
                      child: Column(
                        children: [
                          TextField(
                            controller: _titleController,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: _fontSize + 4,
                              fontWeight: FontWeight.bold,
                              color: Color(_textColorValue),
                            ),
                            decoration: const InputDecoration(
                              hintText: 'عنوان الملاحظة (مثلاً: موعد الدواء)...',
                              border: InputBorder.none,
                            ),
                          ),
                          Divider(color: paper.accentColor.withOpacity(0.35)),
                          Expanded(
                            child: TextField(
                              controller: _contentController,
                              maxLines: null,
                              expands: true,
                              style: TextStyle(
                                fontSize: _fontSize,
                                height: 1.8,
                                color: Color(_textColorValue),
                              ),
                              decoration: const InputDecoration(
                                hintText: 'اكتب ملاحظتك هنا...',
                                border: InputBorder.none,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    ..._stickers.map((sticker) {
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
                            setState(() => _stickers
                                .removeWhere((s) => s.id == sticker.id));
                          },
                          child: Text(
                            sticker.emojiOrAsset,
                            style: const TextStyle(fontSize: 44),
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),
          ),

          // الشريط السفلي + الزرار الذهبي بالقلم (حفظ)
          Container(
            margin: const EdgeInsets.fromLTRB(14, 6, 14, 14),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFFFFFAF4),
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: const Color(0xFFEAD7C5)),
              boxShadow: [
                BoxShadow(
                  color: Colors.brown.withOpacity(0.08),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _ToolButton(
                  icon: Icons.auto_stories_outlined,
                  label: 'الورق',
                  onTap: _openPaperPicker,
                ),
                _ToolButton(
                  icon: Icons.alarm_add_rounded,
                  label: 'منبّه',
                  onTap: _pickReminderDateTime,
                ),
                _ToolButton(
                  icon: Icons.emoji_emotions_outlined,
                  label: 'ملصقات',
                  onTap: _openStickerPicker,
                ),
                _ToolButton(
                  icon: Icons.text_fields_rounded,
                  label: 'الخط',
                  onTap: _openFontPicker,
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
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFC59B27).withOpacity(0.4),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.edit_rounded, color: Colors.white, size: 19),
                        SizedBox(width: 5),
                        Text(
                          'حفظ',
                          style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 14),
                        ),
                      ],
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
}

class _ToolButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ToolButton(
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
