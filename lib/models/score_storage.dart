import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class TopScore {
  final String name;
  final int score;

  TopScore({required this.name, required this.score});

  Map<String, dynamic> toJson() => {'name': name, 'score': score};

  factory TopScore.fromJson(Map<String, dynamic> json) {
    return TopScore(name: json['name'], score: json['score']);
  }
}

class TopScoresManager {
  static const String _key = 'top_scores';

  /// Lấy danh sách top 10 người chơi
  static Future<List<TopScore>> getTopScores() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_key);
    if (jsonString == null) return [];
    final List<dynamic> data = json.decode(jsonString);
    return data.map((e) => TopScore.fromJson(e)).toList();
  }

  /// Thêm người chơi mới vào top
  static Future<void> addScore(String name, int score) async {
    final prefs = await SharedPreferences.getInstance();
    final List<TopScore> list = await getTopScores();

    list.add(TopScore(name: name, score: score));
    list.sort((a, b) => b.score.compareTo(a.score)); // giảm dần
    if (list.length > 10) list.removeRange(10, list.length);

    final jsonString = json.encode(list.map((e) => e.toJson()).toList());
    await prefs.setString(_key, jsonString);
  }

  /// Xoá top (tuỳ chọn)
  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}
