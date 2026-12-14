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
  ];

  static PaperTheme getById(String id) {
    return papers.firstWhere((p) => p.id == id, orElse: () => papers.first);
  }

  static const List<String> availableStickers = [
    '🐰', '🧸', '🐱', '🦋', '🌹', '🌸', '🌻', '🪻',
    '🌷', '💐', '✨', '🎀', '☕', '📖', '🖋️', '💌',
  ];
}
