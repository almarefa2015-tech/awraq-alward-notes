import 'dart:async';
import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:uuid/uuid.dart';

import '../models/note_model.dart';

const _gold = Color(0xFFC59B27);
const _rose = Color(0xFFB85C7A);
const _brown = Color(0xFF4E342E);

String formatClip(int ms) {
  final s = (ms / 1000).round();
  return '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}';
}

/// زرار الميكروفون الدهبي اللي فوق الورقة.
class MicButton extends StatelessWidget {
  final VoidCallback onTap;
  const MicButton({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 52,
        height: 52,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const LinearGradient(
            colors: [Color(0xFFF3D58D), _gold, Color(0xFF9C7614)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          border: Border.all(color: Colors.white, width: 2),
          boxShadow: [
            BoxShadow(
              color: _gold.withOpacity(0.5),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: const Icon(Icons.mic_rounded, color: Colors.white, size: 28),
      ),
    );
  }
}

/// قايمة: تسجيل صوتي / اتكلم وهو يكتب.
Future<void> showVoiceMenu(
  BuildContext context, {
  required ValueChanged<VoiceClip> onClip,
  required ValueChanged<String> onText,
}) async {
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
          const Text('🎙️ الصوت',
              style: TextStyle(
                  fontSize: 18, fontWeight: FontWeight.bold, color: _brown)),
          ListTile(
            leading: const CircleAvatar(
              backgroundColor: Color(0xFFFBE3E8),
              child: Icon(Icons.fiber_manual_record_rounded, color: _rose),
            ),
            title: const Text('تسجيل مذكرة صوتية'),
            subtitle: const Text('صوتك يتحفظ في الملاحظة وتسمعه وقت ما تحب'),
            onTap: () => Navigator.pop(ctx, 'record'),
          ),
          ListTile(
            leading: const CircleAvatar(
              backgroundColor: Color(0xFFFFF1D6),
              child: Icon(Icons.record_voice_over_rounded, color: _gold),
            ),
            title: const Text('اتكلم وهو يكتب'),
            subtitle: const Text('كلامك يتحول لكتابة على الورقة'),
            onTap: () => Navigator.pop(ctx, 'dictate'),
          ),
          const SizedBox(height: 10),
        ],
      ),
    ),
  );
  if (choice == null || !context.mounted) return;

  if (choice == 'record') {
    final clip = await showModalBottomSheet<VoiceClip>(
      context: context,
      isDismissible: false,
      enableDrag: false,
      backgroundColor: const Color(0xFFFFF8F8),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const _RecordSheet(),
    );
    if (clip != null) onClip(clip);
  } else {
    final text = await showModalBottomSheet<String>(
      context: context,
      isDismissible: false,
      enableDrag: false,
      backgroundColor: const Color(0xFFFFF8F8),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const _DictationSheet(),
    );
    if (text != null && text.trim().isNotEmpty) onText(text.trim());
  }
}

// ---------------- التسجيل ----------------

class _RecordSheet extends StatefulWidget {
  const _RecordSheet();

  @override
  State<_RecordSheet> createState() => _RecordSheetState();
}

