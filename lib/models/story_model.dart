import 'package:flutter/material.dart';

enum StoryObjectiveType {
  feedCount,
  bakeCount,
  collectCoinsCount,
  careCount,
  unlockIsland,
  placeBuilding,
  adoptBreed,
  raiseDogStage,
  breedCount,
  playerLevel,
}

class StoryDialogueLine {
  final String speaker;
  final String speakerTitle;
  final String portraitAsset;
  final String text;
  final bool isWizard;
  final String? slideImageAsset;
  final bool hidePortrait;
  final double? voicePitch;
  final double? voiceRate;
  final String voiceStyle;

  const StoryDialogueLine({
    required this.speaker,
    required this.speakerTitle,
    required this.portraitAsset,
    required this.text,
    this.isWizard = false,
    this.slideImageAsset,
    this.hidePortrait = false,
    this.voicePitch,
    this.voiceRate,
    this.voiceStyle = 'wizard',
  });
}

class DogHistoryFact {
  final String breedId;
  final String breedName;
  final String islandId;
  final String originCountry;
  final String eraYears;
  final String historySummary;
  final String portraitAsset;

  const DogHistoryFact({
    required this.breedId,
    required this.breedName,
    required this.islandId,
    required this.originCountry,
    required this.eraYears,
    required this.historySummary,
    required this.portraitAsset,
  });
}

class StoryObjective {
  final String id;
  final String title;
  final String description;
  final StoryObjectiveType type;
  final String? targetId;
  final List<String> targetIds;
  final int targetValue;
  final int rewardCoins;
  final int rewardCrystals;
  final int rewardKibble;
  final int rewardXp;

  const StoryObjective({
    required this.id,
    required this.title,
    required this.description,
    required this.type,
    this.targetId,
    this.targetIds = const [],
    this.targetValue = 1,
    this.rewardCoins = 0,
    this.rewardCrystals = 0,
    this.rewardKibble = 0,
    this.rewardXp = 0,
  });

  String get actionLabel {
    switch (type) {
      case StoryObjectiveType.feedCount:
      case StoryObjectiveType.raiseDogStage:
        return 'FEED';
      case StoryObjectiveType.bakeCount:
        return 'BAKERY';
      case StoryObjectiveType.collectCoinsCount:
        return 'COLLECT';
      case StoryObjectiveType.careCount:
        return 'CARE';
      case StoryObjectiveType.unlockIsland:
        return 'ISLANDS';
      case StoryObjectiveType.placeBuilding:
      case StoryObjectiveType.adoptBreed:
        return 'BUILD';
      case StoryObjectiveType.breedCount:
        return 'BREED';
      case StoryObjectiveType.playerLevel:
        return 'JOURNAL';
    }
  }

  String get howToHint {
    switch (type) {
      case StoryObjectiveType.feedCount:
        return 'Tap a habitat → Care → Feed Kibble';
      case StoryObjectiveType.bakeCount:
        return 'Tap Dogfood Factory → Bake a recipe';
      case StoryObjectiveType.collectCoinsCount:
        return 'Tap the coin bubble above a habitat';
      case StoryObjectiveType.careCount:
        return 'Tap a habitat → Care → Pet, Bath, or Play';
      case StoryObjectiveType.unlockIsland:
        return 'Tap ISLANDS (bottom-left) to unlock';
      case StoryObjectiveType.placeBuilding:
        return 'Tap BUILD (bottom-right) to place it';
      case StoryObjectiveType.adoptBreed:
        return 'Tap BUILD → Dogs tab to adopt';
      case StoryObjectiveType.raiseDogStage:
        return 'Feed your dog in Habitat Care to level it up';
      case StoryObjectiveType.breedCount:
        return 'Open Breeding Den to pair two Lv 12+ dogs';
      case StoryObjectiveType.playerLevel:
        return 'Earn XP from feeding, baking, and quests';
    }
  }
}

class StoryChapter {
  final int chapterNumber;
  final String id;
  final String islandId;
  final String title;
  final String subtitle;
  final String storySummary;
  final String guardianName;
  final String guardianBreed;
  final String guardianPortraitAsset;
  final String sceneBackgroundAsset;
  final Color accentColor;
  final String keepsakeName;
  final String keepsakeDescription;
  final List<StoryDialogueLine> introLines;
  final List<StoryDialogueLine> outroLines;
  final List<StoryObjective> objectives;
  final int completionCoins;
  final int completionCrystals;
  final int completionKibble;
  final int completionXp;

  const StoryChapter({
    required this.chapterNumber,
    required this.id,
    required this.islandId,
    required this.title,
    required this.subtitle,
    required this.storySummary,
    required this.guardianName,
    required this.guardianBreed,
    required this.guardianPortraitAsset,
    required this.sceneBackgroundAsset,
    required this.accentColor,
    required this.keepsakeName,
    required this.keepsakeDescription,
    required this.introLines,
    required this.outroLines,
    required this.objectives,
    required this.completionCoins,
    required this.completionCrystals,
    required this.completionKibble,
    required this.completionXp,
  });
}

class StoryCatalog {
  static const String _wizardPortrait = 'assets/ui/DogWizard.png';

