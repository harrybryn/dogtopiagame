import 'package:flutter/material.dart';
import '../../services/audio_service.dart';
import '../../services/social_service.dart';
import '../../state/game_controller.dart';
import '../common/generic_modal.dart';
import '../common/hover_scale.dart';

class RankingDialog extends StatefulWidget {
  final GameController? game;

  const RankingDialog({super.key, this.game});

  @override
  State<RankingDialog> createState() => _RankingDialogState();
}

class _RankingDialogState extends State<RankingDialog> {
  List<GlobalLeaderboardEntry> _entries = const [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadLeaderboard();
  }

  Future<void> _loadLeaderboard() async {
    setState(() => _isLoading = true);
    final entries =
        await SocialService.instance.fetchGlobalLeaderboard(widget.game);
    if (!mounted) return;
    setState(() {
      _entries = entries;
      _isLoading = false;
    });
  }

  String? _badgeAssetForRank(int rank) {
    switch (rank) {
      case 1:
        return 'assets/ui/Rank1Badge.png';
      case 2:
        return 'assets/ui/Rank2Badge.png';
      case 3:
        return 'assets/ui/Rank3Badge.png';
      default:
        return null;
    }
  }

  Widget _buildRankBadge(int rank) {
    final badgeAsset = _badgeAssetForRank(rank);
    if (badgeAsset != null) {
      return SizedBox(
        width: 42,
        height: 42,
        child: Image.asset(
          badgeAsset,
          width: 42,
          height: 42,
          fit: BoxFit.contain,
          filterQuality: FilterQuality.high,
        ),
      );
    }

    return Container(
      width: 34,
      height: 34,
      margin: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: const Color(0xFF78350F),
        border: Border.all(color: const Color(0xFFD97706), width: 1.5),
      ),
      child: Center(
        child: Text(
          '$rank',
          style: const TextStyle(
            color: Colors.white,
            fontFamily: 'Lilita One',
            fontSize: 13.5,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
    );
  }

  Widget _buildAvatar(String username, String? avatarUrl) {
    final initial =
        username.trim().isNotEmpty ? username.trim()[0].toUpperCase() : 'K';
    final fallback = Center(
      child: Text(
        initial,
        style: const TextStyle(
          color: Color(0xFFFEF08A),
          fontFamily: 'Lilita One',
          fontSize: 15,
        ),
      ),
    );
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFFF59E0B), width: 1.8),
        color: const Color(0xFF381503),
      ),
      child: avatarUrl != null && avatarUrl.isNotEmpty
          ? ClipOval(
              child: Image.network(
                avatarUrl,
                width: 36,
                height: 36,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => fallback,
              ),
            )
          : fallback,
    );
  }

  @override
  Widget build(BuildContext context) {
    GlobalLeaderboardEntry? myEntry;
    for (final e in _entries) {
      if (e.isYou) {
        myEntry = e;
        break;
      }
    }

    return GenericModal(
      title: 'GLOBAL LEADERBOARD',
      titleExtra: HoverScale(
        scale: 1.08,
        onTap: _isLoading
            ? null
            : () {
                SoundManager.instance.playClick();
                _loadLeaderboard();
              },
        child: const Icon(
          Icons.refresh_rounded,
          color: Color(0xFF3B1404),
          size: 20,
        ),
      ),
      onClose: () {
        SoundManager.instance.playClick();
        Navigator.of(context).pop();
      },
      child: Column(
        children: [
          if (myEntry != null && !_isLoading)
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                color: const Color(0xFF451A03),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFF59E0B), width: 1.5),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.emoji_events_rounded,
                    color: Color(0xFFFBBF24),
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Your Global Rank: #${myEntry.rank} · Lv.${myEntry.level} · ${myEntry.buildingsCount} Buildings',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFFFEF3C7),
                        fontFamily: 'Lilita One',
                        fontSize: 12.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: Color(0xFFD97706)),
                  )
                : _entries.isEmpty
                    ? const Center(
                        child: Text(
                          'No trainers ranked yet!',
                          style: TextStyle(
                            color: Color(0xFF78350F),
                            fontFamily: 'Fredoka',
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.symmetric(
                          vertical: 2,
                          horizontal: 2,
                        ),
                        itemCount: _entries.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 6),
                        itemBuilder: (context, index) {
                          final entry = _entries[index];
                          final isTop3 = entry.rank <= 3;

                          return Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              gradient: entry.isYou
                                  ? const LinearGradient(
                                      colors: [
                                        Color(0xFFFEF3C7),
                                        Color(0xFFFDE68A),
                                      ],
                                    )
                                  : isTop3
                                      ? const LinearGradient(
                                          colors: [
                                            Color(0xFFFFFBEB),
                                            Color(0xFFFEF3C7),
                                          ],
                                        )
                                      : const LinearGradient(
                                          colors: [
                                            Color(0xFFFFFFFF),
                                            Color(0xFFFFFBF2),
                                            Color(0xFFFAECD5),
                                          ],
                                          begin: Alignment.topCenter,
                                          end: Alignment.bottomCenter,
                                        ),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: entry.isYou
                                    ? const Color(0xFFD97706)
                                    : isTop3
                                        ? const Color(0xFFF59E0B)
                                        : const Color(0xFFE5D5C2),
                                width: entry.isYou ? 2.2 : 1.5,
                              ),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x1878350F),
                                  offset: Offset(0, 2),
                                  blurRadius: 4,
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                _buildRankBadge(entry.rank),
                                const SizedBox(width: 8),
                                _buildAvatar(entry.username, entry.avatarUrl),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Row(
                                        children: [
                                          Flexible(
                                            child: Text(
                                              entry.username,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                color: entry.isYou
                                                    ? const Color(0xFF92400E)
                                                    : const Color(0xFF3B1404),
                                                fontFamily: 'Lilita One',
                                                fontSize: 14,
                                                fontWeight: FontWeight.w900,
                                              ),
                                            ),
                                          ),
                                          if (entry.isYou) ...[
                                            const SizedBox(width: 6),
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 6,
                                                vertical: 1.5,
                                              ),
                                              decoration: BoxDecoration(
                                                color: const Color(0xFFD97706),
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                              ),
                                              child: const Text(
                                                'YOU',
                                                style: TextStyle(
                                                  color: Colors.white,
                                                  fontFamily: 'Lilita One',
                                                  fontSize: 9,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                      Text(
                                        '${entry.buildingsCount} Buildings Placed',
                                        style: const TextStyle(
                                          color: Color(0xFFB45309),
                                          fontFamily: 'Fredoka',
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(
                                      colors: [
                                        Color(0xFFF59E0B),
                                        Color(0xFFD97706),
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: const Color(0xFFFEF3C7),
                                      width: 1.2,
                                    ),
                                  ),
                                  child: Text(
                                    'LV ${entry.level}',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontFamily: 'Lilita One',
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
