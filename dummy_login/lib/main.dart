import 'package:material_ui/material_ui.dart';

import 'analytics/web_analytics.dart';
import 'app.dart';

void main() {
  runApp(DummyLoginApp(analytics: WebAnalyticsService()));
}
