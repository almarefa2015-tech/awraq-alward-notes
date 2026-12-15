import 'package:flutter/material.dart';

class BookCoverTheme {
  final String id;
  final String name;
  final String imageAsset;
  final Color accentColor;
  /// مكان لوحة الاسم على الغلاف (عشان متغطيش وش الحيوان)
  final Alignment titleAlignment;

  const BookCoverTheme({
    required this.id,
    required this.name,
    required this.imageAsset,
    required this.accentColor,
    this.titleAlignment = Alignment.center,
  });
}

class CoversCatalog {
  static const List<BookCoverTheme> covers = [
    BookCoverTheme(
      id: 'cover_pinkbouquet',
      name: 'باقة ورد وردي',
      imageAsset: 'assets/images/covers/cover_pinkbouquet.jpg',
      accentColor: Color(0xFFD9849A),
    ),
    BookCoverTheme(
      id: 'cover_goldframe',
      name: 'الإطار الذهبي',
      imageAsset: 'assets/images/covers/cover_goldframe.jpg',
      accentColor: Color(0xFFB8903A),
    ),
    BookCoverTheme(
      id: 'cover_midnight',
      name: 'ورد الليل',
      imageAsset: 'assets/images/covers/cover_midnight.jpg',
      accentColor: Color(0xFFC9A44C),
    ),
    BookCoverTheme(
      id: 'cover_mint',
      name: 'نعناعي وبنفسجي',
      imageAsset: 'assets/images/covers/cover_mint.jpg',
      accentColor: Color(0xFF9C86B8),
    ),
    BookCoverTheme(
      id: 'cover_burgundy',
      name: 'النبيتي الملكي',
      imageAsset: 'assets/images/covers/cover_burgundy.jpg',
      accentColor: Color(0xFFC9A44C),
    ),
    BookCoverTheme(
      id: 'cover_collage',
      name: 'رسائل قديمة',
      imageAsset: 'assets/images/covers/cover_collage.jpg',
      accentColor: Color(0xFF9E3B3B),
    ),
    BookCoverTheme(
      id: 'cover_lavender',
      name: 'لافندر وفراشات',
      imageAsset: 'assets/images/covers/cover_lavender.jpg',
      accentColor: Color(0xFF9C86B8),
      titleAlignment: Alignment.center,
    ),
    BookCoverTheme(
      id: 'cover_sakura',
      name: 'سكورا',
      imageAsset: 'assets/images/covers/cover_sakura.jpg',
      accentColor: Color(0xFFD9849A),
      titleAlignment: Alignment(0, 0.15),
    ),
    BookCoverTheme(
      id: 'cover_lace_roses',
      name: 'دانتيل وورد كريمي',
      imageAsset: 'assets/images/covers/cover_lace_roses.jpg',
      accentColor: Color(0xFFB8A27A),
      titleAlignment: Alignment(0, 0.82),
    ),
    BookCoverTheme(
      id: 'cover_bunny_garden',
      name: 'أرنوبة في الحديقة',
      imageAsset: 'assets/images/covers/cover_bunny_garden.jpg',
      accentColor: Color(0xFFD9849A),
      titleAlignment: Alignment(0, -0.55),
    ),
    BookCoverTheme(
      id: 'cover_kitten_moon',
      name: 'القطة والقمر',
      imageAsset: 'assets/images/covers/cover_kitten_moon.jpg',
      accentColor: Color(0xFFC9A44C),
      titleAlignment: Alignment(0, -0.75),
    ),
    BookCoverTheme(
      id: 'cover_bear_balloons',
      name: 'دبدوب البالونات',
      imageAsset: 'assets/images/covers/cover_bear_balloons.jpg',
      accentColor: Color(0xFF8FB58A),
      titleAlignment: Alignment(0, 0.72),
    ),
  ];

  static BookCoverTheme getById(String id) {
    return covers.firstWhere((c) => c.id == id, orElse: () => covers.first);
  }
}
