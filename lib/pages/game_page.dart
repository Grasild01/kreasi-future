// lib/pages/game_page.dart

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/game.dart';
import '../services/game_service.dart';
import '../widgets/game_card.dart';

class GamePage extends StatefulWidget {
  const GamePage({super.key});

  @override
  State<GamePage> createState() => _GamePageState();
}

class _GamePageState extends State<GamePage> {
  final GameService _service = GameService();
  late Future<List<Game>> _futureGames;

  Timer? _refreshTimer;
  final Duration _refreshInterval = const Duration(seconds: 20);

  Set<String> _favorites = {};

  @override
  void initState() {
    super.initState();
    _loadFavorites();
    _futureGames = _service.fetchGames();
    _startAutoRefresh();
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  void _startAutoRefresh() {
    _refreshTimer = Timer.periodic(_refreshInterval, (_) {
      setState(() {
        _futureGames = _service.fetchGames();
      });
    });
  }

  Future<void> _loadFavorites() async {
    final sp = await SharedPreferences.getInstance();
    final favs = sp.getStringList('favorites') ?? [];
    setState(() => _favorites = favs.toSet());
  }

  Future<void> _toggleFavorite(String gameName) async {
    final sp = await SharedPreferences.getInstance();

    setState(() {
      if (_favorites.contains(gameName)) {
        _favorites.remove(gameName);
      } else {
        _favorites.add(gameName);
      }
    });

    await sp.setStringList('favorites', _favorites.toList());
  }

  Future<void> _refreshNow() async {
    setState(() => _futureGames = _service.fetchGames());
    await _futureGames;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Game Price Checker'),
        actions: [
          IconButton(onPressed: _refreshNow, icon: const Icon(Icons.refresh)),
        ],
      ),
      body: FutureBuilder<List<Game>>(
        future: _futureGames,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return const Center(child: Text('Gagal memuat data.'));
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('Tidak ada game tersedia.'));
          }

          final games = snapshot.data!;

          return RefreshIndicator(
            onRefresh: _refreshNow,
            child: ListView.separated(
              padding: const EdgeInsets.all(12),
              itemCount: games.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final game = games[index];
                final isFavorite = _favorites.contains(game.name);

                return GameCard(
                  game: game,
                  isFavorite: isFavorite,
                  onFavoriteToggle: () => _toggleFavorite(game.name),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
