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

  NoteModel({
    required this.id,
    required this.title,
    required this.content,
    required this.date,
    this.paperId = 'corners_rose_1',
    this.fontFamily = 'Cairo',
    this.fontSize = 18.0,
    this.textColorValue = 0xFF3E2723,
    this.showLines = true,
    this.reminderTime,
    this.isPinnedTop = false,
    List<StickerItem>? stickers,
  }) : stickers = stickers ?? [];

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'content': content,
        'date': date,
        'paperId': paperId,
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
        paperId: map['paperId'] ?? 'corners_rose_1',
        fontFamily: map['fontFamily'] ?? 'Cairo',
        fontSize: (map['fontSize'] ?? 18.0).toDouble(),
        textColorValue: map['textColorValue'] ?? 0xFF3E2723,
        showLines: map['showLines'] ?? true,
        reminderTime: map['reminderTime'] != null
            ? DateTime.tryParse(map['reminderTime'])
            : null,
        isPinnedTop: map['isPinnedTop'] ?? false,
        stickers: (map['stickers'] as List<dynamic>? ?? [])
            .map((e) => StickerItem.fromMap(e as Map<String, dynamic>))
            .toList(),
      );

  String toJson() => json.encode(toMap());
  factory NoteModel.fromJson(String source) =>
      NoteModel.fromMap(json.decode(source));
}
