import 'package:flutter/material.dart';
import '../../models/friend_visit_model.dart';
import '../../services/audio_service.dart';
import '../../services/social_service.dart';
import '../../state/game_controller.dart';
import '../common/generic_modal.dart';
import '../common/hover_scale.dart';

class RankingDialog extends StatefulWidget {
  final GameController? game;
  final Function(MockFriend friend)? onVisitFriend;

  const RankingDialog({
    super.key,
    this.game,
    this.onVisitFriend,
  });

  @override
  State<RankingDialog> createState() => _RankingDialogState();
}

class _RankingDialogState extends State<RankingDialog> {
  List<GlobalLeaderboardEntry> _entries = const [];
  bool _isLoading = true;
  bool _isVisiting = false;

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

  Future<void> _handleViewIsland(GlobalLeaderboardEntry entry) async {
    if (_isVisiting || widget.onVisitFriend == null) return;
    SoundManager.instance.playClick();
    setState(() => _isVisiting = true);
    try {
      final preview = PlayerSearchPreview(
        userId: entry.userId,
        username: entry.username,
        level: entry.level,
        buildingsCount: entry.buildingsCount,
        avatarUrl: entry.avatarUrl,
      );
      final friend =
          await SocialService.instance.fetchPlayerIslandForVisit(preview);
      if (!mounted) return;
      setState(() => _isVisiting = false);
      widget.onVisitFriend!(friend);
    } catch (_) {
      if (mounted) {
        setState(() => _isVisiting = false);
      }
    }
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

  Color? _auraGlowColorForRank(int rank) {
    switch (rank) {
      case 1:
        return const Color(0xFFF59E0B);
      case 2:
        return const Color(0xFF38BDF8);
      case 3:
        return const Color(0xFFEA580C);
      default:
        return null;
    }
  }

  Widget _buildRankBadge(int rank) {
    final badgeAsset = _badgeAssetForRank(rank);
    final auraColor = _auraGlowColorForRank(rank);
    if (badgeAsset != null) {
      return Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [
            if (auraColor != null)
              BoxShadow(
                color: auraColor.withValues(alpha: rank == 1 ? 0.65 : 0.45),
                blurRadius: rank == 1 ? 14 : 10,
                spreadRadius: rank == 1 ? 2 : 1,
              ),
          ],
        ),
        child: Image.asset(
          badgeAsset,
          width: 48,
          height: 48,
          fit: BoxFit.contain,
          filterQuality: FilterQuality.high,
        ),
      );
    }

    return Container(
      width: 36,
      height: 36,
      margin: const EdgeInsets.symmetric(horizontal: 6),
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
            fontSize: 14,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
    );
  }

  Widget _buildAvatar(String username, String? avatarUrl, int rank) {
    final auraColor = _auraGlowColorForRank(rank);
    final initial =
        username.trim().isNotEmpty ? username.trim()[0].toUpperCase() : 'K';
    final fallback = Center(
      child: Text(
        initial,
        style: const TextStyle(
          color: Color(0xFFFEF08A),
          fontFamily: 'Lilita One',
          fontSize: 16,
        ),
      ),
    );
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: auraColor ?? const Color(0xFFF59E0B),
          width: rank <= 3 ? 2.4 : 1.8,
        ),
        color: const Color(0xFF381503),
        boxShadow: [
          if (auraColor != null)
            BoxShadow(
              color: auraColor.withValues(alpha: rank == 1 ? 0.55 : 0.35),
              blurRadius: rank == 1 ? 10 : 6,
              spreadRadius: rank == 1 ? 1.5 : 0.5,
            ),
        ],
      ),
      child: avatarUrl != null && avatarUrl.isNotEmpty
          ? ClipOval(
              child: Image.network(
                avatarUrl,
                width: 40,
                height: 40,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => fallback,
              ),
            )
          : fallback,
    );
  }

  BoxDecoration _cardDecorationForEntry(GlobalLeaderboardEntry entry) {
    switch (entry.rank) {
      case 1:
        return BoxDecoration(
          gradient: const LinearGradient(
            colors: [
              Color(0xFFFFFBEB),
              Color(0xFFFEF08A),
              Color(0xFFFDE047),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFF59E0B), width: 2.6),
          boxShadow: const [
            BoxShadow(
              color: Color(0xAAF59E0B),
              blurRadius: 16,
              spreadRadius: 2,
              offset: Offset(0, 2),
            ),
            BoxShadow(
              color: Color(0x66FACC15),
              blurRadius: 8,
              spreadRadius: 1,
            ),
          ],
        );
      case 2:
        return BoxDecoration(
          gradient: const LinearGradient(
            colors: [
              Color(0xFFF8FAFC),
              Color(0xFFE0F2FE),
              Color(0xFFBAE6FD),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFF38BDF8), width: 2.2),
          boxShadow: const [
            BoxShadow(
              color: Color(0x8038BDF8),
              blurRadius: 12,
              spreadRadius: 1.5,
              offset: Offset(0, 2),
            ),
          ],
        );
      case 3:
        return BoxDecoration(
          gradient: const LinearGradient(
            colors: [
              Color(0xFFFFF7ED),
              Color(0xFFFFEDD5),
              Color(0xFFFED7AA),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFEA580C), width: 2.0),
          boxShadow: const [
            BoxShadow(
              color: Color(0x66EA580C),
              blurRadius: 9,
              spreadRadius: 1,
              offset: Offset(0, 2),
            ),
          ],
        );
      default:
        return BoxDecoration(
          gradient: entry.isYou
              ? const LinearGradient(
                  colors: [Color(0xFFFEF3C7), Color(0xFFFDE68A)],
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
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return GenericModal(
      title: 'GLOBAL LEADERBOARD',
      maxWidth: 960,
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
                    vertical: 6,
                    horizontal: 8,
                  ),
                  itemCount: _entries.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 9),
                  itemBuilder: (context, index) {
                    final entry = _entries[index];
                    final canViewIsland = !entry.isYou &&
                        entry.userId.isNotEmpty &&
                        entry.userId != 'local_player' &&
                        widget.onVisitFriend != null;

                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: _cardDecorationForEntry(entry),
                      child: Row(
                        children: [
                          _buildRankBadge(entry.rank),
                          const SizedBox(width: 10),
                          _buildAvatar(
                            entry.username,
                            entry.avatarUrl,
                            entry.rank,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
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
                                          fontSize: 15,
                                          fontWeight: FontWeight.w900,
                                        ),
                                      ),
                                    ),
                                    if (entry.isYou) ...[
                                      const SizedBox(width: 6),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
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
                                            fontSize: 9.5,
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
                                    fontSize: 11.5,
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
                          if (canViewIsland) ...[
                            const SizedBox(width: 8),
                            HoverScale(
                              scale: 1.06,
                              onTap: _isVisiting
                                  ? null
                                  : () => _handleViewIsland(entry),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [
                                      Color(0xFF0EA5E9),
                                      Color(0xFF0284C7),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: const Color(0xFFBAE6FD),
                                  ),
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.flight_takeoff_rounded,
                                      size: 13,
                                      color: Colors.white,
                                    ),
                                    SizedBox(width: 4),
                                    Text(
                                      'VIEW ISLAND',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontFamily: 'Lilita One',
                                        fontSize: 10.5,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    );
                  },
                ),
    );
  }
}