class _RecordSheetState extends State<_RecordSheet> {
  final AudioRecorder _rec = AudioRecorder();
  Timer? _timer;
  int _ms = 0;
  String? _path;
  String? _error;
  bool _recording = false;

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    try {
      if (!await _rec.hasPermission()) {
        setState(() => _error = 'لازم توافق على استخدام الميكروفون من الإعدادات');
        return;
      }
      final dir = await getApplicationDocumentsDirectory();
      final folder = Directory('${dir.path}/voice');
      if (!await folder.exists()) await folder.create(recursive: true);
      _path = '${folder.path}/${const Uuid().v4()}.m4a';
      await _rec.start(
        const RecordConfig(encoder: AudioEncoder.aacLc, bitRate: 96000),
        path: _path!,
      );
      setState(() => _recording = true);
      _timer = Timer.periodic(const Duration(milliseconds: 200), (_) {
        if (mounted) setState(() => _ms += 200);
      });
    } catch (e) {
      setState(() => _error = 'مقدرناش نشغّل الميكروفون');
    }
  }

  Future<void> _stop({required bool save}) async {
    _timer?.cancel();
    String? out;
    try {
      out = await _rec.stop();
    } catch (_) {}
    final path = out ?? _path;
    if (!mounted) return;
    if (save && path != null && _ms >= 600) {
      Navigator.pop(
        context,
        VoiceClip(
          id: const Uuid().v4(),
          path: path,
          durationMs: _ms,
          createdAt: DateTime.now().toIso8601String(),
        ),
      );
    } else {
      if (path != null) {
        try {
          await File(path).delete();
        } catch (_) {}
      }
      if (mounted) Navigator.pop(context);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _rec.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _error ?? (_recording ? 'بيسجّل دلوقتي...' : 'ثانية واحدة...'),
              style: const TextStyle(
                  fontSize: 17, fontWeight: FontWeight.bold, color: _brown),
            ),
            const SizedBox(height: 18),
            if (_error == null) ...[
              _PulseDot(active: _recording),
              const SizedBox(height: 12),
              Text(formatClip(_ms),
                  style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w800,
                      color: _rose)),
              const SizedBox(height: 18),
            ],
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _stop(save: false),
                    child: const Text('إلغاء'),
                  ),
                ),
                const SizedBox(width: 12),
                if (_error == null)
                  Expanded(
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(backgroundColor: _gold),
                      onPressed: _recording ? () => _stop(save: true) : null,
                      icon: const Icon(Icons.stop_rounded),
                      label: const Text('وقف واحفظ'),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PulseDot extends StatefulWidget {
  final bool active;
  const _PulseDot({required this.active});

  @override
  State<_PulseDot> createState() => _PulseDotState();
}

class _PulseDotState extends State<_PulseDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 900))
    ..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (_, __) {
        final s = widget.active ? 1 + _c.value * 0.25 : 1.0;
        return Transform.scale(
          scale: s,
          child: Container(
            width: 70,
            height: 70,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFFE5486F),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFE5486F).withOpacity(0.4),
                  blurRadius: 20 * s,
                ),
              ],
            ),
            child: const Icon(Icons.mic_rounded, color: Colors.white, size: 36),
          ),
        );
      },
    );
  }
}

// ---------------- اتكلم وهو يكتب ----------------

class _DictationSheet extends StatefulWidget {
  const _DictationSheet();

  @override
  State<_DictationSheet> createState() => _DictationSheetState();
}

