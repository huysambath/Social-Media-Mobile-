import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Search box plus the category and level pickers.
///
/// The web puts all three on one line. On a phone the search box takes the
/// full width and the two pickers share the line under it.
class GameFilterBar extends StatelessWidget {
  const GameFilterBar({
    required this.controller,
    required this.categories,
    required this.levels,
    required this.selectedCategory,
    required this.selectedLevel,
    required this.onSearchChanged,
    required this.onCategoryChanged,
    required this.onLevelChanged,
  });

  final TextEditingController controller;
  final List<String> categories;
  final List<String> levels;
  final String selectedCategory;
  final String selectedLevel;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<String> onCategoryChanged;
  final ValueChanged<String> onLevelChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE4E7EC)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x080F172A),
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          SizedBox(
            height: 46,
            child: TextField(
              controller: controller,
              onChanged: onSearchChanged,
              textInputAction: TextInputAction.search,
              style: const TextStyle(
                color: Color(0xFF1D2433),
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
              decoration: InputDecoration(
                hintText: 'Search games...',
                hintStyle: const TextStyle(
                  color: Color(0xFF98A2B3),
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
                prefixIcon: const Icon(
                  LucideIcons.search,
                  color: Color(0xFF98A2B3),
                  size: 18,
                ),
                suffixIcon: controller.text.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(
                          LucideIcons.x,
                          size: 16,
                          color: Color(0xFF98A2B3),
                        ),
                        onPressed: () {
                          controller.clear();
                          onSearchChanged('');
                        },
                      ),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
                enabledBorder: _border(),
                focusedBorder: _border(
                  color: const Color(0xFF2563EB),
                  width: 1.4,
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _FilterPicker(
                  icon: LucideIcons.layoutGrid,
                  label: 'Category',
                  value: selectedCategory,
                  defaultValue: categories.first,
                  options: categories,
                  onChanged: onCategoryChanged,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _FilterPicker(
                  icon: LucideIcons.barChart2,
                  label: 'Level',
                  value: selectedLevel,
                  defaultValue: levels.first,
                  options: levels,
                  onChanged: onLevelChanged,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  OutlineInputBorder _border({
    Color color = const Color(0xFFE2E8F0),
    double width = 1.2,
  }) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(color: color, width: width),
    );
  }
}

/// A tappable pill that opens a styled bottom sheet to pick one option.
///
/// Replaces the platform [DropdownButton], whose popup menu is unstyled and
/// renders as a plain floating list detached from the app's design.
class _FilterPicker extends StatelessWidget {
  const _FilterPicker({
    required this.icon,
    required this.label,
    required this.value,
    required this.defaultValue,
    required this.options,
    required this.onChanged,
  });

  final IconData icon;
  final String label;
  final String value;
  final String defaultValue;
  final List<String> options;
  final ValueChanged<String> onChanged;

  bool get _isActive => value != defaultValue;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: () => _openPicker(context),
      child: Container(
        height: 46,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: _isActive ? const Color(0xFFEFF4FF) : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: _isActive
                ? const Color(0xFF2563EB)
                : const Color(0xFFE2E8F0),
            width: 1.2,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 16,
              color: _isActive
                  ? const Color(0xFF2563EB)
                  : const Color(0xFF64748B),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: _isActive
                      ? const Color(0xFF2563EB)
                      : const Color(0xFF1D2433),
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Icon(
              LucideIcons.chevronDown,
              size: 18,
              color: _isActive
                  ? const Color(0xFF2563EB)
                  : const Color(0xFF64748B),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openPicker(BuildContext context) async {
    final selected = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE2E8F0),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                Text(
                  'Select $label',
                  style: const TextStyle(
                    color: Color(0xFF0F172A),
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 8),
                for (final option in options)
                  _PickerOption(
                    label: option,
                    selected: option == value,
                    onTap: () => Navigator.of(sheetContext).pop(option),
                  ),
                const SizedBox(height: 4),
              ],
            ),
          ),
        );
      },
    );

    if (selected != null) onChanged(selected);
  }
}

class _PickerOption extends StatelessWidget {
  const _PickerOption({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 6),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFEFF4FF) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  color: selected
                      ? const Color(0xFF2563EB)
                      : const Color(0xFF1D2433),
                  fontSize: 15,
                  fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                ),
              ),
            ),
            if (selected)
              const Icon(LucideIcons.check, size: 18, color: Color(0xFF2563EB)),
          ],
        ),
      ),
    );
  }
}
