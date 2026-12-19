import 'package:permission_handler/permission_handler.dart';
import 'package:flutter/material.dart';
import '../../../viewmodel/push_service.dart';

class NotificationSettingsScreen extends StatelessWidget {
  const NotificationSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Thông báo')),
    body: ListenableBuilder(
      listenable: PushService.instance,
      builder: (context, _) => SwitchListTile(
        title: const Text('Thông báo bài viết mới'),
        subtitle: const Text(
          'Hiện thông báo khi đang mở app. Xem lại bài mới trong mục Thông báo.',
        ),
        value: PushService.instance.enabled,
        onChanged: PushService.instance.busy
            ? null
            : (value) async {
                try {
                  await PushService.instance.setEnabled(value);
                  if (value &&
                      !PushService.instance.enabled &&
                      context.mounted) {
                    final openSettings = await showDialog<bool>(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text('Quyền thông báo đang tắt'),
                        content: const Text(
                          'Cho phép thông báo trong cài đặt điện thoại để bật tính năng này.',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context, false),
                            child: const Text('Hủy'),
                          ),
                          TextButton(
                            onPressed: () => Navigator.pop(context, true),
                            child: const Text('Mở cài đặt'),
                          ),
                        ],
                      ),
                    );
                    if (openSettings == true) await openAppSettings();
                  }
                } catch (_) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Không thể cập nhật thông báo. Vui lòng thử lại.',
                        ),
                      ),
                    );
                  }
                }
              },
      ),
    ),
  );
}
