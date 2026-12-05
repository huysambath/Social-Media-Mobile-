import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class ArticleSearchHeader extends StatelessWidget {
  const ArticleSearchHeader({
    required this.controller,
    required this.onSearchChanged,
  });

  final TextEditingController controller;
  final ValueChanged<String> onSearchChanged;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: TextField(
        controller: controller,
        onChanged: onSearchChanged,
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          hintText: 'Search articles...',
          hintStyle: const TextStyle(color: Color(0xFF64748B), fontSize: 15),
          prefixIcon: const Icon(
            LucideIcons.search,
            color: Color(0xFF475569),
            size: 20,
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(vertical: 12),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: Color(0xFFDCE3ED)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(
              color: Color.fromARGB(255, 57, 130, 255),
              width: 1.5,
            ),
          ),
        ),
      ),
    );
  }
}
