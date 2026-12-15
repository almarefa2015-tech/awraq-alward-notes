import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// شرح طريقة الاستخدام: يظهر أول مرة، ويتفتح تاني من زرار «؟».
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  static const _doneKey = 'onboarding_done_v1';

  /// يفتح الشرح لو المستخدم لسه ما شافوش.
  static Future<void> showIfFirstTime(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(_doneKey) ?? false) return;
    if (!context.mounted) return;
    await open(context);
  }

  static Future<void> open(BuildContext context) async {
    await Navigator.push(
      context,
      PageRouteBuilder(
        opaque: true,
        transitionDuration: const Duration(milliseconds: 450),
        pageBuilder: (_, __, ___) => const OnboardingScreen(),
        transitionsBuilder: (_, a, __, child) =>
            FadeTransition(opacity: a, child: child),
      ),
    );
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_doneKey, true);
  }

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _Step {
  final String image;
  final String title;
  final List<String> points;
  final Color tint;
  final Widget? extra;
  const _Step({
    required this.image,
    required this.title,
    required this.points,
    required this.tint,
    this.extra,
  });
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _ctrl = PageController();
  int _index = 0;

  late final List<_Step> _steps = [
    const _Step(
      image: 'assets/images/home/notes_bunny.png',
      title: 'أهلاً بيك في أوراق الورد 🌸',
      points: [
        'ملاحظاتك ومهامك ومذكراتك في مكان واحد',
        'على ورق مرسوم بالورد والحيوانات الكيوت',
        'اسحب الشاشة يمين وشمال عشان تتفرج',
      ],
      tint: Color(0xFFF8E1E7),
    ),
    const _Step(
      image: 'assets/images/home/notes_bunny.png',
      title: 'ملاحظات ومنبّه ⏰',
      points: [
        'اضغط زرار القلم عشان تكتب ملاحظة جديدة',
        'زرار المنبّه ⏰ اللي فوق بيرن في الميعاد حتى لو الشاشة مقفولة',
        'زرار الدبوس 📌 بيثبّت الملاحظة في أعلى شاشة الموبايل',
      ],
      tint: Color(0xFFFBEBD9),
    ),
    _Step(
      image: 'assets/images/papers/anime_bunny.jpg',
      title: 'زيّن ورقتك 🎀',
      points: const [
        'تغيير الورق: ورود فينتاج أو حيوانات أنمي',
        'ملصقات تسحبها لأي حتة، ودوستين عليها تمسحها',
        'ألوان الورد لكلامك، وحجم الخط من «الخط»',
        'وفي الآخر اضغط زرار الحفظ الدهبي',
      ],
      tint: const Color(0xFFF3E6F5),
      extra: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: const [
          'paper',
          'stickers',
          'colors',
          'font',
          'save',
        ]
            .map((n) => Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Image.asset('assets/images/icons/$n.png',
                      width: 44, height: 44),
                ))
            .toList(),
      ),
    ),
    _Step(
      image: 'assets/images/home/notes_bunny.png',
      title: 'اتكلم بدل ما تكتب 🎙️',
      points: const [
        'دوس على الميكروفون الدهبي اللي على الورقة',
        'سجّل مذكرة صوتية تتحفظ في الملاحظة وتسمعها بعدين',
        'أو اختار «اتكلم وهو يكتب» وكلامك يتكتب لوحده',
      ],
      tint: const Color(0xFFFFF3D6),
      extra: Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const LinearGradient(
            colors: [Color(0xFFF3D58D), Color(0xFFC59B27), Color(0xFF9C7614)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          border: Border.all(color: Colors.white, width: 2),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFC59B27).withOpacity(0.5),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: const Icon(Icons.mic_rounded, color: Colors.white, size: 30),
      ),
    ),
    const _Step(
      image: 'assets/images/home/tasks_bear.png',
      title: 'مهامي ✅',
      points: [
        'اكتب المهمة واضغط ➕',
        'علّم ✓ لما تخلّصها',
        'حط لها منبّه مرة واحدة أو كل يوم',
        'اسحب المهمة لليمين عشان تمسحها',
      ],
      tint: Color(0xFFE6F1E1),
    ),
    const _Step(
      image: 'assets/images/home/diary_kitten.png',
      title: 'مذكراتي 📖',
      points: [
        'اعمل دفتر واختار غلافه الفينتاج',
        'قلّب الصفحات بإصبعك زي الكتاب الحقيقي',
        'كل صفحة ليها ورقها وملصقاتها وتسجيلاتها',
        'دوسة طويلة على الدفتر تغيّر غلافه أو اسمه',
      ],
      tint: Color(0xFFF9E3EA),
    ),
  ];

  void _next() {
    if (_index == _steps.length - 1) {
      Navigator.pop(context);
    } else {
      _ctrl.nextPage(
          duration: const Duration(milliseconds: 450),
          curve: Curves.easeInOutCubic);
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final last = _index == _steps.length - 1;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: Container(
          decoration: const BoxDecoration(
            image: DecorationImage(
              image: AssetImage('assets/images/home/home_bg.jpg'),
              fit: BoxFit.cover,
            ),
          ),
          child: SafeArea(
            child: Column(
              children: [
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: TextButton(
                      style: TextButton.styleFrom(
                        backgroundColor: Colors.white.withOpacity(0.85),
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        shape: const StadiumBorder(),
                      ),
                      onPressed: () => Navigator.pop(context),
                      child: const Text('تخطي',
                          style: TextStyle(
                              color: Color(0xFF7A5638),
                              fontWeight: FontWeight.bold)),
                    ),
                  ),
                ),
                Expanded(
                  child: PageView.builder(
                    controller: _ctrl,
                    itemCount: _steps.length,
                    onPageChanged: (i) => setState(() => _index = i),
                    itemBuilder: (_, i) => _StepView(step: _steps[i]),
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(_steps.length, (i) {
                    final on = i == _index;
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: on ? 22 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: on
                            ? const Color(0xFFC59B27)
                            : const Color(0xFFE8CFC4),
                        borderRadius: BorderRadius.circular(8),
                      ),
                    );
                  }),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(32, 16, 32, 22),
                  child: SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(26),
                        gradient: const LinearGradient(
                          colors: [
                            Color(0xFFE9C46A),
                            Color(0xFFC59B27),
                            Color(0xFFA67C12)
                          ],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFC59B27).withOpacity(0.4),
                            blurRadius: 12,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: TextButton(
                        onPressed: _next,
                        child: Text(
                          last ? 'يلا نبدأ 🌹' : 'التالي',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StepView extends StatelessWidget {
  final _Step step;
  const _StepView({required this.step});

  @override
  Widget build(BuildContext context) {
    final isPaper = step.image.contains('/papers/');
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 8),
      child: Column(
        children: [
          const SizedBox(height: 4),
          if (isPaper)
            Container(
              height: 230,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.brown.withOpacity(0.2),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.asset(step.image,
                    fit: BoxFit.contain, cacheWidth: 400),
              ),
            )
          else
            Container(
              width: 210,
              height: 210,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: step.tint,
                boxShadow: [
                  BoxShadow(
                    color: step.tint.withOpacity(0.9),
                    blurRadius: 30,
                    spreadRadius: 8,
                  ),
                ],
              ),
              padding: const EdgeInsets.all(14),
              child: Image.asset(step.image, fit: BoxFit.contain),
            ),
          if (step.extra != null) ...[
            const SizedBox(height: 18),
            step.extra!,
          ],
          const SizedBox(height: 22),
          Text(
            step.title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w900,
              color: Color(0xFF5D4037),
            ),
          ),
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.82),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFF0D3D9)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: step.points
                  .map((p) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 5),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Padding(
                              padding: EdgeInsets.only(top: 3),
                              child: Text('🌸', style: TextStyle(fontSize: 13)),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                p,
                                style: const TextStyle(
                                  fontSize: 15,
                                  height: 1.5,
                                  color: Color(0xFF4E342E),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ))
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }
}
