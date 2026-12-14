import 'package:flutter/material.dart';

enum PaperStyleType {
  corners,   // ورود في الأركان الأربعة والوسط هادي للكتابة
  fullLight, // أرضية ورود خفيفة كاملة شفافة للكتابة فوقها
}

class PaperTheme {
  final String id;
  final String name;
  final PaperStyleType type;
  final Color baseColor;
  final Color accentColor;
  final Color lineColor;
  final String cornerEmoji;
  final String? imageAsset;

  const PaperTheme({
    required this.id,
    required this.name,
    required this.type,
    required this.baseColor,
    required this.accentColor,
    required this.lineColor,
    required this.cornerEmoji,
    this.imageAsset,
  });
}

class PapersCatalog {
  static const List<PaperTheme> papers = [
    // --- القسم الأول: ورود في الأركان الأربعة ---
    PaperTheme(
      id: 'corners_rose_1',
      name: 'ورد روز كلاسيكي',
      type: PaperStyleType.corners,
      baseColor: Color(0xFFFFF8F5),
      accentColor: Color(0xFFD87A8E),
      lineColor: Color(0xFFEBD3D8),
      cornerEmoji: '🌹',
    ),
    PaperTheme(
      id: 'corners_lavender_2',
      name: 'لافندر بنفسجي',
      type: PaperStyleType.corners,
      baseColor: Color(0xFFFBF7FF),
      accentColor: Color(0xFF9C7EC2),
      lineColor: Color(0xFFE3D7F0),
      cornerEmoji: '🪻',
    ),
    PaperTheme(
      id: 'corners_sunflower_3',
      name: 'أصفر عباد الشمس',
      type: PaperStyleType.corners,
      baseColor: Color(0xFFFFFCF0),
      accentColor: Color(0xFFD9A441),
      lineColor: Color(0xFFF0E4C3),
      cornerEmoji: '🌻',
    ),
    PaperTheme(
      id: 'corners_vintage_4',
      name: 'ورق فينتاج عتيق',
      type: PaperStyleType.corners,
      baseColor: Color(0xFFF9F1E1),
      accentColor: Color(0xFFA67B5B),
      lineColor: Color(0xFFE2D3B8),
      cornerEmoji: '🥀',
    ),
    PaperTheme(
      id: 'corners_blossom_5',
      name: 'أزهار الكرز',
      type: PaperStyleType.corners,
      baseColor: Color(0xFFFFF5F8),
      accentColor: Color(0xFFE88AA5),
      lineColor: Color(0xFFF2D5DF),
      cornerEmoji: '🌸',
    ),
    PaperTheme(
      id: 'corners_mint_6',
      name: 'أخضر نعناعي مزهر',
      type: PaperStyleType.corners,
      baseColor: Color(0xFFF4FAF6),
      accentColor: Color(0xFF6FA384),
      lineColor: Color(0xFFD4E8DC),
      cornerEmoji: '🌿',
    ),
    PaperTheme(
      id: 'corners_tulip_7',
      name: 'توليب ربيعي',
      type: PaperStyleType.corners,
      baseColor: Color(0xFFFFF7F2),
      accentColor: Color(0xFFE07A5F),
      lineColor: Color(0xFFF0D6CE),
      cornerEmoji: '🌷',
    ),
    PaperTheme(
      id: 'corners_butterfly_8',
      name: 'فراشات وورود',
      type: PaperStyleType.corners,
      baseColor: Color(0xFFF7FAFF),
      accentColor: Color(0xFF7A9CC6),
      lineColor: Color(0xFFD8E4F2),
      cornerEmoji: '🦋',
    ),
    PaperTheme(
      id: 'corners_daisy_9',
      name: 'أقحوان أبيض',
      type: PaperStyleType.corners,
      baseColor: Color(0xFFFCFCF7),
      accentColor: Color(0xFFC2A83E),
      lineColor: Color(0xFFEAE8D5),
      cornerEmoji: '🌼',
    ),
    PaperTheme(
      id: 'corners_gold_10',
      name: 'إطار ذهبي ملكي',
      type: PaperStyleType.corners,
      baseColor: Color(0xFFFFFAF0),
      accentColor: Color(0xFFC59B27),
      lineColor: Color(0xFFECE0C1),
      cornerEmoji: '✨',
    ),

    // --- القسم الثاني: أرضية ورود خفيفة كاملة ---
    PaperTheme(
      id: 'full_red_rose_11',
      name: 'أرضية ورد أحمر خفيف',
      type: PaperStyleType.fullLight,
      baseColor: Color(0xFFFFF2F3),
      accentColor: Color(0xFFB83B5E),
      lineColor: Color(0xFFEAD0D5),
      cornerEmoji: '🌹',
    ),
    PaperTheme(
      id: 'full_pink_vintage_12',
      name: 'أرضية وردي فينتاج',
      type: PaperStyleType.fullLight,
      baseColor: Color(0xFFFFF0F5),
      accentColor: Color(0xFFD67D9B),
      lineColor: Color(0xFFEDD2DC),
      cornerEmoji: '🌸',
    ),
    PaperTheme(
      id: 'full_purple_mist_13',
      name: 'أرضية بنفسجي ناعم',
      type: PaperStyleType.fullLight,
      baseColor: Color(0xFFF6F0FF),
      accentColor: Color(0xFF8E6BBF),
      lineColor: Color(0xFFE1D4F2),
      cornerEmoji: '🪻',
    ),
    PaperTheme(
      id: 'full_yellow_warm_14',
      name: 'أرضية أصفر دافئ',
      type: PaperStyleType.fullLight,
      baseColor: Color(0xFFFFF9E6),
      accentColor: Color(0xFFCFA038),
      lineColor: Color(0xFFEFE3BD),
      cornerEmoji: '🌻',
    ),
    PaperTheme(
      id: 'full_antique_lace_15',
      name: 'دانتيل وورود عتيقة',
      type: PaperStyleType.fullLight,
      baseColor: Color(0xFFF7EFE2),
      accentColor: Color(0xFF9E7B56),
      lineColor: Color(0xFFE3D5BE),
      cornerEmoji: '🥀',
    ),
    PaperTheme(
      id: 'full_paris_dream_16',
      name: 'حلم باريسي وردي',
      type: PaperStyleType.fullLight,
      baseColor: Color(0xFFFFF3F7),
      accentColor: Color(0xFFD96B8A),
      lineColor: Color(0xFFF0D4DF),
      cornerEmoji: '🌺',
    ),
    PaperTheme(
      id: 'full_sage_garden_17',
      name: 'حديقة الميرمية',
      type: PaperStyleType.fullLight,
      baseColor: Color(0xFFF2F7F3),
      accentColor: Color(0xFF6B8E78),
      lineColor: Color(0xFFD5E3D9),
      cornerEmoji: '🌿',
    ),
    PaperTheme(
      id: 'full_peach_bloom_18',
      name: 'خوخي مزهر',
      type: PaperStyleType.fullLight,
      baseColor: Color(0xFFFFF5EE),
      accentColor: Color(0xFFE08D6D),
      lineColor: Color(0xFFF0DCD0),
      cornerEmoji: '🌷',
    ),
    PaperTheme(
      id: 'full_sky_petals_19',
      name: 'بتلات السماء',
      type: PaperStyleType.fullLight,
      baseColor: Color(0xFFF2F8FF),
      accentColor: Color(0xFF6C9BCF),
      lineColor: Color(0xFFD4E4F5),
      cornerEmoji: '🦋',
    ),
    PaperTheme(
      id: 'full_royal_cream_20',
      name: 'كريمي مزخرف خفيف',
      type: PaperStyleType.fullLight,
      baseColor: Color(0xFFFDF9F0),
      accentColor: Color(0xFFB8924A),
      lineColor: Color(0xFFEAE0CC),
      cornerEmoji: '💐',
    ),
  ];

  static PaperTheme getById(String id) {
    return papers.firstWhere(
      (p) => p.id == id,
      orElse: () => papers.first,
    );
  }

  static const List<String> availableStickers = [
    '🐰', '🧸', '🐱', '🦋', '🌹', '🌸', '🌻', '🪻',
    '🌷', '💐', '✨', '🎀', '☕', '📖', '🖋️', '💌',
  ];
}
