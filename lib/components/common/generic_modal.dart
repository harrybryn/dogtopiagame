import 'dart:math';
import 'package:flutter/material.dart';
import '../../services/audio_service.dart';

class GenericModal extends StatelessWidget {
  final String title;
  final Widget? titleExtra;
  final Widget child;
  final VoidCallback onClose;
  final double maxWidth;
  final bool highlightClose;

  /// Wrap the body in a vertical scroll view. Use this for fixed-height
  /// content that could overflow on short screens.
  final bool scrollable;

  const GenericModal({
    super.key,
    required this.title,
    required this.onClose,
    required this.child,
    this.titleExtra,
    this.maxWidth = 720,
    this.highlightClose = false,
    this.scrollable = false,
  });

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.sizeOf(context);
    final isCompact = screenSize.height < 520;
    final double fixedMaxWidth = max(760.0, maxWidth);
    const double nativeAspect = 1402.0 / 1122.0;

    final maxAllowedW =
        (screenSize.width - (isCompact ? 20 : 32)).clamp(280.0, fixedMaxWidth);
    final maxAllowedH = screenSize.height * (isCompact ? 0.94 : 0.90);

    // Maintain native GenericModal.png aspect ratio (1402 : 1122) across all
    // dialogs so every GenericModal shares the exact same size and proportions.
    double modalW = maxAllowedW;
    double modalH = modalW / nativeAspect;
    if (modalH > maxAllowedH) {
      modalH = maxAllowedH;
      modalW = min(maxAllowedW, modalH * nativeAspect);
    }

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.symmetric(
        horizontal: isCompact ? 10 : 16,
        vertical: isCompact ? 6 : 16,
      ),
      child: Center(
        child: SizedBox(
          width: modalW,
          height: modalH,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              // ── Background frame (Handcrafted GenericModal.png) ──
              Positioned.fill(
                child: Image.asset(
                  'assets/ui/GenericModal.png',
                  fit: BoxFit.fill,
                  filterQuality: FilterQuality.high,
                ),
              ),

              // Title placed inside the top wooden banner
              Positioned(
                left: modalW * 0.20,
                right: modalW * 0.20,
                top: modalH * 0.065,
                height: modalH * 0.145,
                child: Center(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(
                          title,
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: 'Lilita One',
                            fontSize: (modalW * 0.038).clamp(15.0, 24.0),
                            fontWeight: FontWeight.w900,
                            color: const Color(0xFF3B1404),
                            letterSpacing: 0.8,
                            shadows: const [
                              Shadow(
                                color: Color(0xF2FFFFFF),
                                offset: Offset(0, 1.5),
                                blurRadius: 1,
                              ),
                              Shadow(
                                color: Color(0x40000000),
                                offset: Offset(0, -0.5),
                                blurRadius: 1,
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (titleExtra != null) ...[
                        const SizedBox(width: 8),
                        titleExtra!,
                      ],
                    ],
                  ),
                ),
              ),

              // Inner content area inside the parchment frame — pixel-matched to GenericModal.png
              Positioned(
                left: modalW * 0.105,
                right: modalW * 0.105,
                top: modalH * 0.238,
                bottom: modalH * 0.148,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: (modalW * 0.012).clamp(6.0, 10.0),
                      vertical: (modalH * 0.014).clamp(6.0, 10.0),
                    ),
                    child: scrollable
                        ? LayoutBuilder(
                            builder: (context, constraints) => FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.topCenter,
                              child: SizedBox(
                                width: constraints.maxWidth,
                                child: child,
                              ),
                            ),
                          )
                        : child,
                  ),
                ),
              ),

              // Close (X) Button placed last in Stack so it is always on top of content
              Positioned(
                left: modalW * 0.815,
                top: modalH * 0.068,
                width: modalW * 0.11,
                height: modalW * 0.11,
                child: MouseRegion(
                  cursor: SystemMouseCursors.click,
                  onEnter: (_) => SoundManager.instance.playHover(),
                  child: Material(
                    type: MaterialType.transparency,
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () {
                        SoundManager.instance.playClick();
                        onClose();
                      },
                      child: const SizedBox.expand(),
                    ),
                  ),
                ),
              ),

              if (highlightClose) ...[
                if ((screenSize.width - modalW) / 2 >= 50)
                  Positioned(
                    left: modalW * (0.815 + 0.11) + 6,
                    top: modalH * 0.068 + (modalW * 0.11 - 72) / 2,
                    child: const _BouncingExitArrow(horizontal: true),
                  )
                else
                  Positioned(
                    left: modalW * 0.815 + (modalW * 0.11 - 72) / 2,
                    top: modalH * 0.068 - 72 - 4,
                    child: const _BouncingExitArrow(horizontal: false),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _BouncingExitArrow extends StatefulWidget {
  final bool horizontal;

  const _BouncingExitArrow({required this.horizontal});

  @override
  State<_BouncingExitArrow> createState() => _BouncingExitArrowState();
}

class _BouncingExitArrowState extends State<_BouncingExitArrow>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final t = Curves.easeInOut.transform(_controller.value);
          return Transform.translate(
            offset: widget.horizontal ? Offset(12 * t, 0) : Offset(0, -12 * t),
            child: child,
          );
        },
        child: Transform.rotate(
          angle: widget.horizontal ? pi / 2 : 0.0,
          child: Image.asset(
            'assets/ui/GenericArrow.png',
            width: 72,
            height: 72,
            fit: BoxFit.contain,
            filterQuality: FilterQuality.high,
          ),
        ),
      ),
    );
  }
}
