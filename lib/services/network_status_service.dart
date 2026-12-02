import 'dart:async';
import 'package:flutter/foundation.dart';

import 'network_probe_stub.dart'
    if (dart.library.js_interop) 'network_probe_web.dart'
    if (dart.library.io) 'network_probe_io.dart';

enum NetworkConnectionState { online, slow, offline }

class NetworkStatusService extends ChangeNotifier {
  static final NetworkStatusService instance = NetworkStatusService._();
  NetworkStatusService._();

  NetworkConnectionState _state = NetworkConnectionState.online;
  Timer? _pollTimer;
  bool _started = false;
  bool _probing = false;

  NetworkConnectionState get state => _state;
  bool get isOffline => _state == NetworkConnectionState.offline;
  bool get isSlow => _state == NetworkConnectionState.slow;

  void startMonitoring() {
    if (_started) return;
    _started = true;
    registerBrowserNetworkListeners(() {
      unawaited(checkNow());
    });
    unawaited(checkNow());
    _pollTimer?.cancel();
    _pollTimer = Timer.periodic(const Duration(seconds: 6), (_) {
      unawaited(checkNow());
    });
  }

  Future<void> checkNow() async {
    if (_probing) return;
    _probing = true;
    try {
      final result = await probeNetworkConnectivity();
      final next = switch (result) {
        NetworkProbeResult.online => NetworkConnectionState.online,
        NetworkProbeResult.slow => NetworkConnectionState.slow,
        NetworkProbeResult.offline => NetworkConnectionState.offline,
      };
      if (next != _state) {
        _state = next;
        notifyListeners();
      }
    } finally {
      _probing = false;
    }
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    super.dispose();
  }
}
