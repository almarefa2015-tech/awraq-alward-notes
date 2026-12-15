import 'dart:convert';
import 'note_model.dart';

class DiaryPage {
  final String id;
  String title;
  String content;
  String date;
  String paperId;
  double fontSize;
  int textColorValue;
  bool showLines;
  List<StickerItem> stickers;
  List<VoiceClip> voiceClips;

  DiaryPage({
    required this.id,
    required this.title,
    required this.content,
    required this.date,
    this.paperId = 'rose_pink',
    this.fontSize = 18.0,
    this.textColorValue = 0xFF3E2723,
    this.showLines = true,
    List<StickerItem>? stickers,
    List<VoiceClip>? voiceClips,
  })  : stickers = stickers ?? [],
        voiceClips = voiceClips ?? [];

  Map<String, dynamic> toMap() => {
        'voiceClips': voiceClips.map((v) => v.toMap()).toList(),
        'id': id,
        'title': title,
        'content': content,
        'date': date,
        'paperId': paperId,
        'fontSize': fontSize,
        'textColorValue': textColorValue,
        'showLines': showLines,
        'stickers': stickers.map((s) => s.toMap()).toList(),
      };

  factory DiaryPage.fromMap(Map<String, dynamic> map) => DiaryPage(
        id: map['id'] ?? '',
        title: map['title'] ?? '',
        content: map['content'] ?? '',
        date: map['date'] ?? '',
        paperId: map['paperId'] ?? 'rose_pink',
        fontSize: (map['fontSize'] ?? 18.0).toDouble(),
        textColorValue: map['textColorValue'] ?? 0xFF3E2723,
        showLines: map['showLines'] ?? true,
        voiceClips: VoiceClip.listFrom(map['voiceClips']),
        stickers: (map['stickers'] as List<dynamic>? ?? [])
            .map((e) => StickerItem.fromMap(e as Map<String, dynamic>))
            .toList(),
      );
}

class DiaryBook {
  final String id;
  String title;
  String subtitle;
  String coverId;
  String createdAt;
  List<DiaryPage> pages;

  DiaryBook({
    required this.id,
    required this.title,
    this.subtitle = 'مذكراتي الخاصة',
    this.coverId = 'cover_pinkbouquet',
    required this.createdAt,
    List<DiaryPage>? pages,
  }) : pages = pages ?? [];

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'subtitle': subtitle,
        'coverId': coverId,
        'createdAt': createdAt,
        'pages': pages.map((p) => p.toMap()).toList(),
      };

  factory DiaryBook.fromMap(Map<String, dynamic> map) => DiaryBook(
        id: map['id'] ?? '',
        title: map['title'] ?? 'مذكراتي',
        subtitle: map['subtitle'] ?? 'مذكراتي الخاصة',
        coverId: map['coverId'] ?? 'cover_pinkbouquet',
        createdAt: map['createdAt'] ?? '',
        pages: (map['pages'] as List<dynamic>? ?? [])
            .map((e) => DiaryPage.fromMap(e as Map<String, dynamic>))
            .toList(),
      );

  String toJson() => json.encode(toMap());
  factory DiaryBook.fromJson(String source) =>
      DiaryBook.fromMap(json.decode(source));
}
