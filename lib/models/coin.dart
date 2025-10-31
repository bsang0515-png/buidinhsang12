import 'package:flutter/material.dart';
import 'dart:math';

class Coin {
  double x;
  double y;
  double size;
  bool collected = false;

  Coin({required this.x, required this.y, this.size = 20});

  // Rect get rect => Rect.fromLTWH(x, y, size, size); // Giữ lại nếu cần cho va chạm

  // ✅ PHẦN ĐÃ SỬA: Vẽ đồng xu 3D chi tiết hơn
  void draw(Canvas canvas, Paint paint, double offsetY) {
    if (!collected) {
      final double adjustedY = y + offsetY;
      final center = Offset(x + size / 2, adjustedY + size / 2);
      final radius = size / 2;

      // 1. Vẽ Viền/Độ dày 3D (Màu vàng đậm)
      final darkGoldPaint = Paint()
        ..color = const Color(0xFFD4AF37)
            .withOpacity(0.9) // Màu vàng đậm hơn
        ..style = PaintingStyle.fill;

      // Vẽ một hình elip ở phía dưới để tạo cảm giác dày
      canvas.drawOval(
        Rect.fromCircle(
          center: center.translate(0, radius * 0.1),
          radius: radius,
        ),
        darkGoldPaint,
      );

      // 2. Vẽ Mặt xu (Tạo độ bóng bằng Radial Gradient)
      final goldGradient = RadialGradient(
        center: Alignment.topRight, // Đặt tâm ánh sáng lệch
        colors: [
          const Color(0xFFFFD700), // Vàng sáng (Highlight)
          const Color(0xFFFFDF32), // Vàng trung gian
          const Color(0xFFDAA520), // Vàng tối (Shadow)
        ],
        stops: const [0.0, 0.6, 1.0],
      );

      final faceRect = Rect.fromCircle(center: center, radius: radius);
      paint.shader = goldGradient.createShader(faceRect);

      canvas.drawCircle(center, radius, paint);
      paint.shader = null;

      // 3. Vẽ Viền (Stroke) cho rõ nét
      final strokePaint = Paint()
        ..color = Colors.black.withOpacity(0.4)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5;

      canvas.drawCircle(center, radius, strokePaint);

      // 4. Vẽ ký hiệu ngôi sao (hoặc biểu tượng) ở giữa (tùy chọn)
      final textPainter = TextPainter(
        text: TextSpan(
          text: '\$', // Hoặc bất kỳ ký hiệu nào bạn muốn
          style: TextStyle(
            color: Colors.white.withOpacity(0.7),
            fontSize: size * 0.7,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        center - Offset(textPainter.width / 2, textPainter.height / 2),
      );
    }
  }

  static List<Coin> generateCoins(List platforms, {int count = 6}) {
    // ... (Giữ nguyên logic tạo coin) ...
    final rand = Random();
    final coins = <Coin>[];

    for (int i = 0; i < count; i++) {
      final p = platforms[rand.nextInt(platforms.length)];
      final cx = p.pos.x + p.width / 2 - 10;
      final cy = p.pos.y - 30 - rand.nextInt(20);
      coins.add(Coin(x: cx, y: cy, size: 25));
    }
    return coins;
  }
}
