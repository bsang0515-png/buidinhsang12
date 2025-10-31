import 'package:flutter/material.dart';
import '../models/player.dart';
import '../models/platform.dart';
import '../models/enums.dart';
import '../models/obstacle.dart';
import '../models/coin.dart';
import './sky_painter.dart';

class GamePainter extends CustomPainter {
  final Player? player;
  final List<Platform> platforms;
  final double cameraY;
  final List<Obstacle>? obstacles;
  final List<Coin>? coins;
  final SkyPainter skyPainter = SkyPainter();

  GamePainter({
    required this.player,
    required this.platforms,
    required this.cameraY,
    this.obstacles,
    this.coins,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Vẽ nền trời
    skyPainter.drawSky(canvas, size);

    final double offsetY = size.height - cameraY;

    // Vẽ platforms
    for (final p in platforms) {
      _drawPlatform(canvas, p, offsetY);
    }

    // Vẽ obstacles
    if (obstacles != null) {
      final paint = Paint();
      for (var o in obstacles!) {
        o.draw(canvas, paint, offsetY);
      }
    }

    // Vẽ coins
    if (coins != null) {
      final paint = Paint();
      for (var c in coins!) {
        if (!c.collected) {
          c.draw(canvas, paint, offsetY);
        }
      }
    }

    // Vẽ nhân vật
    if (player != null) {
      drawAmongUs(
        canvas,
        Offset(player!.pos.x, player!.pos.y + offsetY),
        player!.width,
        player!.height,
        Colors.red,
      );
    }
  }

  void _drawPlatform(Canvas canvas, Platform p, double offsetY) {
    final double grassHeight = p.height * 0.3;
    final double dirtHeight = p.height * 0.7;

    Color dirtColor;
    Color grassColor;

    switch (p.type) {
      case PlatformType.staticPlat:
        dirtColor = const Color(0xFF8B4513);
        grassColor = const Color(0xFF3CB043);
        break;
      case PlatformType.moving:
        dirtColor = const Color(0xFFD2691E);
        grassColor = const Color(0xFF90EE90);
        break;
      case PlatformType.disappearing:
        dirtColor = const Color(0xFFB22222);
        grassColor = const Color(0xFF6B8E23);
        break;
    }

    final dirtPaint = Paint()..color = dirtColor;
    final dirtRect = Rect.fromLTWH(
      p.pos.x,
      p.pos.y + offsetY + grassHeight,
      p.width,
      dirtHeight,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(dirtRect, const Radius.circular(6)),
      dirtPaint,
    );

    final grassPaint = Paint()..color = grassColor;
    final grassRect = Rect.fromLTWH(
      p.pos.x,
      p.pos.y + offsetY,
      p.width,
      grassHeight,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(grassRect, const Radius.circular(4)),
      grassPaint,
    );

    // Edge effect
    final edgePaint = Paint()
      ..color = Colors.green.shade900.withOpacity(0.4)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    for (double i = p.pos.x; i < p.pos.x + p.width; i += 6) {
      canvas.drawLine(
        Offset(i, p.pos.y + offsetY + grassHeight),
        Offset(i + 3, p.pos.y + offsetY + grassHeight + 2),
        edgePaint,
      );
    }

    // Crack for disappearing
    if (p.type == PlatformType.disappearing) {
      final crackPaint = Paint()
        ..color = Colors.black.withOpacity(0.5)
        ..strokeWidth = 1.5;
      canvas.drawLine(
        Offset(p.pos.x + p.width * 0.2, p.pos.y + offsetY + p.height * 0.3),
        Offset(p.pos.x + p.width * 0.8, p.pos.y + offsetY + p.height * 0.8),
        crackPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

// === AmongUs character drawing ===
void drawAmongUs(
  Canvas canvas,
  Offset position,
  double width,
  double height,
  Color bodyColor,
) {
  final paint = Paint()..color = bodyColor;
  final visorPaint = Paint()..color = const Color(0xFF9AD9E8);
  final blackPaint = Paint()..color = Colors.black;

  // Legs
  final leftLegRect = Rect.fromLTWH(
    position.dx + width * 0.15,
    position.dy + height * 0.85,
    width * 0.2,
    height * 0.4,
  );
  canvas.drawRRect(
    RRect.fromRectAndRadius(leftLegRect, const Radius.circular(6)),
    paint,
  );
  final rightLegRect = Rect.fromLTWH(
    position.dx + width * 0.65,
    position.dy + height * 0.85,
    width * 0.2,
    height * 0.4,
  );
  canvas.drawRRect(
    RRect.fromRectAndRadius(rightLegRect, const Radius.circular(6)),
    paint,
  );

  // Body
  final bodyRect = Rect.fromLTWH(position.dx, position.dy, width, height);
  final rrect = RRect.fromRectAndRadius(bodyRect, Radius.circular(width / 3));
  canvas.drawRRect(rrect, paint);

  // Visor
  final visorRect = Rect.fromLTWH(
    position.dx + width * 0.2,
    position.dy + height * 0.2,
    width * 0.6,
    height * 0.35,
  );
  final visorRRect = RRect.fromRectAndRadius(
    visorRect,
    Radius.circular(width * 0.2),
  );
  canvas.drawRRect(visorRRect, visorPaint);

  final visorOutline = Paint()
    ..color = const Color.fromARGB(255, 15, 113, 155).withOpacity(0.3)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2;
  canvas.drawRRect(visorRRect, visorOutline);

  // Backpack
  final backpackRect = Rect.fromLTWH(
    position.dx - width * 0.15,
    position.dy + height * 0.25,
    width * 0.25,
    height * 0.4,
  );
  final backpackRRect = RRect.fromRectAndRadius(
    backpackRect,
    const Radius.circular(5),
  );
  canvas.drawRRect(backpackRRect, blackPaint);
}
