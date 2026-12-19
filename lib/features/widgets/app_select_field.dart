import 'package:flutter/material.dart';

/// Shared appearance for category and role selectors in either theme.
class AppSelectField<T> extends StatelessWidget {
  const AppSelectField({
    super.key,
    required this.label,
    required this.items,
    required this.onChanged,
    this.initialValue,
    this.hint,
    this.leadingIcon,
  });

  final String label;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?>? onChanged;
  final T? initialValue;
  final String? hint;
  final IconData? leadingIcon;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return DropdownButtonFormField<T>(
      initialValue: initialValue,
      isExpanded: true,
      menuMaxHeight: 336,
      itemHeight: 56,
      borderRadius: BorderRadius.circular(18),
      elevation: 8,
      dropdownColor: colors.surface,
      style: TextStyle(
        color: colors.onSurface,
        fontSize: 15,
        fontWeight: FontWeight.w500,
      ),
      icon: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: colors.primaryContainer,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          Icons.keyboard_arrow_down_rounded,
          color: colors.onPrimaryContainer,
          size: 20,
        ),
      ),
      hint: hint == null
          ? null
          : Text(hint!, maxLines: 1, overflow: TextOverflow.ellipsis),
      selectedItemBuilder: (context) => items
          .map(
            (item) => Align(
              alignment: AlignmentDirectional.centerStart,
              child: DefaultTextStyle.merge(
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                child: item.child,
              ),
            ),
          )
          .toList(),
      items: items.map((item) {
        final selected = item.value == initialValue;
        return DropdownMenuItem<T>(
          value: item.value,
          enabled: item.enabled,
          onTap: item.onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: selected ? colors.primaryContainer : Colors.transparent,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                Expanded(
                  child: DefaultTextStyle.merge(
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: selected
                          ? colors.onPrimaryContainer
                          : colors.onSurface,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    ),
                    child: item.child,
                  ),
                ),
                if (selected) ...[
                  const SizedBox(width: 12),
                  Icon(
                    Icons.check_rounded,
                    color: colors.onPrimaryContainer,
                    size: 20,
                  ),
                ],
              ],
            ),
          ),
        );
      }).toList(),
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: label,
        floatingLabelBehavior: FloatingLabelBehavior.always,
        prefixIcon: leadingIcon == null
            ? null
            : Icon(leadingIcon, color: colors.primary),
        fillColor: colors.surfaceContainerLow,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
      ),
    );
  }
}
