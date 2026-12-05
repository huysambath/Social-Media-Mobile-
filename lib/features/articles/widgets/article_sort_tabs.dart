import 'package:flutter/material.dart';

class ArticleSortTabs extends StatelessWidget {
  const ArticleSortTabs({
    required this.selectedIndex,
    required this.onSelected,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _ArticleSortTab(
          label: 'Popular',
          isSelected: selectedIndex == 0,
          onPressed: () => onSelected(0),
        ),
        const SizedBox(width: 28),
        _ArticleSortTab(
          label: 'Latest',
          isSelected: selectedIndex == 1,
          onPressed: () => onSelected(1),
        ),
      ],
    );
  }
}

class _ArticleSortTab extends StatelessWidget {
  const _ArticleSortTab({
    required this.label,
    required this.isSelected,
    required this.onPressed,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onPressed,
      child: Container(
        padding: const EdgeInsets.fromLTRB(4, 4, 4, 10),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: isSelected ? const Color(0xFF2563EB) : Colors.transparent,
              width: 2.5,
            ),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected
                ? const Color(0xFF111827)
                : const Color(0xFF64748B),
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
