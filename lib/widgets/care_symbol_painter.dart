import 'dart:math' as math;

import 'package:flutter/material.dart';

/// ISO 3758 国际洗护标志矢量绘制组件（支持任意尺寸清晰渲染，便于阶段二转位图打印）
class CareSymbolIcon extends StatelessWidget {
  const CareSymbolIcon({
    super.key,
    required this.optionId,
    this.size = 28,
    this.color = Colors.black,
    this.strokeScale = 1.0,
  });

  final String optionId;
  final double size;
  final Color color;
  final double strokeScale;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _Iso3758CarePainter(
          optionId: optionId,
          color: color,
          strokeScale: strokeScale,
        ),
      ),
    );
  }
}

class _Iso3758CarePainter extends CustomPainter {
  const _Iso3758CarePainter({
    required this.optionId,
    required this.color,
    required this.strokeScale,
  });

  final String optionId;
  final Color color;
  final double strokeScale;

  @override
  void paint(Canvas canvas, Size size) {
    final s = math.min(size.width, size.height);
    final ox = (size.width - s) / 2;
    final oy = (size.height - s) / 2;

    canvas.save();
    canvas.translate(ox, oy);
    // 统一在 100x100 坐标系内绘制，确保各符号视觉比例一致
    canvas.scale(s / 100.0);

    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5.4 * strokeScale
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final thinStroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.4 * strokeScale
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final fill = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    switch (optionId) {
      // ===== 洗涤 =====
      case 'wash_30':
        _drawWashTub(canvas, stroke, thinStroke);
        _drawCenteredText(canvas, '30', const Offset(50, 56), 27);
        break;
      case 'wash_40':
        _drawWashTub(canvas, stroke, thinStroke);
        _drawCenteredText(canvas, '40', const Offset(50, 56), 27);
        break;
      case 'wash_50':
        _drawWashTub(canvas, stroke, thinStroke);
        _drawCenteredText(canvas, '50', const Offset(50, 56), 27);
        break;
      case 'wash_60':
        _drawWashTub(canvas, stroke, thinStroke);
        _drawCenteredText(canvas, '60', const Offset(50, 56), 27);
        break;
      case 'wash_hand':
        _drawWashTub(canvas, stroke, thinStroke);
        _drawHand(canvas, thinStroke);
        break;
      case 'wash_no':
        _drawWashTub(canvas, stroke, thinStroke);
        _drawCross(canvas, stroke, 15, 22, 85, 86);
        break;

      // ===== 漂白 =====
      case 'bleach_no':
        _drawTriangle(canvas, stroke);
        _drawCross(canvas, stroke, 14, 24, 86, 86);
        break;
      case 'bleach_oxygen':
        _drawTriangle(canvas, stroke);
        // ISO 3758 氧漂：三角形内两条斜线
        canvas.drawLine(const Offset(43, 83), const Offset(63, 45), thinStroke);
        canvas.drawLine(const Offset(58, 83), const Offset(72, 57), thinStroke);
        break;
      case 'bleach_chlorine':
        _drawTriangle(canvas, stroke);
        break;

      // ===== 干燥 =====
      case 'dry_line':
        _drawSquare(canvas, stroke);
        final linePath = Path()
          ..moveTo(18, 22)
          ..quadraticBezierTo(50, 48, 82, 22);
        canvas.drawPath(linePath, stroke);
        break;
      case 'dry_flat':
        _drawSquare(canvas, stroke);
        canvas.drawLine(const Offset(26, 52), const Offset(74, 52), stroke);
        break;
      case 'dry_shade':
        _drawSquare(canvas, stroke);
        // ISO 3758 阴干：左上角斜线
        canvas.drawLine(const Offset(18, 46), const Offset(48, 18), stroke);
        break;
      case 'dry_no_wring':
        _drawTwistCloth(canvas, thinStroke);
        _drawCross(canvas, stroke, 18, 24, 82, 80);
        break;
      case 'dry_tumble_low':
        _drawSquare(canvas, stroke);
        canvas.drawCircle(const Offset(50, 52), 26, thinStroke);
        canvas.drawCircle(const Offset(50, 52), 6.2, fill);
        break;
      case 'dry_no_tumble':
        _drawSquare(canvas, stroke);
        canvas.drawCircle(const Offset(50, 52), 26, thinStroke);
        _drawCross(canvas, stroke, 12, 16, 88, 88);
        break;

      // ===== 熨烫 =====
      case 'iron_110':
        _drawIron(canvas, stroke);
        canvas.drawCircle(const Offset(54, 62), 5.2, fill);
        break;
      case 'iron_150':
        _drawIron(canvas, stroke);
        canvas.drawCircle(const Offset(46, 62), 4.8, fill);
        canvas.drawCircle(const Offset(62, 62), 4.8, fill);
        break;
      case 'iron_200':
        _drawIron(canvas, stroke);
        canvas.drawCircle(const Offset(39, 62), 4.6, fill);
        canvas.drawCircle(const Offset(54, 62), 4.6, fill);
        canvas.drawCircle(const Offset(69, 62), 4.6, fill);
        break;
      case 'iron_no':
        _drawIron(canvas, stroke);
        _drawCross(canvas, stroke, 16, 22, 84, 86);
        break;
      case 'iron_no_steam':
        _drawIron(canvas, stroke, offsetY: -8);
        // 蒸汽线 + 下方叉号（ISO 3758 不可蒸汽熨烫）
        canvas.drawLine(const Offset(38, 70), const Offset(34, 84), thinStroke);
        canvas.drawLine(const Offset(54, 70), const Offset(54, 85), thinStroke);
        canvas.drawLine(const Offset(70, 70), const Offset(74, 84), thinStroke);
        _drawCross(canvas, thinStroke, 28, 69, 80, 88);
        break;

      // ===== 干洗 =====
      case 'dryclean_no':
        canvas.drawCircle(const Offset(50, 52), 34, stroke);
        _drawCross(canvas, stroke, 14, 16, 86, 88);
        break;
      case 'dryclean_normal':
        canvas.drawCircle(const Offset(50, 52), 34, stroke);
        _drawCenteredText(canvas, 'P', const Offset(50, 52), 42);
        break;
      case 'dryclean_mild':
        canvas.drawCircle(const Offset(50, 44), 31, stroke);
        _drawCenteredText(canvas, 'P', const Offset(50, 44), 38);
        canvas.drawLine(const Offset(18, 86), const Offset(82, 86), stroke);
        break;

      default:
        canvas.drawCircle(const Offset(50, 50), 30, stroke);
    }

    canvas.restore();
  }

