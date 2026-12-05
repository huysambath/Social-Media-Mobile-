import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

// "2h ago · 🌐" under a name, telling everyone the post is public.
class PostTimeAndVisibility extends StatelessWidget {
  const PostTimeAndVisibility({required this.timeAgo});

  final String timeAgo;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          timeAgo,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Color(0xFF6B7280),
          ),
        ),
        const SizedBox(width: 4),
        const Text(
          '·',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Color(0xFF6B7280),
          ),
        ),
        const SizedBox(width: 4),
        const Icon(LucideIcons.globe, size: 12, color: Color(0xFF6B7280)),
      ],
    );
  }
}

// One choice inside the options bottom sheet.
class PostSheetOption {
  const PostSheetOption({
    required this.icon,
    required this.text,
    required this.value,
    this.color = const Color(0xFF334155),
  });

  final IconData icon;
  final String text;
  final String value;
  final Color color;
}

/// Slides the post/share options up from the bottom of the screen.
/// Returns the value of the tapped option, or null when it is dismissed.
Future<String?> showPostOptionsSheet({
  required BuildContext context,
  required List<PostSheetOption> options,
}) {
  return showModalBottomSheet<String>(
    context: context,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (sheetContext) {
      return SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // The little grey handle at the top of the sheet.
            Container(
              width: 42,
              height: 4,
              margin: const EdgeInsets.only(top: 10, bottom: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFD6DEE9),
                borderRadius: BorderRadius.circular(20),
              ),
            ),
            for (final option in options)
              ListTile(
                onTap: () => Navigator.pop(sheetContext, option.value),
                leading: Icon(option.icon, size: 20, color: option.color),
                title: Text(
                  option.text,
                  style: TextStyle(
                    color: option.color,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            const SizedBox(height: 8),
          ],
        ),
      );
    },
  );
}

// The red confirm dialog shown before removing a post or a share.
class DeleteConfirmDialog extends StatelessWidget {
  const DeleteConfirmDialog({
    required this.message,
    required this.onCancel,
    required this.onDelete,
  });

  final String message;
  final VoidCallback onCancel;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: 34),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 26, 24, 22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xFF6B7280),
                fontSize: 17,
                height: 1.4,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: onCancel,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.black,
                      minimumSize: const Size.fromHeight(48),
                      side: const BorderSide(color: Color(0xFF6B7280)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text(
                      'Cancel',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: onDelete,
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFFDC2626),
                      foregroundColor: Colors.white,
                      minimumSize: const Size.fromHeight(48),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text(
                      'Remove',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
