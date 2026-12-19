import 'package:flutter/material.dart';

class AppSurfaces {
  static BoxDecoration panel(BuildContext context, {double radius = 16}) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    return BoxDecoration(
      color: theme.colorScheme.surface,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: theme.colorScheme.outlineVariant),
      boxShadow: [
        BoxShadow(
          color: dark
              ? Colors.white.withValues(alpha: 0.075)
              : const Color(0xFF12283A).withValues(alpha: 0.16),
          blurRadius: dark ? 12 : 14,
          spreadRadius: dark ? 0.5 : 0,
          offset: Offset(0, dark ? 0 : 5),
        ),
      ],
    );
  }
}
