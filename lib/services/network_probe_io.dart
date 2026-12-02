import 'dart:async';
import 'dart:io';

import 'network_probe_stub.dart';
export 'network_probe_stub.dart' show NetworkProbeResult;

void registerBrowserNetworkListeners(void Function() onStatusChanged) {}

Future<NetworkProbeResult> probeNetworkConnectivity() async {
  final sw = Stopwatch()..start();
  try {
    final result = await InternetAddress.lookup('dns.google')
        .timeout(const Duration(seconds: 4));
    sw.stop();
    if (result.isEmpty || result.first.rawAddress.isEmpty) {
      return NetworkProbeResult.offline;
    }
    if (sw.elapsedMilliseconds >= 1200) {
      return NetworkProbeResult.slow;
    }
    return NetworkProbeResult.online;
  } on TimeoutException {
    return NetworkProbeResult.slow;
  } on SocketException {
    return NetworkProbeResult.offline;
  } catch (_) {
    return NetworkProbeResult.offline;
  }
}
