import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

typedef WordBoundaryCallback = void Function(int charIndex);

@JS('window.speechSynthesis')
external JSObject? get _speechSynthesis;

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

JSObject? _pickWizardVoice(JSObject synth, {String voiceStyle = 'wizard'}) {
  try {
    final rawVoices = synth.callMethod<JSArray<JSObject>>('getVoices'.toJS);
    final voices = rawVoices.toDart;
    if (voices.isEmpty) return null;

    // Distinct voice lists per character archetype
    const wizardMaleNames = [
      'microsoft roger',
      'microsoft george',
      'google uk english male',
      'daniel',
      'arthur',
      'oliver',
      'microsoft andrew',
      'microsoft brian',
      'microsoft christopher',
      'microsoft guy',
    ];

    const muscularMaleNames = [
      'microsoft brian',
      'microsoft davis',
      'microsoft guy',
      'microsoft christopher',
      'microsoft tony',
      'microsoft steffan',
      'microsoft andrew',
      'microsoft eric',
      'microsoft mark',
      'microsoft david',
      'google uk english male',
    ];

    const playfulNames = [
      'google us english',
      'microsoft jenny',
      'microsoft aria',
      'samantha',
      'karen',
      'microsoft ryan',
    ];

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

    final preferredList = switch (voiceStyle) {
      'muscular' => muscularMaleNames,
      'playful' => playfulNames,
      _ => wizardMaleNames,
    };

    // 1. Prefer natural/cloud voices matching the requested character style
    for (final target in preferredList) {
      for (final entry in englishVoices) {
        if (entry.isNaturalOrCloud && entry.name.contains(target)) {
          return entry.voice;
        }
      }
    }

    // 2. Any natural/cloud English voice matching style
    for (final entry in englishVoices) {
      if (voiceStyle == 'playful') {
        if (entry.isNaturalOrCloud) return entry.voice;
      } else if (entry.isNaturalOrCloud &&
          !isLikelyFemale(entry.name) &&
          !isRoboticLegacy(entry.name)) {
        return entry.voice;
      }
    }

    // 3. Any local voice matching the requested character style
    for (final target in preferredList) {
      for (final entry in englishVoices) {
        if (entry.name.contains(target)) return entry.voice;
      }
    }

    // 4. Any English voice explicitly labeled male
    for (final entry in englishVoices) {
      if (entry.name.contains('male') && !entry.name.contains('female')) {
        return entry.voice;
      }
    }

    // 5. Any non-female, non-robotic English voice
    for (final entry in englishVoices) {
      if (!isLikelyFemale(entry.name) && !isRoboticLegacy(entry.name)) {
        return entry.voice;
      }
    }

    // 6. Last resort: legacy voices
    for (final target in legacyRoboticVoices) {
      for (final entry in englishVoices) {
        if (entry.name.contains(target)) return entry.voice;
      }
    }

    if (englishVoices.isNotEmpty) return englishVoices.first.voice;
    return voices.first;
  } catch (_) {
    return null;
  }
}

void playWizardBlipImpl({
  required double volume,
  required int wordIndex,
}) {}

void _enqueueSpeech(
  JSObject synth,
  String text, {
  required int generation,
  required double volume,
  double? pitchOverride,
  double? rateOverride,
  String voiceStyle = 'wizard',
  WordBoundaryCallback? onBoundary,
  void Function()? onComplete,
}) {
  if (generation != _speechGeneration) return;

  final voice = _pickWizardVoice(synth, voiceStyle: voiceStyle);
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

  // Natural/cloud voices handle deeper pitch cleanly; local SAPI voices sound
  // metallic/AI if pitch-shifted too far down.
  final double defaultPitch;
  final double defaultRate;
  if (voiceStyle == 'muscular') {
    defaultPitch = isNaturalOrCloud ? 0.55 : 0.68;
    defaultRate = 0.88;
  } else if (voiceStyle == 'playful') {
    defaultPitch = 1.15;
    defaultRate = 0.96;
  } else {
    defaultPitch = isNaturalOrCloud ? 0.84 : 0.90;
    defaultRate = isNaturalOrCloud ? 0.84 : 0.86;
  }
  final targetPitch = (pitchOverride ?? defaultPitch).clamp(0.45, 1.5);
  final targetRate = (rateOverride ?? defaultRate).clamp(0.65, 1.3);

  final utterance = _SpeechSynthesisUtterance(text);
  utterance.lang =
      (voiceLang != null && voiceLang.isNotEmpty) ? voiceLang : 'en-US';
  utterance.pitch = targetPitch;
  utterance.rate = targetRate;
  utterance.volume = volume.clamp(0.0, 1.0);

  if (voice != null) {
    utterance.voice = voice;
  }

  if (onBoundary != null) {
    utterance.onboundary = ((JSObject event) {
      if (generation != _speechGeneration) return;
      final idx = event.getProperty<JSNumber?>('charIndex'.toJS)?.toDartInt;
      if (idx != null) {
        onBoundary(idx);
      }
    }).toJS;
  }

  if (onComplete != null) {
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

  try {
    synth.callMethod<JSAny?>('resume'.toJS);
  } catch (_) {}
  synth.callMethod<JSAny?>('speak'.toJS, utterance);
}

void speakWizardTextImpl(
  String text, {
  required double volume,
  double? pitch,
  double? rate,
  String voiceStyle = 'wizard',
  WordBoundaryCallback? onBoundary,
  void Function()? onComplete,
}) {
  final synth = _speechSynthesis;
  if (synth == null) return;
  try {
    _speechGeneration++;
    final generation = _speechGeneration;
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
            _enqueueSpeech(
              synth,
              text,
              generation: generation,
              volume: volume,
              pitchOverride: pitch,
              rateOverride: rate,
              voiceStyle: voiceStyle,
              onBoundary: onBoundary,
              onComplete: onComplete,
            );
          }

          synth.setProperty('onvoiceschanged'.toJS, (() => dispatchOnce()).toJS);
          Timer(const Duration(milliseconds: 250), dispatchOnce);
          return;
        }

        _enqueueSpeech(
          synth,
          text,
          generation: generation,
          volume: volume,
          pitchOverride: pitch,
          rateOverride: rate,
          voiceStyle: voiceStyle,
          onBoundary: onBoundary,
          onComplete: onComplete,
        );
      } catch (_) {}
    }

    if (isSpeakingOrPending) {
      // Chrome often silently drops speak() if called synchronously right
      // after cancel(). Only cancel+defer when speech is actually active.
      synth.callMethod<JSAny?>('cancel'.toJS);
      Timer(const Duration(milliseconds: 50), dispatchSpeech);
    } else {
      // Call synchronously inside the user click handler so browser autoplay
      // policy allows immediate playback on START.
      dispatchSpeech();
    }
  } catch (_) {}
}

void stopWizardSpeechImpl() {
  final synth = _speechSynthesis;
  if (synth == null) return;
  try {
    _speechGeneration++;
    synth.setProperty('onvoiceschanged'.toJS, null);
    synth.callMethod<JSAny?>('cancel'.toJS);
  } catch (_) {}
}
