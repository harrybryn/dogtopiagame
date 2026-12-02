enum NetworkProbeResult { online, slow, offline }

void registerBrowserNetworkListeners(void Function() onStatusChanged) {}

Future<NetworkProbeResult> probeNetworkConnectivity() async =>
    NetworkProbeResult.online;
