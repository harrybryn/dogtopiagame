import 'dart:async';
import 'package:flutter/material.dart';
import '../../models/story_model.dart';
import '../../services/audio_service.dart';
import '../../services/wizard_voice_service.dart';
import '../common/hover_scale.dart';

class StoryCutsceneOverlay extends StatefulWidget {
  final StoryChapter chapter;
  final bool isOutro;
  final VoidCallback onFinished;

  const StoryCutsceneOverlay({
    super.key,
    required this.chapter,
    required this.isOutro,
    required this.onFinished,
  });

  @override
  State<StoryCutsceneOverlay> createState() => _StoryCutsceneOverlayState();
}

class _StoryCutsceneOverlayState extends State<StoryCutsceneOverlay>
    with TickerProviderStateMixin {
  bool _hasStarted = false;
  int _lineIndex = 0;
  int _activeWordIndex = -1;
  bool _sawSpeechBoundary = false;
  Timer? _immersiveTimer;
  Timer? _safetyUnlockTimer;

  late final AnimationController _fadeController;
  late final AnimationController _kenBurnsController;
  late final AnimationController _portraitBobController;

  List<StoryDialogueLine> get _lines =>
      widget.isOutro ? widget.chapter.outroLines : widget.chapter.introLines;

  StoryDialogueLine get _currentLine =>
      _lines[_lineIndex.clamp(0, _lines.length - 1)];

  bool get _isReading =>
      _hasStarted &&
      ((_immersiveTimer != null && _immersiveTimer!.isActive) ||
          _activeWordIndex >= 0);

  Duration _durationForWord(String word) {
    int ms = 120 + (word.length * 56);
    if (word.endsWith(',') || word.endsWith(';')) ms += 220;
    if (word.endsWith('.') ||
        word.endsWith('!') ||
        word.endsWith('?') ||
        word.contains('—')) {
      ms += 360;
    }
    return Duration(milliseconds: ms.clamp(180, 950));
  }

  void _scheduleFallbackWordStep(List<RegExpMatch> matches, String fullText) {
    _immersiveTimer?.cancel();
    if (!mounted || _sawSpeechBoundary) return;
    if (_activeWordIndex < 0 || _activeWordIndex >= matches.length) return;

    final currentWord = fullText.substring(
      matches[_activeWordIndex].start,
      matches[_activeWordIndex].end,
    );
    _immersiveTimer = Timer(_durationForWord(currentWord), () {
      if (!mounted || _sawSpeechBoundary) return;
      if (_activeWordIndex + 1 < matches.length) {
        setState(() => _activeWordIndex += 1);
        _scheduleFallbackWordStep(matches, fullText);
      } else {
        setState(() => _activeWordIndex = -1);
      }
    });
  }

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    )..forward();

    _kenBurnsController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 18),
    )..repeat(reverse: true);

    _portraitBobController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _immersiveTimer?.cancel();
    _safetyUnlockTimer?.cancel();
    WizardVoiceService.instance.stop();
    _fadeController.dispose();
    _kenBurnsController.dispose();
    _portraitBobController.dispose();
    super.dispose();
  }

  void _startStory() {
    SoundManager.instance.playClick();
    setState(() => _hasStarted = true);
    _startLine();
  }

  void _startLine() {
    _immersiveTimer?.cancel();
    _safetyUnlockTimer?.cancel();
    WizardVoiceService.instance.stop();
    final fullText = _currentLine.text;
    final matches = RegExp(r'\S+').allMatches(fullText).toList();
    if (matches.isEmpty) {
      setState(() => _activeWordIndex = -1);
      return;
    }

    _sawSpeechBoundary = false;
    setState(() => _activeWordIndex = 0);

    if (WizardVoiceService.instance.enabled) {
      WizardVoiceService.instance.speak(
        fullText,
        pitch: _currentLine.voicePitch,
        rate: _currentLine.voiceRate,
        voiceStyle: _currentLine.voiceStyle,
        onBoundary: (charIdx) {
          if (!mounted) return;
          _sawSpeechBoundary = true;
          int found = 0;
          for (int i = 0; i < matches.length; i++) {
            if (charIdx >= matches[i].start) {
              found = i;
            } else {
              break;
            }
          }
          if (found != _activeWordIndex) {
            setState(() => _activeWordIndex = found);
          }
        },
        onComplete: () {
          _immersiveTimer?.cancel();
          _safetyUnlockTimer?.cancel();
          if (mounted) setState(() => _activeWordIndex = -1);
        },
      );

      // Safety unlock in case the browser speech engine fails to fire onend
      final estimatedMs = matches.fold<int>(
        2500,
        (sum, m) =>
            sum + _durationForWord(fullText.substring(m.start, m.end)).inMilliseconds,
      );
      _safetyUnlockTimer = Timer(Duration(milliseconds: estimatedMs + 3000), () {
        if (!mounted) return;
        _immersiveTimer?.cancel();
        if (_activeWordIndex >= 0) {
          setState(() => _activeWordIndex = -1);
        }
      });
    }

    _scheduleFallbackWordStep(matches, fullText);
  }

  void _advance() {
    if (!_hasStarted) {
      _startStory();
      return;
    }
    if (_isReading) return;
    SoundManager.instance.playClick();
    if (_lineIndex + 1 < _lines.length) {
      setState(() => _lineIndex += 1);
      _startLine();
    } else {
      _close();
    }
  }

  Future<void> _close() async {
    _immersiveTimer?.cancel();
    _safetyUnlockTimer?.cancel();
    WizardVoiceService.instance.stop();
    await _fadeController.reverse();
    if (mounted) widget.onFinished();
  }

  Widget _buildImmersiveSubtitle(
    String text, {
    required TextStyle baseStyle,
  }) {
    if (_activeWordIndex < 0) {
      return Text(text, style: baseStyle);
    }
    final matches = RegExp(r'\S+').allMatches(text).toList();
    if (matches.isEmpty) {
      return Text(text, style: baseStyle);
    }

    final spans = <InlineSpan>[];
    int cursor = 0;
    for (int i = 0; i < matches.length; i++) {
      final m = matches[i];
      if (m.start > cursor) {
        spans.add(TextSpan(text: text.substring(cursor, m.start)));
      }
      final word = text.substring(m.start, m.end);
      final isCurrent = i == _activeWordIndex;
      final isUpcoming = i > _activeWordIndex;
      spans.add(
        TextSpan(
          text: word,
          style: isCurrent
              ? baseStyle.copyWith(
                  color: const Color(0xFF7C2D12),
                  backgroundColor: const Color(0xAAFDE047),
                  fontWeight: FontWeight.w900,
                )
              : (isUpcoming
                    ? baseStyle.copyWith(color: const Color(0x993B1404))
                    : baseStyle),
        ),
      );
      cursor = m.end;
    }
    if (cursor < text.length) {
      spans.add(TextSpan(text: text.substring(cursor)));
    }

    return Text.rich(TextSpan(style: baseStyle, children: spans));
  }

  @override
  Widget build(BuildContext context) {
    final chapter = widget.chapter;
    final line = _currentLine;
    final isLastLine = _lineIndex >= _lines.length - 1;

    return FadeTransition(
      opacity: _fadeController,
      child: Material(
        color: Colors.black,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _advance,
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Animated illustrated scene background (per-slide with chapter fallback)
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 450),
                child: SizedBox.expand(
                  key: ValueKey(
                    line.slideImageAsset ?? chapter.sceneBackgroundAsset,
                  ),
                  child: AnimatedBuilder(
                    animation: _kenBurnsController,
                    builder: (context, child) {
                      final scale = 1.0 + (_kenBurnsController.value * 0.08);
                      return Transform.scale(scale: scale, child: child);
                    },
                    child: Image.asset(
                      line.slideImageAsset ?? chapter.sceneBackgroundAsset,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Image.asset(
                        chapter.sceneBackgroundAsset,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                chapter.accentColor.withValues(alpha: 0.7),
                                const Color(0xFF1F1209),
                              ],
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              // Atmospheric storybook gradient vignette
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      const Color(0x99120A05),
                      const Color(0x26120A05),
                      const Color(0xCC120A05),
                    ],
                    stops: const [0.0, 0.45, 1.0],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),

              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 16,
                  ),
                  child: Column(
                    children: [
                      // Top chapter header
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xE63B1404),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: chapter.accentColor,
                                width: 1.8,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  widget.isOutro
                                      ? Icons.auto_awesome_rounded
                                      : Icons.menu_book_rounded,
                                  color: chapter.accentColor,
                                  size: 16,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  widget.isOutro
                                      ? 'CHAPTER ${chapter.chapterNumber} COMPLETE • ${chapter.title.toUpperCase()}'
                                      : '${chapter.subtitle.toUpperCase()} • ${chapter.title.toUpperCase()}',
                                  style: const TextStyle(
                                    color: Color(0xFFFFFBF2),
                                    fontFamily: 'Lilita One',
                                    fontSize: 13,
                                    letterSpacing: 0.6,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Spacer(),
                        ],
                      ),

                      const Spacer(),

                      // Outro Keepsake Banner on final line
                      if (widget.isOutro && isLastLine)
                        Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFFFEF3C7), Color(0xFFFDE68A)],
                            ),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: const Color(0xFFB45309),
                              width: 2,
                            ),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x66000000),
                                blurRadius: 14,
                                offset: Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.workspace_premium_rounded,
                                color: Color(0xFFB45309),
                                size: 22,
                              ),
                              const SizedBox(width: 8),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'KEEPSAKE UNLOCKED: ${chapter.keepsakeName.toUpperCase()}',
                                    style: const TextStyle(
                                      color: Color(0xFF78350F),
                                      fontFamily: 'Lilita One',
                                      fontSize: 13,
                                    ),
                                  ),
                                  Text(
                                    chapter.keepsakeDescription,
                                    style: const TextStyle(
                                      color: Color(0xFF92400E),
                                      fontFamily: 'Fredoka',
                                      fontWeight: FontWeight.w600,
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                      // Walkthrough-style Mascot + Parchment Subtitle Banner
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 820),
                        child: Stack(
                          clipBehavior: Clip.none,
                          alignment: Alignment.bottomLeft,
                          children: [
                            // Main Wooden/Parchment Speech Card
                            Container(
                              margin: const EdgeInsets.only(left: 72, top: 20),
                              padding: const EdgeInsets.fromLTRB(
                                96,
                                18,
                                22,
                                18,
                              ),
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [
                                    Color(0xFFFFFBEB),
                                    Color(0xFFFEF3C7),
                                    Color(0xFFFDE68A),
                                  ],
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                ),
                                borderRadius: BorderRadius.circular(26),
                                border: Border.all(
                                  color: const Color(0xFF78350F),
                                  width: 4.0,
                                ),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Color(0xCC000000),
                                    blurRadius: 26,
                                    offset: Offset(0, 10),
                                  ),
                                  BoxShadow(
                                    color: Color(0x66FBBF24),
                                    blurRadius: 16,
                                    spreadRadius: 1,
                                  ),
                                ],
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Header: Speaker Badge + Slide Counter + Voice + Skip
                                  Row(
                                    children: [
                                      Flexible(
                                        child: FittedBox(
                                          fit: BoxFit.scaleDown,
                                          alignment: Alignment.centerLeft,
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 12,
                                              vertical: 5,
                                            ),
                                            decoration: BoxDecoration(
                                              gradient: const LinearGradient(
                                                colors: [
                                                  Color(0xFF0F766E),
                                                  Color(0xFF115E59),
                                                ],
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                              border: Border.all(
                                                color: const Color(0xFFFBBF24),
                                                width: 1.8,
                                              ),
                                            ),
                                            child: Text(
                                              line.speaker.toUpperCase(),
                                              maxLines: 1,
                                              style: const TextStyle(
                                                color: Color(0xFFFEF08A),
                                                fontFamily: 'Lilita One',
                                                fontSize: 15,
                                                letterSpacing: 0.7,
                                                decoration: TextDecoration.none,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 3,
                                        ),
                                        decoration: BoxDecoration(
                                          color: const Color(0x26B45309),
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
                                        ),
                                        child: Text(
                                          'SLIDE ${_lineIndex + 1} / ${_lines.length}',
                                          style: const TextStyle(
                                            color: Color(0xFF78350F),
                                            fontFamily: 'Lilita One',
                                            fontSize: 11.5,
                                            decoration: TextDecoration.none,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      HoverScale(
                                        scale: 1.08,
                                        onTap: () {
                                          setState(() {
                                            WizardVoiceService
                                                    .instance
                                                    .enabled =
                                                !WizardVoiceService
                                                    .instance
                                                    .enabled;
                                            if (WizardVoiceService
                                                .instance
                                                .enabled) {
                                              _startLine();
                                            } else {
                                              WizardVoiceService.instance
                                                  .stop();
                                            }
                                          });
                                        },
                                        tooltip: WizardVoiceService
                                                .instance
                                                .enabled
                                            ? 'Mute Narration'
                                            : 'Read Aloud',
                                        child: Container(
                                          padding: const EdgeInsets.all(5),
                                          decoration: BoxDecoration(
                                            color: WizardVoiceService
                                                    .instance
                                                    .enabled
                                                ? const Color(0x33D97706)
                                                : const Color(0x2678350F),
                                            borderRadius: BorderRadius.circular(
                                              10,
                                            ),
                                            border: Border.all(
                                              color: const Color(0x8078350F),
                                              width: 1.3,
                                            ),
                                          ),
                                          child: Icon(
                                            WizardVoiceService.instance.enabled
                                                ? Icons.volume_up_rounded
                                                : Icons.volume_off_rounded,
                                            size: 16,
                                            color: const Color(0xFF78350F),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      HoverScale(
                                        scale: 1.08,
                                        onTap: _close,
                                        tooltip: 'Skip Story',
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 5,
                                          ),
                                          decoration: BoxDecoration(
                                            color: const Color(0x2678350F),
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                            border: Border.all(
                                              color: const Color(0x8078350F),
                                              width: 1.3,
                                            ),
                                          ),
                                          child: const Text(
                                            'SKIP',
                                            style: TextStyle(
                                              color: Color(0xFF78350F),
                                              fontFamily: 'Lilita One',
                                              fontSize: 12.5,
                                              letterSpacing: 0.7,
                                              decoration: TextDecoration.none,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),

                                  // Immersive Subtitle + Action CTA
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: [
                                      Expanded(
                                        child: _hasStarted
                                            ? _buildImmersiveSubtitle(
                                                line.text,
                                                baseStyle: const TextStyle(
                                                  color: Color(0xFF3B1404),
                                                  fontFamily: 'Fredoka',
                                                  fontWeight: FontWeight.w700,
                                                  fontSize: 16.5,
                                                  height: 1.35,
                                                  decoration:
                                                      TextDecoration.none,
                                                ),
                                              )
                                            : Text(
                                                'Press START to begin ${chapter.title} with voice narration!',
                                                style: const TextStyle(
                                                  color: Color(0xFF3B1404),
                                                  fontFamily: 'Fredoka',
                                                  fontWeight: FontWeight.w700,
                                                  fontSize: 16.5,
                                                  height: 1.35,
                                                  decoration:
                                                      TextDecoration.none,
                                                ),
                                              ),
                                      ),
                                      const SizedBox(width: 16),
                                      HoverScale(
                                        scale: _isReading ? 1.0 : 1.06,
                                        onTap: _isReading ? null : _advance,
                                        child: Opacity(
                                          opacity: _isReading ? 0.52 : 1.0,
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 20,
                                              vertical: 10,
                                            ),
                                            decoration: BoxDecoration(
                                              gradient: LinearGradient(
                                                colors: _isReading
                                                    ? const [
                                                        Color(0xFF9CA3AF),
                                                        Color(0xFF6B7280),
                                                      ]
                                                    : const [
                                                        Color(0xFF34D399),
                                                        Color(0xFF059669),
                                                      ],
                                                begin: Alignment.topCenter,
                                                end: Alignment.bottomCenter,
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(18),
                                              border: Border.all(
                                                color: _isReading
                                                    ? const Color(0xFFD1D5DB)
                                                    : const Color(0xFFFEF08A),
                                                width: 2.2,
                                              ),
                                              boxShadow: _isReading
                                                  ? null
                                                  : const [
                                                      BoxShadow(
                                                        color: Color(
                                                          0x66064E3B,
                                                        ),
                                                        blurRadius: 10,
                                                        offset: Offset(0, 4),
                                                      ),
                                                    ],
                                            ),
                                            child: Text(
                                              !_hasStarted
                                                  ? 'START'
                                                  : (_isReading
                                                        ? 'LISTENING...'
                                                        : (isLastLine
                                                              ? (widget.isOutro
                                                                    ? 'CONTINUE'
                                                                    : 'BEGIN!')
                                                              : 'NEXT')),
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontFamily: 'Lilita One',
                                                fontSize: 15.5,
                                                letterSpacing: 0.8,
                                                decoration: TextDecoration.none,
                                                shadows: [
                                                  Shadow(
                                                    color: Color(0x80000000),
                                                    offset: Offset(0, 1.5),
                                                    blurRadius: 2,
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),

                            // Floating Mascot overlapping left side of the card
                            Positioned(
                              left: -4,
                              bottom: -8,
                              child: IgnorePointer(
                                child: AnimatedBuilder(
                                  animation: _portraitBobController,
                                  builder: (context, child) {
                                    final t = Curves.easeInOut.transform(
                                      _portraitBobController.value,
                                    );
                                    return Transform.translate(
                                      offset: Offset(0, -5 * t),
                                      child: child,
                                    );
                                  },
                                  child: Transform.flip(
                                    flipX: line.isWizard,
                                    child: Image.asset(
                                      line.portraitAsset,
                                      width: 158,
                                      height: 174,
                                      fit: BoxFit.contain,
                                      filterQuality: FilterQuality.high,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
