import '../../../../core/theme/app_surfaces.dart';
import '../../../widgets/profile_avatar.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../viewmodel/authen_viewmodel.dart';
import '../../../authentication/login_screen.dart';
import '../history_reading/reading_history_screen.dart';
import 'edit_profile_screen.dart';
import 'change_password_screen.dart';
import '../setting/setting_screen.dart';
import '../../../admin/screens/admin_dashboard_screen.dart';

class ProfileTab extends StatelessWidget {
  const ProfileTab({super.key});

  @override
  Widget build(BuildContext context) {
    final userVM = Provider.of<AuthenViewModel>(context);

    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    if (userVM.isLoading) {
      return Center(child: CircularProgressIndicator(color: colors.primary));
    }

    final user = userVM.currentUser;
    if (user == null) {
      return Center(
        child: Text(
          "Profile unavailable",
          style: textTheme.bodyMedium?.copyWith(color: colors.onSurface),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 50),

            Column(
              children: [
                const ProfileAvatar(),
                const SizedBox(height: 14),

                Text(
                  user.fullName,
                  style: textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: colors.onSurface,
                  ),
                ),

                const SizedBox(height: 6),

                Text(
                  user.email,
                  style: textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              child: Column(
                children: [
                  _buildMenuItem(
                    context: context,
                    icon: Icons.person_outline,
                    title: 'Edit profile',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const EditProfileScreen(),
                        ),
                      );
                    },
                  ),
                  _buildMenuItem(
                    context: context,
                    icon: Icons.lock_outline,
                    title: 'Change password',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const ChangePasswordScreen(),
                        ),
                      );
                    },
                  ),
                  _buildMenuItem(
                    context: context,
                    icon: Icons.history,
                    title: 'Reading history',
                    onTap: () {
                      final userId = user.uid;

                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ReadingHistoryScreen(userId: userId),
                        ),
                      );
                    },
                  ),
                  _buildMenuItem(
                    context: context,
                    icon: Icons.settings_outlined,
                    title: 'Settings',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const AppSettingsScreen(),
                        ),
                      );
                    },
                  ),
                  if (user.isActive &&
                      ['admin', 'mod'].contains(user.role.toLowerCase()))
                    _buildMenuItem(
                      context: context,
                      icon: Icons.admin_panel_settings_outlined,
                      title: 'Admin dashboard',
                      onTap: () {
                        Navigator.of(context).pushAndRemoveUntil(
                          MaterialPageRoute(
                            builder: (_) => const AdminDashboardScreen(),
                          ),
                          (route) => false,
                        );
                      },
                    ),
                  _buildMenuItem(
                    context: context,
                    icon: Icons.logout,
                    title: 'Sign out',
                    color: Colors.red,
                    onTap: () async {
                      final confirm = await showDialog<bool>(
                        context: context,
                        builder: (ctx) {
                          final dialogColors = Theme.of(ctx).colorScheme;
                          final dialogText = Theme.of(ctx).textTheme;

                          return AlertDialog(
                            backgroundColor: dialogColors.surface,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            title: Text(
                              "Sign out",
                              style: dialogText.titleLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: dialogColors.onSurface,
                              ),
                            ),
                            content: Text(
                              "Are you sure you want to sign out?",
                              style: dialogText.bodyMedium?.copyWith(
                                color: dialogColors.onSurfaceVariant,
                              ),
                            ),
                            actionsAlignment: MainAxisAlignment.end,
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(ctx, false),
                                child: Text(
                                  "Cancel",
                                  style: TextStyle(color: dialogColors.outline),
                                ),
                              ),
                              TextButton(
                                onPressed: () => Navigator.pop(ctx, true),
                                child: Text(
                                  "Sign out",
                                  style: TextStyle(color: dialogColors.primary),
                                ),
                              ),
                            ],
                          );
                        },
                      );

                      if (confirm == true) {
                        await userVM.signOut();
                        if (!context.mounted) return;
                        Navigator.of(context).pushAndRemoveUntil(
                          MaterialPageRoute(
                            builder: (context) => const LoginScreen(),
                          ),
                          (route) => false,
                        );
                      }
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuItem({
    required BuildContext context,
    required IconData icon,
    required String title,
    Color? color,
    required VoidCallback onTap,
  }) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      decoration: AppSurfaces.panel(context, radius: 14),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(vertical: 4, horizontal: 16),
        leading: Icon(icon, color: color ?? colors.onSurface, size: 26),
        title: Text(
          title,
          style: textTheme.bodyLarge?.copyWith(
            color: color ?? colors.onSurface,
            fontWeight: FontWeight.w500,
          ),
        ),
        trailing: Icon(
          Icons.arrow_forward_ios,
          size: 16,
          color: colors.onSurfaceVariant,
        ),
        onTap: onTap,
      ),
    );
  }
}
