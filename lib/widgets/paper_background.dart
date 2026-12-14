import 'package:flutter/material.dart';
import '../data/papers_catalog.dart';

class PaperBackgroundWidget extends StatelessWidget {
  final PaperTheme paper;
  final bool showLines;
  final Widget child;

  const PaperBackgroundWidget({
    super.key,
    required this.paper,
    required this.showLines,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: paper.baseColor,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: paper.accentColor.withOpacity(0.45),
          width: 1.8,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.brown.withOpacity(0.14),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          children: [
            // 1. نوع الأرضية: ورود خفيفة كاملة أو ورود في الأركان الأربعة
            if (paper.type == PaperStyleType.fullLight)
              Positioned.fill(
                child: Opacity(
                  opacity: 0.12,
                  child: GridView.builder(
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 4,
                    ),
                    itemCount: 36,
                    itemBuilder: (_, __) => Center(
                      child: Text(
                        paper.cornerEmoji,
                        style: const TextStyle(fontSize: 38),
                      ),
                    ),
                  ),
                ),
              )
            else ...[
              Positioned(
                top: 10,
                right: 10,
                child: Text(paper.cornerEmoji,
                    style: const TextStyle(fontSize: 32)),
              ),
              Positioned(
                top: 10,
                left: 10,
                child: Text(paper.cornerEmoji,
                    style: const TextStyle(fontSize: 32)),
              ),
              Positioned(
                bottom: 10,
                right: 10,
                child: Text(paper.cornerEmoji,
                    style: const TextStyle(fontSize: 32)),
              ),
              Positioned(
                bottom: 10,
                left: 10,
                child: Text(paper.cornerEmoji,
                    style: const TextStyle(fontSize: 32)),
              ),
            ],

            // 2. سطور الورقة
            if (showLines)
              Positioned.fill(
                child: CustomPaint(
                  painter: _PaperLinesPainter(lineColor: paper.lineColor),
                ),
              ),

            // 3. المحتوى
            child,
          ],
        ),
      ),
    );
  }
}

class _PaperLinesPainter extends CustomPainter {
  final Color lineColor;
  _PaperLinesPainter({required this.lineColor});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = lineColor
      ..strokeWidth = 1.0;
    for (double y = 115; y < size.height - 40; y += 34) {
      canvas.drawLine(Offset(20, y), Offset(size.width - 20, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
