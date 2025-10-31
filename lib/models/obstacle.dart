import 'package:flutter/material.dart';

class Obstacle {
  double x;
  double y;
  double width;
  double height;

  Obstacle({
    required this.x,
    required this.y,
    required this.width,
    required this.height,
  });

  Rect get rect => Rect.fromLTWH(x, y, width, height);

  // ✅ Hàm vẽ chướng ngại vật (màu đỏ)
  void draw(Canvas canvas, Paint paint, double offsetY) {
    paint.color = Colors.redAccent;
    final rectToDraw = Rect.fromLTWH(x, y + offsetY, width, height);
    canvas.drawRRect(
      RRect.fromRectAndRadius(rectToDraw, const Radius.circular(4)),
      paint,
    );
  }
}