  void _drawWashTub(Canvas canvas, Paint stroke, Paint waveStroke) {
    final tub = Path()
      ..moveTo(10, 26)
      ..lineTo(22, 78)
      ..lineTo(78, 78)
      ..lineTo(90, 26);
    canvas.drawPath(tub, stroke);

    // 水波纹（位于盆口略下方）
    final wave = Path()
      ..moveTo(15, 34)
      ..quadraticBezierTo(24, 28, 32, 34)
      ..quadraticBezierTo(41, 40, 50, 34)
      ..quadraticBezierTo(59, 28, 68, 34)
      ..quadraticBezierTo(76, 40, 85, 34);
    canvas.drawPath(wave, waveStroke);
  }

  void _drawHand(Canvas canvas, Paint paint) {
    final hand = Path()
      ..moveTo(34, 48)
      ..lineTo(34, 24)
      ..lineTo(44, 16)
      ..lineTo(49, 20)
      ..lineTo(43, 30)
      ..lineTo(62, 16)
      ..lineTo(66, 20)
      ..lineTo(50, 34)
      ..lineTo(69, 23)
      ..lineTo(72, 28)
      ..lineTo(54, 40)
      ..lineTo(68, 36)
      ..lineTo(69, 41)
      ..lineTo(50, 52)
      ..quadraticBezierTo(40, 58, 34, 48);
    canvas.drawPath(hand, paint);
  }

  void _drawTriangle(Canvas canvas, Paint stroke) {
    final tri = Path()
      ..moveTo(50, 17)
      ..lineTo(86, 83)
      ..lineTo(14, 83)
      ..close();
    canvas.drawPath(tri, stroke);
  }

  void _drawSquare(Canvas canvas, Paint stroke) {
    canvas.drawRect(const Rect.fromLTWH(18, 20, 64, 64), stroke);
  }

  void _drawTwistCloth(Canvas canvas, Paint stroke) {
    final p = Path()
      ..moveTo(18, 35)
      ..quadraticBezierTo(30, 28, 50, 50)
      ..quadraticBezierTo(70, 72, 82, 65)
      ..lineTo(82, 35)
      ..quadraticBezierTo(70, 28, 50, 50)
      ..quadraticBezierTo(30, 72, 18, 65)
      ..close();
    canvas.drawPath(p, stroke);
  }

  void _drawIron(Canvas canvas, Paint stroke, {double offsetY = 0}) {
    final iron = Path()
      // 手柄
      ..moveTo(31, 30 + offsetY)
      ..lineTo(66, 30 + offsetY)
      ..quadraticBezierTo(75, 30 + offsetY, 79, 44 + offsetY)
      ..lineTo(86, 72 + offsetY)
      ..lineTo(15, 72 + offsetY)
      ..quadraticBezierTo(15, 48 + offsetY, 44, 48 + offsetY)
      ..lineTo(80, 48 + offsetY);
    canvas.drawPath(iron, stroke);
  }

  void _drawCross(
    Canvas canvas,
    Paint stroke,
    double x1,
    double y1,
    double x2,
    double y2,
  ) {
    canvas.drawLine(Offset(x1, y1), Offset(x2, y2), stroke);
    canvas.drawLine(Offset(x2, y1), Offset(x1, y2), stroke);
  }

  void _drawCenteredText(
    Canvas canvas,
    String text,
    Offset center,
    double fontSize,
  ) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: fontSize,
          fontWeight: FontWeight.w800,
          height: 1.0,
          letterSpacing: -0.5,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    painter.paint(
      canvas,
      Offset(center.dx - painter.width / 2, center.dy - painter.height / 2),
    );
  }

  @override
  bool shouldRepaint(covariant _Iso3758CarePainter oldDelegate) {
    return oldDelegate.optionId != optionId ||
        oldDelegate.color != color ||
        oldDelegate.strokeScale != strokeScale;
  }
}
