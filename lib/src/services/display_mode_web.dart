import 'dart:js_interop';

import 'package:web/web.dart' as web;

@JS('navigator.standalone')
external JSBoolean? get _iosNavigatorStandalone;

/// True when the page is already opened from a home-screen icon.
bool isRunningStandalone() {
  try {
    if (web.window.matchMedia('(display-mode: standalone)').matches) return true;
    final ios = _iosNavigatorStandalone;
    if (ios != null && ios.toDart) return true;
  } catch (_) {
    return false;
  }
  return false;
}
