import 'package:flutter/material.dart';
import 'dart:math';

class SkyPainter {
  // Vẽ bầu trời (được gọi trong GamePainter)
  void drawSky(Canvas canvas, Size size) {
    _drawBackground(canvas, size);
    _drawSun(canvas, size);
    _drawClouds(canvas, size);
    _drawBirds(canvas, size);
  }

  // Bầu trời xanh đậm, sắc nét
  void _drawBackground(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(0, 0, size.width, size.height);
    final paint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFF4FC3F7), // xanh trời đậm hơn
          Color(0xFF81D4FA),
          Color(0xFFE1F5FE), // không trắng hẳn
        ],
      ).createShader(rect);
    canvas.drawRect(rect, paint);
  }

  // Mặt trời sắc nét, ít mờ
  void _drawSun(Canvas canvas, Size size) {
    final sunPaint = Paint()
      ..shader =
          RadialGradient(
            colors: [
              Colors.yellowAccent.shade200,
              Colors.orangeAccent.withOpacity(0.8),
              Colors.transparent,
            ],
            stops: const [0.0, 0.6, 1.0],
          ).createShader(
            Rect.fromCircle(
              center: Offset(size.width * 0.8, size.height * 0.2),
              radius: 70,
            ),
          );
    canvas.drawCircle(
      Offset(size.width * 0.8, size.height * 0.2),
      70,
      sunPaint,
    );

    // viền mặt trời cho sắc hơn
    final sunCore = Paint()..color = Colors.yellowAccent;
    canvas.drawCircle(Offset(size.width * 0.8, size.height * 0.2), 25, sunCore);
  }

  // Mây trắng rõ nét hơn (bỏ blur)
  void _drawClouds(Canvas canvas, Size size) {
    final cloudPaint = Paint()
      ..color = Colors.white.withOpacity(0.95); // trắng rõ hơn, không blur
    final random = Random(5);

    for (int i = 0; i < 6; i++) {
      double x = random.nextDouble() * size.width;
      double y = random.nextDouble() * size.height * 0.4;
      _drawSingleCloud(canvas, Offset(x, y), cloudPaint);
    }
  }

  void _drawSingleCloud(Canvas canvas, Offset offset, Paint paint) {
    canvas.drawCircle(offset, 28, paint);
    canvas.drawCircle(offset + const Offset(25, 5), 25, paint);
    canvas.drawCircle(offset + const Offset(-25, 10), 23, paint);
    canvas.drawCircle(offset + const Offset(10, -10), 20, paint);
  }

  // Chim bay
  void _drawBirds(Canvas canvas, Size size) {
    final birdPaint = Paint()
      ..color = Colors.black
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;

    final random = Random(15);
    for (int i = 0; i < 5; i++) {
      double x = random.nextDouble() * size.width;
      double y = random.nextDouble() * size.height * 0.3;
      _drawBird(canvas, Offset(x, y), birdPaint);
    }
  }

  void _drawBird(Canvas canvas, Offset pos, Paint paint) {
    final path = Path()
      ..moveTo(pos.dx - 8, pos.dy)
      ..quadraticBezierTo(pos.dx, pos.dy - 6, pos.dx + 8, pos.dy)
      ..moveTo(pos.dx + 8, pos.dy)
      ..quadraticBezierTo(pos.dx + 16, pos.dy - 6, pos.dx + 24, pos.dy);
    canvas.drawPath(path, paint);
  }
}
