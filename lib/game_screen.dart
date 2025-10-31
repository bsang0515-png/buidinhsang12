import 'dart:math';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/enums.dart';
import '../models/player.dart';
import '../models/platform_manager.dart';
import '../models/score.dart';
import '../models/vector2.dart';
import '../models/obstacle.dart';
import '../models/coin.dart';
import '../painters/game_painter.dart';
import '../audio_manager.dart';
import '../menu.dart'; // 👉 thêm để quay lại menu

class GameScreen extends StatefulWidget {
  final String playerName;
  const GameScreen({super.key, required this.playerName});

  @override
  _GameScreenState createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  Duration _lastTick = Duration.zero;
  Player? player;
  late PlatformManager platformManager;
  late Score score;
  GameStatus status = GameStatus.menu;

  double cameraY = 0;
  Size screenSize = Size.zero;

  bool leftPressed = false;
  bool rightPressed = false;
  bool gameStarted = false;

  final List<Obstacle> obstacles = [];
  final List<Coin> coins = [];

  final double deathZoneHeight = 60.0;

  @override
  void initState() {
    super.initState();
    platformManager = PlatformManager();
    score = Score();

    AudioManager().init();

    _controller =
        AnimationController(vsync: this, duration: const Duration(days: 9999))
          ..addListener(() {
            final elapsed = _controller.lastElapsedDuration ?? Duration.zero;
            _onTick(elapsed);
          });

    _controller.repeat();
    RawKeyboard.instance.addListener(_handleKey);
  }

  Future<void> _saveTopPlayer(int scoreValue) async {
    final prefs = await SharedPreferences.getInstance();
    final String? data = prefs.getString('top_players');
    List<Map<String, dynamic>> topList = [];
    if (data != null) {
      try {
        final List<dynamic> decoded = jsonDecode(data);
        topList = decoded.cast<Map<String, dynamic>>();
      } catch (e) {
        topList = [];
      }
    }

    topList.add({'name': widget.playerName, 'score': scoreValue});
    topList.sort((a, b) => b['score'].compareTo(a['score']));
    if (topList.length > 10) topList = topList.sublist(0, 10);

    await prefs.setString('top_players', jsonEncode(topList));
  }

