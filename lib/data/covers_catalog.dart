import 'package:flutter/material.dart';

class BookCoverTheme {
  final String id;
  final String name;
  final List<Color> gradientColors;
  final Color borderColor;
  final Color textColor;
  final String emblemEmoji;
  final String? imageAsset;

  const BookCoverTheme({
    required this.id,
    required this.name,
    required this.gradientColors,
    required this.borderColor,
    required this.textColor,
    required this.emblemEmoji,
    this.imageAsset,
  });
}

class CoversCatalog {
  static const List<BookCoverTheme> covers = [
    BookCoverTheme(
      id: 'cover_vintage_rose',
      name: 'الورد الأحمر العتيق',
      gradientColors: [Color(0xFF6D213C), Color(0xFF4A1525)],
      borderColor: Color(0xFFE3C16F),
      textColor: Color(0xFFFFF5E4),
      emblemEmoji: '🌹',
    ),
    BookCoverTheme(
      id: 'cover_romantic_lavender',
      name: 'بنفسجي وورود رومانسية',
      gradientColors: [Color(0xFF7D5A88), Color(0xFF4E355B)],
      borderColor: Color(0xFFEAD4F5),
      textColor: Color(0xFFFFF8FF),
      emblemEmoji: '🪻',
    ),
    BookCoverTheme(
      id: 'cover_royal_gold',
      name: 'فخامة الورد والذهب',
      gradientColors: [Color(0xFFF3E2C6), Color(0xFFD6B98C)],
      borderColor: Color(0xFF9C7614),
      textColor: Color(0xFF4E342E),
      emblemEmoji: '✨',
    ),
    BookCoverTheme(
      id: 'cover_pink_blossom',
      name: 'وردي أنيق بإطار ذهبي',
      gradientColors: [Color(0xFFF4C2C2), Color(0xFFD98B9A)],
      borderColor: Color(0xFFFFF0D4),
      textColor: Color(0xFF5A2A35),
      emblemEmoji: '🌸',
    ),
    BookCoverTheme(
      id: 'cover_sage_antique',
      name: 'دانتيل وورود الميرمية',
      gradientColors: [Color(0xFF8EA898), Color(0xFF5A7564)],
      borderColor: Color(0xFFEFE5D1),
      textColor: Color(0xFFFFFAF0),
      emblemEmoji: '🌿',
    ),
    BookCoverTheme(
      id: 'cover_paris_dream',
      name: 'حلم باريس الوردي',
      gradientColors: [Color(0xFFE89EB8), Color(0xFFB56576)],
      borderColor: Color(0xFFFFE5B4),
      textColor: Color(0xFFFFFFFF),
      emblemEmoji: '🦋',
    ),
    BookCoverTheme(
      id: 'cover_sunflower_warm',
      name: 'عباد الشمس الذهبي',
      gradientColors: [Color(0xFFE6B85C), Color(0xFFB58024)],
      borderColor: Color(0xFFFFF6DC),
      textColor: Color(0xFF3E2723),
      emblemEmoji: '🌻',
    ),
    BookCoverTheme(
      id: 'cover_midnight_floral',
      name: 'ليالي الورد الملكية',
      gradientColors: [Color(0xFF2C3E50), Color(0xFF1A252F)],
      borderColor: Color(0xFFD4AF37),
      textColor: Color(0xFFF9E79F),
      emblemEmoji: '💐',
    ),
  ];

  static BookCoverTheme getById(String id) {
    return covers.firstWhere(
      (c) => c.id == id,
      orElse: () => covers.first,
    );
  }
}
