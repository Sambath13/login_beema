import 'package:dummy_login/analytics/analytics_service.dart';
import 'package:dummy_login/app.dart';
import 'package:dummy_login/screens/login_screen.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeAnalytics implements AnalyticsService {
  final _n = ValueNotifier<List<TrackedEvent>>([]);
  @override
  ValueListenable<List<TrackedEvent>> get events => _n;
  @override
  void track(String name, [Map<String, Object?> params = const {}]) =>
      _n.value = [..._n.value, TrackedEvent(name, params)];
  List<String> get names => _n.value.map((e) => e.name).toList();
}

Future<FakeAnalytics> _pump(WidgetTester t) async {
  t.view.physicalSize = const Size(1200, 1000);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  final a = FakeAnalytics();
  await t.pumpWidget(DummyLoginApp(analytics: a));
  return a;
}

void main() {
  testWidgets('page_view fires on load', (t) async {
    final a = await _pump(t);
    expect(a.names, ['page_view']);
  });

  testWidgets('empty submit -> click + validation error, no attempt', (t) async {
    final a = await _pump(t);
    await t.tap(find.byKey(const Key('loginButton')));
    await t.pump();
    expect(a.names, ['page_view', 'login_button_click', 'login_validation_error']);
    expect(find.text('Enter your email'), findsOneWidget);
  });

  testWidgets('wrong password -> attempt + failure', (t) async {
    final a = await _pump(t);
    await t.enterText(find.byKey(const Key('email')), kDemoEmail);
    await t.enterText(find.byKey(const Key('password')), 'wrongpass');
    await t.tap(find.byKey(const Key('loginButton')));
    await t.pump();
    await t.pump(const Duration(seconds: 1));
    expect(a.names,
        ['page_view', 'login_button_click', 'login_attempt', 'login_failure']);
    expect(find.byKey(const Key('error')), findsOneWidget);
  });

  testWidgets('correct credentials -> success, home, logout', (t) async {
    final a = await _pump(t);
    await t.enterText(find.byKey(const Key('email')), kDemoEmail);
    await t.enterText(find.byKey(const Key('password')), kDemoPassword);
    await t.tap(find.byKey(const Key('loginButton')));
    await t.pump();
    await t.pump(const Duration(seconds: 1));
    expect(a.names,
        ['page_view', 'login_button_click', 'login_attempt', 'login_success']);
    expect(find.text('Login successful!'), findsOneWidget);
    await t.tap(find.byKey(const Key('logoutButton')));
    await t.pumpAndSettle();
    expect(a.names.sublist(a.names.length - 2), ['logout', 'page_view']);
    expect(find.byKey(const Key('loginButton')), findsOneWidget);
  });
}