  void _handleKey(RawKeyEvent event) {
    if (event is RawKeyDownEvent) {
      if (event.logicalKey == LogicalKeyboardKey.keyA) leftPressed = true;
      if (event.logicalKey == LogicalKeyboardKey.keyD) rightPressed = true;
    } else if (event is RawKeyUpEvent) {
      if (event.logicalKey == LogicalKeyboardKey.keyA) leftPressed = false;
      if (event.logicalKey == LogicalKeyboardKey.keyD) rightPressed = false;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    RawKeyboard.instance.removeListener(_handleKey);
    super.dispose();
  }

  void startNewGame() {
    screenSize = MediaQuery.of(context).size;

    platformManager.seedInitial(screenSize.width, screenSize.height);
    obstacles.clear();
    coins.clear();

    final midPlatform = platformManager
        .platforms[(platformManager.platforms.length / 2).floor()];

    player = Player(
      pos: Vector2(
        midPlatform.pos.x + midPlatform.width / 2 - 22,
        midPlatform.pos.y - 55,
      ),
      width: 44,
      height: 44,
      jumpStrength: 650,
    );

    cameraY = player!.pos.y + 300;
    status = GameStatus.playing;
    score.reset();
    _lastTick = Duration.zero;
  }

  void _onTick(Duration elapsed) {
    double dt = 0;
    if (_lastTick != Duration.zero) {
      dt = (elapsed - _lastTick).inMilliseconds / 1000.0;
    }
    _lastTick = elapsed;

    if (status == GameStatus.playing) _updateGame(dt);
    setState(() {});
  }

  void _updateGame(double dt) {
    if (player == null) return;

    if (leftPressed)
      player!.moveLeft();
    else if (rightPressed)
      player!.moveRight();
    else
      player!.stopHorizontal();

    player!.update(dt);

    if (player!.pos.x < 0) player!.pos.x = 0;
    if (player!.pos.x + player!.width > screenSize.width) {
      player!.pos.x = screenSize.width - player!.width;
    }

    // ⚠️ Vùng chết cao hơn ~200px để nằm trên nút điều khiển
    final double bottomY =
        cameraY + screenSize.height - (deathZoneHeight + 520);
    if (player!.pos.y + player!.height >= bottomY) {
      status = GameStatus.gameOver;
      _saveTopPlayer(score.current);
      return;
    }

    // coin collision
    coins.removeWhere((coin) {
      final dx = (player!.pos.x + player!.width / 2) - (coin.x + coin.size / 2);
      final dy =
          (player!.pos.y + player!.height / 2) - (coin.y + coin.size / 2);
      final distance = sqrt(dx * dx + dy * dy);
      if (distance < (coin.size / 1.5)) {
        score.increase();
        AudioManager().playCoin();
        return true;
      }
      return false;
    });

    // obstacle collision
    for (final o in obstacles) {
      if (player!.rect.overlaps(o.rect)) {
        status = GameStatus.gameOver;
        _saveTopPlayer(score.current);
        return;
      }
    }

    if (player!.pos.y < cameraY - 300) {
      cameraY = player!.pos.y + 300;
      score.increase();
    }

    for (var p in platformManager.platforms) {
      Rect platRect = p.rect;
      bool isFalling = player!.vel.y > 0;
      double nextY = player!.pos.y + player!.vel.y * dt;

      bool isOverlappingX = player!.pos.x + player!.width > platRect.left &&
          player!.pos.x < platRect.right;

      if (isFalling &&
          isOverlappingX &&
          player!.pos.y + player!.height <= platRect.top &&
          nextY + player!.height >= platRect.top) {
        player!.pos.y = platRect.top - player!.height;
        player!.vel.y = 0;
        player!.jump();
        AudioManager().playJump();

        if (p.type == PlatformType.disappearing) p.willDisappear = true;
        break;
      }
    }

    platformManager.platforms.removeWhere((p) => p.isGone);

    final random = Random();
    for (var p in platformManager.platforms) {
      if (!p.hasCoin) {
        if (random.nextDouble() < 0.3) {
          final coinX = p.pos.x + random.nextDouble() * (p.width - 25);
          final coinY = p.pos.y - 35 - random.nextInt(20);
          coins.add(Coin(x: coinX, y: coinY, size: 25));
          p.hasCoin = true;
        }
      }
    }

    platformManager.updateAll(dt, screenSize.width);
    platformManager.ensurePlatforms(screenSize.width, cameraY);
  }

  @override
  Widget build(BuildContext context) {
    screenSize = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                onTap: () {
                  if (status == GameStatus.menu) startNewGame();
                },
                child: CustomPaint(
                  painter: GamePainter(
                    player: player,
                    platforms: platformManager.platforms,
                    cameraY: cameraY,
                    obstacles: obstacles,
                    coins: coins,
                  ),
                ),
              ),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Score: ${score.current}",
                            style: const TextStyle(fontSize: 20)),
                        Text("Best: ${score.best}",
                            style: const TextStyle(fontSize: 20)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            if (status == GameStatus.playing)
              Positioned(
                bottom: 30,
                left: 20,
                right: 20,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildControlButton(Icons.arrow_left, () {
                      setState(() => leftPressed = true);
                    }, () {
                      setState(() => leftPressed = false);
                    }),
                    _buildControlButton(Icons.arrow_right, () {
                      setState(() => rightPressed = true);
                    }, () {
                      setState(() => rightPressed = false);
                    }),
                  ],
                ),
              ),
            if (!gameStarted || status == GameStatus.menu)
              Center(
                child: ElevatedButton(
                  onPressed: () {
                    setState(() {
                      gameStarted = true;
                      startNewGame();
                    });
                  },
                  child: const Text('🎮 Bắt đầu chơi'),
                ),
              ),
            if (status == GameStatus.gameOver)
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('💀 Game Over 💀',
                        style: TextStyle(
                            fontSize: 36,
                            color: Colors.redAccent,
                            fontWeight: FontWeight.bold,
                            shadows: [
                              Shadow(blurRadius: 5, color: Colors.black45)
                            ])),
                    const SizedBox(height: 20),
                    Text('Điểm đạt được: ${score.current}',
                        style: const TextStyle(
                            fontSize: 28,
                            color: Colors.black,
                            shadows: [
                              Shadow(blurRadius: 5, color: Colors.white)
                            ])),
                    const SizedBox(height: 30),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        ElevatedButton(
                          onPressed: () => setState(() => startNewGame()),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 30, vertical: 15),
                            backgroundColor: Colors.green,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                          child: const Text('🔁 Chơi lại',
                              style:
                                  TextStyle(fontSize: 20, color: Colors.white)),
                        ),
                        const SizedBox(width: 20),
                        ElevatedButton(
                          onPressed: () {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => MenuScreen(
                                      playerName: widget.playerName)),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 30, vertical: 15),
                            backgroundColor: Colors.red,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                          child: const Text('🚪 Thoát',
                              style:
                                  TextStyle(fontSize: 20, color: Colors.white)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildControlButton(
      IconData icon, VoidCallback onPress, VoidCallback onRelease) {
    return GestureDetector(
      onTapDown: (_) => onPress(),
      onTapUp: (_) => onRelease(),
      onTapCancel: () => onRelease(),
      child: Container(
        width: 60,
        height: 60,
        decoration: BoxDecoration(
            color: Colors.black26, borderRadius: BorderRadius.circular(30)),
        child: Icon(icon, color: Colors.white, size: 36),
      ),
    );
  }
}
