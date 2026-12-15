import 'package:flutter/material.dart';

/// الشريط السفلي بأيقونات الـ 3D اللامعة + زرار الحفظ الدهبي.
class GlossyToolbar extends StatelessWidget {
  final VoidCallback onPaper;
  final VoidCallback onStickers;
  final VoidCallback onColors;
  final VoidCallback onFont;
  final VoidCallback onSave;

  const GlossyToolbar({
    super.key,
    required this.onPaper,
    required this.onStickers,
    required this.onColors,
    required this.onFont,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 6, 12, 12),
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF5F6),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: const Color(0xFFF0D3D9)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFB85C7A).withOpacity(0.12),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: _IconTool(
              asset: 'assets/images/icons/paper.png',
              label: 'تغيير الورق',
              onTap: onPaper,
            ),
          ),
          Expanded(
            child: _IconTool(
              asset: 'assets/images/icons/stickers.png',
              label: 'ملصقات',
              onTap: onStickers,
            ),
          ),
          Expanded(
            child: _IconTool(
              asset: 'assets/images/icons/colors.png',
              label: 'ألوان الورد',
              onTap: onColors,
            ),
          ),
          Expanded(
            child: _IconTool(
              asset: 'assets/images/icons/font.png',
              label: 'الخط',
              onTap: onFont,
            ),
          ),
          Container(
            width: 1,
            height: 52,
            margin: const EdgeInsets.symmetric(horizontal: 6),
            color: const Color(0xFFEBCBD2),
          ),
          // زرار الحفظ الدهبي
          GestureDetector(
            onTap: onSave,
            child: SizedBox(
              width: 74,
              height: 74,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFC59B27).withOpacity(0.45),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Image.asset('assets/images/icons/save.png'),
                  ),
                  const Positioned(
                    bottom: 9,
                    child: Text(
                      'حفظ',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF4A3410),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _IconTool extends StatelessWidget {
  final String asset;
  final String label;
  final VoidCallback onTap;

  const _IconTool(
      {required this.asset, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Image.asset(asset, width: 46, height: 46),
          const SizedBox(height: 3),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: Color(0xFF6D4C41),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// ألوان الكتابة (ألوان الورد).
const List<Color> roseInkColors = [
  Color(0xFF4E342E), // بني غامق
  Color(0xFF212121), // أسود
  Color(0xFF8E2C3C), // نبيتي
  Color(0xFFC2185B), // وردي غامق
  Color(0xFFD9849A), // وردي فاتح
  Color(0xFF7B5EA7), // بنفسجي
  Color(0xFF3F6E9E), // أزرق
  Color(0xFF4E7D4A), // أخضر
  Color(0xFFB8860B), // دهبي
  Color(0xFFD2691E), // برتقالي
];

Future<void> showRoseColorPicker(
  BuildContext context, {
  required int current,
  required ValueChanged<int> onPick,
}) {
  return showModalBottomSheet(
    context: context,
    backgroundColor: const Color(0xFFFFF8F8),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('ألوان الورد 🌹',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            Wrap(
              spacing: 14,
              runSpacing: 14,
              alignment: WrapAlignment.center,
              children: roseInkColors.map((c) {
                final selected = c.value == current;
                return GestureDetector(
                  onTap: () {
                    onPick(c.value);
                    Navigator.pop(ctx);
                  },
                  child: Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        center: const Alignment(-0.35, -0.4),
                        colors: [Color.lerp(c, Colors.white, 0.45)!, c],
                      ),
                      border: Border.all(
                        color: selected
                            ? const Color(0xFFC59B27)
                            : Colors.white,
                        width: selected ? 3.5 : 2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: c.withOpacity(0.35),
                          blurRadius: 6,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: selected
                        ? const Icon(Icons.check, color: Colors.white)
                        : null,
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    ),
  );
}

/// حجم الخط وإظهار السطور.
Future<void> showFontSheet(
  BuildContext context, {
  required double fontSize,
  required bool showLines,
  required ValueChanged<double> onSize,
  required ValueChanged<bool> onLines,
}) {
  double size = fontSize;
  bool lines = showLines;
  return showModalBottomSheet(
    context: context,
    backgroundColor: const Color(0xFFFFF8F8),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => StatefulBuilder(
      builder: (context, setModal) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('الخط',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Text('حجم الخط:'),
                  Expanded(
                    child: Slider(
                      value: size,
                      min: 14,
                      max: 28,
                      activeColor: const Color(0xFFC59B27),
                      onChanged: (v) {
                        setModal(() => size = v);
                        onSize(v);
                      },
                    ),
                  ),
                  Text('${size.toInt()}'),
                ],
              ),
              SwitchListTile(
                title: const Text('إظهار سطور الورقة'),
                value: lines,
                activeColor: const Color(0xFFC59B27),
                onChanged: (v) {
                  setModal(() => lines = v);
                  onLines(v);
                },
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
