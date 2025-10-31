import 'package:flutter/material.dart';
import 'dart:math';
import 'dart:ui';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'game_screen.dart';
import '../audio_manager.dart';

class MenuScreen extends StatefulWidget {
  final String playerName;
  const MenuScreen({super.key, required this.playerName});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _skyController;
  List<Map<String, dynamic>> topPlayers = [];

  @override
  void initState() {
    super.initState();
    _skyController = AnimationController(
      duration: const Duration(seconds: 40),
      vsync: this,
    )..repeat();
    _loadTopPlayers();
  }

  Future<void> _loadTopPlayers() async {
    final prefs = await SharedPreferences.getInstance();
    final String? data = prefs.getString('top_players');
    if (data != null) {
      try {
        final List<dynamic> decoded = jsonDecode(data);
        setState(() {
          topPlayers = decoded.cast<Map<String, dynamic>>();
        });
      } catch (e) {
        topPlayers = [];
      }
    }
  }

  @override
  void dispose() {
    _skyController.dispose();
    super.dispose();
  }

  void _navigateToGame(BuildContext context) {
    Navigator.of(context)
        .push(PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 600),
          pageBuilder: (context, animation, secondaryAnimation) =>
              FadeTransition(
            opacity: animation,
            child: GameScreen(playerName: widget.playerName),
          ),
        ))
        .then((_) => _loadTopPlayers());
  }

  void _showTopPlayers() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.black87,
          title: const Text('🏆 Top 10 Người Chơi',
              style: TextStyle(color: Colors.white)),
          content: SizedBox(
            width: double.maxFinite,
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: topPlayers.length,
              itemBuilder: (context, index) {
                final player = topPlayers[index];
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4.0),
                  child: Text(
                    '${index + 1}. ${player['name']} - ${player['score']} điểm',
                    style: const TextStyle(color: Colors.white, fontSize: 18),
                  ),
                );
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Đóng', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  void _showSettings() {
    showDialog(
      context: context,
      builder: (context) {
        final audio = AudioManager();
        return StatefulBuilder(builder: (context, setStateDialog) {
          return AlertDialog(
            backgroundColor: Colors.black87,
            title:
                const Text('⚙️ Cài đặt', style: TextStyle(color: Colors.white)),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    const Text('Âm thanh',
                        style: TextStyle(color: Colors.white)),
                    const Spacer(),
                    Switch(
                      value: !audio.isMuted,
                      onChanged: (val) {
                        setStateDialog(() {
                          audio.toggleMute();
                        });
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                const Text('Âm lượng nhạc',
                    style: TextStyle(color: Colors.white)),
                Slider(
                  value: audio.volume,
                  min: 0,
                  max: 1,
                  divisions: 10,
                  label: (audio.volume * 100).toInt().toString(),
                  onChanged: (val) {
                    setStateDialog(() {
                      audio.setVolume(val);
                    });
                  },
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child:
                    const Text('Đóng', style: TextStyle(color: Colors.white)),
              ),
            ],
          );
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final options = [
      {'title': '🎮 Chơi Game', 'action': () => _navigateToGame(context)},
      {'title': '🏆 Top điểm cao nhất', 'action': _showTopPlayers},
      {'title': '⚙️ Cài đặt', 'action': _showSettings},
      {'title': '🚪 Thoát', 'action': () => Navigator.pop(context)},
    ];

    return AnimatedBuilder(
      animation: _skyController,
      builder: (context, child) {
        return Scaffold(
          body: Stack(
            children: [
              CustomPaint(
                painter: RealDaySkyPainter(progress: _skyController.value),
                size: MediaQuery.of(context).size,
              ),
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.wb_sunny_rounded,
                        color: Colors.amberAccent, size: 90),
                    const SizedBox(height: 16),
                    Text(
                      'Xin chào, ${widget.playerName}!',
                      style: const TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        shadows: [
                          Shadow(blurRadius: 10, color: Colors.black54),
                        ],
                      ),
                    ),
                    const SizedBox(height: 50),
                    ...options.map(
                      (opt) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: ElevatedButton(
                          onPressed: opt['action'] as VoidCallback,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white.withOpacity(0.25),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 90, vertical: 20),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                            ),
                          ),
                          child: Text(
                            opt['title'] as String,
                            style: const TextStyle(
                              fontSize: 22,
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// 🎨 Bầu trời xanh chân thật, có núi, mây rõ nét và chim bay
class RealDaySkyPainter extends CustomPainter {
  final double progress;
  static final Random _rand = Random();

  static final List<Offset> _clouds =
      List.generate(6, (_) => Offset(_rand.nextDouble(), _rand.nextDouble()));
  static final List<double> _cloudSpeeds =
      List.generate(6, (_) => 0.015 + _rand.nextDouble() * 0.05);
  static final List<double> _cloudSizes =
      List.generate(6, (_) => 200 + _rand.nextDouble() * 180);

  RealDaySkyPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = Offset.zero & size;

    // 🌈 Nền trời gradient thật
    final sky = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFF69B9FF),
          Color(0xFFB8E4FF),
          Color(0xFFE6F7FF),
        ],
        stops: [0.0, 0.7, 1.0],
      ).createShader(rect);
    canvas.drawRect(rect, sky);

    // 🌞 Mặt trời sáng rực
    final sunCenter = Offset(size.width * 0.8, size.height * 0.25);
    final sunPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          Colors.yellow.shade300,
          Colors.orangeAccent.withOpacity(0.4),
          Colors.transparent
        ],
      ).createShader(Rect.fromCircle(center: sunCenter, radius: 220));
    canvas.drawCircle(sunCenter, 120, sunPaint);

    // 🏔️ Dãy núi xa
    final mountainPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFF6B8E23), Color(0xFFB0E57C)],
        begin: Alignment.bottomCenter,
        end: Alignment.topCenter,
      ).createShader(rect);
    final mountainPath = Path()
      ..moveTo(0, size.height * 0.8)
      ..lineTo(size.width * 0.2, size.height * 0.6)
      ..lineTo(size.width * 0.5, size.height * 0.75)
      ..lineTo(size.width * 0.8, size.height * 0.55)
      ..lineTo(size.width, size.height * 0.8)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(mountainPath, mountainPaint);

    // ☁️ Mây rõ nét
    for (int i = 0; i < _clouds.length; i++) {
      final dx = (_clouds[i].dx + progress * _cloudSpeeds[i]) % 1.5;
      final dy = _clouds[i].dy * size.height * 0.6;
      final w = _cloudSizes[i];
      final h = w * 0.4;

      final Paint cloud = Paint()
        ..shader = RadialGradient(
          colors: [
            Colors.white.withOpacity(0.95),
            Colors.grey.withOpacity(0.2),
          ],
        ).createShader(Rect.fromCenter(
            center: Offset(dx * size.width, dy), width: w, height: h));

      canvas.drawOval(
          Rect.fromCenter(
              center: Offset(dx * size.width, dy), width: w, height: h),
          cloud);
    }

    // 🐦 Chim bay
    final birdPaint = Paint()..color = Colors.black87;
    for (int i = 0; i < 4; i++) {
      final bx = ((progress + i * 0.25) % 1.2) * size.width;
      final by = size.height * (0.2 + 0.15 * sin(progress * 2 * pi + i));
      final path = Path()
        ..moveTo(bx, by)
        ..relativeLineTo(10, -5)
        ..relativeLineTo(-10, 5)
        ..relativeLineTo(10, 5)
        ..close();
      canvas.drawPath(path, birdPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
