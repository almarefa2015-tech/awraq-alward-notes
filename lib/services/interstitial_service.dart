import 'package:google_mobile_ads/google_mobile_ads.dart';

/// إعلان بشاشة كاملة يظهر بعد الحفظ والرجوع فقط،
/// مرة كل 3 حفظات، وبين كل إعلان والتاني 3 دقايق على الأقل.
class InterstitialService {
  static const String _adUnitId = 'ca-app-pub-2190356904946294/6472632200';
  static const int _everySaves = 3;
  static const Duration _minGap = Duration(minutes: 3);

  static InterstitialAd? _ad;
  static bool _loading = false;
  static int _saves = 0;
  static DateTime _lastShown = DateTime.now(); // لا إعلان في أول 3 دقايق

  static void preload() {
    if (_ad != null || _loading) return;
    _loading = true;
    InterstitialAd.load(
      adUnitId: _adUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _ad = ad;
          _loading = false;
        },
        onAdFailedToLoad: (_) {
          _ad = null;
          _loading = false;
        },
      ),
    );
  }

  /// يتنادى بعد الحفظ مباشرة قبل الرجوع.
  static void onSaved() {
    _saves++;
    final ad = _ad;
    if (ad == null) {
      preload();
      return;
    }
    if (_saves < _everySaves) return;
    if (DateTime.now().difference(_lastShown) < _minGap) return;

    _saves = 0;
    _lastShown = DateTime.now();
    _ad = null;
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (a) {
        a.dispose();
        preload();
      },
      onAdFailedToShowFullScreenContent: (a, _) {
        a.dispose();
        preload();
      },
    );
    ad.show();
  }
}
