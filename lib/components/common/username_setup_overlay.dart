import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../services/audio_service.dart';
import '../../services/cloud_save_service.dart';
import '../world/settings_dialog.dart';
import 'hover_scale.dart';

class UsernameSetupOverlay extends StatefulWidget {
  final ValueChanged<String> onConfirmUsername;
  final Future<String?> Function()? onLoginExistingAccount;

  const UsernameSetupOverlay({
    super.key,
    required this.onConfirmUsername,
    this.onLoginExistingAccount,
  });

  @override
  State<UsernameSetupOverlay> createState() => _UsernameSetupOverlayState();
}

class _UsernameSetupOverlayState extends State<UsernameSetupOverlay>
    with SingleTickerProviderStateMixin {
  final TextEditingController _controller = TextEditingController();
  late final AnimationController _bobController;
  final Random _rng = Random();
  late List<String> _suggestedIgns;
  String? _errorText;
  bool _isChecking = false;

  static const List<String> _ignPrefixes = [
    'Paw',
    'Pup',
    'Bark',
    'Luna',
    'Sunny',
    'Astro',
    'Nova',
    'Milo',
    'Coco',
    'Kai',
    'Rex',
    'Zoe',
  ];

  static const List<String> _ignSuffixes = [
    'Hero',
    'Ace',
    'Star',
    'Pug',
    'Wolf',
    'King',
    'Dash',
    'Pro',
    'Fox',
    'Lord',
  ];

  String _generateIgn() {
    final prefix = _ignPrefixes[_rng.nextInt(_ignPrefixes.length)];
    final suffix = _ignSuffixes[_rng.nextInt(_ignSuffixes.length)];
    final num = _rng.nextInt(90) + 10;
    final candidate = '$prefix$suffix$num';
    if (candidate.length <= 12) return candidate;
    return '$prefix$suffix'.substring(0, min(12, '$prefix$suffix'.length));
  }

  List<String> _generateSuggestions() {
    final set = <String>{};
    while (set.length < 3) {
      set.add(_generateIgn());
    }
    return set.toList();
  }

  void _rollRandomIgn() {
    SoundManager.instance.playClick();
    final next = _generateIgn();
    setState(() {
      _controller.text = next;
      _controller.selection = TextSelection.collapsed(offset: next.length);
      _errorText = null;
      _suggestedIgns = _generateSuggestions();
    });
  }

  void _pickSuggestedIgn(String ign) {
    SoundManager.instance.playClick();
    setState(() {
      _controller.text = ign;
      _controller.selection = TextSelection.collapsed(offset: ign.length);
      _errorText = null;
    });
  }

  @override
  void initState() {
    super.initState();
    _suggestedIgns = _generateSuggestions();
    _bobController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    _bobController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isChecking) return;
    final name = _controller.text.trim();
    if (RegExp(r'\s').hasMatch(name)) {
      setState(() => _errorText = 'Username cannot contain spaces.');
      return;
    }
    if (name.length < 2) {
      setState(() => _errorText = 'Please enter at least 2 characters.');
      return;
    }
    if (name.length > 12) {
      setState(() => _errorText = 'Keep your name under 12 characters.');
      return;
    }

    setState(() {
      _isChecking = true;
      _errorText = null;
    });
    final error = await CloudSaveService.instance.checkUsernameAvailability(name);
    if (!mounted) return;
    setState(() => _isChecking = false);

    if (error != null) {
      setState(() => _errorText = error);
      return;
    }
    widget.onConfirmUsername(name);
  }

  Future<void> _handleExistingLogin() async {
    if (_isChecking || widget.onLoginExistingAccount == null) return;
    if (!CloudSaveService.instance.isAvailable) {
      setState(() {
        _errorText =
            'Google Cloud Save requires SUPABASE_URL and SUPABASE_ANON_KEY to be configured.';
      });
      return;
    }
    setState(() {
      _isChecking = true;
      _errorText = null;
    });
    final msg = await widget.onLoginExistingAccount!();
    if (!mounted) return;
    setState(() {
      _isChecking = false;
      if (msg != null) _errorText = msg;
    });
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final isCompact = media.size.height < 520 || media.size.width < 640;

    return Material(
      type: MaterialType.transparency,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => FocusScope.of(context).unfocus(),
        child: AnimatedPadding(
          duration: const Duration(milliseconds: 180),
          padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
          child: Container(
            color: Colors.black.withValues(alpha: 0.78),
            alignment: Alignment.center,
            padding: EdgeInsets.symmetric(
              horizontal: isCompact ? 12 : 20,
              vertical: isCompact ? 10 : 20,
            ),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.9, end: 1.0),
              duration: const Duration(milliseconds: 340),
              curve: Curves.easeOutBack,
              builder: (context, scale, child) =>
                  Transform.scale(scale: scale, child: child),
              child: SafeArea(
                child: media.viewInsets.bottom > 0
                    ? SingleChildScrollView(
                        child: _buildModalContent(isCompact),
                      )
                    : FittedBox(
                        fit: BoxFit.scaleDown,
                        child: _buildModalContent(isCompact),
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildModalContent(bool isCompact) {
    return ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: isCompact ? 480 : 540,
                  ),
                  child: Stack(
                    clipBehavior: Clip.none,
                    alignment: Alignment.topCenter,
                    children: [
                      // Main Wooden/Parchment Card
                      Container(
                        margin: EdgeInsets.only(top: isCompact ? 50 : 86),
                        padding: EdgeInsets.fromLTRB(
                          isCompact ? 20 : 30,
                          isCompact ? 58 : 102,
                          isCompact ? 20 : 30,
                          isCompact ? 16 : 26,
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
                          borderRadius: BorderRadius.circular(isCompact ? 22 : 30),
                          border: Border.all(
                              color: const Color(0xFF78350F),
                              width: isCompact ? 3.5 : 4.5),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0xCC000000),
                              blurRadius: 36,
                              offset: Offset(0, 16),
                            ),
                            BoxShadow(
                              color: Color(0x66FBBF24),
                              blurRadius: 24,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Title Ribbon
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: isCompact ? 16 : 22,
                                vertical: isCompact ? 6 : 8,
                              ),
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [
                                    Color(0xFF0F766E),
                                    Color(0xFF115E59),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                    color: const Color(0xFFFBBF24), width: 2.2),
                              ),
                              child: Text(
                                'NAME YOUR KEEPER',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: const Color(0xFFFEF08A),
                                  fontFamily: 'Lilita One',
                                  fontSize: isCompact ? 18 : 22,
                                  letterSpacing: 0.9,
                                  decoration: TextDecoration.none,
                                ),
                              ),
                            ),
                            SizedBox(height: isCompact ? 8 : 14),

                            Text(
                              'Welcome to Dogtopia! Enter your game username so we can save your island progress automatically on this device.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: const Color(0xFF3B1404),
                                fontFamily: 'Fredoka',
                                fontWeight: FontWeight.w700,
                                fontSize: isCompact ? 13.5 : 16,
                                height: 1.32,
                                decoration: TextDecoration.none,
                              ),
                            ),
                            SizedBox(height: isCompact ? 10 : 18),

                          // Username TextField
                          TextField(
                            controller: _controller,
                            autofocus: true,
                            maxLength: 12,
                            inputFormatters: [
                              FilteringTextInputFormatter.deny(RegExp(r'\s')),
                              LengthLimitingTextInputFormatter(12),
                            ],
                            textInputAction: TextInputAction.done,
                            onSubmitted: (_) => _submit(),
                            onChanged: (_) {
                              if (_errorText != null) {
                                setState(() => _errorText = null);
                              }
                            },
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Color(0xFF3B1404),
                              fontFamily: 'Lilita One',
                              fontSize: 20,
                              letterSpacing: 0.6,
                            ),
                            decoration: InputDecoration(
                              counterText: '',
                              hintText: 'Enter your username...',
                              hintStyle: TextStyle(
                                color: const Color(0xFF92400E)
                                    .withValues(alpha: 0.55),
                                fontFamily: 'Fredoka',
                                fontWeight: FontWeight.w600,
                                fontSize: 16,
                              ),
                              filled: true,
                              fillColor: Colors.white,
                              contentPadding: EdgeInsets.symmetric(
                                  horizontal: 18,
                                  vertical: isCompact ? 10 : 14),
                              prefixIcon: const SizedBox(width: 40),
                              suffixIcon: Tooltip(
                                message: 'Randomize IGN',
                                child: IconButton(
                                  onPressed: _isChecking ? null : _rollRandomIgn,
                                  icon: const Icon(
                                    Icons.casino_rounded,
                                    color: Color(0xFFD97706),
                                    size: 24,
                                  ),
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(18),
                                borderSide: const BorderSide(
                                    color: Color(0xFFD97706), width: 2.4),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(18),
                                borderSide: const BorderSide(
                                    color: Color(0xFF0F766E), width: 2.8),
                              ),
                            ),
                          ),

                          SizedBox(height: isCompact ? 8 : 10),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            alignment: WrapAlignment.center,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                'Suggested:',
                                style: TextStyle(
                                  color: const Color(0xFF78350F),
                                  fontFamily: 'Fredoka',
                                  fontWeight: FontWeight.w700,
                                  fontSize: isCompact ? 11.5 : 12.5,
                                  decoration: TextDecoration.none,
                                ),
                              ),
                              for (final ign in _suggestedIgns)
                                HoverScale(
                                  scale: 1.05,
                                  onTap: _isChecking
                                      ? null
                                      : () => _pickSuggestedIgn(ign),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: const Color(0xFFD97706),
                                        width: 1.4,
                                      ),
                                    ),
                                    child: Text(
                                      ign,
                                      style: TextStyle(
                                        color: const Color(0xFF3B1404),
                                        fontFamily: 'Lilita One',
                                        fontSize: isCompact ? 11.5 : 12.5,
                                        decoration: TextDecoration.none,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),

                          if (_errorText != null) ...[
                            const SizedBox(height: 8),
                            Text(
                              _errorText!,
                              style: const TextStyle(
                                color: Color(0xFFDC2626),
                                fontFamily: 'Fredoka',
                                fontWeight: FontWeight.w700,
                                fontSize: 13.5,
                                decoration: TextDecoration.none,
                              ),
                            ),
                          ],
                          SizedBox(height: isCompact ? 10 : 20),

                          // Start CTA + Google Login (matched width)
                          IntrinsicWidth(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                HoverScale(
                                  scale: 1.04,
                                  onTap: _isChecking ? null : _submit,
                                  child: Container(
                                    alignment: Alignment.center,
                                    padding: EdgeInsets.symmetric(
                                        horizontal: 28,
                                        vertical: isCompact ? 10 : 13),
                                    decoration: BoxDecoration(
                                      gradient: const LinearGradient(
                                        colors: [
                                          Color(0xFF34D399),
                                          Color(0xFF059669),
                                        ],
                                        begin: Alignment.topCenter,
                                        end: Alignment.bottomCenter,
                                      ),
                                      borderRadius: BorderRadius.circular(18),
                                      border: Border.all(
                                          color: const Color(0xFFFEF08A),
                                          width: 2.2),
                                      boxShadow: const [
                                        BoxShadow(
                                          color: Color(0x66064E3B),
                                          blurRadius: 10,
                                          offset: Offset(0, 4),
                                        ),
                                      ],
                                    ),
                                    child: Text(
                                      _isChecking
                                          ? 'CHECKING...'
                                          : 'START MY ISLAND',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontFamily: 'Lilita One',
                                        fontSize: 17.5,
                                        letterSpacing: 0.9,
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
                                if (widget.onLoginExistingAccount != null) ...[
                                  SizedBox(height: isCompact ? 8 : 12),
                                  HoverScale(
                                    scale: 1.025,
                                    onTap: _isChecking
                                        ? null
                                        : _handleExistingLogin,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 18, vertical: 11),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(16),
                                        border: Border.all(
                                          color: const Color(0xFFE5E7EB),
                                          width: 1.5,
                                        ),
                                        boxShadow: const [
                                          BoxShadow(
                                            color: Color(0x40000000),
                                            blurRadius: 10,
                                            offset: Offset(0, 4),
                                          ),
                                        ],
                                      ),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          SizedBox(
                                            width: 20,
                                            height: 20,
                                            child: CustomPaint(
                                              painter: GoogleLogoPainter(),
                                            ),
                                          ),
                                          const SizedBox(width: 10),
                                          Flexible(
                                            child: FittedBox(
                                              fit: BoxFit.scaleDown,
                                              child: Text(
                                                CloudSaveService
                                                        .instance
                                                        .isSignedIn
                                                    ? 'Switch Google Account'
                                                    : 'Already have an account? Log in with Google',
                                                maxLines: 1,
                                                style: const TextStyle(
                                                  color: Color(0xFF1F2937),
                                                  fontFamily: 'Fredoka',
                                                  fontWeight: FontWeight.w800,
                                                  fontSize: 13.5,
                                                  letterSpacing: 0.2,
                                                  decoration:
                                                      TextDecoration.none,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Floating Barnaby the Dog Wizard on top
                    Positioned(
                      top: isCompact ? -10 : -20,
                      child: AnimatedBuilder(
                        animation: _bobController,
                        builder: (context, child) {
                          final t =
                              Curves.easeInOut.transform(_bobController.value);
                          return Transform.translate(
                            offset: Offset(0, -6 * t),
                            child: child,
                          );
                        },
                        child: Image.asset(
                          'assets/ui/DogWizard.png',
                          width: isCompact ? 112 : 192,
                          height: isCompact ? 114 : 196,
                          fit: BoxFit.contain,
                          filterQuality: FilterQuality.high,
                        ),
                      ),
                    ),
                  ],
                ),
              );
  }
}
