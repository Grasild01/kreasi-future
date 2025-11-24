import 'package:flutter/material.dart';
import '../models/game.dart';

class GameCard extends StatelessWidget {
  final Game game;
  final bool isFavorite;
  final VoidCallback onFavoriteToggle;

  const GameCard({
    super.key,
    required this.game,
    required this.isFavorite,
    required this.onFavoriteToggle,
  });

  // Format harga IDR sederhana
  String _formatCurrency(int value) {
    final s = value.toString();
    final buffer = StringBuffer();
    int count = 0;

    for (int i = s.length - 1; i >= 0; i--) {
      buffer.write(s[i]);
      count++;
      if (count == 3 && i != 0) {
        buffer.write('.');
        count = 0;
      }
    }

    return 'Rp ' + buffer.toString().split('').reversed.join('');
  }

  // FUNGSI BARU: otomatis pilih asset atau network
  Widget _buildImage(String path) {
    // Jika path dimulai dengan "http", maka load dari network
    final bool isNetwork = path.startsWith('http');

    if (isNetwork) {
      return Image.network(
        path,
        width: 100,
        height: 100,
        fit: BoxFit.cover,
        errorBuilder: (context, e, st) => Container(
          width: 100,
          height: 100,
          color: Colors.grey[300],
          alignment: Alignment.center,
          child: const Icon(Icons.broken_image),
        ),
      );
    }

    // Jika bukan http → load dari assets
    return Image.asset(
      path,
      width: 100,
      height: 100,
      fit: BoxFit.cover,
      errorBuilder: (context, e, st) => Container(
        width: 100,
        height: 100,
        color: Colors.grey[300],
        alignment: Alignment.center,
        child: const Icon(Icons.broken_image),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final after = game.priceAfterDiscount.toInt();

    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: _buildImage(game.image), // DIGANTI: fungsi image otomatis
          ),
          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  game.name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),

                if (game.discount > 0) ...[
                  Text(
                    _formatCurrency(game.price),
                    style: const TextStyle(
                      decoration: TextDecoration.lineThrough,
                      fontSize: 12,
                    ),
                  ),
                  Text(
                    '${game.discount}% OFF - ${_formatCurrency(after)}',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ] else ...[
                  Text(
                    _formatCurrency(game.price),
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ],
              ],
            ),
          ),

          IconButton(
            onPressed: onFavoriteToggle,
            icon: Icon(
              isFavorite ? Icons.favorite : Icons.favorite_border,
              color: isFavorite ? Colors.red : null,
            ),
          ),
        ],
      ),
    );
  }
}
