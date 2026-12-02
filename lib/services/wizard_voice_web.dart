import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

typedef WordBoundaryCallback = void Function(int charIndex);

const String _ttsEndpoint = String.fromEnvironment(
  'ELEVENLABS_TTS_URL',
  defaultValue: '/api/tts',
);

@JS('window.speechSynthesis')
external JSObject? get _speechSynthesis;

@JS('fetch')
external JSPromise<JSObject> _jsFetch(JSString url, JSAny? options);

@JS('URL.createObjectURL')
external JSString _createObjectUrl(JSObject blob);

@JS('Audio')
extension type _HTMLAudioElement._(JSObject _) implements JSObject {
  external factory _HTMLAudioElement();
  external set src(JSString value);
  external set playsInline(bool value);
  external set volume(double value);
  external set currentTime(double value);
  external double get currentTime;
  external double get duration;
  external set onended(JSFunction? value);
  external set onerror(JSFunction? value);
  external void load();
  external JSPromise<JSAny?> play();
  external void pause();
}

_HTMLAudioElement _acquireSharedAudio(String objectUrl) {
  final existing = globalContext.getProperty<JSObject?>('__dogtopiaAudio'.toJS);
  final _HTMLAudioElement audio;
  if (existing != null) {
    audio = _HTMLAudioElement._(existing);
  } else {
    audio = _HTMLAudioElement();
    audio.playsInline = true;
    globalContext.setProperty('__dogtopiaAudio'.toJS, audio);
  }
  audio.onended = null;
  audio.onerror = null;
  audio.src = objectUrl.toJS;
  audio.load();
  return audio;
}

@JS('SpeechSynthesisUtterance')
extension type _SpeechSynthesisUtterance._(JSObject _) implements JSObject {
  external factory _SpeechSynthesisUtterance(String text);
  external set rate(double value);
  external set pitch(double value);
  external set volume(double value);
  external set lang(String value);
  external set voice(JSObject? value);
  external set onboundary(JSFunction? value);
  external set onend(JSFunction? value);
  external set onerror(JSFunction? value);
}

int _speechGeneration = 0;
_HTMLAudioElement? _activeAudio;
Timer? _audioBoundaryTimer;
final Map<String, String> _elevenLabsUrlCache = {};
bool _elevenLabsDisabledForSession = false;

class _VoiceProfile {
  final List<String> preferredVoices;
  final double naturalPitch;
  final double localPitch;
  final double rate;
  final bool preferFemale;

  const _VoiceProfile({
    required this.preferredVoices,
    required this.naturalPitch,
    required this.localPitch,
    required this.rate,
    this.preferFemale = false,
  });
}

