import 'package:flutter/material.dart';
import '../../models/story_model.dart';
import '../../services/audio_service.dart';
import '../../state/game_controller.dart';
import '../common/generic_modal.dart';
import '../common/hover_scale.dart';

class StoryJournalDialog extends StatefulWidget {
  final GameController game;
  final void Function(StoryObjective objective)? onGoToObjective;

  const StoryJournalDialog({
    super.key,
    required this.game,
    this.onGoToObjective,
  });

  @override
  State<StoryJournalDialog> createState() => _StoryJournalDialogState();
}

class _StoryJournalDialogState extends State<StoryJournalDialog> {
  late int _selectedChapterIndex;

  @override
  void initState() {
    super.initState();
    _selectedChapterIndex = (widget.game.activeStoryChapter.chapterNumber - 1)
        .clamp(0, StoryCatalog.chapters.length - 1);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.game,
      builder: (context, _) {
        final chapters = StoryCatalog.chapters;
        final chapter = chapters[_selectedChapterIndex];
        final isUnlocked = widget.game.isStoryChapterUnlocked(chapter);
        final isCompleted = widget.game.isStoryChapterCompleted(chapter);
        final completedCount = widget.game.completedStoryChaptersCount;

        return GenericModal(
          title: 'STORY JOURNAL',
          onClose: () => Navigator.of(context).pop(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Overall Adventure Progress + Keepsake Medallions
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEF3C7),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: const Color(0xFFD97706),
                    width: 1.5,
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.auto_stories_rounded,
                      color: Color(0xFFB45309),
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'THE SIX PAWS OF HARMONY • $completedCount/${chapters.length} CHAPTERS',
                            style: const TextStyle(
                              color: Color(0xFF78350F),
                              fontFamily: 'Lilita One',
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 4),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: LinearProgressIndicator(
                              value: completedCount / chapters.length,
                              minHeight: 7,
                              backgroundColor: const Color(0xFFE5D3B3),
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                Color(0xFF10B981),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: chapters.map((c) {
                        final done = widget.game.isStoryChapterCompleted(c);
                        return Tooltip(
                          message: done
                              ? '${c.keepsakeName} (Unlocked)'
                              : '${c.keepsakeName} (Locked)',
                          child: Container(
                            width: 22,
                            height: 22,
                            margin: const EdgeInsets.only(left: 4),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: done
                                  ? c.accentColor
                                  : const Color(0xFFE5D3B3),
                              border: Border.all(
                                color: done
                                    ? const Color(0xFF3B1404)
                                    : const Color(0xFFB8A894),
                                width: 1.3,
                              ),
                            ),
                            child: Icon(
                              done ? Icons.pets_rounded : Icons.lock_rounded,
                              size: 12,
                              color: done
                                  ? Colors.white
                                  : const Color(0xFF8C7A66),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),

              // Chapter selector tabs
              SizedBox(
                height: 36,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: chapters.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 6),
                  itemBuilder: (context, index) {
                    final c = chapters[index];
                    final selected = index == _selectedChapterIndex;
                    final chDone = widget.game.isStoryChapterCompleted(c);
                    final chUnlocked = widget.game.isStoryChapterUnlocked(c);
                    final hasClaimable = c.objectives.any(
                      widget.game.isStoryObjectiveReady,
                    );

                    return HoverScale(
                      onTap: () {
                        SoundManager.instance.playClick();
                        setState(() => _selectedChapterIndex = index);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: selected
                              ? c.accentColor
                              : (chUnlocked
                                    ? const Color(0xFFFFFBF2)
                                    : const Color(0xFFE2D9CC)),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: selected
                                ? const Color(0xFF3B1404)
                                : (hasClaimable
                                      ? const Color(0xFF10B981)
                                      : const Color(0xFFD97706)),
                            width: selected ? 2 : 1.3,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              chDone
                                  ? Icons.check_circle_rounded
                                  : (chUnlocked
                                        ? Icons.menu_book_rounded
                                        : Icons.lock_rounded),
                              size: 14,
                              color: selected
                                  ? Colors.white
                                  : (chDone
                                        ? const Color(0xFF059669)
                                        : const Color(0xFF78350F)),
                            ),
                            const SizedBox(width: 5),
                            Text(
                              'Ch.${c.chapterNumber}',
                              style: TextStyle(
                                color: selected
                                    ? Colors.white
                                    : const Color(0xFF3B1404),
                                fontFamily: 'Lilita One',
                                fontSize: 12,
                              ),
                            ),
                            if (hasClaimable && !selected) ...[
                              const SizedBox(width: 4),
                              Container(
                                width: 7,
                                height: 7,
                                decoration: const BoxDecoration(
                                  color: Color(0xFF10B981),
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 8),

              // Selected Chapter Body
              Expanded(
                child: ListView(
                  padding: EdgeInsets.zero,
                  children: [
                    // Scene Banner + Guardian Character + Summary
                    Container(
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFFFFFFF), Color(0xFFFAECD5)],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: chapter.accentColor,
                          width: 1.8,
                        ),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            height: 112,
                            width: double.infinity,
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                Image.asset(
                                  chapter.sceneBackgroundAsset,
                                  fit: BoxFit.cover,
                                ),
                                Container(
                                  decoration: const BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        Color(0x22000000),
                                        Color(0xCC1C0D04),
                                      ],
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                    ),
                                  ),
                                ),
                                Positioned(
                                  left: 12,
                                  right: 12,
                                  bottom: 10,
                                  child: Row(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Container(
                                        width: 56,
                                        height: 56,
                                        padding: const EdgeInsets.all(4),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFFFFBF2),
                                          borderRadius: BorderRadius.circular(
                                            14,
                                          ),
                                          border: Border.all(
                                            color: chapter.accentColor,
                                            width: 2,
                                          ),
                                        ),
                                        child: Image.asset(
                                          chapter.guardianPortraitAsset,
                                          fit: BoxFit.contain,
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Text(
                                              chapter.subtitle.toUpperCase(),
                                              style: TextStyle(
                                                color: chapter.accentColor,
                                                fontFamily: 'Lilita One',
                                                fontSize: 11,
                                              ),
                                            ),
                                            Text(
                                              chapter.title,
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontFamily: 'Lilita One',
                                                fontSize: 17,
                                              ),
                                            ),
                                            Text(
                                              'Guardian: ${chapter.guardianName} (${chapter.guardianBreed})',
                                              style: const TextStyle(
                                                color: Color(0xFFFDE68A),
                                                fontFamily: 'Fredoka',
                                                fontWeight: FontWeight.w600,
                                                fontSize: 11,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      if (isUnlocked)
                                        HoverScale(
                                          onTap: () {
                                            Navigator.of(context).pop();
                                            widget.game.queueStoryCutscene(
                                              chapter,
                                              isOutro: false,
                                              force: true,
                                            );
                                          },
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 10,
                                              vertical: 6,
                                            ),
                                            decoration: BoxDecoration(
                                              color: const Color(0xDD78350F),
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                              border: Border.all(
                                                color: const Color(0xFFFDE68A),
                                              ),
                                            ),
                                            child: const Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Icon(
                                                  Icons.play_arrow_rounded,
                                                  color: Color(0xFFFDE68A),
                                                  size: 16,
                                                ),
                                                SizedBox(width: 3),
                                                Text(
                                                  'SCENE',
                                                  style: TextStyle(
                                                    color: Color(0xFFFDE68A),
                                                    fontFamily: 'Lilita One',
                                                    fontSize: 11,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(12),
                            child: Text(
                              chapter.storySummary,
                              style: const TextStyle(
                                color: Color(0xFF451A03),
                                fontFamily: 'Fredoka',
                                fontWeight: FontWeight.w500,
                                fontSize: 12.5,
                                height: 1.35,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Chapter Objectives
                    ...chapter.objectives.map((obj) {
                      final claimed = widget.game.isStoryObjectiveClaimed(obj);
                      final ready = widget.game.isStoryObjectiveReady(obj);
                      final progress = widget.game.storyObjectiveProgress(obj);

                      return Container(
                        margin: const EdgeInsets.only(bottom: 7),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 9,
                        ),
                        decoration: BoxDecoration(
                          color: claimed
                              ? const Color(0xFFE2D9CC)
                              : const Color(0xFFFFFBF2),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: claimed
                                ? const Color(0xFFB8A894)
                                : (ready
                                      ? const Color(0xFF10B981)
                                      : const Color(0xFFD97706)),
                            width: 1.6,
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    obj.title,
                                    style: TextStyle(
                                      color: claimed
                                          ? const Color(0xFF786B5A)
                                          : const Color(0xFF3B1404),
                                      fontFamily: 'Lilita One',
                                      fontSize: 13.5,
                                      decoration: claimed
                                          ? TextDecoration.lineThrough
                                          : null,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    obj.description,
                                    style: const TextStyle(
                                      color: Color(0xFF78350F),
                                      fontFamily: 'Fredoka',
                                      fontWeight: FontWeight.w500,
                                      fontSize: 11.5,
                                    ),
                                  ),
                                  if (!claimed && !ready && isUnlocked) ...[
                                    const SizedBox(height: 2),
                                    Text(
                                      'Tip: ${obj.howToHint}',
                                      style: const TextStyle(
                                        color: Color(0xFFB45309),
                                        fontFamily: 'Fredoka',
                                        fontWeight: FontWeight.w600,
                                        fontSize: 11,
                                      ),
                                    ),
                                  ],
                                  const SizedBox(height: 4),
                                  Wrap(
                                    spacing: 8,
                                    children: [
                                      if (obj.rewardCoins > 0)
                                        _rewardText(
                                          '+${obj.rewardCoins} Coins',
                                          const Color(0xFFB45309),
                                        ),
                                      if (obj.rewardCrystals > 0)
                                        _rewardText(
                                          '+${obj.rewardCrystals} Diamonds',
                                          const Color(0xFF0284C7),
                                        ),
                                      if (obj.rewardKibble > 0)
                                        _rewardText(
                                          '+${obj.rewardKibble} Kibble',
                                          const Color(0xFFD97706),
                                        ),
                                      if (obj.rewardXp > 0)
                                        _rewardText(
                                          '+${obj.rewardXp} XP',
                                          const Color(0xFF059669),
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 10),
                            if (claimed)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFC7B9A6),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Text(
                                  'CLAIMED',
                                  style: TextStyle(
                                    color: Color(0xFF5C4E3E),
                                    fontFamily: 'Lilita One',
                                    fontSize: 11,
                                  ),
                                ),
                              )
                            else if (ready && isUnlocked)
                              HoverScale(
                                onTap: () =>
                                    widget.game.claimStoryObjective(obj.id),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(
                                      colors: [
                                        Color(0xFF10B981),
                                        Color(0xFF059669),
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: const Text(
                                    'CLAIM',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontFamily: 'Lilita One',
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              )
                            else
                              Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFFEF3C7),
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(
                                        color: const Color(0xFFF59E0B),
                                      ),
                                    ),
                                    child: Text(
                                      isUnlocked
                                          ? '$progress/${obj.targetValue}'
                                          : 'LOCKED',
                                      style: const TextStyle(
                                        color: Color(0xFF78350F),
                                        fontFamily: 'Lilita One',
                                        fontSize: 11,
                                      ),
                                    ),
                                  ),
                                  if (isUnlocked &&
                                      widget.onGoToObjective != null) ...[
                                    const SizedBox(height: 5),
                                    HoverScale(
                                      onTap: () {
                                        Navigator.of(context).pop();
                                        widget.onGoToObjective!(obj);
                                      },
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 9,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          gradient: const LinearGradient(
                                            colors: [
                                              Color(0xFFF59E0B),
                                              Color(0xFFD97706),
                                            ],
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                        ),
                                        child: Text(
                                          '${obj.actionLabel} →',
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontFamily: 'Lilita One',
                                            fontSize: 10.5,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                          ],
                        ),
                      );
                    }),

                    // Chapter Completion Bonus Card
                    Container(
                      margin: const EdgeInsets.only(top: 2),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: isCompleted
                            ? const Color(0xFFD1FAE5)
                            : const Color(0xFFFEF3C7),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: isCompleted
                              ? const Color(0xFF10B981)
                              : const Color(0xFFF59E0B),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            isCompleted
                                ? Icons.verified_rounded
                                : Icons.card_giftcard_rounded,
                            color: isCompleted
                                ? const Color(0xFF059669)
                                : const Color(0xFFB45309),
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              isCompleted
                                  ? 'Chapter Complete! Unlocked "${chapter.keepsakeName}".'
                                  : 'Chapter Bonus: +${chapter.completionCoins} Coins, +${chapter.completionCrystals} Diamonds, +${chapter.completionKibble} Kibble, +${chapter.completionXp} XP & ${chapter.keepsakeName}',
                              style: TextStyle(
                                color: isCompleted
                                    ? const Color(0xFF065F46)
                                    : const Color(0xFF78350F),
                                fontFamily: 'Fredoka',
                                fontWeight: FontWeight.w700,
                                fontSize: 11.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Real-World Dog History for this Island
                    if (StoryCatalog.dogHistoriesForIsland(
                      chapter.islandId,
                    ).isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          const Icon(
                            Icons.history_edu_rounded,
                            color: Color(0xFF78350F),
                            size: 18,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'DOGS OF THIS ISLAND • REAL HISTORY',
                            style: TextStyle(
                              color: const Color(0xFF78350F),
                              fontFamily: 'Lilita One',
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      ...StoryCatalog.dogHistoriesForIsland(
                        chapter.islandId,
                      ).map(
                        (fact) => Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFFBF2),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: const Color(0xFFD97706),
                              width: 1.4,
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 52,
                                height: 52,
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFEF3C7),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: chapter.accentColor,
                                    width: 1.5,
                                  ),
                                ),
                                child: Image.asset(
                                  fact.portraitAsset,
                                  fit: BoxFit.contain,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      fact.breedName,
                                      style: const TextStyle(
                                        color: Color(0xFF3B1404),
                                        fontFamily: 'Lilita One',
                                        fontSize: 13.5,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'Origin: ${fact.originCountry}',
                                      style: const TextStyle(
                                        color: Color(0xFFB45309),
                                        fontFamily: 'Fredoka',
                                        fontWeight: FontWeight.w700,
                                        fontSize: 11,
                                      ),
                                    ),
                                    Text(
                                      'Era: ${fact.eraYears}',
                                      style: const TextStyle(
                                        color: Color(0xFF0284C7),
                                        fontFamily: 'Fredoka',
                                        fontWeight: FontWeight.w700,
                                        fontSize: 11,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      fact.historySummary,
                                      style: const TextStyle(
                                        color: Color(0xFF451A03),
                                        fontFamily: 'Fredoka',
                                        fontWeight: FontWeight.w500,
                                        fontSize: 11.5,
                                        height: 1.3,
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
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _rewardText(String text, Color color) {
    return Text(
      text,
      style: TextStyle(
        color: color,
        fontFamily: 'Fredoka',
        fontWeight: FontWeight.w700,
        fontSize: 11,
      ),
    );
  }
}
