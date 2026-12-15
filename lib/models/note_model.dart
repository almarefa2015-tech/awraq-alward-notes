import 'dart:convert';

class StickerItem {
  final String id;
  final String emojiOrAsset;
  final bool isAsset;
  double x;
  double y;
  double scale;

  StickerItem({
    required this.id,
    required this.emojiOrAsset,
    this.isAsset = false,
    this.x = 110,
    this.y = 160,
    this.scale = 1.0,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'emojiOrAsset': emojiOrAsset,
        'isAsset': isAsset,
        'x': x,
        'y': y,
        'scale': scale,
      };

  factory StickerItem.fromMap(Map<String, dynamic> map) => StickerItem(
        id: map['id'] ?? '',
        emojiOrAsset: map['emojiOrAsset'] ?? '🌸',
        isAsset: map['isAsset'] ?? false,
        x: (map['x'] ?? 110).toDouble(),
        y: (map['y'] ?? 160).toDouble(),
        scale: (map['scale'] ?? 1.0).toDouble(),
      );
}

/// تسجيل صوتي محفوظ جوه الملاحظة أو صفحة المذكرات.
class VoiceClip {
  final String id;
  final String path;
  final int durationMs;
  final String createdAt;

  VoiceClip({
    required this.id,
    required this.path,
    required this.durationMs,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'path': path,
        'durationMs': durationMs,
        'createdAt': createdAt,
      };

  factory VoiceClip.fromMap(Map<String, dynamic> m) => VoiceClip(
        id: m['id'] ?? '',
        path: m['path'] ?? '',
        durationMs: m['durationMs'] ?? 0,
        createdAt: m['createdAt'] ?? '',
      );

  static List<VoiceClip> listFrom(dynamic v) => (v as List<dynamic>? ?? [])
      .map((e) => VoiceClip.fromMap(e as Map<String, dynamic>))
      .toList();
}

class NoteModel {
  final String id;
  String title;
  String content;
  String date;
  String paperId;
  String fontFamily;
  double fontSize;
  int textColorValue;
  bool showLines;
  DateTime? reminderTime;
  bool isPinnedTop;
  List<StickerItem> stickers;
  List<VoiceClip> voiceClips;

  NoteModel({
    required this.id,
    required this.title,
    required this.content,
    required this.date,
    this.paperId = 'rose_pink',
    this.fontFamily = 'Cairo',
    this.fontSize = 18.0,
    this.textColorValue = 0xFF3E2723,
    this.showLines = true,
    this.reminderTime,
    this.isPinnedTop = false,
    List<StickerItem>? stickers,
    List<VoiceClip>? voiceClips,
  })  : stickers = stickers ?? [],
        voiceClips = voiceClips ?? [];

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'content': content,
        'date': date,
        'paperId': paperId,
        'voiceClips': voiceClips.map((v) => v.toMap()).toList(),
        'fontFamily': fontFamily,
        'fontSize': fontSize,
        'textColorValue': textColorValue,
        'showLines': showLines,
        'reminderTime': reminderTime?.toIso8601String(),
        'isPinnedTop': isPinnedTop,
        'stickers': stickers.map((s) => s.toMap()).toList(),
      };

  factory NoteModel.fromMap(Map<String, dynamic> map) => NoteModel(
        id: map['id'] ?? '',
        title: map['title'] ?? '',
        content: map['content'] ?? '',
        date: map['date'] ?? '',
        paperId: map['paperId'] ?? 'rose_pink',
        fontFamily: map['fontFamily'] ?? 'Cairo',
        fontSize: (map['fontSize'] ?? 18.0).toDouble(),
        textColorValue: map['textColorValue'] ?? 0xFF3E2723,
        showLines: map['showLines'] ?? true,
        reminderTime: map['reminderTime'] != null
            ? DateTime.tryParse(map['reminderTime'])
            : null,
        isPinnedTop: map['isPinnedTop'] ?? false,
        voiceClips: VoiceClip.listFrom(map['voiceClips']),
        stickers: (map['stickers'] as List<dynamic>? ?? [])
            .map((e) => StickerItem.fromMap(e as Map<String, dynamic>))
            .toList(),
      );

  String toJson() => json.encode(toMap());
  factory NoteModel.fromJson(String source) =>
      NoteModel.fromMap(json.decode(source));
}