_VoiceProfile _profileFor({
  required String speaker,
  required String voiceStyle,
}) {
  final key = speaker.trim().toLowerCase();

  if (key.contains('barnaby')) {
    return const _VoiceProfile(
      preferredVoices: [
        'microsoft george',
        'google uk english male',
        'microsoft roger',
        'daniel',
        'arthur',
        'microsoft ryan',
      ],
      naturalPitch: 0.85,
      localPitch: 0.88,
      rate: 0.90,
    );
  }
  if (key.contains('biscuit')) {
    return const _VoiceProfile(
      preferredVoices: [
        'microsoft brian',
        'microsoft davis',
        'microsoft guy',
        'microsoft tony',
      ],
      naturalPitch: 0.60,
      localPitch: 0.70,
      rate: 0.86,
    );
  }
  if (key.contains('pug')) {
    return const _VoiceProfile(
      preferredVoices: [
        'microsoft jenny',
        'google us english',
        'samantha',
        'karen',
        'microsoft ana',
      ],
      naturalPitch: 1.32,
      localPitch: 1.26,
      rate: 1.05,
      preferFemale: true,
    );
  }
  if (key.contains('anubis')) {
    return const _VoiceProfile(
      preferredVoices: [
        'microsoft ryan',
        'arthur',
        'daniel',
        'google uk english male',
        'microsoft andrew',
      ],
      naturalPitch: 0.76,
      localPitch: 0.80,
      rate: 0.84,
    );
  }
  if (key == 'rex') {
    return const _VoiceProfile(
      preferredVoices: [
        'microsoft steffan',
        'microsoft christopher',
        'microsoft andrew',
        'microsoft eric',
      ],
      naturalPitch: 0.68,
      localPitch: 0.74,
      rate: 0.94,
    );
  }
  if (key.contains('frost')) {
    return const _VoiceProfile(
      preferredVoices: [
        'microsoft guy',
        'microsoft eric',
        'google us english',
        'oliver',
      ],
      naturalPitch: 1.06,
      localPitch: 1.04,
      rate: 1.01,
    );
  }
  if (key.contains('bramble')) {
    return const _VoiceProfile(
      preferredVoices: [
        'microsoft aria',
        'microsoft libby',
        'oliver',
        'google uk english female',
      ],
      naturalPitch: 1.16,
      localPitch: 1.14,
      rate: 1.00,
      preferFemale: true,
    );
  }
  if (key.contains('koda')) {
    return const _VoiceProfile(
      preferredVoices: [
        'oliver',
        'microsoft andrew',
        'daniel',
        'microsoft brian',
      ],
      naturalPitch: 0.90,
      localPitch: 0.92,
      rate: 0.86,
    );
  }
  if (key.contains('sunny')) {
    return const _VoiceProfile(
      preferredVoices: [
        'microsoft jenny',
        'microsoft aria',
        'samantha',
        'google us english',
      ],
      naturalPitch: 1.12,
      localPitch: 1.10,
      rate: 0.99,
      preferFemale: true,
    );
  }
  if (key.contains('anchor')) {
    return const _VoiceProfile(
      preferredVoices: [
        'microsoft davis',
        'microsoft tony',
        'microsoft brian',
        'microsoft christopher',
      ],
      naturalPitch: 0.62,
      localPitch: 0.70,
      rate: 0.88,
    );
  }
  if (key.contains('celeste')) {
    return const _VoiceProfile(
      preferredVoices: [
        'microsoft sonia',
        'microsoft libby',
        'microsoft aria',
        'serena',
        'fiona',
      ],
      naturalPitch: 1.22,
      localPitch: 1.18,
      rate: 0.87,
      preferFemale: true,
    );
  }
  if (key.contains('chronos')) {
    return const _VoiceProfile(
      preferredVoices: [
        'microsoft roger',
        'microsoft christopher',
        'microsoft george',
        'microsoft davis',
      ],
      naturalPitch: 0.54,
      localPitch: 0.68,
      rate: 0.78,
    );
  }
  if (key.contains('hachi')) {
    return const _VoiceProfile(
      preferredVoices: [
        'microsoft eric',
        'microsoft guy',
        'google us english',
      ],
      naturalPitch: 0.98,
      localPitch: 0.98,
      rate: 0.94,
    );
  }

  return switch (voiceStyle) {
    'muscular' => const _VoiceProfile(
        preferredVoices: [
          'microsoft brian',
          'microsoft davis',
          'microsoft guy',
          'microsoft christopher',
        ],
        naturalPitch: 0.62,
        localPitch: 0.70,
        rate: 0.88,
      ),
    'playful' => const _VoiceProfile(
        preferredVoices: [
          'microsoft jenny',
          'google us english',
          'microsoft aria',
          'samantha',
        ],
        naturalPitch: 1.24,
        localPitch: 1.18,
        rate: 1.00,
        preferFemale: true,
      ),
    _ => const _VoiceProfile(
        preferredVoices: [
          'microsoft george',
          'google uk english male',
          'microsoft roger',
          'daniel',
        ],
        naturalPitch: 0.85,
        localPitch: 0.88,
        rate: 0.90,
      ),
  };
}

