import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class ArticleCodeBlock extends StatelessWidget {
  const ArticleCodeBlock({required this.code});

  final String code;

  static const _keywords = {
    'function',
    'return',
    'const',
    'let',
    'var',
    'class',
    'if',
    'else',
    'for',
    'while',
    'await',
    'async',
    'import',
    'export',
    'new',
  };

  List<TextSpan> _highlight() {
    final spans = <TextSpan>[];
    // Split on word boundaries so keywords keep their surrounding punctuation.
    for (final token in code.split(RegExp(r'(?<=\W)|(?=\W)'))) {
      if (token.isEmpty) continue;

      spans.add(
        TextSpan(
          text: token,
          style: TextStyle(
            color: _keywords.contains(token)
                ? const Color(0xFFE11D48)
                : const Color(0xFF334155),
            fontWeight: _keywords.contains(token)
                ? FontWeight.w600
                : FontWeight.w400,
          ),
        ),
      );
    }

    return spans;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 8, 16),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: RichText(
                text: TextSpan(
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 14,
                    height: 1.5,
                  ),
                  children: _highlight(),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: code));
              if (!context.mounted) return;

              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Code copied'),
                  duration: Duration(seconds: 1),
                ),
              );
            },
            tooltip: 'Copy code',
            visualDensity: VisualDensity.compact,
            icon: const Icon(
              LucideIcons.copy,
              size: 18,
              color: Color(0xFF64748B),
            ),
          ),
        ],
      ),
    );
  }
}