  static const List<StoryChapter> chapters = [
    // =========================================================================
    // CHAPTER 1: MEADOW SANCTUARY
    // =========================================================================
    StoryChapter(
      chapterNumber: 1,
      id: 'ch1_meadow',
      islandId: 'meadow',
      title: 'The Awakening Meadow',
      subtitle: 'Chapter 1 • Meadow Sanctuary',
      storySummary:
          'Long ago, Dogtopia was one united sky-realm—until Lord Umbra '
          'shattered it into six drifting islands and left the guardian dogs '
          'defeated and scattered. Now, as Dogtopia’s chosen hero, you must '
          'rebuild Meadow Sanctuary with Biscuit and begin breaking the curse.',
      guardianName: 'Biscuit',
      guardianBreed: 'English Bulldog',
      guardianPortraitAsset: 'assets/itemsInShop/dogs/BulldogAdultSit.png',
      sceneBackgroundAsset: 'assets/story/ch1_slide2_meadow.png',
      accentColor: Color(0xFF22C55E),
      keepsakeName: 'Meadow Paw Emblem',
      keepsakeDescription:
          'Proof that Meadow Sanctuary once again hums with warmth and laughter.',
      introLines: [
        StoryDialogueLine(
          speaker: 'Elder Barnaby',
          speakerTitle: 'Keeper of the Six Islands',
          portraitAsset: _wizardPortrait,
          slideImageAsset: 'assets/story/ch1_prologue1_golden_realm.png',
          hidePortrait: true,
          voicePitch: 0.82,
          voiceRate: 0.85,
          text:
              'Long ago, Dogtopia was a single peaceful sky-kingdom, where '
              'all six lands bloomed together beneath the warm glow of the '
              'Harmony Beacon.',
          isWizard: true,
        ),
        StoryDialogueLine(
          speaker: 'Elder Barnaby',
          speakerTitle: 'Keeper of the Six Islands',
          portraitAsset: _wizardPortrait,
          slideImageAsset: 'assets/story/ch1_prologue1b_peaceful_dogs.png',
          hidePortrait: true,
          voicePitch: 0.82,
          voiceRate: 0.85,
          text:
              'Every breed lived in joy—playing in sunlit gardens, sharing '
              'warm kibble, and filling the skies with happy barks and laughter.',
          isWizard: true,
        ),
        StoryDialogueLine(
          speaker: 'Elder Barnaby',
          speakerTitle: 'Keeper of the Six Islands',
          portraitAsset: _wizardPortrait,
          slideImageAsset: 'assets/story/ch1_prologue1c_two_heroes_peace.png',
          hidePortrait: true,
          voicePitch: 0.82,
          voiceRate: 0.85,
          text:
              'Watching over us were Dogtopia’s two Legendary Heroes—the Astral '
              'Hound and the Chronos Dog—keeping every paw safe in harmony.',
          isWizard: true,
        ),
        StoryDialogueLine(
          speaker: 'Elder Barnaby',
          speakerTitle: 'Keeper of the Six Islands',
          portraitAsset: _wizardPortrait,
          slideImageAsset: 'assets/story/ch1_prologue1d_barnaby_leaves.png',
          hidePortrait: true,
          voicePitch: 0.82,
          voiceRate: 0.85,
          text:
              'One day, I left on a journey beyond the clouds to gather rare '
              'starlight, trusting our two Legendary Heroes to watch over the '
              'kingdom.',
          isWizard: true,
        ),
        StoryDialogueLine(
          speaker: 'Elder Barnaby',
          speakerTitle: 'Keeper of the Six Islands',
          portraitAsset: _wizardPortrait,
          slideImageAsset: 'assets/story/ch1_prologue2_enemy_arrives.png',
          hidePortrait: true,
          voicePitch: 0.82,
          voiceRate: 0.85,
          text:
              'While I was away, Lord Umbra, the Shadow Tyrant, descended from '
              'the dark clouds—coveting the Six Paws of Harmony for himself!',
          isWizard: true,
        ),
        StoryDialogueLine(
          speaker: 'Elder Barnaby',
          speakerTitle: 'Keeper of the Six Islands',
          portraitAsset: _wizardPortrait,
          slideImageAsset: 'assets/story/ch1_prologue3_guardians_fight.png',
          hidePortrait: true,
          voicePitch: 0.82,
          voiceRate: 0.85,
          text:
              'Dogtopia’s two Legendary Heroes—the Astral Hound and the Chronos '
              'Dog—fought alone with all their might to defend the Harmony '
              'Beacon!',
          isWizard: true,
        ),
        StoryDialogueLine(
          speaker: 'Elder Barnaby',
          speakerTitle: 'Keeper of the Six Islands',
          portraitAsset: _wizardPortrait,
          slideImageAsset: 'assets/story/ch1_prologue4_guardians_defeated.png',
          hidePortrait: true,
          voicePitch: 0.82,
          voiceRate: 0.85,
          text:
              'Alas, Lord Umbra’s dark magic overwhelmed them. Our two Heroes '
              'were defeated and sealed away, and he struck the Beacon itself!',
          isWizard: true,
        ),
        StoryDialogueLine(
          speaker: 'Elder Barnaby',
          speakerTitle: 'Keeper of the Six Islands',
          portraitAsset: _wizardPortrait,
          slideImageAsset: 'assets/story/ch1_prologue5_barnaby_returns.png',
          hidePortrait: true,
          voicePitch: 0.82,
          voiceRate: 0.85,
          text:
              'When I finally returned, my heart broke—my home lay in ruins, '
              'defeated by Lord Umbra, and our two Heroes were gone!',
          isWizard: true,
        ),
        StoryDialogueLine(
          speaker: 'Elder Barnaby',
          speakerTitle: 'Keeper of the Six Islands',
          portraitAsset: _wizardPortrait,
          slideImageAsset: 'assets/story/ch1_prologue6_barnaby_confronts.png',
          hidePortrait: true,
          voicePitch: 0.82,
          voiceRate: 0.85,
          text:
              'Summoning all my magic, I stood before Lord Umbra in the ruins—'
              'refusing to let the darkness claim Dogtopia’s last hope!',
          isWizard: true,
        ),
        StoryDialogueLine(
          speaker: 'Elder Barnaby',
          speakerTitle: 'Keeper of the Six Islands',
          portraitAsset: _wizardPortrait,
          slideImageAsset:
              'assets/story/ch1_prologue6b_barnaby_clash_shattering.png',
          hidePortrait: true,
          voicePitch: 0.82,
          voiceRate: 0.85,
          text:
              'Our spells collided in a blinding flash! The shockwave shattered '
              'the broken kingdom into six drifting islands—and my old island '
              'was lost!',
          isWizard: true,
        ),
        StoryDialogueLine(
          speaker: 'Elder Barnaby',
          speakerTitle: 'Keeper of the Six Islands',
          portraitAsset: _wizardPortrait,
          slideImageAsset: 'assets/story/ch1_prologue6c_umbra_retreats.png',
          hidePortrait: true,
          voicePitch: 0.82,
          voiceRate: 0.85,
          text:
              'Lord Umbra was driven back, but not destroyed—he vanished into '
              'the shadows, waiting to strike again when his strength returns.',
          isWizard: true,
        ),
        StoryDialogueLine(
          speaker: 'Elder Barnaby',
          speakerTitle: 'Keeper of the Six Islands',
          portraitAsset: _wizardPortrait,
          slideImageAsset: 'assets/story/ch1_prologue6d_barnaby_sorrow.png',
          hidePortrait: true,
          voicePitch: 0.82,
          voiceRate: 0.85,
          text:
              'I stood alone in sorrow as I looked out at our kingdom—broken '
              'into six separated islands drifting far apart in the mist.',
          isWizard: true,
        ),
        StoryDialogueLine(
          speaker: 'Elder Barnaby',
          speakerTitle: 'Keeper of the Six Islands',
          portraitAsset: _wizardPortrait,
          slideImageAsset:
              'assets/story/ch1_prologue7_barnaby_builds_meadow.png',
          hidePortrait: true,
          voicePitch: 0.82,
          voiceRate: 0.85,
          text:
              'Refusing to give up, I landed on Meadow Sanctuary, built a '
              'cozy Garden Park habitat, and welcomed one little English '
              'Bulldog puppy—Biscuit—to start anew!',
          isWizard: true,
        ),
        StoryDialogueLine(
          speaker: 'Elder Barnaby',
          speakerTitle: 'Keeper of the Six Islands',
          portraitAsset: _wizardPortrait,
          slideImageAsset: 'assets/story/ch1_prologue8_hero_called.png',
          hidePortrait: true,
          voicePitch: 0.82,
          voiceRate: 0.85,
          text:
              'Now I am growing old, Caretaker. With Biscuit beside me on this '
              'first island, I call on you to rebuild Dogtopia and reunite all '
              'six lands!',
          isWizard: true,
        ),
        StoryDialogueLine(
          speaker: 'Elder Barnaby',
          speakerTitle: 'Keeper of the Six Islands',
          portraitAsset: _wizardPortrait,
          slideImageAsset: 'assets/story/ch1_slide1_legend.png',
          hidePortrait: true,
          voicePitch: 0.82,
          voiceRate: 0.85,
          text:
              'To break Lord Umbra’s curse, we must rebuild all six islands and '
              'grow strong enough to awaken the two Legendary Heroes!',
          isWizard: true,
        ),
        StoryDialogueLine(
          speaker: 'Elder Barnaby',
          speakerTitle: 'Keeper of the Six Islands',
          portraitAsset: _wizardPortrait,
          slideImageAsset: 'assets/story/ch1_slide2_meadow.png',
          hidePortrait: true,
          voicePitch: 0.82,
          voiceRate: 0.85,
          text:
              'Our adventure begins on Meadow Sanctuary, the heart of Dogtopia. '
              'The Garden Park grew quiet and the Dogfood Factory ovens went cold, '
              'waiting for a Caretaker to bring them back to life.',
          isWizard: true,
        ),
        StoryDialogueLine(
          speaker: 'Biscuit',
          speakerTitle: 'English Bulldog • England (13th–19th Century)',
          portraitAsset: 'assets/itemsInShop/dogs/BulldogAdultSit.png',
          slideImageAsset: 'assets/story/ch1_slide3_biscuit.png',
          hidePortrait: true,
          voiceStyle: 'muscular',
          voicePitch: 0.55,
          voiceRate: 0.88,
          text:
              'Woof! I’m Biscuit, an English Bulldog! My breed began in England '
              'in the 13th–16th centuries. After 1835, kind breeders in London '
              '(1860s–1875) shaped us into the gentle, loyal companions we are today!',
        ),
        StoryDialogueLine(
          speaker: 'Toy Pug',
          speakerTitle: 'Royal Companion • China (~200 BCE) & Europe (1572)',
          portraitAsset: 'assets/itemsInShop/dogs/PugAdultSit.png',
          slideImageAsset: 'assets/story/ch1_slide4_pug.png',
          hidePortrait: true,
          voiceStyle: 'playful',
          voicePitch: 1.15,
          voiceRate: 0.96,
          text:
              'Yip! You can also welcome us Toy Pugs on this meadow! We started '
              'in China’s Han Dynasty (~200 BCE – 200 CE) as royal lapdogs, '
              'before sailing to Europe and becoming heroes in 1572!',
        ),
        StoryDialogueLine(
          speaker: 'Elder Barnaby',
          speakerTitle: 'Keeper of the Six Islands',
          portraitAsset: _wizardPortrait,
          slideImageAsset: 'assets/story/ch1_slide5_adventure_begins.png',
          hidePortrait: true,
          voicePitch: 0.82,
          voiceRate: 0.85,
          text:
              'Now let’s begin! First I’ll walk you through caring for Biscuit '
              'and baking kibble—then we’ll rekindle the Meadow Paw together!',
          isWizard: true,
        ),
      ],
      outroLines: [
        StoryDialogueLine(
          speaker: 'Biscuit',
          speakerTitle: 'Meadow Guardian',
          portraitAsset: 'assets/itemsInShop/dogs/BulldogAdultSit.png',
          slideImageAsset: 'assets/story/ch1_outro1_meadow_restored.png',
          hidePortrait: true,
          voiceStyle: 'muscular',
          voicePitch: 0.55,
          voiceRate: 0.88,
          text:
              'Arf! Meadow Sanctuary is blooming again! With English Bulldogs '
              'and Toy Pugs playing in the park, the Meadow Paw shines bright!',
        ),
        StoryDialogueLine(
          speaker: 'Elder Barnaby',
          speakerTitle: 'Keeper of the Six Islands',
          portraitAsset: _wizardPortrait,
          slideImageAsset: 'assets/story/ch1_outro2_desert_horizon.jpg',
          hidePortrait: true,
          voicePitch: 0.82,
          voiceRate: 0.85,
          text:
              'Splendidly done! Look toward the horizon—our compass now points '
              'to the golden dunes of the Sunlit Desert. Chapter 2 awaits!',
          isWizard: true,
        ),
      ],
      objectives: [
        StoryObjective(
          id: 'ch1_feed',
          title: 'Nourish Your Companion',
          description: 'Feed any dog kibble 2 times to restore its energy.',
          type: StoryObjectiveType.feedCount,
          targetValue: 2,
          rewardCoins: 400,
          rewardKibble: 150,
          rewardXp: 150,
        ),
        StoryObjective(
          id: 'ch1_bake',
          title: 'Fire Up the Bakery',
          description: 'Bake kibble in the Dogfood Factory.',
          type: StoryObjectiveType.bakeCount,
          targetValue: 1,
          rewardCoins: 500,
          rewardXp: 160,
        ),
        StoryObjective(
          id: 'ch1_care',
          title: 'Bond with Biscuit',
          description: 'Pet, brush, bathe, or play with a dog 2 times.',
          type: StoryObjectiveType.careCount,
          targetValue: 2,
          rewardCoins: 450,
          rewardCrystals: 3,
          rewardXp: 150,
        ),
        StoryObjective(
          id: 'ch1_collect',
          title: 'Gather Voyage Funds',
          description: 'Collect Paw Coins from a habitat 2 times.',
          type: StoryObjectiveType.collectCoinsCount,
          targetValue: 2,
          rewardCoins: 1000,
          rewardXp: 220,
        ),
      ],
      completionCoins: 2500,
      completionCrystals: 10,
      completionKibble: 300,
      completionXp: 400,
    ),

    // =========================================================================
    // CHAPTER 2: SUNLIT DESERT
    // =========================================================================
    StoryChapter(
      chapterNumber: 2,
      id: 'ch2_desert',
      islandId: 'desert',
      title: 'Sands of the Lost Relic',
      subtitle: 'Chapter 2 • Sunlit Desert',
      storySummary:
          'Lord Umbra’s Shattering dried up the Sunlit Desert oasis and hid '
          'its ancient sandstone shrine. Unlock the Sunlit Desert, revive a '
          'Desert Oasis, welcome Anubis or Rex, and build the Breeding Den to '
          'break the desert’s seal.',
      guardianName: 'Anubis',
      guardianBreed: 'Pharaoh Hound',
      guardianPortraitAsset: 'assets/itemsInShop/dogs/PharaohAdultSit.png',
      sceneBackgroundAsset: 'assets/story/ch2_desert.jpg',
      accentColor: Color(0xFFF59E0B),
      keepsakeName: 'Sunburst Oasis Crest',
      keepsakeDescription:
          'Recovered from the ancient desert shrine once the oasis bloomed anew.',
      introLines: [
        StoryDialogueLine(
          speaker: 'Elder Barnaby',
          speakerTitle: 'Keeper of the Six Islands',
          portraitAsset: _wizardPortrait,
          slideImageAsset: 'assets/story/ch2_slide1_dunes.png',
          hidePortrait: true,
          voiceStyle: 'wizard',
          voicePitch: 0.82,
          voiceRate: 0.85,
          text:
              'Welcome to the Sunlit Desert! When Lord Umbra shattered Dogtopia, '
              'his dark curse dried up this oasis and buried the ancient '
              'sandstone shrine.',
          isWizard: true,
        ),
        StoryDialogueLine(
          speaker: 'Anubis',
          speakerTitle: 'Pharaoh Hound • Malta & Ancient Mediterranean (~3,000+ Years)',
          portraitAsset: 'assets/itemsInShop/dogs/PharaohAdultSit.png',
          slideImageAsset: 'assets/story/ch2_slide2_pharaoh_origin.png',
          hidePortrait: true,
          voiceStyle: 'wizard',
          voicePitch: 0.88,
          voiceRate: 0.88,
          text:
              'Greetings, Caretaker! I am Anubis, a Pharaoh Hound. Our sleek '
              'ancestors traveled the ancient Mediterranean over 3,000 years ago '
              'and lived on the island of Malta—becoming Malta’s National Dog in 1979!',
        ),
        StoryDialogueLine(
          speaker: 'Rex',
          speakerTitle: 'German Shepherd • Germany (1899)',
          portraitAsset: 'assets/itemsInShop/dogs/GermanAdultSit.png',
          slideImageAsset: 'assets/story/ch2_slide3_shepherd_origin.png',
          hidePortrait: true,
          voiceStyle: 'muscular',
          voicePitch: 0.68,
          voiceRate: 0.88,
          text:
              'And I’m Rex, a German Shepherd! My breed was founded in Germany '
              'in 1899 by Captain Max von Stephanitz, uniting loyal herding dogs '
              'into brave, intelligent guardians.',
        ),
        StoryDialogueLine(
          speaker: 'Anubis',
          speakerTitle: 'Warden of the Dunes',
          portraitAsset: 'assets/itemsInShop/dogs/PharaohAdultSit.png',
          slideImageAsset: 'assets/story/ch2_slide4_breeding_den.png',
          hidePortrait: true,
          voiceStyle: 'wizard',
          voicePitch: 0.88,
          voiceRate: 0.88,
          text:
              'To awaken the Sunburst Oasis Crest, revive a Desert Oasis habitat, '
              'welcome a desert guardian, and build the Breeding Den so new '
              'generations can thrive!',
        ),
        StoryDialogueLine(
          speaker: 'Elder Barnaby',
          speakerTitle: 'Keeper of the Six Islands',
          portraitAsset: _wizardPortrait,
          slideImageAsset: 'assets/story/ch2_slide5_oasis_quest.png',
          hidePortrait: true,
          voiceStyle: 'wizard',
          voicePitch: 0.82,
          voiceRate: 0.85,
          text:
              'Check your Story Quest tracker whenever you need guidance. Let’s '
              'bring water and life back to the Sunlit Desert!',
          isWizard: true,
        ),
      ],
      outroLines: [
        StoryDialogueLine(
          speaker: 'Anubis',
          speakerTitle: 'Warden of the Dunes',
          portraitAsset: 'assets/itemsInShop/dogs/PharaohAdultSit.png',
          slideImageAsset: 'assets/story/ch2_outro1_oasis_blooms.png',
          hidePortrait: true,
          voiceStyle: 'wizard',
          voicePitch: 0.88,
          voiceRate: 0.88,
          text:
              'The oasis shimmers once more, and the Breeding Den stands strong! '
              'You have awakened the Sunburst Oasis Crest!',
        ),
        StoryDialogueLine(
          speaker: 'Elder Barnaby',
          speakerTitle: 'Keeper of the Six Islands',
          portraitAsset: _wizardPortrait,
          slideImageAsset: 'assets/story/ch2_outro2_frosty_peaks.png',
          hidePortrait: true,
          voiceStyle: 'wizard',
          voicePitch: 0.82,
          voiceRate: 0.85,
          text:
              'Marvelous! Look north—the Sun Crest reveals a snowy mountain trail '
              'leading to Frosty Peaks. Chapter 3 awaits!',
          isWizard: true,
        ),
      ],
      objectives: [
        StoryObjective(
          id: 'ch2_unlock',
          title: 'Chart the Golden Dunes',
          description: 'Reach Lv 3 and unlock the Sunlit Desert island.',
          type: StoryObjectiveType.unlockIsland,
          targetId: 'desert',
          rewardCoins: 800,
          rewardXp: 250,
        ),
        StoryObjective(
          id: 'ch2_habitat',
          title: 'Revive the Oasis',
          description: 'Place a Desert Oasis habitat on the Sunlit Desert.',
          type: StoryObjectiveType.placeBuilding,
          targetId: 'desert-oasis',
          rewardCoins: 1000,
          rewardKibble: 200,
          rewardXp: 280,
        ),
        StoryObjective(
          id: 'ch2_dog',
          title: 'Welcome a Desert Guardian',
          description: 'Adopt a German Shepherd or Pharaoh Hound.',
          type: StoryObjectiveType.adoptBreed,
          targetIds: ['german-shepherd', 'pharaoh-hound'],
          rewardCoins: 1200,
          rewardCrystals: 5,
          rewardXp: 320,
        ),
        StoryObjective(
          id: 'ch2_breeding_den',
          title: 'Found the Lineage',
          description: 'Build a Breeding Den (available at Lv 4).',
          type: StoryObjectiveType.placeBuilding,
          targetId: 'breeding-den',
          rewardCoins: 1500,
          rewardCrystals: 5,
          rewardXp: 380,
        ),
      ],
      completionCoins: 4000,
      completionCrystals: 15,
      completionKibble: 400,
      completionXp: 650,
    ),

    // =========================================================================
    // CHAPTER 3: FROSTY PEAKS
    // =========================================================================
    StoryChapter(
      chapterNumber: 3,
      id: 'ch3_ice',
      islandId: 'ice',
      title: 'Echoes Beneath the Glacier',
      subtitle: 'Chapter 3 • Frosty Peaks',
      storySummary:
          'Lord Umbra’s icy curse trapped Frosty Peaks in a relentless '
          'blizzard. Help Koda and Frost build a Snowy Peak shelter and raise '
          'a Young-stage companion (Lv 6+) to break the frost seal and move '
          'closer to the two Legendary Heroes.',
      guardianName: 'Koda',
      guardianBreed: 'Arctic Husky',
      guardianPortraitAsset: 'assets/itemsInShop/dogs/HuskyAdultSit.png',
      sceneBackgroundAsset: 'assets/story/ch3_ice.jpg',
      accentColor: Color(0xFF38BDF8),
      keepsakeName: 'Glacier Lantern Shard',
      keepsakeDescription:
          'A crystalline lantern charm gifted by Koda after the blizzard cleared.',
      introLines: [
        StoryDialogueLine(
          speaker: 'Elder Barnaby',
          speakerTitle: 'Keeper of the Six Islands',
          portraitAsset: _wizardPortrait,
          slideImageAsset: 'assets/story/ch3_slide1_blizzard.png',
          hidePortrait: true,
          voiceStyle: 'wizard',
          voicePitch: 0.82,
          voiceRate: 0.85,
          text:
              'Brrr—welcome to Frosty Peaks! Lord Umbra’s blizzard froze the '
              'mountain lanterns here, sealing away the Frost Paw beneath the '
              'glacier.',
          isWizard: true,
        ),
        StoryDialogueLine(
          speaker: 'Koda',
          speakerTitle: 'Arctic Husky • Siberia (3,000+ Years) & Alaska (1925)',
          portraitAsset: 'assets/itemsInShop/dogs/HuskyAdultSit.png',
          slideImageAsset: 'assets/story/ch3_slide2_husky_origin.png',
          hidePortrait: true,
          voiceStyle: 'muscular',
          voicePitch: 0.72,
          voiceRate: 0.88,
          text:
              'Awooo! I’m Koda, an Arctic Husky! Bred by the Chukchi people of '
              'Siberia for over 3,000 years, our endurance sled dogs reached '
              'Alaska in 1908 and became heroes in the 1925 Nome Serum Run!',
        ),
        StoryDialogueLine(
          speaker: 'Frost',
          speakerTitle: 'White Samoyed • Siberia & 1911 South Pole Expedition',
          portraitAsset: 'assets/itemsInShop/dogs/WhiteSamoyedAdultSit.png',
          slideImageAsset: 'assets/story/ch3_slide3_samoyed_origin.png',
          hidePortrait: true,
          voiceStyle: 'playful',
          voicePitch: 1.05,
          voiceRate: 0.92,
          text:
              'Hi there! I’m Frost, a White Samoyed! Our smiling ancestors '
              'herded reindeer in Siberia for millennia, arrived in England in '
              '1889, and even helped reach the South Pole in 1911!',
        ),
        StoryDialogueLine(
          speaker: 'Koda',
          speakerTitle: 'Alpine Trailblazer',
          portraitAsset: 'assets/itemsInShop/dogs/HuskyAdultSit.png',
          slideImageAsset: 'assets/story/ch3_slide4_snow_shelter.png',
          hidePortrait: true,
          voiceStyle: 'muscular',
          voicePitch: 0.72,
          voiceRate: 0.88,
          text:
              'To brave these drifts, build a warm Snowy Peak habitat, welcome '
              'our snow pack, and train any dog to the Young stage (Level 6+)!',
        ),
        StoryDialogueLine(
          speaker: 'Elder Barnaby',
          speakerTitle: 'Keeper of the Six Islands',
          portraitAsset: _wizardPortrait,
          slideImageAsset: 'assets/story/ch3_slide5_ice_quest.png',
          hidePortrait: true,
          voiceStyle: 'wizard',
          voicePitch: 0.82,
          voiceRate: 0.85,
          text:
              'Light the mountain lanterns and raise your pack’s strength—let’s '
              'uncover the Glacier Lantern Shard!',
          isWizard: true,
        ),
      ],
      outroLines: [
        StoryDialogueLine(
          speaker: 'Koda',
          speakerTitle: 'Alpine Trailblazer',
          portraitAsset: 'assets/itemsInShop/dogs/HuskyAdultSit.png',
          slideImageAsset: 'assets/story/ch3_outro1_lanterns_lit.png',
          hidePortrait: true,
          voiceStyle: 'muscular',
          voicePitch: 0.72,
          voiceRate: 0.88,
          text:
              'Awooo! Every mountain lantern is glowing again, and the Snowy Peak '
              'is warm and lively! The Glacier Lantern Shard is yours!',
        ),
        StoryDialogueLine(
          speaker: 'Elder Barnaby',
          speakerTitle: 'Keeper of the Six Islands',
          portraitAsset: _wizardPortrait,
          slideImageAsset: 'assets/story/ch3_outro2_emerald_forest.png',
          hidePortrait: true,
          voiceStyle: 'wizard',
          voicePitch: 0.82,
          voiceRate: 0.85,
          text:
              'Look below the parting clouds—the lush canopy of the Emerald '
              'Forest awaits us next. Onward to Chapter 4!',
          isWizard: true,
        ),
      ],
      objectives: [
        StoryObjective(
          id: 'ch3_unlock',
          title: 'Ascend Frosty Peaks',
          description: 'Reach Lv 6 and unlock the Frosty Peaks island.',
          type: StoryObjectiveType.unlockIsland,
          targetId: 'ice',
          rewardCoins: 1500,
          rewardXp: 400,
        ),
        StoryObjective(
          id: 'ch3_habitat',
          title: 'Build an Alpine Shelter',
          description: 'Place a Snowy Peak habitat on Frosty Peaks.',
          type: StoryObjectiveType.placeBuilding,
          targetId: 'snowy-peak',
          rewardCoins: 1800,
          rewardKibble: 300,
          rewardXp: 450,
        ),
        StoryObjective(
          id: 'ch3_dog',
          title: 'Recruit the Snow Pack',
          description: 'Adopt an Arctic Husky or White Samoyed.',
          type: StoryObjectiveType.adoptBreed,
          targetIds: ['arctic-husky', 'white-samoyed'],
          rewardCoins: 2000,
          rewardCrystals: 8,
          rewardXp: 500,
        ),
        StoryObjective(
          id: 'ch3_young',
          title: 'Train a Young Companion',
          description: 'Raise any dog to Level 6 (Young stage).',
          type: StoryObjectiveType.raiseDogStage,
          targetValue: 6,
          rewardCoins: 2500,
          rewardCrystals: 10,
          rewardXp: 600,
        ),
      ],
      completionCoins: 6500,
      completionCrystals: 20,
      completionKibble: 600,
      completionXp: 900,
    ),

    // =========================================================================
    // CHAPTER 4: EMERALD FOREST
    // =========================================================================
    StoryChapter(
      chapterNumber: 4,
      id: 'ch4_forest',
      islandId: 'forest',
      title: 'Whispers of the Ancient Grove',
      subtitle: 'Chapter 4 • Emerald Forest',
      storySummary:
          'Lord Umbra’s shadow silenced the ancient Emerald Forest. Help '
          'Bramble and Hachi restore a Forest Meadow and welcome a new pup '
          'in the Breeding Den to break the forest’s curse.',
      guardianName: 'Bramble',
      guardianBreed: 'Forest Beagle',
      guardianPortraitAsset: 'assets/itemsInShop/dogs/BeagleAdultSit.png',
      sceneBackgroundAsset: 'assets/story/ch4_slide1_grove.png',
      accentColor: Color(0xFF16A34A),
      keepsakeName: 'Emerald Shrine Leaf',
      keepsakeDescription:
          'An ever-glowing leaf symbolizing new life in the Emerald Forest.',
      introLines: [
        StoryDialogueLine(
          speaker: 'Elder Barnaby',
          speakerTitle: 'Keeper of the Six Islands',
          portraitAsset: _wizardPortrait,
          slideImageAsset: 'assets/story/ch4_slide1_grove.png',
          hidePortrait: true,
          voiceStyle: 'wizard',
          voicePitch: 0.82,
          voiceRate: 0.85,
          text:
              'Here lies the Emerald Forest! Its ancient mossy shrines still '
              'remember the old songs of Dogtopia, waiting for new life to '
              'awaken the grove.',
          isWizard: true,
        ),
        StoryDialogueLine(
          speaker: 'Bramble',
          speakerTitle: 'Forest Beagle • England (1500s & 1830s–1890)',
          portraitAsset: 'assets/itemsInShop/dogs/BeagleAdultSit.png',
          slideImageAsset: 'assets/story/ch4_slide2_beagle_origin.png',
          hidePortrait: true,
          voiceStyle: 'playful',
          voicePitch: 1.02,
          voiceRate: 0.92,
          text:
              'Sniff, sniff—I’m Bramble, a Forest Beagle! Our merry scent hounds '
              'roamed England by the 1500s—Queen Elizabeth I even kept Pocket '
              'Beagles—before our modern breed club formed in 1890!',
        ),
        StoryDialogueLine(
          speaker: 'Hachi',
          speakerTitle: 'Japanese Shiba • Japan (~300 BCE & 1936)',
          portraitAsset: 'assets/itemsInShop/dogs/ShibaAdultSit.png',
          slideImageAsset: 'assets/story/ch4_slide3_shiba_origin.png',
          hidePortrait: true,
          voiceStyle: 'wizard',
          voicePitch: 0.88,
          voiceRate: 0.88,
          text:
              'And I’m Hachi, a Japanese Shiba! Our spirited ancestors lived in '
              'Japan’s misty mountains since ~300 BCE, and we were named a '
              'Natural Monument of Japan in 1936!',
        ),
        StoryDialogueLine(
          speaker: 'Elder Barnaby',
          speakerTitle: 'Keeper of the Six Islands',
          portraitAsset: _wizardPortrait,
          slideImageAsset: 'assets/story/ch4_slide4_new_generation.png',
          hidePortrait: true,
          voiceStyle: 'wizard',
          voicePitch: 0.82,
          voiceRate: 0.85,
          text:
              'Restore a Forest Meadow habitat, welcome a woodland guardian, and '
              'breed a new generation in your Breeding Den to reawaken the '
              'Emerald Shrine Leaf!',
          isWizard: true,
        ),
        StoryDialogueLine(
          speaker: 'Bramble',
          speakerTitle: 'Woodland Tracker',
          portraitAsset: 'assets/itemsInShop/dogs/BeagleAdultSit.png',
          slideImageAsset: 'assets/story/ch4_slide5_forest_quest.png',
          hidePortrait: true,
          voiceStyle: 'playful',
          voicePitch: 1.02,
          voiceRate: 0.92,
          text:
              'Follow my nose through the ferns, Caretaker—let’s bring the '
              'patter of young paws back to the Emerald Forest!',
        ),
      ],
      outroLines: [
        StoryDialogueLine(
          speaker: 'Bramble',
          speakerTitle: 'Woodland Tracker',
          portraitAsset: 'assets/itemsInShop/dogs/BeagleAdultSit.png',
          slideImageAsset: 'assets/story/ch4_outro1_shrine_awakens.png',
          hidePortrait: true,
          voiceStyle: 'playful',
          voicePitch: 1.02,
          voiceRate: 0.92,
          text:
              'Listen! The fireflies are dancing and the ancient shrine hums '
              'with life! The Emerald Shrine Leaf is yours!',
        ),
        StoryDialogueLine(
          speaker: 'Elder Barnaby',
          speakerTitle: 'Keeper of the Six Islands',
          portraitAsset: _wizardPortrait,
          slideImageAsset: 'assets/story/ch4_outro2_sunny_shores.png',
          hidePortrait: true,
          voiceStyle: 'wizard',
          voicePitch: 0.82,
          voiceRate: 0.85,
          text:
              'Follow the woodland river—it flows straight toward the tropical '
              'lagoon of Sunny Shores. Chapter 5 awaits!',
          isWizard: true,
        ),
      ],
      objectives: [
        StoryObjective(
          id: 'ch4_unlock',
          title: 'Enter the Emerald Forest',
          description: 'Reach Lv 10 and unlock the Emerald Forest island.',
          type: StoryObjectiveType.unlockIsland,
          targetId: 'forest',
          rewardCoins: 2500,
          rewardXp: 650,
        ),
        StoryObjective(
          id: 'ch4_habitat',
          title: 'Restore the Woodland Clearing',
          description: 'Place a Forest Meadow habitat on Emerald Forest.',
          type: StoryObjectiveType.placeBuilding,
          targetId: 'forest-meadow',
          rewardCoins: 3000,
          rewardKibble: 400,
          rewardXp: 750,
        ),
        StoryObjective(
          id: 'ch4_dog',
          title: 'Befriend a Woodland Guardian',
          description: 'Adopt a Forest Beagle or Japanese Shiba.',
          type: StoryObjectiveType.adoptBreed,
          targetIds: ['beagle', 'shiba-inu'],
          rewardCoins: 3500,
          rewardCrystals: 10,
          rewardXp: 850,
        ),
        StoryObjective(
          id: 'ch4_breed',
          title: 'Welcome a New Generation',
          description: 'Start or complete a breeding session in the Breeding Den.',
          type: StoryObjectiveType.breedCount,
          targetValue: 1,
          rewardCoins: 4000,
          rewardCrystals: 12,
          rewardXp: 950,
        ),
      ],
      completionCoins: 10000,
      completionCrystals: 25,
      completionKibble: 900,
      completionXp: 1400,
    ),

    // =========================================================================
    // CHAPTER 5: SUNNY SHORES
    // =========================================================================
    StoryChapter(
      chapterNumber: 5,
      id: 'ch5_beach',
      islandId: 'beach',
      title: 'Tides of the Starlight Cove',
      subtitle: 'Chapter 5 • Sunny Shores',
      storySummary:
          'Lord Umbra sank the Starlight Compass beneath Sunny Shores so no '
          'one could reach the two Legendary Heroes on Astral Sanctuary. '
          'Build a Beach Cove, recruit Captain Sunny or Anchor, and raise an '
          'Adult dog (Lv 12+) to recover it.',
      guardianName: 'Captain Sunny',
      guardianBreed: 'Golden Retriever',
      guardianPortraitAsset: 'assets/itemsInShop/dogs/GoldenRetrieverAdultSit.png',
      sceneBackgroundAsset: 'assets/story/ch5_slide1_lagoon.png',
      accentColor: Color(0xFF06B6D4),
      keepsakeName: 'Starlight Compass',
      keepsakeDescription:
          'Recovered from the lagoon tides—points straight toward the stars.',
      introLines: [
        StoryDialogueLine(
          speaker: 'Elder Barnaby',
          speakerTitle: 'Keeper of the Six Islands',
          portraitAsset: _wizardPortrait,
          slideImageAsset: 'assets/story/ch5_slide1_lagoon.png',
          hidePortrait: true,
          voiceStyle: 'wizard',
          voicePitch: 0.82,
          voiceRate: 0.85,
          text:
              'Welcome to Sunny Shores! Lord Umbra sank the Starlight Compass '
              'beneath this lagoon to stop anyone from reaching the two '
              'Legendary Heroes on Astral Sanctuary.',
          isWizard: true,
        ),
        StoryDialogueLine(
          speaker: 'Captain Sunny',
          speakerTitle: 'Golden Retriever • Scotland (1868 & 1911)',
          portraitAsset: 'assets/itemsInShop/dogs/GoldenRetrieverAdultSit.png',
          slideImageAsset: 'assets/story/ch5_slide2_golden_origin.png',
          hidePortrait: true,
          voiceStyle: 'wizard',
          voicePitch: 0.90,
          voiceRate: 0.88,
          text:
              'Ahoy! I’m Captain Sunny, a Golden Retriever! My breed began in '
              'the Scottish Highlands in 1868 when Lord Tweedmouth paired water '
              'spaniels and retrievers—creating gentle swimmers recognized in 1911!',
        ),
        StoryDialogueLine(
          speaker: 'Anchor',
          speakerTitle: 'Labrador Retriever • Newfoundland, Canada (1700s–1903)',
          portraitAsset: 'assets/itemsInShop/dogs/LabradorAdultSit.png',
          slideImageAsset: 'assets/story/ch5_slide3_labrador_origin.png',
          hidePortrait: true,
          voiceStyle: 'muscular',
          voicePitch: 0.70,
          voiceRate: 0.88,
          text:
              'And I’m Anchor, a Labrador Retriever! Our ancestors, the St. '
              'John’s Water Dogs, helped fishermen in Newfoundland, Canada in '
              'the 1700s–1800s before reaching England in the 1830s!',
        ),
        StoryDialogueLine(
          speaker: 'Captain Sunny',
          speakerTitle: 'Harbor Navigator',
          portraitAsset: 'assets/itemsInShop/dogs/GoldenRetrieverAdultSit.png',
          slideImageAsset: 'assets/story/ch5_slide4_adult_dive.png',
          hidePortrait: true,
          voiceStyle: 'wizard',
          voicePitch: 0.90,
          voiceRate: 0.88,
          text:
              'To dive the tidal reef safely, build a Beach Cove habitat, '
              'welcome our coastal crew, and raise any companion to the Adult '
              'stage (Level 12+)!',
        ),
        StoryDialogueLine(
          speaker: 'Elder Barnaby',
          speakerTitle: 'Keeper of the Six Islands',
          portraitAsset: _wizardPortrait,
          slideImageAsset: 'assets/story/ch5_slide5_beach_quest.png',
          hidePortrait: true,
          voiceStyle: 'wizard',
          voicePitch: 0.82,
          voiceRate: 0.85,
          text:
              'With our coastal retrievers ready on the pier, let’s recover the '
              'Starlight Compass and chart our final voyage!',
          isWizard: true,
        ),
      ],
      outroLines: [
        StoryDialogueLine(
          speaker: 'Captain Sunny',
          speakerTitle: 'Harbor Navigator',
          portraitAsset: 'assets/itemsInShop/dogs/GoldenRetrieverAdultSit.png',
          slideImageAsset: 'assets/story/ch5_outro1_compass_found.png',
          hidePortrait: true,
          voiceStyle: 'wizard',
          voicePitch: 0.90,
          voiceRate: 0.88,
          text:
              'We found it! The Starlight Compass is shining bright, and our '
              'Beach Cove is thriving with coastal guardians!',
        ),
        StoryDialogueLine(
          speaker: 'Elder Barnaby',
          speakerTitle: 'Keeper of the Six Islands',
          portraitAsset: _wizardPortrait,
          slideImageAsset: 'assets/story/ch5_outro2_astral_sky.png',
          hidePortrait: true,
          voiceStyle: 'wizard',
          voicePitch: 0.82,
          voiceRate: 0.85,
          text:
              'Behold the starlight bridge! The compass points straight up into '
              'the twilight sky—toward the Astral Sanctuary. Chapter 6 awaits!',
          isWizard: true,
        ),
      ],
      objectives: [
        StoryObjective(
          id: 'ch5_unlock',
          title: 'Sail to Sunny Shores',
          description: 'Reach Lv 14 and unlock the Sunny Shores island.',
          type: StoryObjectiveType.unlockIsland,
          targetId: 'beach',
          rewardCoins: 4500,
          rewardXp: 1100,
        ),
        StoryObjective(
          id: 'ch5_habitat',
          title: 'Establish the Cove',
          description: 'Place a Beach Cove habitat on Sunny Shores.',
          type: StoryObjectiveType.placeBuilding,
          targetId: 'beach-cove',
          rewardCoins: 5000,
          rewardKibble: 600,
          rewardXp: 1200,
        ),
        StoryObjective(
          id: 'ch5_dog',
          title: 'Assemble the Coastal Crew',
          description: 'Adopt a Golden Retriever or Labrador Retriever.',
          type: StoryObjectiveType.adoptBreed,
          targetIds: ['golden-retriever', 'labrador'],
          rewardCoins: 6000,
          rewardCrystals: 15,
          rewardXp: 1400,
        ),
        StoryObjective(
          id: 'ch5_adult',
          title: 'Raise a True Adult Guardian',
          description: 'Raise any dog to Level 12 (Adult stage).',
          type: StoryObjectiveType.raiseDogStage,
          targetValue: 12,
          rewardCoins: 7500,
          rewardCrystals: 18,
          rewardXp: 1600,
        ),
      ],
      completionCoins: 16000,
      completionCrystals: 35,
      completionKibble: 1200,
      completionXp: 2200,
    ),

    // =========================================================================
    // CHAPTER 6: ASTRAL SANCTUARY
    // =========================================================================
    StoryChapter(
      chapterNumber: 6,
      id: 'ch6_astral',
      islandId: 'legendary',
      title: 'The Harmony Beacon',
      subtitle: 'Chapter 6 • Astral Sanctuary',
      storySummary:
          'You have reached the celestial heart of Dogtopia! Rebuild the '
          'Legendary Realm, unite Celeste and Chronos with the heroes of all '
          'six islands, and reignite the Harmony Beacon to heal the Great '
          'Shattering forever.',
      guardianName: 'Celeste',
      guardianBreed: 'Astral Hound',
      guardianPortraitAsset: 'assets/itemsInShop/dogs/AstralAdultSit.png',
      sceneBackgroundAsset: 'assets/story/ch6_slide1_sanctuary.png',
      accentColor: Color(0xFFA855F7),
      keepsakeName: 'Crown of Six Paws',
      keepsakeDescription:
          'The highest honor of Dogtopia, awarded for uniting all six islands.',
      introLines: [
        StoryDialogueLine(
          speaker: 'Elder Barnaby',
          speakerTitle: 'Keeper of the Six Islands',
          portraitAsset: _wizardPortrait,
          slideImageAsset: 'assets/story/ch6_slide1_sanctuary.png',
          hidePortrait: true,
          voiceStyle: 'wizard',
          voicePitch: 0.82,
          voiceRate: 0.85,
          text:
              'At last—the Astral Sanctuary! Here stands the dormant Harmony '
              'Beacon, waiting for all six islands’ light to unite once more.',
          isWizard: true,
        ),
        StoryDialogueLine(
          speaker: 'Celeste',
          speakerTitle: 'Astral Hound • Inspired by Sirius & Canis Major (~3000 BCE)',
          portraitAsset: 'assets/itemsInShop/dogs/AstralAdultSit.png',
          slideImageAsset: 'assets/story/ch6_slide2_astral_lore.png',
          hidePortrait: true,
          voiceStyle: 'playful',
          voicePitch: 1.06,
          voiceRate: 0.90,
          text:
              'Welcome, Caretaker! I’m Celeste, the Astral Hound—inspired by '
              'Canis Major and Sirius, the “Dog Star” charted by ancient '
              'astronomers since 3000 BCE!',
        ),
        StoryDialogueLine(
          speaker: 'Chronos',
          speakerTitle: 'Chronos Dog • 15,000+ Years of Companionship',
          portraitAsset: 'assets/itemsInShop/dogs/ChronosAdultSit.png',
          slideImageAsset: 'assets/story/ch6_slide3_chronos_lore.png',
          hidePortrait: true,
          voiceStyle: 'muscular',
          voicePitch: 0.68,
          voiceRate: 0.85,
          text:
              'I am Chronos, keeper of time. For over 15,000 years, dogs have '
              'walked beside humanity—from ancient campfires to every corner of '
              'the world.',
        ),
        StoryDialogueLine(
          speaker: 'Elder Barnaby',
          speakerTitle: 'Keeper of the Six Islands',
          portraitAsset: _wizardPortrait,
          slideImageAsset: 'assets/story/ch6_slide4_legendary_realm.webp',
          hidePortrait: true,
          voiceStyle: 'wizard',
          voicePitch: 0.82,
          voiceRate: 0.85,
          text:
              'Forge the Legendary Realm habitat and welcome an Astral Hound or '
              'Chronos Dog to awaken the Crown of Six Paws!',
          isWizard: true,
        ),
        StoryDialogueLine(
          speaker: 'Celeste',
          speakerTitle: 'Keeper of the Stars',
          portraitAsset: 'assets/itemsInShop/dogs/AstralAdultSit.png',
          slideImageAsset: 'assets/story/ch6_slide5_beacon_quest.webp',
          hidePortrait: true,
          voiceStyle: 'playful',
          voicePitch: 1.06,
          voiceRate: 0.90,
          text:
              'You journeyed across all six islands to awaken us—Dogtopia’s two '
              'Legendary Heroes! Now let’s ignite the Harmony Beacon and end '
              'Lord Umbra’s curse!',
        ),
      ],
      outroLines: [
        StoryDialogueLine(
          speaker: 'Celeste',
          speakerTitle: 'Keeper of the Stars',
          portraitAsset: 'assets/itemsInShop/dogs/AstralAdultSit.png',
          slideImageAsset: 'assets/story/ch6_outro1_beacon_ignited.webp',
          hidePortrait: true,
          voiceStyle: 'playful',
          voicePitch: 1.06,
          voiceRate: 0.90,
          text:
              'Behold! All six Paws of Harmony shine as one, shattering Lord '
              'Umbra’s curse forever! The Crown of Six Paws is yours!',
        ),
        StoryDialogueLine(
          speaker: 'Elder Barnaby',
          speakerTitle: 'Keeper of the Six Islands',
          portraitAsset: _wizardPortrait,
          slideImageAsset: 'assets/story/ch6_outro2_six_islands_united.webp',
          hidePortrait: true,
          voiceStyle: 'wizard',
          voicePitch: 0.82,
          voiceRate: 0.85,
          text:
              'Dogtopia’s golden age has returned! You awakened the two '
              'Legendary Heroes and united every island—your legend will live '
              'forever!',
          isWizard: true,
        ),
      ],
      objectives: [
        StoryObjective(
          id: 'ch6_unlock',
          title: 'Ascend to the Stars',
          description: 'Reach Lv 20 and unlock the Astral Sanctuary island.',
          type: StoryObjectiveType.unlockIsland,
          targetId: 'legendary',
          rewardCoins: 8000,
          rewardCrystals: 20,
          rewardXp: 1800,
        ),
        StoryObjective(
          id: 'ch6_habitat',
          title: 'Forge the Legendary Realm',
          description: 'Place a Legendary Realm habitat on Astral Sanctuary.',
          type: StoryObjectiveType.placeBuilding,
          targetId: 'legendary-realm',
          rewardCoins: 10000,
          rewardCrystals: 25,
          rewardXp: 2200,
        ),
        StoryObjective(
          id: 'ch6_dog',
          title: 'Awaken a Celestial Guardian',
          description: 'Adopt an Astral Hound or Chronos Dog.',
          type: StoryObjectiveType.adoptBreed,
          targetIds: ['astral-hound', 'chronos-dog'],
          rewardCoins: 15000,
          rewardCrystals: 40,
          rewardXp: 2800,
        ),
      ],
      completionCoins: 30000,
      completionCrystals: 80,
      completionKibble: 2500,
      completionXp: 4000,
    ),
  ];