JSObject? _pickWizardVoice(
  JSObject synth, {
  required _VoiceProfile profile,
}) {
  try {
    final rawVoices = synth.callMethod<JSArray<JSObject>>('getVoices'.toJS);
    final voices = rawVoices.toDart;
    if (voices.isEmpty) return null;

    const legacyRoboticVoices = [
      'microsoft david',
      'microsoft mark',
      'fred',
    ];

    const femaleMarkers = [
      'female',
      'aria',
      'jenny',
      'michelle',
      'ana',
      'sonia',
      'libby',
      'maisie',
      'clara',
      'natasha',
      'zira',
      'hazel',
      'susan',
      'samantha',
      'karen',
      'kate',
      'serena',
      'moira',
      'fiona',
      'tessa',
      'victoria',
      'ava',
      'allison',
      'salli',
      'joanna',
      'kendra',
      'kimberly',
      'ivy',
    ];

    bool isLikelyFemale(String name) =>
        femaleMarkers.any((marker) => name.contains(marker));

    bool isRoboticLegacy(String name) =>
        legacyRoboticVoices.any((marker) => name.contains(marker));

    final englishVoices =
        <({JSObject voice, String name, bool isNaturalOrCloud})>[];
    for (final v in voices) {
      final lang = (v.getProperty<JSString?>('lang'.toJS)?.toDart ?? '')
          .toLowerCase();
      if (lang.startsWith('en')) {
        final name = (v.getProperty<JSString?>('name'.toJS)?.toDart ?? '')
            .toLowerCase();
        final localService =
            v.getProperty<JSBoolean?>('localService'.toJS)?.toDart ?? true;
        final isNaturalOrCloud =
            !localService ||
            name.contains('natural') ||
            name.contains('online') ||
            name.contains('google');
        englishVoices.add((
          voice: v,
          name: name,
          isNaturalOrCloud: isNaturalOrCloud,
        ));
      }
    }

    for (final target in profile.preferredVoices) {
      for (final entry in englishVoices) {
        if (entry.isNaturalOrCloud && entry.name.contains(target)) {
          return entry.voice;
        }
      }
    }

    for (final entry in englishVoices) {
      if (profile.preferFemale) {
        if (entry.isNaturalOrCloud && isLikelyFemale(entry.name)) {
          return entry.voice;
        }
      } else {
        if (entry.isNaturalOrCloud &&
            !isLikelyFemale(entry.name) &&
            !isRoboticLegacy(entry.name)) {
          return entry.voice;
        }
      }
    }

    for (final target in profile.preferredVoices) {
      for (final entry in englishVoices) {
        if (entry.name.contains(target)) return entry.voice;
      }
    }

    for (final entry in englishVoices) {
      if (profile.preferFemale && isLikelyFemale(entry.name)) {
        return entry.voice;
      }
      if (!profile.preferFemale &&
          !isLikelyFemale(entry.name) &&
          !isRoboticLegacy(entry.name)) {
        return entry.voice;
      }
    }

    if (englishVoices.isNotEmpty) return englishVoices.first.voice;
    return voices.first;
  } catch (_) {
    return null;
  }
}

class _ExpressiveChunk {
  final String text;
  final int startOffset;
  final double pitchDelta;
  final double rateDelta;

  const _ExpressiveChunk({
    required this.text,
    required this.startOffset,
    required this.pitchDelta,
    required this.rateDelta,
  });
}

