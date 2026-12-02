import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'network_probe_stub.dart';
export 'network_probe_stub.dart' show NetworkProbeResult;

@JS('navigator.onLine')
external bool get _navigatorOnLine;

@JS('navigator.connection')
external JSObject? get _navigatorConnection;

@JS('window')
external JSObject get _window;

@JS('fetch')
external JSPromise<JSObject> _jsFetch(JSString url, JSAny? options);

bool _listenersRegistered = false;

void registerBrowserNetworkListeners(void Function() onStatusChanged) {
  if (_listenersRegistered) return;
  _listenersRegistered = true;
  try {
    _window.callMethod<JSAny?>(
      'addEventListener'.toJS,
      'online'.toJS,
      (() => onStatusChanged()).toJS,
    );
    _window.callMethod<JSAny?>(
      'addEventListener'.toJS,
      'offline'.toJS,
      (() => onStatusChanged()).toJS,
    );
    final conn = _navigatorConnection;
    if (conn != null) {
      conn.callMethod<JSAny?>(
        'addEventListener'.toJS,
        'change'.toJS,
        (() => onStatusChanged()).toJS,
      );
    }
  } catch (_) {}
}

bool _isConnectionSlowHint() {
  try {
    final conn = _navigatorConnection;
    if (conn == null) return false;
    final effectiveType = (conn.getProperty<JSString?>('effectiveType'.toJS)?.toDart ?? '')
        .toLowerCase();
    if (effectiveType == 'slow-2g' || effectiveType == '2g') {
      return true;
    }
    final rtt = conn.getProperty<JSNumber?>('rtt'.toJS)?.toDartDouble ?? 0;
    if (rtt >= 900) return true;
    final downlink = conn.getProperty<JSNumber?>('downlink'.toJS)?.toDartDouble;
    if (downlink != null && downlink > 0 && downlink < 0.6) return true;
  } catch (_) {}
  return false;
}

Future<NetworkProbeResult> probeNetworkConnectivity() async {
  try {
    if (!_navigatorOnLine) return NetworkProbeResult.offline;
  } catch (_) {}

  final sw = Stopwatch()..start();
  try {
    final probeUrl =
        'manifest.json?_ping=${DateTime.now().millisecondsSinceEpoch}';
    final options = {'method': 'HEAD', 'cache': 'no-store'}.jsify();
    await _jsFetch(probeUrl.toJS, options)
        .toDart
        .timeout(const Duration(seconds: 4));
    sw.stop();
    if (sw.elapsedMilliseconds >= 1200 || _isConnectionSlowHint()) {
      return NetworkProbeResult.slow;
    }
    return NetworkProbeResult.online;
  } on TimeoutException {
    try {
      return _navigatorOnLine
          ? NetworkProbeResult.slow
          : NetworkProbeResult.offline;
    } catch (_) {
      return NetworkProbeResult.slow;
    }
  } catch (_) {
    try {
      return _navigatorOnLine
          ? NetworkProbeResult.slow
          : NetworkProbeResult.offline;
    } catch (_) {
      return NetworkProbeResult.offline;
    }
  }
}
