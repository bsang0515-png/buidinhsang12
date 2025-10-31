import 'dart:math';
import 'package:flutter/material.dart';
import 'vector2.dart';
import 'enums.dart';

class Platform {
  Vector2 pos;
  double width;
  double height;
  PlatformType type;
  bool willDisappear = false;
  bool hasCoin = false; // ✅ thêm thuộc tính coin

  // thời gian đếm để platform thực sự biến mất (giây)
  double disappearTimer = 0.0;

  // cho platform di chuyển
  double speed = 40.0;
  int dir = 1;

  Platform({
    required this.pos,
    required this.width,
    required this.height,
    this.type = PlatformType.staticPlat,
    this.hasCoin = false,
  }) {
    if (type == PlatformType.moving) {
      final rnd = Random();
      speed = 30 + rnd.nextDouble() * 80;
      dir = rnd.nextBool() ? 1 : -1;
    }
  }

  void update(double dt, double screenWidth) {
    if (type == PlatformType.moving) {
      pos.x += speed * dt * dir;
      if (pos.x <= 0) {
        pos.x = 0;
        dir = 1;
      } else if (pos.x + width >= screenWidth) {
        pos.x = screenWidth - width;
        dir = -1;
      }
    }

    if (willDisappear) {
      disappearTimer += dt;
    }
  }

  bool get isGone => willDisappear && disappearTimer > 0.5;

  Rect get rect => Rect.fromLTWH(pos.x, pos.y, width, height);
}