List<_ExpressiveChunk> _splitExpressiveChunks(String text) {
  final matches = RegExp(r'[^.!?;—]+(?:[.!?;—]+|\.{3})?').allMatches(text);
  final raw = <({String slice, int start})>[];

  for (final m in matches) {
    final full = m.group(0) ?? '';
    final leadingWs = full.length - full.trimLeft().length;
    final trimmed = full.trim();
    if (trimmed.isEmpty) continue;
    raw.add((slice: trimmed, start: m.start + leadingWs));
  }

  if (raw.isEmpty) {
    return [
      _ExpressiveChunk(
        text: text,
        startOffset: 0,
        pitchDelta: 0.0,
        rateDelta: 0.0,
      ),
    ];
  }

  const somberWords = [
    'umbra',
    'shatter',
    'dark',
    'shadow',
    'curse',
    'frozen',
    'freeze',
    'defeat',
    'seal',
    'gloom',
    'storm',
    'trap',
    'sorry',
    'lost',
  ];
  const upliftedWords = [
    'hero',
    'welcome',
    'victory',
    'shine',
    'unite',
    'restored',
    'awaken',
    'together',
    'legendary',
    'bravo',
    'thank',
    'proud',
    'bright',
    'harmony',
  ];

  final chunks = <_ExpressiveChunk>[];
  for (int i = 0; i < raw.length; i++) {
    final slice = raw[i].slice;
    final lower = slice.toLowerCase();
    double pDelta = (i.isEven ? 0.02 : -0.02);
    double rDelta = 0.0;

    if (slice.endsWith('!')) {
      pDelta += 0.11;
      rDelta += 0.05;
    } else if (slice.endsWith('?')) {
      pDelta += 0.10;
      rDelta -= 0.03;
    } else if (slice.endsWith('—') || slice.contains('...')) {
      pDelta -= 0.05;
      rDelta -= 0.07;
    }

    if (somberWords.any(lower.contains)) {
      pDelta -= 0.08;
      rDelta -= 0.07;
    } else if (upliftedWords.any(lower.contains)) {
      pDelta += 0.07;
      rDelta += 0.04;
    }

    chunks.add(
      _ExpressiveChunk(
        text: slice,
        startOffset: raw[i].start,
        pitchDelta: pDelta,
        rateDelta: rDelta,
      ),
    );
  }
  return chunks;
}

void playWizardBlipImpl({
  required double volume,
  required int wordIndex,
}) {}

void _stopActiveAudio() {
  _audioBoundaryTimer?.cancel();
  _audioBoundaryTimer = null;
  final audio = _activeAudio;
  _activeAudio = null;
  if (audio != null) {
    try {
      audio.onended = null;
      audio.onerror = null;
      audio.pause();
      audio.currentTime = 0;
    } catch (_) {}
  }
}

Future<bool> _tryPlayElevenLabs(
  String text, {
  required int generation,
  required double volume,
  required String voiceStyle,
  required String speaker,
  WordBoundaryCallback? onBoundary,
  void Function()? onComplete,
}) async {
  if (_elevenLabsDisabledForSession || _ttsEndpoint.isEmpty) return false;
  try {
    final cacheKey = '$speaker|$voiceStyle|$text';
    String? objectUrl = _elevenLabsUrlCache[cacheKey];

    if (objectUrl == null) {
      final options = {
        'method': 'POST',
        'headers': {'Content-Type': 'application/json'},
        'body': jsonEncode({
          'text': text,
          'speaker': speaker,
          'voiceStyle': voiceStyle,
        }),
      }.jsify();

      final response = await _jsFetch(_ttsEndpoint.toJS, options).toDart;
      if (generation != _speechGeneration) return true;

      final ok = response.getProperty<JSBoolean?>('ok'.toJS)?.toDart ?? false;
      final status = response.getProperty<JSNumber?>('status'.toJS)?.toDartInt ?? 0;
      if (!ok) {
        if (status == 404 || status == 405 || status == 503) {
          _elevenLabsDisabledForSession = true;
        }
        return false;
      }

      final contentType = (response
                  .getProperty<JSObject?>('headers'.toJS)
                  ?.callMethod<JSString?>('get'.toJS, 'content-type'.toJS)
                  ?.toDart ??
              '')
          .toLowerCase();
      if (!contentType.contains('audio')) {
        _elevenLabsDisabledForSession = true;
        return false;
      }

      final blob = await response.callMethod<JSPromise<JSObject>>('blob'.toJS).toDart;
      if (generation != _speechGeneration) return true;

      objectUrl = _createObjectUrl(blob).toDart;
      _elevenLabsUrlCache[cacheKey] = objectUrl;
    }

    _stopActiveAudio();
    final audio = _acquireSharedAudio(objectUrl);
    audio.volume = volume.clamp(0.0, 1.0);
    _activeAudio = audio;

    if (onBoundary != null) {
      onBoundary(0);
      _audioBoundaryTimer =
          Timer.periodic(const Duration(milliseconds: 60), (timer) {
        if (generation != _speechGeneration || _activeAudio != audio) {
          timer.cancel();
          return;
        }
        final dur = audio.duration;
        if (!dur.isNaN && dur > 0) {
          final ratio = (audio.currentTime / dur).clamp(0.0, 1.0);
          final idx = (ratio * text.length).floor().clamp(0, text.length);
          onBoundary(idx);
        }
      });
    }

    audio.onended = (() {
      if (generation == _speechGeneration) {
        _stopActiveAudio();
        onComplete?.call();
      }
    }).toJS;

    audio.onerror = (() {
      if (generation == _speechGeneration) {
        _stopActiveAudio();
        onComplete?.call();
      }
    }).toJS;

    await audio.play().toDart;
    return true;
  } catch (_) {
    _stopActiveAudio();
    return false;
  }
}

