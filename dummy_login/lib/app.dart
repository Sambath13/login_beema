import 'package:material_ui/material_ui.dart';

import 'analytics/analytics_service.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';

class DummyLoginApp extends StatefulWidget {
  const DummyLoginApp({super.key, required this.analytics});
  final AnalyticsService analytics;

  @override
  State<DummyLoginApp> createState() => _DummyLoginAppState();
}

class _DummyLoginAppState extends State<DummyLoginApp> {
  bool _loggedIn = false;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Dummy Login',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF3D5AFE)),
        useMaterial3: true,
      ),
      home: _loggedIn
          ? HomeScreen(
              analytics: widget.analytics,
              onLogout: () => setState(() => _loggedIn = false),
            )
          : LoginScreen(
              analytics: widget.analytics,
              onSuccess: () => setState(() => _loggedIn = true),
            ),
    );
  }
}
