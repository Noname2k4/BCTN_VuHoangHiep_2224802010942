import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../viewmodel/authen_viewmodel.dart';
import '../../../viewmodel/push_service.dart';
import '../../../admin/screens/admin_dashboard_screen.dart';
import '../home/home_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  bool _hasError = false;
  @override
  void initState() {
    super.initState();

    _restoreSession();
  }

  Future<void> _restoreSession() async {
    final auth = context.read<AuthenViewModel>();
    try {
      await PushService.instance.initialize();
    } catch (e) {
      debugPrint('Notification initialization failed: $e');
    }
    try {
      await auth.fetchCurrentUser().timeout(const Duration(seconds: 20));
      if (!mounted) return;
      final role = auth.currentUser?.role.toLowerCase();
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => ['admin', 'mod'].contains(role)
              ? const AdminDashboardScreen()
              : const HomeScreen(),
        ),
      );
    } catch (_) {
      if (mounted) setState(() => _hasError = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF015E53),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: Image.asset(
                'screenshots/logo.png',
                width: 90,
                height: 90,
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Newss',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),

            const Text(
              'Welcome to Newss',
              style: TextStyle(fontSize: 14, color: Colors.white70),
            ),
            const SizedBox(height: 40),
            if (_hasError) ...[
              const Text(
                'Could not restore your session. Check your connection and try again.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white),
              ),
              TextButton(
                onPressed: () {
                  setState(() => _hasError = false);
                  _restoreSession();
                },
                child: const Text(
                  'Retry',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ] else
              const CircularProgressIndicator(color: Colors.white),
          ],
        ),
      ),
    );
  }
}
