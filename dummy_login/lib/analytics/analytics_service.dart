import 'package:flutter/foundation.dart';

/// One recorded analytics event (also shown on the home screen).
class TrackedEvent {
  TrackedEvent(this.name, this.params) : time = DateTime.now();
  final String name;
  final Map<String, Object?> params;
  final DateTime time;
}

/// Contract used by the UI, so tests can supply a fake.
abstract class AnalyticsService {
  /// Newest events last.
  ValueListenable<List<TrackedEvent>> get events;
  void track(String name, [Map<String, Object?> params = const {}]);
}

/// Event names (snake_case, GA4 recommended style).
class AnalyticsEvents {
  static const pageView = 'page_view';
  static const loginButtonClick = 'login_button_click';
  static const loginAttempt = 'login_attempt';
  static const loginSuccess = 'login_success';
  static const loginFailure = 'login_failure';
  static const validationError = 'login_validation_error';
  static const passwordToggle = 'password_visibility_toggle';
  static const logout = 'logout';
}
