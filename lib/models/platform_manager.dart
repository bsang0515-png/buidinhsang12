import 'dart:math';
import 'platform.dart';
import 'vector2.dart';
import 'enums.dart';

class PlatformManager {
  final List<Platform> platforms = [];
  final Random rng = Random();

  void seedInitial(double screenWidth, double screenHeight) {
    platforms.clear();

    // 🟢 Platform đầu tiên ở dưới cùng (thấp hơn khoảng 15px ~ 1.5cm)
    platforms.add(
      Platform(
        pos: Vector2(screenWidth / 2 - 50, screenHeight - 65), // ⬇️ thấp hơn
        width: 100,
        height: 20,
      ),
    );

    // 🟢 Tạo 8 platform phía trên, nhưng thấp hơn tổng thể
    for (int i = 1; i < 8; i++) {
      // mỗi platform cách nhau 65px thay vì 60px để rải đều và thấp hơn
      double y = screenHeight - 65.0 * i;
      platforms.add(_createRandomPlatform(screenWidth, y));
    }
  }

  Platform _createRandomPlatform(double screenWidth, double y) {
    double w = rng.nextDouble() * 40 + 60;
    double x = rng.nextDouble() * (screenWidth - w);
    x = x.clamp(10, screenWidth - w - 10);

    PlatformType type;
    double p = rng.nextDouble();
    if (p < 0.6) {
      type = PlatformType.staticPlat;
    } else if (p < 0.95) {
      type = PlatformType.moving;
    } else {
      type = PlatformType.disappearing;
    }

    // Coin chỉ spawn khi tạo platform mới
    bool hasCoin = rng.nextDouble() < 0.4;

    return Platform(
      pos: Vector2(x, y),
      width: w,
      height: 15,
      type: type,
      hasCoin: hasCoin,
    );
  }

  void updateAll(double dt, double screenWidth) {
    for (var p in platforms) {
      p.update(dt, screenWidth);
    }
    platforms.removeWhere((p) => p.isGone || p.pos.y > 2000);
  }

  void ensurePlatforms(double screenWidth, double cameraY) {
    if (platforms.isEmpty) return;

    double topY = platforms.map((p) => p.pos.y).reduce(min);

    while (topY > cameraY - 1000) {
      double difficulty = (cameraY / 2000).clamp(0, 1);
      double gap = 65 + difficulty * 30;
      double variance = rng.nextDouble() * 15;
      double newY = topY - (gap + variance);

      platforms.add(_createRandomPlatform(screenWidth, newY));
      topY = newY;
    }
  }
}