void _enqueueBrowserSpeech(
  JSObject synth,
  String text, {
  required int generation,
  required double volume,
  double? pitchOverride,
  double? rateOverride,
  String voiceStyle = 'wizard',
  String speaker = 'Elder Barnaby',
  WordBoundaryCallback? onBoundary,
  void Function()? onComplete,
}) {
  if (generation != _speechGeneration) return;

  final profile = _profileFor(speaker: speaker, voiceStyle: voiceStyle);
  final voice = _pickWizardVoice(synth, profile: profile);
  final voiceLang = voice?.getProperty<JSString?>('lang'.toJS)?.toDart;
  final voiceName =
      (voice?.getProperty<JSString?>('name'.toJS)?.toDart ?? '').toLowerCase();
  final localService =
      voice?.getProperty<JSBoolean?>('localService'.toJS)?.toDart ?? true;
  final isNaturalOrCloud =
      !localService ||
      voiceName.contains('natural') ||
      voiceName.contains('online') ||
      voiceName.contains('google');

  final basePitch =
      pitchOverride ??
      (isNaturalOrCloud ? profile.naturalPitch : profile.localPitch);
  final baseRate = rateOverride ?? profile.rate;

  final chunks = _splitExpressiveChunks(text);

  try {
    synth.callMethod<JSAny?>('resume'.toJS);
  } catch (_) {}

  for (int i = 0; i < chunks.length; i++) {
    final chunk = chunks[i];
    final isLast = i == chunks.length - 1;

    final minPitch = isNaturalOrCloud ? 0.45 : 0.65;
    final maxPitch = isNaturalOrCloud ? 1.50 : 1.36;
    final chunkPitch = (basePitch + chunk.pitchDelta).clamp(minPitch, maxPitch);
    final chunkRate = (baseRate + chunk.rateDelta).clamp(0.66, 1.28);

    final utterance = _SpeechSynthesisUtterance(chunk.text);
    utterance.lang =
        (voiceLang != null && voiceLang.isNotEmpty) ? voiceLang : 'en-US';
    utterance.pitch = chunkPitch;
    utterance.rate = chunkRate;
    utterance.volume = volume.clamp(0.0, 1.0);

    if (voice != null) {
      utterance.voice = voice;
    }

    if (onBoundary != null) {
      utterance.onboundary = ((JSObject event) {
        if (generation != _speechGeneration) return;
        final idx = event.getProperty<JSNumber?>('charIndex'.toJS)?.toDartInt;
        if (idx != null) {
          onBoundary(chunk.startOffset + idx);
        }
      }).toJS;
    }

    if (isLast && onComplete != null) {
      utterance.onend = (() {
        if (generation == _speechGeneration) {
          onComplete();
        }
      }).toJS;
      utterance.onerror = (() {
        if (generation == _speechGeneration) {
          onComplete();
        }
      }).toJS;
    }

    synth.callMethod<JSAny?>('speak'.toJS, utterance);
  }
}

