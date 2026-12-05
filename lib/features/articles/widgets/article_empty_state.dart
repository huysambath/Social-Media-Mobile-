import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class ArticleEmptyState extends StatelessWidget {
  const ArticleEmptyState();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 64),
      child: Center(
        child: Column(
          children: [
            Icon(LucideIcons.fileSearch, size: 44, color: Color(0xFF94A3B8)),
            SizedBox(height: 12),
            Text(
              'No articles found',
              style: TextStyle(
                color: Color(0xFF475569),
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
