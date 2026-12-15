import 'package:flutter/material.dart';

/// أقسام الورق في شاشة الاختيار.
enum PaperStyleType {
  roses,   // ورق مرسوم بالورد
  animals, // ورق حيوانات أنمي (هيتضاف لما الصور تجهز)
}

class PaperTheme {
  final String id;
  final String name;
  final PaperStyleType type;
  final Color baseColor;
  final Color accentColor;
  final Color lineColor;
  final String imageAsset;

  const PaperTheme({
    required this.id,
    required this.name,
    required this.type,
    required this.baseColor,
    required this.accentColor,
    required this.lineColor,
    required this.imageAsset,
  });
}

class PapersCatalog {
  static const List<PaperTheme> papers = [
    PaperTheme(
      id: 'rose_pink',
      name: 'ورد وردي',
      type: PaperStyleType.roses,
      baseColor: Color(0xFFFBF7EC),
      accentColor: Color(0xFFD9849A),
      lineColor: Color(0xFFE4DCCD),
      imageAsset: 'assets/images/papers/rose_pink.jpg',
    ),
    PaperTheme(
      id: 'rose_sakura',
      name: 'سكورا بارزة',
      type: PaperStyleType.roses,
      baseColor: Color(0xFFEFEADE),
      accentColor: Color(0xFFD98FA6),
      lineColor: Color(0xFFDDD4CC),
      imageAsset: 'assets/images/papers/rose_sakura.jpg',
    ),
    PaperTheme(
      id: 'rose_lace',
      name: 'دانتيل وورد',
      type: PaperStyleType.roses,
      baseColor: Color(0xFFF0ECE1),
      accentColor: Color(0xFFC9A0A8),
      lineColor: Color(0xFFDDD4CC),
      imageAsset: 'assets/images/papers/rose_lace.jpg',
    ),
    PaperTheme(
      id: 'rose_lavender',
      name: 'لافندر بارز',
      type: PaperStyleType.roses,
      baseColor: Color(0xFFE8E1E8),
      accentColor: Color(0xFF9C86B8),
      lineColor: Color(0xFFDDD4CC),
      imageAsset: 'assets/images/papers/rose_lavender.jpg',
    ),
    PaperTheme(
      id: 'rose_butterfly',
      name: 'فراشات وورد',
      type: PaperStyleType.roses,
      baseColor: Color(0xFFF8F6F7),
      accentColor: Color(0xFFB58BC4),
      lineColor: Color(0xFFE2D8E2),
      imageAsset: 'assets/images/papers/rose_butterfly.jpg',
    ),
    PaperTheme(
      id: 'rose_aged',
      name: 'ورق عتيق',
      type: PaperStyleType.roses,
      baseColor: Color(0xFFF5ECDB),
      accentColor: Color(0xFFA67B5B),
      lineColor: Color(0xFFDCCFB8),
      imageAsset: 'assets/images/papers/rose_aged.jpg',
    ),
    PaperTheme(
      id: 'rose_redframe',
      name: 'إطار وورد أحمر',
      type: PaperStyleType.roses,
      baseColor: Color(0xFFF8F8F2),
      accentColor: Color(0xFF8E2C3C),
      lineColor: Color(0xFFE2DED6),
      imageAsset: 'assets/images/papers/rose_redframe.jpg',
    ),
    PaperTheme(
      id: 'rose_hydrangea',
      name: 'هايدرانجا زرقا',
      type: PaperStyleType.roses,
      baseColor: Color(0xFFF2F6FA),
      accentColor: Color(0xFF6C82C4),
      lineColor: Color(0xFFD6DCE6),
      imageAsset: 'assets/images/papers/rose_hydrangea.jpg',
    ),
    PaperTheme(
      id: 'rose_daisy',
      name: 'أقحوان',
      type: PaperStyleType.roses,
      baseColor: Color(0xFFFDF6DA),
      accentColor: Color(0xFFB8963C),
      lineColor: Color(0xFFE6DDBE),
      imageAsset: 'assets/images/papers/rose_daisy.jpg',
    ),
    PaperTheme(
      id: 'anime_bunny',
      name: 'أرنوبة بالقلم',
      type: PaperStyleType.animals,
      baseColor: Color(0xFFFAF6EB),
      accentColor: Color(0xFFD9849A),
      lineColor: Color(0xFFDDD4CC),
      imageAsset: 'assets/images/papers/anime_bunny.jpg',
    ),
    PaperTheme(
      id: 'anime_kitten',
      name: 'قطة نايمة',
      type: PaperStyleType.animals,
      baseColor: Color(0xFFFBF3F1),
      accentColor: Color(0xFFE0909E),
      lineColor: Color(0xFFDDD4CC),
      imageAsset: 'assets/images/papers/anime_kitten.jpg',
    ),
    PaperTheme(
      id: 'anime_bear',
      name: 'دبدوب بالورد',
      type: PaperStyleType.animals,
      baseColor: Color(0xFFE7F2EA),
      accentColor: Color(0xFF8FB58A),
      lineColor: Color(0xFFDDD4CC),
      imageAsset: 'assets/images/papers/anime_bear.jpg',
    ),
    PaperTheme(
      id: 'anime_fox',
      name: 'ثعلب ولافندر',
      type: PaperStyleType.animals,
      baseColor: Color(0xFFE8E5F0),
      accentColor: Color(0xFFA58BC6),
      lineColor: Color(0xFFDDD4CC),
      imageAsset: 'assets/images/papers/anime_fox.jpg',
    ),
    PaperTheme(
      id: 'anime_hamster',
      name: 'همستر وكتكوت',
      type: PaperStyleType.animals,
      baseColor: Color(0xFFFCF5EB),
      accentColor: Color(0xFFE0A85C),
      lineColor: Color(0xFFDDD4CC),
      imageAsset: 'assets/images/papers/anime_hamster.jpg',
    ),
    PaperTheme(
      id: 'anime_panda',
      name: 'باندا وسكورا',
      type: PaperStyleType.animals,
      baseColor: Color(0xFFECF6F8),
      accentColor: Color(0xFFE08FA6),
      lineColor: Color(0xFFDDD4CC),
      imageAsset: 'assets/images/papers/anime_panda.jpg',
    ),
    PaperTheme(
      id: 'anime_bunny_white',
      name: 'أرنوبة بيضا بارزة',
      type: PaperStyleType.animals,
      baseColor: Color(0xFFEFDDD6),
      accentColor: Color(0xFFD98FA6),
      lineColor: Color(0xFFDDD4CC),
      imageAsset: 'assets/images/papers/anime_bunny_white.jpg',
    ),
    PaperTheme(
      id: 'anime_bear_white',
      name: 'دبدوب أبيض بارز',
      type: PaperStyleType.animals,
      baseColor: Color(0xFFE0EBDD),
      accentColor: Color(0xFF8FB58A),
      lineColor: Color(0xFFDDD4CC),
      imageAsset: 'assets/images/papers/anime_bear_white.jpg',
    ),
  ];

  static PaperTheme getById(String id) {
    return papers.firstWhere((p) => p.id == id, orElse: () => papers.first);
  }

  static const List<String> availableStickers = [
    '🐰', '🧸', '🐱', '🦋', '🌹', '🌸', '🌻', '🪻',
    '🌷', '💐', '✨', '🎀', '☕', '📖', '🖋️', '💌',
  ];
}
