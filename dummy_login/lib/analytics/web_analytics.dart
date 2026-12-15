import 'package:flutter/foundation.dart';
import 'dart:js_interop';


import 'analytics_service.dart';

@JS('trackEvent')
external void _jsTrackEvent(JSString name, JSAny? params);

/// Sends events to `window.trackEvent` (defined in web/index.html), which
/// pushes to the GTM dataLayer and/or GA4 gtag.
class WebAnalyticsService implements AnalyticsService {
  final ValueNotifier<List<TrackedEvent>> _events = ValueNotifier(const []);

  @override
  ValueListenable<List<TrackedEvent>> get events => _events;

  @override
  void track(String name, [Map<String, Object?> params = const {}]) {
    _events.value = [..._events.value, TrackedEvent(name, params)];
    try {
      _jsTrackEvent(name.toJS, params.jsify());
    } catch (e) {
      debugPrint('Analytics send failed: $e');
    }
  }
}
