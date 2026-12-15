import 'package:flutter/material.dart';
import '../data/papers_catalog.dart';
import '../data/covers_catalog.dart';

/// خلفية الورقة: صورة الورق المرسوم بالكامل.
/// السطور نفسها بتترسم جوه [LinedTextField] عشان تبقى تحت الكلام بالظبط.
class PaperBackgroundWidget extends StatelessWidget {
  final PaperTheme paper;
  final bool showLines; // محفوظ للتوافق، السطور بقت في LinedTextField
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
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.brown.withOpacity(0.18),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Stack(
          children: [
            Positioned.fill(
              child: Image.asset(
                paper.imageAsset,
                fit: BoxFit.cover,
                alignment: Alignment.center,
                filterQuality: FilterQuality.medium,
              ),
            ),
            child,
          ],
        ),
      ),
    );
  }
}

/// خانة كتابة بسطور مرسومة تحت كل سطر كلام بالظبط، وبتتحرك مع الكلام لما تعمل سكرول.
class LinedTextField extends StatefulWidget {
  final TextEditingController controller;
  final double fontSize;
  final Color textColor;
  final Color lineColor;
  final bool showLines;
  final String hintText;

  const LinedTextField({
    super.key,
    required this.controller,
    required this.fontSize,
    required this.textColor,
    required this.lineColor,
    required this.showLines,
    required this.hintText,
  });

  @override
  State<LinedTextField> createState() => _LinedTextFieldState();
}

class _LinedTextFieldState extends State<LinedTextField> {
  final ScrollController _scroll = ScrollController();
  static const double _heightFactor = 1.9;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lineHeight = widget.fontSize * _heightFactor;
    final offset = _scroll.hasClients ? _scroll.offset : 0.0;
    return Stack(
      children: [
        if (widget.showLines)
          Positioned.fill(
            child: CustomPaint(
              painter: _LinesPainter(
                color: widget.lineColor,
                lineHeight: lineHeight,
                scrollOffset: offset,
              ),
            ),
          ),
        TextField(
          controller: widget.controller,
          scrollController: _scroll,
          maxLines: null,
          expands: true,
          textAlignVertical: TextAlignVertical.top,
          style: TextStyle(
            fontSize: widget.fontSize,
            height: _heightFactor,
            color: widget.textColor,
            leadingDistribution: TextLeadingDistribution.even,
          ),
          strutStyle: StrutStyle(
            fontSize: widget.fontSize,
            height: _heightFactor,
            forceStrutHeight: true,
            leadingDistribution: TextLeadingDistribution.even,
          ),
          decoration: InputDecoration(
            hintText: widget.hintText,
            hintStyle: TextStyle(color: widget.textColor.withOpacity(0.4)),
            border: InputBorder.none,
            isCollapsed: true,
            contentPadding: EdgeInsets.zero,
          ),
        ),
      ],
    );
  }
}

class _LinesPainter extends CustomPainter {
  final Color color;
  final double lineHeight;
  final double scrollOffset;

  _LinesPainter({
    required this.color,
    required this.lineHeight,
    required this.scrollOffset,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.2;
    // السطر بيترسم تحت الحروف مباشرة (قرب أسفل كل سطر)
    final first = lineHeight * 0.86 - (scrollOffset % lineHeight);
    for (double y = first; y < size.height; y += lineHeight) {
      if (y < 0) continue;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _LinesPainter old) =>
      old.scrollOffset != scrollOffset ||
      old.lineHeight != lineHeight ||
      old.color != color;
}

/// صورة مصغّرة للورقة في شاشة الاختيار.
class PaperThumb extends StatelessWidget {
  final PaperTheme paper;
  final bool selected;
  final VoidCallback onTap;

  const PaperThumb({
    super.key,
    required this.paper,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? const Color(0xFFC59B27) : Colors.black12,
            width: selected ? 3 : 1,
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Image.asset(paper.imageAsset,
              fit: BoxFit.cover, cacheWidth: 240),
        ),
      ),
    );
  }
}

/// غلاف الدفتر: صورة الغلاف + لوحة صغيرة فيها اسم الدفتر.
class CoverArt extends StatelessWidget {
  final BookCoverTheme cover;
  final String title;
  final String? subtitle;
  final double titleSize;
  final Widget? bottom;
  final double radius;
  final int? cacheWidth;

  const CoverArt({
    super.key,
    required this.cover,
    required this.title,
    this.subtitle,
    this.titleSize = 18,
    this.bottom,
    this.radius = 14,
    this.cacheWidth,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(radius),
          bottomLeft: Radius.circular(radius),
          topRight: const Radius.circular(6),
          bottomRight: const Radius.circular(6),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.25),
            blurRadius: 12,
            offset: const Offset(4, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(radius),
          bottomLeft: Radius.circular(radius),
          topRight: const Radius.circular(6),
          bottomRight: const Radius.circular(6),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(cover.imageAsset,
                fit: BoxFit.cover, cacheWidth: cacheWidth),
            // كعب الكتاب
            Positioned(
              right: 0,
              top: 0,
              bottom: 0,
              width: 10,
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.black.withOpacity(0.0),
                      Colors.black.withOpacity(0.28),
                    ],
                  ),
                ),
              ),
            ),
            if (title.isNotEmpty)
              Align(
                alignment: cover.titleAlignment,
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 14),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF8EC).withOpacity(0.88),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                        color: cover.accentColor.withOpacity(0.9), width: 1.4),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        title,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: titleSize,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF4E342E),
                        ),
                      ),
                      if (subtitle != null && subtitle!.isNotEmpty)
                        Text(
                          subtitle!,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          style: TextStyle(
                            fontSize: titleSize * 0.55,
                            color: const Color(0xFF6D4C41),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            if (bottom != null)
              Positioned(left: 0, right: 0, bottom: 14, child: Center(child: bottom!)),
          ],
        ),
      ),
    );
  }
}
