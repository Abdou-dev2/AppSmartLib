import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

class BookCardData {
  final String emoji, title, author, badge;
  final Color badgeColor;
  final List<Color> gradient;
  final int stars;

  const BookCardData({
    required this.emoji, required this.title, required this.author,
    required this.badge, required this.badgeColor,
    required this.gradient, required this.stars,
  });
}

class BookCard extends StatelessWidget {
  final BookCardData data;
  final VoidCallback? onTap;

  const BookCard({super.key, required this.data, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 100,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // ── Cover ──
          Stack(children: [
            Container(
              width: 100, height: 140,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: data.gradient,
                  begin: Alignment.topLeft, end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [BoxShadow(
                  color: data.gradient[0].withOpacity(0.3),
                  blurRadius: 10, offset: const Offset(0, 4),
                )],
              ),
              child: Stack(children: [
                // Gradient overlay
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.transparent, Colors.black.withOpacity(0.55)],
                      begin: Alignment.center, end: Alignment.bottomCenter,
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                Center(child: Text(data.emoji, style: const TextStyle(fontSize: 36))),
              ]),
            ),
            // Badge
            Positioned(top: 8, right: 8, child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                  color: data.badgeColor, borderRadius: BorderRadius.circular(20)),
              child: Text(data.badge, style: const TextStyle(
                  color: Colors.white, fontSize: 9, fontWeight: FontWeight.w700)),
            )),
          ]),
          const SizedBox(height: 8),
          // Title
          Text(data.title, style: const TextStyle(
            fontWeight: FontWeight.w700, fontSize: 11, color: AppColors.textPrimary,
          ), maxLines: 1, overflow: TextOverflow.ellipsis),
          // Author
          Text(data.author, style: const TextStyle(
            fontSize: 10, color: AppColors.textMuted,
          ), maxLines: 1, overflow: TextOverflow.ellipsis),
          // Stars
          Row(children: List.generate(5, (i) => Text(
            i < data.stars ? '★' : '☆',
            style: TextStyle(
              fontSize: 10,
              color: i < data.stars ? AppColors.yellow : AppColors.border,
            ),
          ))),
        ]),
      ),
    );
  }
}