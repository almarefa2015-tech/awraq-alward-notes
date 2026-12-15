import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import '../services/storage_service.dart';
import '../services/app_extras.dart';
import 'notes_screen.dart';
import 'diaries_shelf_screen.dart';
import 'tasks_screen.dart';

class ModeSelectionScreen extends StatefulWidget {
  const ModeSelectionScreen({super.key});

  @override
  State<ModeSelectionScreen> createState() => _ModeSelectionScreenState();
}

class _ModeSelectionScreenState extends State<ModeSelectionScreen> {
  int _notesCount = 0;
  int _remindersCount = 0;
  int _diariesCount = 0;
  int _openTasks = 0;
  BannerAd? _bannerAd;
  bool _isBannerLoaded = false;

  // ⚠️ رقم إعلان الاختبار الرسمي من جوجل (استبدله برقم وحدتك الإعلانية قبل النشر)
  final String _adUnitId = 'ca-app-pub-3940256099942544/6300978111';

  @override
  void initState() {
    super.initState();
    _refreshStats();
    _loadSingleBannerAd();
  }

  void _loadSingleBannerAd() {
    _bannerAd = BannerAd(
      adUnitId: _adUnitId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (_) => setState(() => _isBannerLoaded = true),
        onAdFailedToLoad: (ad, error) => ad.dispose(),
      ),
    )..load();
  }

  Future<void> _refreshStats() async {
    final notes = await StorageService.loadNotes();
    final diaries = await StorageService.loadDiaries();
    final tasks = await StorageService.loadTasks();
    final now = DateTime.now();
    final activeReminders = notes
        .where((n) => n.reminderTime != null && n.reminderTime!.isAfter(now))
        .length;
    if (mounted) {
      setState(() {
        _notesCount = notes.length;
        _remindersCount = activeReminders;
        _diariesCount = diaries.length;
        _openTasks = tasks.where((x) => !x.isDoneNow).length;
      });
    }
  }

  Future<void> _afterReturn() async {
    await _refreshStats();
    if (mounted) {
      await AppExtras.maybeAskForRating(context, _notesCount + _diariesCount);
    }
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF6F0),
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: IconButton(
                tooltip: 'تواصل معنا',
                icon: const Icon(Icons.mail_outline_rounded, color: Color(0xFF9C7B63)),
                onPressed: AppExtras.contactSupport,
              ),
            ),
            const Text(
              'أوراق الورد',
              style: TextStyle(
                fontSize: 34,
                fontWeight: FontWeight.bold,
                color: Color(0xFF7A5638),
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'اختر القسم الذي تريد فتحه الآن',
              style: TextStyle(
                fontSize: 15,
                color: Color(0xFF9C7B63),
              ),
            ),
            const SizedBox(height: 26),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  children: [
                    // الخيار الأول: ملاحظات عامة + منبه + تثبيت فوق الشاشة
                    Expanded(
                      child: _ModeCard(
                        title: 'ملاحظات ومنبّه',
                        subtitle:
                            'مهامك اليومية، تنبيهات بالوقت، وتثبيت الملاحظة أعلى شاشة الموبايل',
                        badgeText: _remindersCount > 0
                            ? '⏰ $_remindersCount تنبيه قادم • $_notesCount ملاحظة'
                            : '📌 $_notesCount ملاحظة محفوظة',
                        emoji: '⏰',
                        gradientColors: const [
                          Color(0xFFFFF3E4),
                          Color(0xFFF6DEC4),
                        ],
                        accentColor: const Color(0xFFC59B27),
                        onTap: () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const NotesScreen(),
                            ),
                          );
                          _afterReturn();
                        },
                      ),
                    ),
                    const SizedBox(height: 14),
                    // الخيار الجديد: قايمة المهام بالمنبه
                    Expanded(
                      child: _ModeCard(
                        title: 'مهامي',
                        subtitle: 'قايمة مهام بعلامة ✓ ومنبّه لكل مهمة، مرة واحدة أو كل يوم',
                        badgeText: '✅ $_openTasks مهمة باقية',
                        emoji: '✅',
                        gradientColors: const [
                          Color(0xFFEFF6EA),
                          Color(0xFFDCEBD2),
                        ],
                        accentColor: const Color(0xFF6E9B5A),
                        onTap: () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const TasksScreen(),
                            ),
                          );
                          _afterReturn();
                        },
                      ),
                    ),
                    const SizedBox(height: 14),
                    // الخيار الثاني: مذكرات (كتب بأغلفة وتقليب صفحات بصباعك)
                    Expanded(
                      child: _ModeCard(
                        title: 'مذكراتي (دفاتر بأغلفة)',
                        subtitle:
                            'كتب فينتاج بأغلفة فخمة.. افتح الدفتر وقلّب صفحاته بصباعك',
                        badgeText: '📖 $_diariesCount دفتر مذكرات',
                        emoji: '🌹',
                        gradientColors: const [
                          Color(0xFFFBE9EE),
                          Color(0xFFEFD2DB),
                        ],
                        accentColor: const Color(0xFFB85C7A),
                        onTap: () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const DiariesShelfScreen(),
                            ),
                          );
                          _afterReturn();
                        },
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ),
            // إعلان واحد فقط في أسفل الشاشة الرئيسية
            if (_isBannerLoaded && _bannerAd != null)
              SizedBox(
                width: _bannerAd!.size.width.toDouble(),
                height: _bannerAd!.size.height.toDouble(),
                child: AdWidget(ad: _bannerAd!),
              ),
          ],
        ),
      ),
    );
  }
}

class _ModeCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String badgeText;
  final String emoji;
  final List<Color> gradientColors;
  final Color accentColor;
  final VoidCallback onTap;

  const _ModeCard({
    required this.title,
    required this.subtitle,
    required this.badgeText,
    required this.emoji,
    required this.gradientColors,
    required this.accentColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: gradientColors,
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
          ),
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: accentColor.withOpacity(0.45), width: 1.8),
          boxShadow: [
            BoxShadow(
              color: accentColor.withOpacity(0.18),
              blurRadius: 16,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.85),
                    shape: BoxShape.circle,
                  ),
                  child: Text(emoji, style: const TextStyle(fontSize: 24)),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.85),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    badgeText,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: accentColor,
                    ),
                  ),
                ),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF4E342E),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF6D4C41),
                    height: 1.45,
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
