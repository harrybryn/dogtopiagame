import 'dart:js_interop';
import 'dart:js_interop_unsafe';

extension type _DogtopiaWebAudio._(JSObject _) implements JSObject {
  external void unlock();
  external void playSfx(String assetPath, double volume);
  external void startBgm(String assetPath, double volume);
  external void stopBgm();
  external void pauseBgm();
  external void resumeBgm(double volume);
  external void setBgmVolume(double volume);
  external bool get isBgmPlaying;
}

_DogtopiaWebAudio? get _webAudio {
  final obj = globalContext.getProperty<JSObject?>('__dogtopiaWebAudio'.toJS);
  return obj != null ? _DogtopiaWebAudio._(obj) : null;
}

class WebAudioBridge {
  static void unlock() => _webAudio?.unlock();
  static void playSfx(String assetPath, double volume) =>
      _webAudio?.playSfx(assetPath, volume);
  static void startBgm(String assetPath, double volume) =>
      _webAudio?.startBgm(assetPath, volume);
  static void stopBgm() => _webAudio?.stopBgm();
  static void pauseBgm() => _webAudio?.pauseBgm();
  static void resumeBgm(double volume) => _webAudio?.resumeBgm(volume);
  static void setBgmVolume(double volume) => _webAudio?.setBgmVolume(volume);
  static bool get isBgmPlaying => _webAudio?.isBgmPlaying ?? false;
}