  static const List<DogHistoryFact> dogHistories = [
    DogHistoryFact(
      breedId: 'english-bulldog',
      breedName: 'English Bulldog',
      islandId: 'meadow',
      originCountry: 'England (United Kingdom)',
      eraYears: '13th–16th century • Modern breed: 1860s–1875',
      historySummary:
          'Originated in medieval England as sturdy working dogs. After '
          'bull-baiting was outlawed in 1835, breeders in London (founding '
          'the Bulldog Club in 1875) transformed them into calm, affectionate '
          'companion dogs.',
      portraitAsset: 'assets/itemsInShop/dogs/BulldogAdultSit.png',
    ),
    DogHistoryFact(
      breedId: 'pug',
      breedName: 'Toy Pug',
      islandId: 'meadow',
      originCountry: 'China (later Netherlands & England)',
      eraYears: '~200 BCE – 200 CE (Han Dynasty) • Europe: 1572',
      historySummary:
          'One of the oldest dog breeds in the world, treasured by Chinese '
          'emperors during the Han Dynasty. Dutch traders brought Pugs to '
          'Europe in the late 1500s, where one famously saved Prince William '
          'of Orange in 1572.',
      portraitAsset: 'assets/itemsInShop/dogs/PugAdultSit.png',
    ),
    DogHistoryFact(
      breedId: 'pharaoh-hound',
      breedName: 'Pharaoh Hound',
      islandId: 'desert',
      originCountry: 'Malta (Ancient Mediterranean roots)',
      eraYears: '~3,000+ years ago • National Dog of Malta: 1979',
      historySummary:
          'Known in Malta as Kelb tal-Fenek, this ancient sighthound was '
          'brought to the island by Phoenician traders and preserved for over '
          '2,000 years before being named Malta’s National Dog in 1979.',
      portraitAsset: 'assets/itemsInShop/dogs/PharaohAdultSit.png',
    ),
    DogHistoryFact(
      breedId: 'german-shepherd',
      breedName: 'German Shepherd',
      islandId: 'desert',
      originCountry: 'Germany',
      eraYears: '1899 (Standardized by Captain Max von Stephanitz)',
      historySummary:
          'Created in Germany in 1899 by uniting traditional herding dogs, '
          'the German Shepherd became renowned worldwide for intelligence, '
          'courage, and devotion as a working and family guardian.',
      portraitAsset: 'assets/itemsInShop/dogs/GermanAdultSit.png',
    ),
    DogHistoryFact(
      breedId: 'arctic-husky',
      breedName: 'Arctic Husky',
      islandId: 'ice',
      originCountry: 'Siberia (Chukotka) & Alaska (USA)',
      eraYears: '3,000+ years ago • Alaska: 1908 • Nome Serum Run: 1925',
      historySummary:
          'Bred by the Chukchi people of Siberia for thousands of years as '
          'tireless sled dogs, Huskies were brought to Alaska in 1908 and '
          'became world-famous in 1925 for delivering life-saving medicine to Nome.',
      portraitAsset: 'assets/itemsInShop/dogs/HuskyAdultSit.png',
    ),
    DogHistoryFact(
      breedId: 'white-samoyed',
      breedName: 'White Samoyed',
      islandId: 'ice',
      originCountry: 'Siberia (Russia)',
      eraYears: 'Ancient Siberian roots • England: 1889 • South Pole: 1911',
      historySummary:
          'Named after the Samoyedic people of Siberia who bred them to herd '
          'reindeer and keep families warm, Samoyeds were brought to England in '
          '1889 and pulled sleds on Roald Amundsen’s 1911 South Pole expedition.',
      portraitAsset: 'assets/itemsInShop/dogs/WhiteSamoyedAdultSit.png',
    ),
    DogHistoryFact(
      breedId: 'beagle',
      breedName: 'Forest Beagle',
      islandId: 'forest',
      originCountry: 'England (United Kingdom)',
      eraYears: '1500s (Pocket Beagles) • Modern breed club: 1890',
      historySummary:
          'Cheerful scent hounds kept in England since the 14th–16th '
          'centuries—including tiny Pocket Beagles favored by Queen Elizabeth I '
          'in the 1500s—before the modern Beagle was standardized in 1890.',
      portraitAsset: 'assets/itemsInShop/dogs/BeagleAdultSit.png',
    ),
    DogHistoryFact(
      breedId: 'shiba-inu',
      breedName: 'Japanese Shiba',
      islandId: 'forest',
      originCountry: 'Japan',
      eraYears: '~300 BCE (Ancient Japan) • Natural Monument: 1936',
      historySummary:
          'One of Japan’s oldest native breeds, originally bred to hunt small '
          'game in the rugged mountain forests of Honshu, and officially '
          'designated a Natural Monument of Japan in 1936.',
      portraitAsset: 'assets/itemsInShop/dogs/ShibaAdultSit.png',
    ),
    DogHistoryFact(
      breedId: 'golden-retriever',
      breedName: 'Golden Retriever',
      islandId: 'beach',
      originCountry: 'Scotland (United Kingdom)',
      eraYears: '1868 (Scottish Highlands) • Recognized: 1911',
      historySummary:
          'Developed in 1868 at Guisachan Estate in the Scottish Highlands by '
          'Lord Tweedmouth, who crossed a yellow retriever with a Tweed Water '
          'Spaniel to create a gentle, devoted swimmer and retriever.',
      portraitAsset: 'assets/itemsInShop/dogs/GoldenRetrieverAdultSit.png',
    ),
    DogHistoryFact(
      breedId: 'labrador',
      breedName: 'Labrador Retriever',
      islandId: 'beach',
      originCountry: 'Newfoundland & Labrador, Canada',
      eraYears: '1700s–1800s (St. John’s Water Dog) • Recognized: 1903',
      historySummary:
          'Descended from the St. John’s Water Dogs that helped Canadian '
          'fishermen haul nets in icy waters during the 1700s–1800s, before '
          'being refined in England in the 1830s and recognized in 1903.',
      portraitAsset: 'assets/itemsInShop/dogs/LabradorAdultSit.png',
    ),
    DogHistoryFact(
      breedId: 'astral-hound',
      breedName: 'Astral Hound',
      islandId: 'legendary',
      originCountry: 'Celestial Lore (Sirius & Canis Major)',
      eraYears: '~3000 BCE (Ancient Astronomy)',
      historySummary:
          'A mythical guardian of Dogtopia inspired by Canis Major and '
          'Sirius—the brightest star in the night sky, known as the “Dog Star” '
          'and tracked by ancient Egyptian and Greek astronomers since ~3000 BCE.',
      portraitAsset: 'assets/itemsInShop/dogs/AstralAdultSit.png',
    ),
    DogHistoryFact(
      breedId: 'chronos-dog',
      breedName: 'Chronos Dog',
      islandId: 'legendary',
      originCountry: 'Global Heritage (Human-Dog Bond)',
      eraYears: '15,000+ Years Ago – Present',
      historySummary:
          'A legendary guardian honoring more than 15,000 years of real-world '
          'history between humans and dogs—making dogs humanity’s very first '
          'and most loyal domesticated companions.',
      portraitAsset: 'assets/itemsInShop/dogs/ChronosAdultSit.png',
    ),
  ];

  static List<DogHistoryFact> dogHistoriesForIsland(String islandId) {
    return dogHistories.where((d) => d.islandId == islandId).toList();
  }

  static StoryChapter chapterForIsland(String islandId) {
    return chapters.firstWhere(
      (c) => c.islandId == islandId,
      orElse: () => chapters.first,
    );
  }

  static StoryChapter? findById(String id) {
    for (final c in chapters) {
      if (c.id == id) return c;
    }
    return null;
  }
}
