import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

/// رسالة التقييم + إيميل الدعم.
class AppExtras {
  static const String packageName = 'com.awraqalward.awraq_alward';
  static const String supportEmail = 'eng.khaled.musician@gmail.com';

  static const String _ratedKey = 'rate_done';
  static const String _nextAskKey = 'rate_next_ask_at';

  /// تظهر بعد ما المستخدم يكتب 3 ملاحظات/دفاتر، ولو اختار "بعدين" تظهر تاني بعد 5 كمان.
  static Future<void> maybeAskForRating(BuildContext context, int itemsCount) async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(_ratedKey) ?? false) return;
    final nextAskAt = prefs.getInt(_nextAskKey) ?? 3;
    if (itemsCount < nextAskAt) return;
    if (!context.mounted) return;

    final rate = await showDialog<bool>(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          backgroundColor: const Color(0xFFFDF6F0),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  5,
                  (_) => const Icon(Icons.star_rounded, color: Color(0xFFFFC107), size: 40),
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'قيّمنا في جوجل إذا أعجبك التطبيق',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF4E342E),
                ),
              ),
            ],
          ),
          actionsAlignment: MainAxisAlignment.center,
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('بعدين'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: const Color(0xFFB85C7A)),
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('قيّم الآن ⭐'),
            ),
          ],
        ),
      ),
    );

    if (rate == true) {
      await prefs.setBool(_ratedKey, true);
      await openPlayStore();
    } else {
      await prefs.setInt(_nextAskKey, itemsCount + 5);
    }
  }

  static Future<void> openPlayStore() async {
    final market = Uri.parse('market://details?id=$packageName');
    final web = Uri.parse('https://play.google.com/store/apps/details?id=$packageName');
    try {
      if (await launchUrl(market, mode: LaunchMode.externalApplication)) return;
    } catch (_) {}
    await launchUrl(web, mode: LaunchMode.externalApplication);
  }

  static Future<void> contactSupport() async {
    final uri = Uri(
      scheme: 'mailto',
      path: supportEmail,
      query: 'subject=${Uri.encodeComponent('دعم تطبيق Floral Note')}',
    );
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {}
  }
}
