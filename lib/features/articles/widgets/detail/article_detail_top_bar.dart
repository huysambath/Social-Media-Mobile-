import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class ArticleDetailTopBar extends StatelessWidget {
  const ArticleDetailTopBar({
    required this.isSaved,
    required this.onBack,
    required this.onSavePressed,
    required this.onSharePressed,
    required this.onMorePressed,
  });

  final bool isSaved;
  final VoidCallback onBack;
  final VoidCallback onSavePressed;
  final VoidCallback onSharePressed;
  final VoidCallback onMorePressed;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: InkWell(
            onTap: onBack,
            borderRadius: BorderRadius.circular(8),
            child: const Padding(
              padding: EdgeInsets.symmetric(vertical: 6),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    LucideIcons.arrowLeft,
                    size: 20,
                    color: Color(0xFF2563EB),
                  ),
                  SizedBox(width: 8),
                  Text(
                    'Back to Articles',
                    style: TextStyle(
                      color: Color(0xFF2563EB),
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        _ArticleDetailAction(
          // Filled bookmark once saved, outline while it is not.
          icon: isSaved ? Icons.bookmark : LucideIcons.bookmark,
          tooltip: isSaved ? 'Remove from saved' : 'Save article',
          isActive: isSaved,
          onPressed: onSavePressed,
        ),
        const SizedBox(width: 8),
        _ArticleDetailAction(
          icon: LucideIcons.share2,
          tooltip: 'Share article',
          onPressed: onSharePressed,
        ),
        const SizedBox(width: 8),
        _ArticleDetailAction(
          icon: LucideIcons.ellipsis,
          tooltip: 'More options',
          onPressed: onMorePressed,
        ),
      ],
    );
  }
}

class _ArticleDetailAction extends StatelessWidget {
  const _ArticleDetailAction({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.isActive = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: isActive ? const Color(0xFFEFF6FF) : Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isActive
                  ? const Color(0xFFBFDBFE)
                  : const Color(0xFFE2E8F0),
            ),
          ),
          child: Icon(
            icon,
            size: 19,
            color: isActive ? const Color(0xFF2563EB) : const Color(0xFF334155),
          ),
        ),
      ),
    );
  }
}
