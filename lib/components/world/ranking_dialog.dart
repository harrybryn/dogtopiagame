import 'package:flutter/material.dart';
import '../../models/friend_visit_model.dart';
import '../../services/audio_service.dart';
import '../../services/social_service.dart';
import '../../state/game_controller.dart';
import '../common/generic_modal.dart';
import '../common/hover_scale.dart';
import '../common/player_avatar_widget.dart';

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

  Widget _buildAvatar(
    String username,
    String? avatarUrl, {
    double size = 40,
    Color borderColor = const Color(0xFFF59E0B),
    double borderWidth = 2.0,
  }) {
    return PlayerAvatarWidget(
      avatarUrl: avatarUrl,
      username: username,
      size: size,
      borderColor: borderColor,
      borderWidth: borderWidth,
    );
  }

  Widget _buildViewIslandButton(
    GlobalLeaderboardEntry entry, {
    bool compact = false,
  }) {
    return HoverScale(
      scale: 1.06,
      onTap: _isVisiting ? null : () => _handleViewIsland(entry),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 8 : 10,
          vertical: compact ? 4 : 6,
        ),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF0EA5E9), Color(0xFF0284C7)],
          ),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFFBAE6FD)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.flight_takeoff_rounded,
              size: compact ? 11 : 13,
              color: Colors.white,
            ),
            const SizedBox(width: 4),
            Text(
              'VIEW ISLAND',
              style: TextStyle(
                color: Colors.white,
                fontFamily: 'Lilita One',
                fontSize: compact ? 9.5 : 10.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLevelBadge(int level, {bool compact = false}) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 10,
        vertical: compact ? 3 : 5,
      ),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFF59E0B), Color(0xFFD97706)],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFFFEF3C7),
          width: 1.2,
        ),
      ),
      child: Text(
        'LV $level',
        style: TextStyle(
          color: Colors.white,
          fontFamily: 'Lilita One',
          fontSize: compact ? 10.5 : 12,
        ),
      ),
    );
  }

  Widget _buildPodiumSpot(
    GlobalLeaderboardEntry entry, {
    required bool isFirst,
    required bool isCompact,
  }) {
    final badgeAsset = _badgeAssetForRank(entry.rank)!;
    final avatarSize = isFirst ? (isCompact ? 40.0 : 64.0) : (isCompact ? 32.0 : 52.0);
    final badgeSize = isFirst ? (isCompact ? 20.0 : 32.0) : (isCompact ? 17.0 : 28.0);
    final canViewIsland = !entry.isYou &&
        entry.userId.isNotEmpty &&
        entry.userId != 'local_player' &&
        widget.onVisitFriend != null;

    return Expanded(
      child: Container(
        margin: EdgeInsets.only(top: isFirst ? 0 : (isCompact ? 6 : 14)),
        padding: EdgeInsets.symmetric(
          horizontal: isCompact ? 5 : 10,
          vertical: isCompact ? 4 : 10,
        ),
        decoration: BoxDecoration(
          gradient: entry.isYou
              ? const LinearGradient(
                  colors: [Color(0xFFFEF3C7), Color(0xFFFDE68A)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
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
                : const Color(0xFFD97706).withValues(alpha: 0.65),
            width: entry.isYou ? 2.2 : 1.5,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: avatarSize + badgeSize * 0.35,
              height: avatarSize + badgeSize * 0.15,
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.center,
                children: [
                  _buildAvatar(
                    entry.username,
                    entry.avatarUrl,
                    size: avatarSize,
                    borderColor: entry.rank == 1
                        ? const Color(0xFFF59E0B)
                        : entry.rank == 2
                            ? const Color(0xFF94A3B8)
                            : const Color(0xFFB45309),
                    borderWidth: isFirst ? 2.6 : 2.0,
                  ),
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Image.asset(
                      badgeAsset,
                      width: badgeSize,
                      height: badgeSize,
                      fit: BoxFit.contain,
                      filterQuality: FilterQuality.high,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: isCompact ? 2 : 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Flexible(
                  child: Text(
                    entry.username,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: const Color(0xFF3B1404),
                      fontFamily: 'Lilita One',
                      fontSize: isFirst ? (isCompact ? 11.0 : 14) : (isCompact ? 10.0 : 13),
                    ),
                  ),
                ),
                if (entry.isYou) ...[
                  const SizedBox(width: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 5,
                      vertical: 1,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFD97706),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Text(
                      'YOU',
                      style: TextStyle(
                        color: Colors.white,
                        fontFamily: 'Lilita One',
                        fontSize: 8.5,
                      ),
                    ),
                  ),
                ],
              ],
            ),
            SizedBox(height: isCompact ? 2 : 3),
            if (isCompact)
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildLevelBadge(entry.level, compact: true),
                    if (canViewIsland) ...[
                      const SizedBox(width: 4),
                      _buildViewIslandButton(entry, compact: true),
                    ],
                  ],
                ),
              )
            else ...[
              _buildLevelBadge(entry.level, compact: true),
              if (canViewIsland) ...[
                const SizedBox(height: 5),
                _buildViewIslandButton(entry, compact: true),
              ],
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildTopThreePodium(
    List<GlobalLeaderboardEntry> top3, {
    required bool isCompact,
  }) {
    final first = top3.isNotEmpty ? top3[0] : null;
    final second = top3.length > 1 ? top3[1] : null;
    final third = top3.length > 2 ? top3[2] : null;

    return Container(
      margin: EdgeInsets.only(bottom: isCompact ? 6 : 8),
      padding: EdgeInsets.symmetric(
        horizontal: isCompact ? 6 : 10,
        vertical: isCompact ? 6 : 8,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFF451A03).withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFFD97706).withValues(alpha: 0.35),
          width: 1.2,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (second != null) ...[
            _buildPodiumSpot(second, isFirst: false, isCompact: isCompact),
            SizedBox(width: isCompact ? 6 : 10),
          ] else
            const Spacer(),
          if (first != null)
            _buildPodiumSpot(first, isFirst: true, isCompact: isCompact),
          if (third != null) ...[
            SizedBox(width: isCompact ? 6 : 10),
            _buildPodiumSpot(third, isFirst: false, isCompact: isCompact),
          ] else
            const Spacer(),
        ],
      ),
    );
  }

  Widget _buildRankRow(
    GlobalLeaderboardEntry entry, {
    bool isPinnedSelf = false,
    bool isCompact = false,
  }) {
    final canViewIsland = !entry.isYou &&
        entry.userId.isNotEmpty &&
        entry.userId != 'local_player' &&
        widget.onVisitFriend != null;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isCompact ? 10 : 14,
        vertical: isCompact ? 5 : 8,
      ),
      decoration: BoxDecoration(
        gradient: (entry.isYou || isPinnedSelf)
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
          color: (entry.isYou || isPinnedSelf)
              ? const Color(0xFFD97706)
              : const Color(0xFFE5D5C2),
          width: (entry.isYou || isPinnedSelf) ? 2.2 : 1.5,
        ),
        boxShadow: isPinnedSelf
            ? const [
                BoxShadow(
                  color: Color(0x3378350F),
                  offset: Offset(0, -2),
                  blurRadius: 8,
                ),
              ]
            : null,
      ),
      child: Row(
        children: [
          Container(
            width: isCompact ? 28 : 34,
            height: isCompact ? 28 : 34,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: (entry.isYou || isPinnedSelf)
                  ? const Color(0xFFD97706)
                  : const Color(0xFF78350F),
              border: Border.all(color: const Color(0xFFFBBF24), width: 1.4),
            ),
            child: Center(
              child: Text(
                '${entry.rank}',
                style: TextStyle(
                  color: Colors.white,
                  fontFamily: 'Lilita One',
                  fontSize: isCompact ? 11.5 : 13.5,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
          SizedBox(width: isCompact ? 8 : 10),
          _buildAvatar(
            entry.username,
            entry.avatarUrl,
            size: isCompact ? 30 : 36,
          ),
          SizedBox(width: isCompact ? 8 : 10),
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
                          fontSize: isCompact ? 12.5 : 14,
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
                          borderRadius: BorderRadius.circular(8),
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
                  style: TextStyle(
                    color: const Color(0xFFB45309),
                    fontFamily: 'Fredoka',
                    fontSize: isCompact ? 10 : 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          _buildLevelBadge(entry.level, compact: isCompact),
          if (canViewIsland) ...[
            const SizedBox(width: 6),
            _buildViewIslandButton(entry, compact: isCompact),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isCompact = MediaQuery.sizeOf(context).height < 520;
    final top3 = _entries.take(3).toList();
    final rest = _entries.length > 3 ? _entries.sublist(3) : <GlobalLeaderboardEntry>[];
    GlobalLeaderboardEntry? myEntry;
    for (final e in _entries) {
      if (e.isYou) {
        myEntry = e;
        break;
      }
    }
    final showPinnedFooter = myEntry != null && myEntry.rank > 3;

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
              : Column(
                  children: [
                    _buildTopThreePodium(top3, isCompact: isCompact),
                    Expanded(
                      child: rest.isEmpty
                          ? const SizedBox.shrink()
                          : ListView.separated(
                              padding: const EdgeInsets.symmetric(
                                vertical: 2,
                                horizontal: 2,
                              ),
                              itemCount: rest.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: 6),
                              itemBuilder: (context, index) => _buildRankRow(
                                rest[index],
                                isCompact: isCompact,
                              ),
                            ),
                    ),
                    if (showPinnedFooter) ...[
                      SizedBox(height: isCompact ? 4 : 6),
                      _buildRankRow(
                        myEntry,
                        isPinnedSelf: true,
                        isCompact: isCompact,
                      ),
                    ],
                  ],
                ),
    );
  }
}
