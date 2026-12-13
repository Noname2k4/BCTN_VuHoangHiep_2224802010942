import 'package:flutter/material.dart';

class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  State<NotificationSettingsScreen> createState() =>
      _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState
    extends State<NotificationSettingsScreen> {
  bool allowNotification = true;
  bool dailyNews = true;
  bool breakingNews = true;
  bool savedArticleReminder = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Notification settings',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: const Color(0xFF015E53),
        iconTheme: const IconThemeData(color: Colors.white),
      ),

      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            "General",
            style: Theme.of(
              context,
            ).textTheme.titleMedium!.copyWith(fontWeight: FontWeight.bold),
          ),

          SwitchListTile(
            title: Text(
              "Enable notifications",
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            value: allowNotification,
            onChanged: (value) {
              setState(() {
                allowNotification = value;
              });
            },
          ),

          const Divider(height: 30),

          Text(
            "Preferences",
            style: Theme.of(
              context,
            ).textTheme.titleMedium!.copyWith(fontWeight: FontWeight.bold),
          ),

          SwitchListTile(
            title: Text(
              "Daily news",
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            subtitle: Text(
              "Get article recommendations every morning",
              style: Theme.of(context).textTheme.bodySmall,
            ),
            value: dailyNews,
            onChanged: allowNotification
                ? (v) => setState(() => dailyNews = v)
                : null,
          ),

          SwitchListTile(
            title: Text(
              "Breaking news",
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            subtitle: Text(
              "Get alerts for major events",
              style: Theme.of(context).textTheme.bodySmall,
            ),
            value: breakingNews,
            onChanged: allowNotification
                ? (v) => setState(() => breakingNews = v)
                : null,
          ),

          const SizedBox(height: 25),

          Center(
            child: ElevatedButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("Settings saved"),
                    duration: Duration(seconds: 2),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF015E53),
                padding: const EdgeInsets.symmetric(
                  horizontal: 34,
                  vertical: 14,
                ),
              ),
              child: const Text(
                "Save settings",
                style: TextStyle(color: Colors.white, fontSize: 18),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