class _DictationSheetState extends State<_DictationSheet> {
  final SpeechToText _stt = SpeechToText();
  String _done = '';
  String _partial = '';
  String? _error;
  bool _listening = false;
  String? _localeId;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    try {
      final ok = await _stt.initialize(
        onStatus: (s) {
          if (!mounted) return;
          if (s == 'done' || s == 'notListening') {
            setState(() => _listening = false);
          }
        },
        onError: (e) {
          if (!mounted) return;
          setState(() {
            _listening = false;
            if (_done.isEmpty && _partial.isEmpty) {
              _error = 'مسمعتش كلام.. دوس على الميكروفون وجرّب تاني';
            }
          });
        },
      );
      if (!ok) {
        setState(() => _error =
            'الموبايل مش داعم تحويل الكلام لكتابة، أو محتاج تطبيق Google');
        return;
      }
      final locales = await _stt.locales();
      final ar = locales.where((l) => l.localeId.toLowerCase().startsWith('ar'));
      const prefer = ['ar_EG', 'ar-EG', 'ar_SA', 'ar-SA'];
      _localeId = ar
              .firstWhere((l) => prefer.contains(l.localeId),
                  orElse: () => ar.isNotEmpty ? ar.first : locales.first)
              .localeId;
      _listen();
    } catch (_) {
      setState(() => _error = 'مقدرناش نشغّل الميكروفون');
    }
  }

  void _listen() {
    setState(() {
      _error = null;
      _listening = true;
    });
    _stt.listen(
      localeId: _localeId,
      listenFor: const Duration(minutes: 2),
      pauseFor: const Duration(seconds: 4),
      listenOptions: SpeechListenOptions(
        partialResults: true,
        listenMode: ListenMode.dictation,
        cancelOnError: true,
      ),
      onResult: (r) {
        if (!mounted) return;
        setState(() {
          if (r.finalResult) {
            _done = '$_done ${r.recognizedWords}'.trim();
            _partial = '';
          } else {
            _partial = r.recognizedWords;
          }
        });
      },
    );
  }

  Future<void> _finish() async {
    await _stt.stop();
    final text = '$_done $_partial'.trim();
    if (mounted) Navigator.pop(context, text);
  }

  @override
  void dispose() {
    _stt.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = '$_done $_partial'.trim();
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _error ?? (_listening ? 'اتكلم.. أنا بكتب 🎙️' : 'وقفت.. دوس على الميكروفون تكمّل'),
              textAlign: TextAlign.center,
              style: const TextStyle(
                  fontSize: 16, fontWeight: FontWeight.bold, color: _brown),
            ),
            const SizedBox(height: 14),
            GestureDetector(
              onTap: _listening || _localeId == null ? null : _listen,
              child: _PulseDot(active: _listening),
            ),
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              constraints: const BoxConstraints(minHeight: 70, maxHeight: 180),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFF0D3D9)),
              ),
              child: SingleChildScrollView(
                child: Text(
                  text.isEmpty ? 'الكلام هيظهر هنا...' : text,
                  style: TextStyle(
                    fontSize: 16,
                    height: 1.6,
                    color: text.isEmpty ? Colors.black38 : _brown,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () async {
                      await _stt.cancel();
                      if (mounted) Navigator.pop(context);
                    },
                    child: const Text('إلغاء'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(backgroundColor: _gold),
                    onPressed: text.isEmpty ? null : _finish,
                    icon: const Icon(Icons.edit_rounded),
                    label: const Text('اكتبه في الورقة'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------- شريط التسجيلات على الورقة ----------------

class VoiceClipsBar extends StatefulWidget {
  final List<VoiceClip> clips;
  final ValueChanged<VoiceClip> onDelete;
  final Color accent;

  const VoiceClipsBar({
    super.key,
    required this.clips,
    required this.onDelete,
    required this.accent,
  });

  @override
  State<VoiceClipsBar> createState() => _VoiceClipsBarState();
}

class _VoiceClipsBarState extends State<VoiceClipsBar> {
  final AudioPlayer _player = AudioPlayer();
  String? _playingId;
  Duration _pos = Duration.zero;
  final List<StreamSubscription> _subs = [];

  @override
  void initState() {
    super.initState();
    _subs.add(_player.onPlayerComplete.listen((_) {
      if (mounted) setState(() => _playingId = null);
    }));
    _subs.add(_player.onPositionChanged.listen((p) {
      if (mounted) setState(() => _pos = p);
    }));
  }

  @override
  void dispose() {
    for (final s in _subs) {
      s.cancel();
    }
    _player.dispose();
    super.dispose();
  }

  Future<void> _toggle(VoiceClip c) async {
    if (_playingId == c.id) {
      await _player.stop();
      setState(() => _playingId = null);
      return;
    }
    if (!File(c.path).existsSync()) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('التسجيل ده مش موجود على الموبايل')),
        );
      }
      return;
    }
    await _player.stop();
    setState(() {
      _playingId = c.id;
      _pos = Duration.zero;
    });
    await _player.play(DeviceFileSource(c.path));
  }

  Future<void> _confirmDelete(VoiceClip c) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('مسح التسجيل؟'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('لأ')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: _rose),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('امسح'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    if (_playingId == c.id) await _player.stop();
    try {
      await File(c.path).delete();
    } catch (_) {}
    widget.onDelete(c);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.clips.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Wrap(
        spacing: 8,
        runSpacing: 6,
        children: widget.clips.map((c) {
          final playing = _playingId == c.id;
          final label = playing
              ? '${formatClip(_pos.inMilliseconds)} / ${formatClip(c.durationMs)}'
              : formatClip(c.durationMs);
          return GestureDetector(
            onTap: () => _toggle(c),
            onLongPress: () => _confirmDelete(c),
            child: Container(
              padding: const EdgeInsets.fromLTRB(6, 4, 12, 4),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.92),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: widget.accent.withOpacity(0.6)),
                boxShadow: [
                  BoxShadow(
                    color: widget.accent.withOpacity(0.15),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircleAvatar(
                    radius: 13,
                    backgroundColor: widget.accent,
                    child: Icon(
                      playing ? Icons.stop_rounded : Icons.play_arrow_rounded,
                      size: 18,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Icon(Icons.graphic_eq_rounded,
                      size: 18, color: Color(0xFF9C7B63)),
                  const SizedBox(width: 4),
                  Text(label,
                      style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.bold,
                          color: _brown)),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

/// يضيف الكلام المكتوب في آخر خانة الكتابة.
void appendDictation(TextEditingController ctrl, String text) {
  final cur = ctrl.text;
  final sep = cur.isEmpty || cur.endsWith('\n') || cur.endsWith(' ') ? '' : ' ';
  ctrl.text = '$cur$sep$text';
  ctrl.selection = TextSelection.collapsed(offset: ctrl.text.length);
}
