import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/task_model.dart';
import '../services/notification_service.dart';
import '../services/storage_service.dart';

/// قايمة المهام: كل مهمة بمربع ✓ ومنبّه اختياري (مرة واحدة أو يوميًا).
class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  static const _brown = Color(0xFF4E342E);
  static const _gold = Color(0xFFC59B27);
  static const _rose = Color(0xFFB85C7A);

  List<TaskModel> _tasks = [];
  bool _loading = true;
  final _inputCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _inputCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final t = await StorageService.loadTasks();
    if (!mounted) return;
    setState(() {
      _tasks = t;
      _loading = false;
    });
  }

  Future<void> _save() => StorageService.saveTasks(_tasks);

  List<TaskModel> get _open =>
      _tasks.where((t) => !t.isDoneNow).toList()..sort(_byTime);
  List<TaskModel> get _finished => _tasks.where((t) => t.isDoneNow).toList();

  int _byTime(TaskModel a, TaskModel b) {
    final ar = a.reminderTime, br = b.reminderTime;
    if (ar == null && br == null) return a.createdAt.compareTo(b.createdAt);
    if (ar == null) return 1;
    if (br == null) return -1;
    if (a.repeatDaily || b.repeatDaily) {
      return (ar.hour * 60 + ar.minute).compareTo(br.hour * 60 + br.minute);
    }
    return ar.compareTo(br);
  }

  Future<void> _addTask() async {
    final text = _inputCtrl.text.trim();
    if (text.isEmpty) return;
    final task = TaskModel(id: const Uuid().v4(), title: text);
    setState(() {
      _tasks.add(task);
      _inputCtrl.clear();
    });
    await _save();
  }

  Future<void> _toggle(TaskModel task, bool value) async {
    setState(() => task.setDone(value));
    // المهمة العادية لما تخلص منبّهها يتلغى، واليومية تفضل ترن كل يوم
    if (!task.repeatDaily) {
      if (value) {
        await NotificationService.cancelTaskAlarm(task.id);
      } else {
        await NotificationService.scheduleTaskAlarm(task);
      }
    }
    await _save();
  }

  Future<void> _delete(TaskModel task) async {
    await NotificationService.cancelTaskAlarm(task.id);
    setState(() => _tasks.removeWhere((t) => t.id == task.id));
    await _save();
  }

  Future<void> _editTitle(TaskModel task) async {
    final ctrl = TextEditingController(text: task.title);
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('تعديل المهمة'),
        content: TextField(controller: ctrl, autofocus: true, maxLines: null),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: _gold),
            onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
    if (result == null || result.isEmpty) return;
    setState(() => task.title = result);
    await _save();
    if (task.reminderTime != null) {
      await NotificationService.scheduleTaskAlarm(task);
    }
  }

  Future<void> _setAlarm(TaskModel task) async {
    final now = DateTime.now();
    bool daily = task.repeatDaily;

    final choice = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: const Color(0xFFFDF6F0),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 12),
            const Text('⏰ منبّه المهمة',
                style: TextStyle(
                    fontSize: 18, fontWeight: FontWeight.bold, color: _brown)),
            ListTile(
              leading: const Text('🔔', style: TextStyle(fontSize: 24)),
              title: const Text('مرة واحدة (يوم وساعة)'),
              onTap: () => Navigator.pop(ctx, 'once'),
            ),
            ListTile(
              leading: const Text('🔁', style: TextStyle(fontSize: 24)),
              title: const Text('كل يوم في نفس الساعة'),
              onTap: () => Navigator.pop(ctx, 'daily'),
            ),
            if (task.reminderTime != null)
              ListTile(
                leading: const Text('🔕', style: TextStyle(fontSize: 24)),
                title: const Text('إلغاء المنبّه'),
                onTap: () => Navigator.pop(ctx, 'off'),
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (choice == null || !mounted) return;

    if (choice == 'off') {
      setState(() {
        task.reminderTime = null;
        task.repeatDaily = false;
      });
      await NotificationService.cancelTaskAlarm(task.id);
      await _save();
      return;
    }

    daily = choice == 'daily';
    DateTime date = now;
    if (!daily) {
      final picked = await showDatePicker(
        context: context,
        initialDate: task.reminderTime ?? now,
        firstDate: DateTime(now.year, now.month, now.day),
        lastDate: now.add(const Duration(days: 365 * 3)),
      );
      if (picked == null || !mounted) return;
      date = picked;
    }
    final time = await showTimePicker(
      context: context,
      initialTime: task.reminderTime != null
          ? TimeOfDay.fromDateTime(task.reminderTime!)
          : TimeOfDay.fromDateTime(now.add(const Duration(minutes: 5))),
    );
    if (time == null || !mounted) return;

    final when =
        DateTime(date.year, date.month, date.day, time.hour, time.minute);
    if (!daily && when.isBefore(DateTime.now())) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('الوقت ده عدّى.. اختار وقت جاي')),
      );
      return;
    }
    // تغيير نوع المهمة بيصفّر حالتها
    final wasDone = task.isDoneNow;
    setState(() {
      task.repeatDaily = daily;
      task.reminderTime = when;
      task.done = false;
      task.doneDate = null;
    });
    await NotificationService.scheduleTaskAlarm(task);
    await _save();
    if (mounted && !wasDone) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('تم ضبط المنبّه ${_alarmLabel(task)} ⏰')),
      );
    }
  }

  String _two(int n) => n.toString().padLeft(2, '0');

  String _timeText(DateTime d) {
    final h = d.hour % 12 == 0 ? 12 : d.hour % 12;
    final p = d.hour < 12 ? 'ص' : 'م';
    return '$h:${_two(d.minute)} $p';
  }

  String _alarmLabel(TaskModel t) {
    final r = t.reminderTime!;
    if (t.repeatDaily) return 'يوميًا ${_timeText(r)}';
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(r.year, r.month, r.day);
    final diff = day.difference(today).inDays;
    final dayText = diff == 0
        ? 'النهارده'
        : diff == 1
            ? 'بكرة'
            : '${r.day}/${r.month}';
    return '$dayText ${_timeText(r)}';
  }

  @override
  Widget build(BuildContext context) {
    final open = _open;
    final finished = _finished;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFFDF6F0),
        appBar: AppBar(
          backgroundColor: const Color(0xFFFDF6F0),
          elevation: 0,
          centerTitle: true,
          title: const Text('مهامي ✅',
              style: TextStyle(fontWeight: FontWeight.bold, color: _brown)),
        ),
        body: _loading
            ? const Center(child: CircularProgressIndicator())
            : Column(
                children: [
                  if (_tasks.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                      child: _ProgressBar(
                          done: finished.length, total: _tasks.length),
                    ),
                  Expanded(
                    child: _tasks.isEmpty
                        ? const Center(
                            child: Padding(
                              padding: EdgeInsets.all(30),
                              child: Text(
                                'مفيش مهام لسه 🌸\nاكتب أول مهمة تحت واضغط ➕\nوتقدر تحط لها منبّه يفكّرك',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                    fontSize: 16,
                                    color: Color(0xFF9C7B63),
                                    height: 1.8),
                              ),
                            ),
                          )
                        : ListView(
                            padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                            children: [
                              ...open.map(_taskTile),
                              if (finished.isNotEmpty) ...[
                                const Padding(
                                  padding: EdgeInsets.fromLTRB(4, 16, 4, 8),
                                  child: Text('خلصت ✔',
                                      style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFF9C7B63))),
                                ),
                                ...finished.map(_taskTile),
                              ],
                            ],
                          ),
                  ),
                  _inputBar(),
                ],
              ),
      ),
    );
  }

  Widget _taskTile(TaskModel task) {
    final done = task.isDoneNow;
    return Dismissible(
      key: ValueKey(task.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: AlignmentDirectional.centerEnd,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: Colors.red.shade300,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.delete_outline, color: Colors.white),
      ),
      onDismissed: (_) => _delete(task),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: done ? const Color(0xFFF3ECE4) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
              color: done ? Colors.black12 : _gold.withOpacity(0.35)),
          boxShadow: done
              ? []
              : [
                  BoxShadow(
                    color: _gold.withOpacity(0.12),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
        ),
        child: Row(
          children: [
            Checkbox(
              value: done,
              activeColor: _rose,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(5)),
              onChanged: (v) => _toggle(task, v ?? false),
            ),
            Expanded(
              child: InkWell(
                onTap: () => _editTitle(task),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        task.title,
                        style: TextStyle(
                          fontSize: 16,
                          color: done ? Colors.black38 : _brown,
                          decoration:
                              done ? TextDecoration.lineThrough : null,
                        ),
                      ),
                      if (task.reminderTime != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            '${task.repeatDaily ? '🔁' : '⏰'} ${_alarmLabel(task)}',
                            style: TextStyle(
                              fontSize: 12,
                              color: done ? Colors.black26 : _rose,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            IconButton(
              tooltip: 'منبّه',
              onPressed: () => _setAlarm(task),
              icon: Icon(
                task.reminderTime != null
                    ? Icons.alarm_on_rounded
                    : Icons.alarm_add_rounded,
                color: task.reminderTime != null ? _rose : Colors.black38,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _inputBar() {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.brown.withOpacity(0.08),
              blurRadius: 10,
              offset: const Offset(0, -3),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _inputCtrl,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _addTask(),
                decoration: InputDecoration(
                  hintText: 'اكتب مهمة جديدة...',
                  filled: true,
                  fillColor: const Color(0xFFFDF6F0),
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Material(
              color: _gold,
              shape: const CircleBorder(),
              child: IconButton(
                onPressed: _addTask,
                icon: const Icon(Icons.add_rounded, color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProgressBar extends StatelessWidget {
  final int done;
  final int total;
  const _ProgressBar({required this.done, required this.total});

  @override
  Widget build(BuildContext context) {
    final v = total == 0 ? 0.0 : done / total;
    return Row(
      children: [
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: v,
              minHeight: 8,
              backgroundColor: const Color(0xFFF0E2D6),
              color: const Color(0xFFB85C7A),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Text('$done / $total',
            style: const TextStyle(
                fontWeight: FontWeight.bold, color: Color(0xFF9C7B63))),
      ],
    );
  }
}
