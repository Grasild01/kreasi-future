import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import '../models/game.dart';

class GameService {
  // Replace this with your online mock JSON URL if you host one.
  static const String MOCK_API_URL = 'https://example.com/games.json';

  /// Attempts to fetch from online mock API. If it fails, falls back to local asset.
  Future<List<Game>> fetchGames({
    Duration timeout = const Duration(seconds: 8),
  }) async {
    try {
      final resp = await http.get(Uri.parse(MOCK_API_URL)).timeout(timeout);
      if (resp.statusCode == 200) {
        final List parsed = json.decode(resp.body) as List;
        return parsed
            .map((e) => Game.fromJson(e as Map<String, dynamic>))
            .toList();
      } else {
        // fallback
        return _loadFromAsset();
      }
    } catch (e) {
      // fallback to local asset if online fetch fails
      return _loadFromAsset();
    }
  }

  Future<List<Game>> _loadFromAsset() async {
    final raw = await rootBundle.loadString('assets/games_mock.json');
    final List parsed = json.decode(raw) as List;
    return parsed.map((e) => Game.fromJson(e as Map<String, dynamic>)).toList();
  }
}