void _speakWithBrowserFallback(
  String text, {
  required int generation,
  required double volume,
  double? pitch,
  double? rate,
  required String voiceStyle,
  required String speaker,
  WordBoundaryCallback? onBoundary,
  void Function()? onComplete,
}) {
  final synth = _speechSynthesis;
  if (synth == null) return;
  try {
    if (generation != _speechGeneration) return;
    synth.setProperty('onvoiceschanged'.toJS, null);

    final isSpeakingOrPending =
        (synth.getProperty<JSBoolean?>('speaking'.toJS)?.toDart ?? false) ||
        (synth.getProperty<JSBoolean?>('pending'.toJS)?.toDart ?? false);

    void dispatchSpeech() {
      if (generation != _speechGeneration) return;
      try {
        final rawVoices = synth.callMethod<JSArray<JSObject>>('getVoices'.toJS);
        if (rawVoices.toDart.isEmpty) {
          bool dispatched = false;
          void dispatchOnce() {
            if (dispatched || generation != _speechGeneration) return;
            dispatched = true;
            synth.setProperty('onvoiceschanged'.toJS, null);
            _enqueueBrowserSpeech(
              synth,
              text,
              generation: generation,
              volume: volume,
              pitchOverride: pitch,
              rateOverride: rate,
              voiceStyle: voiceStyle,
              speaker: speaker,
              onBoundary: onBoundary,
              onComplete: onComplete,
            );
          }

          synth.setProperty('onvoiceschanged'.toJS, (() => dispatchOnce()).toJS);
          Timer(const Duration(milliseconds: 250), dispatchOnce);
          return;
        }

        _enqueueBrowserSpeech(
          synth,
          text,
          generation: generation,
          volume: volume,
          pitchOverride: pitch,
          rateOverride: rate,
          voiceStyle: voiceStyle,
          speaker: speaker,
          onBoundary: onBoundary,
          onComplete: onComplete,
        );
      } catch (_) {}
    }

    if (isSpeakingOrPending) {
      synth.callMethod<JSAny?>('cancel'.toJS);
      Timer(const Duration(milliseconds: 50), dispatchSpeech);
    } else {
      dispatchSpeech();
    }
  } catch (_) {}
}

void speakWizardTextImpl(
  String text, {
  required double volume,
  double? pitch,
  double? rate,
  String voiceStyle = 'wizard',
  String speaker = 'Elder Barnaby',
  WordBoundaryCallback? onBoundary,
  void Function()? onComplete,
}) {
  _speechGeneration++;
  final generation = _speechGeneration;
  _stopActiveAudio();

  unawaited(() async {
    final played = await _tryPlayElevenLabs(
      text,
      generation: generation,
      volume: volume,
      voiceStyle: voiceStyle,
      speaker: speaker,
      onBoundary: onBoundary,
      onComplete: onComplete,
    );
    if (!played && generation == _speechGeneration) {
      _speakWithBrowserFallback(
        text,
        generation: generation,
        volume: volume,
        pitch: pitch,
        rate: rate,
        voiceStyle: voiceStyle,
        speaker: speaker,
        onBoundary: onBoundary,
        onComplete: onComplete,
      );
    }
  }());
}

void stopWizardSpeechImpl() {
  _speechGeneration++;
  _stopActiveAudio();
  final synth = _speechSynthesis;
  if (synth == null) return;
  try {
    synth.setProperty('onvoiceschanged'.toJS, null);
    synth.callMethod<JSAny?>('cancel'.toJS);
  } catch (_) {}
}
