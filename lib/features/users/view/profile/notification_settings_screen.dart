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
        value: PushService.instance.enabled,
        onChanged: PushService.instance.busy ? null : (value) async {
          try {
            await PushService.instance.setEnabled(value);
          } catch (_) {
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Không thể cập nhật thông báo. Vui lòng thử lại.')),
              );
            }
          }
        },
      ),
    ),
  );
}
