import 'package:flutter/material.dart';

class BookCoverTheme {
  final String id;
  final String name;
  final String imageAsset;
  final Color accentColor;

  const BookCoverTheme({
    required this.id,
    required this.name,
    required this.imageAsset,
    required this.accentColor,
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
  ];

  static BookCoverTheme getById(String id) {
    return covers.firstWhere((c) => c.id == id, orElse: () => covers.first);
  }
}
