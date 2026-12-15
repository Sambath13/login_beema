import 'package:material_ui/material_ui.dart';

import '../analytics/analytics_service.dart';

/// Shown after a successful dummy login. Also lists tracked events so you can
/// confirm tracking without opening dev tools.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.analytics, required this.onLogout});

  final AnalyticsService analytics;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Logged in'),
        actions: [
          TextButton.icon(
            key: const Key('logoutButton'),
            onPressed: () {
              analytics.track(AnalyticsEvents.logout);
              onLogout();
            },
            icon: const Icon(Icons.logout),
            label: const Text('Logout'),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: ValueListenableBuilder<List<TrackedEvent>>(
            valueListenable: analytics.events,
            builder: (context, events, _) => ListView(
              padding: const EdgeInsets.all(24),
              children: [
                const Text('Login successful!',
                    style:
                        TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                const Text('Events sent in this session (newest last):'),
                const SizedBox(height: 12),
                for (final e in events)
                  Card(
                    child: ListTile(
                      dense: true,
                      title: Text(e.name),
                      subtitle: Text(e.params.toString()),
                      trailing: Text(
                          e.time.toIso8601String().substring(11, 19)),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
