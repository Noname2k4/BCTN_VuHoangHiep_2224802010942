import 'comment_manager_page.dart';
import '../../widgets/profile_avatar.dart';
import 'package:flutter/material.dart';
import 'dashboard_page.dart';
import 'category_manager_page.dart';
import 'article_manager_page.dart';
import 'user_manager_page.dart';
import 'profile_screen.dart';
import '../../viewmodel/authen_viewmodel.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/theme_viewmodel.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  int _selectedIndex = 0;

  final List<Widget> _pages = const [
    DashboardPage(),
    CategoryManagerPage(),
    ArticleManagerPage(),
    UserManagerPage(),
    CommentManagerPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,

      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.surface,
        elevation: 1,
        leading: Builder(
          builder: (context) {
            return IconButton(
              icon: Icon(
                Icons.menu,
                color: Theme.of(context).colorScheme.onSurface,
              ),
              onPressed: () => Scaffold.of(context).openDrawer(),
            );
          },
        ),
        title: Text(
          "Admin Panel",
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurface,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          Consumer<AuthenViewModel>(
            builder: (context, auth, child) {
              return Padding(
                padding: const EdgeInsets.only(right: 16),
                child: GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const ProfileScreen()),
                    );
                  },
                  child: const ProfileAvatar(radius: 18),
                ),
              );
            },
          ),
        ],
      ),

      drawer: _buildDrawer(context),

      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 200),
        child:
            _pages[_selectedIndex == 3 &&
                    context
                            .watch<AuthenViewModel>()
                            .currentUser
                            ?.role
                            .toLowerCase() !=
                        'admin'
                ? 0
                : _selectedIndex],
      ),
    );
  }

  Drawer _buildDrawer(BuildContext context) {
    return Drawer(
      backgroundColor: Theme.of(context).colorScheme.surface,
      child: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                children: [
                  Padding(
                    padding: EdgeInsets.all(20),
                    child: Text(
                      "MENU QUẢN LÝ",
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),

                  _drawerItem(Icons.dashboard, "Dashboard", 0),
                  _drawerItem(Icons.grid_view, "Quản lý danh mục", 1),
                  _drawerItem(Icons.article, "Quản lý bài viết", 2),
                  _drawerItem(Icons.comment_outlined, "Quản lý bình luận", 4),
                  if (context
                          .watch<AuthenViewModel>()
                          .currentUser
                          ?.role
                          .toLowerCase() ==
                      'admin')
                    _drawerItem(Icons.person, "Quản lý người dùng", 3),

                  const Divider(indent: 16, endIndent: 16, height: 24),
                  SwitchListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                    secondary: Icon(
                      context.watch<ThemeViewModel>().isDarkMode
                          ? Icons.dark_mode_outlined
                          : Icons.light_mode_outlined,
                    ),
                    title: const Text('Chế độ tối'),
                    value: context.watch<ThemeViewModel>().isDarkMode,
                    onChanged: (value) =>
                        context.read<ThemeViewModel>().toggleTheme(value),
                  ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.all(12),
              child: Text(
                "Phiên bản 1.0.0",
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  fontSize: 13,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _drawerItem(IconData icon, String title, int index) {
    bool selected = _selectedIndex == index;

    return InkWell(
      onTap: () {
        setState(() => _selectedIndex = index);
        Navigator.pop(context);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: selected ? Colors.blue.withOpacity(0.12) : Colors.transparent,
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: selected
                  ? Colors.blue
                  : Theme.of(context).colorScheme.onSurface,
              size: 22,
            ),
            const SizedBox(width: 12),
            Text(
              title,
              style: TextStyle(
                color: selected
                    ? Colors.blue
                    : Theme.of(context).colorScheme.onSurface,
                fontSize: 16,
                fontWeight: selected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
