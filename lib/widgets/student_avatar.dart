import 'package:flutter/material.dart';

/// أيقونة وشعار الطالب الذي يقرأ كتاباً (الموجودة في شاشة تسجيل الدخول)
class StudentAvatar extends StatelessWidget {
  final double size;
  const StudentAvatar({super.key, this.size = 130});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(20),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      padding: EdgeInsets.all(size * 0.12),
      child: CustomPaint(
        size: Size(size, size),
        painter: _StudentPainter(),
      ),
    );
  }
}

class _StudentPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paintDark = Paint()
      ..color = const Color(0xFF0D47A1)
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    final paintWhite = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    final paintStroke = Paint()
      ..color = const Color(0xFF0D47A1)
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.03
      ..isAntiAlias = true;

    final w = size.width;
    final h = size.height;

    // 1. الرأس (دائرة في الجزء العلوي)
    final headRadius = w * 0.16;
    final headCenter = Offset(w * 0.5, h * 0.22);
    canvas.drawCircle(headCenter, headRadius, paintDark);

    // 2. الجسم والأكتاف
    final bodyPath = Path();
    bodyPath.moveTo(w * 0.18, h * 0.88);
    bodyPath.cubicTo(
      w * 0.18, h * 0.48,
      w * 0.35, h * 0.44,
      w * 0.5, h * 0.44,
    );
    bodyPath.cubicTo(
      w * 0.65, h * 0.44,
      w * 0.82, h * 0.48,
      w * 0.82, h * 0.88,
    );
    bodyPath.close();
    canvas.drawPath(bodyPath, paintDark);

    // 3. كتاب مفتوح أبيض في المنتصف
    final bookPath = Path();
    final bookCenterY = h * 0.68;
    final bookW = w * 0.46;
    final bookH = h * 0.32;
    final bookLeft = (w - bookW) / 2;
    final bookTop = bookCenterY - (bookH / 2);

    // الجناح الأيسر للكتاب
    bookPath.moveTo(w * 0.5, bookTop + bookH * 0.2);
    bookPath.quadraticBezierTo(
      bookLeft + bookW * 0.25, bookTop,
      bookLeft, bookTop + bookH * 0.1,
    );
    bookPath.lineTo(bookLeft, bookTop + bookH * 0.9);
    bookPath.quadraticBezierTo(
      bookLeft + bookW * 0.25, bookTop + bookH * 0.8,
      w * 0.5, bookTop + bookH,
    );

    // الجناح الأيمن للكتاب
    bookPath.quadraticBezierTo(
      bookLeft + bookW * 0.75, bookTop + bookH * 0.8,
      bookLeft + bookW, bookTop + bookH * 0.9,
    );
    bookPath.lineTo(bookLeft + bookW, bookTop + bookH * 0.1);
    bookPath.quadraticBezierTo(
      bookLeft + bookW * 0.75, bookTop,
      w * 0.5, bookTop + bookH * 0.2,
    );
    bookPath.close();

    canvas.drawPath(bookPath, paintWhite);

    // خط عمود الكتاب في الوسط
    canvas.drawLine(
      Offset(w * 0.5, bookTop + bookH * 0.2),
      Offset(w * 0.5, bookTop + bookH),
      paintStroke,
    );

    // اليدين ممسكتين بالكتاب
    canvas.drawCircle(Offset(bookLeft + 2, bookTop + bookH * 0.55), w * 0.045, paintDark);
    canvas.drawCircle(Offset(bookLeft + bookW - 2, bookTop + bookH * 0.55), w * 0.045, paintDark);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
