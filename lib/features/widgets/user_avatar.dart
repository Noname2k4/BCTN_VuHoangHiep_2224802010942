import 'package:flutter/material.dart';

/// Stable pseudo-random color per account, shared across all avatar locations.
Color avatarColor(String identity) {
  var hash = 2166136261;
  for (final unit in identity.codeUnits) {
    hash = ((hash ^ unit) * 16777619) & 0xffffffff;
  }
  return HSLColor.fromAHSL(1, (hash % 360).toDouble(), 0.55, 0.36).toColor();
}

class UserAvatar extends StatelessWidget {
  final String uid;
  final String name;
  final String image;
  final double radius;
  const UserAvatar({
    super.key,
    required this.uid,
    required this.name,
    this.image = '',
    this.radius = 22,
  });

  @override
  Widget build(BuildContext context) => CircleAvatar(
    radius: radius,
    backgroundColor: avatarColor(uid.isEmpty ? name : uid),
    foregroundColor: Colors.white,
    backgroundImage: image.isNotEmpty ? NetworkImage(image) : null,
    child: image.isEmpty
        ? Text(
            name.trim().isEmpty
                ? '?'
                : name.trim().characters.first.toUpperCase(),
            style: TextStyle(
              fontSize: radius * 0.65,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          )
        : null,
  );
}
