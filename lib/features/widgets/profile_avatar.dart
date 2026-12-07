import 'user_avatar.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodel/authen_viewmodel.dart';

class ProfileAvatar extends StatelessWidget {
  final double radius;
  const ProfileAvatar({super.key, this.radius = 55});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthenViewModel>().currentUser;
    return UserAvatar(
      uid: user?.uid ?? '',
      name: user?.fullName ?? '',
      image: user?.image ?? '',
      radius: radius,
    );
  }
}
