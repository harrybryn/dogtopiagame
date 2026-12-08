import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';

/// Displays a player's profile picture from either a base64 `data:image/...`
/// string or an `http(s)://` URL, falling back to an initial-letter badge
/// (or transparent when [transparentWhenEmpty] is true for frames that have
/// their own built-in silhouette).
class PlayerAvatarWidget extends StatelessWidget {
  final String? avatarUrl;
  final String username;
  final double size;
  final Color borderColor;
  final double borderWidth;
  final bool transparentWhenEmpty;

  const PlayerAvatarWidget({
    super.key,
    required this.avatarUrl,
    required this.username,
    this.size = 40,
    this.borderColor = const Color(0xFFF59E0B),
    this.borderWidth = 1.8,
    this.transparentWhenEmpty = false,
  });

  static Uint8List? tryDecodeDataUri(String? raw) {
    if (raw == null || !raw.startsWith('data:image/')) return null;
    final commaIdx = raw.indexOf(',');
    if (commaIdx == -1 || commaIdx + 1 >= raw.length) return null;
    try {
      return base64Decode(raw.substring(commaIdx + 1));
    } catch (_) {
      return null;
    }
  }

  Widget _buildFallback() {
    if (transparentWhenEmpty) {
      return const SizedBox.shrink();
    }
    final initial =
        username.trim().isNotEmpty ? username.trim()[0].toUpperCase() : 'K';
    return Center(
      child: Text(
        initial,
        style: TextStyle(
          color: const Color(0xFFFEF08A),
          fontFamily: 'Lilita One',
          fontSize: size * 0.42,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final trimmed = avatarUrl?.trim() ?? '';
    final memoryBytes = tryDecodeDataUri(trimmed);

    Widget inner;
    if (memoryBytes != null) {
      inner = Image.memory(
        memoryBytes,
        width: size,
        height: size,
        fit: BoxFit.cover,
        gaplessPlayback: true,
        errorBuilder: (_, __, ___) => _buildFallback(),
      );
    } else if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      inner = Image.network(
        trimmed,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _buildFallback(),
      );
    } else {
      inner = _buildFallback();
    }

    if (transparentWhenEmpty) {
      return SizedBox(
        width: size,
        height: size,
        child: ClipOval(child: inner),
      );
    }

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: borderColor, width: borderWidth),
        color: const Color(0xFF381503),
      ),
      child: ClipOval(child: inner),
    );
  }
}
