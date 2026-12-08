import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:dogtopia/models/habitat_catalog.dart';
import 'package:dogtopia/models/island_model.dart';
import 'package:dogtopia/models/story_model.dart';
import 'package:dogtopia/state/game_controller.dart';

void _unlockStoryThroughChapter(GameController game, int chapterNumber) {
  final json = game.toJson();
  final completed = <String>{
    ...(json['completedStoryChapterIds'] as List<dynamic>? ?? []).map(
      (e) => e.toString(),
    ),
  };
  for (final ch in StoryCatalog.chapters) {
    if (ch.chapterNumber < chapterNumber) {
      completed.add(ch.id);
    }
  }
  json['completedStoryChapterIds'] = completed.toList();
  game.loadFromJson(json);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    const channels = [
      MethodChannel('xyz.luan/audioplayers.global'),
      MethodChannel('xyz.luan/audioplayers'),
    ];
    for (final ch in channels) {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(ch, (call) async => null);
    }
  });

  test('Water station cooldown is independent per island and persists', () {
    final game = GameController(startWalkthrough: false);
    addTearDown(game.dispose);
    game.addCurrency(coins: 50000);
    for (int i = 0; i < 5; i++) {
      game.addCurrency(xp: 5000);
    }

    expect(game.canHydratePark, isTrue);
    final bonus = game.hydratePark();
    expect(bonus, greaterThan(0));
    expect(game.canHydratePark, isFalse);
    expect(game.hydrationCooldownRemainingSeconds, greaterThan(0));

    expect(game.unlockIsland(IslandCatalog.desertIslandId), isFalse);
    _unlockStoryThroughChapter(game, 2);
    expect(game.unlockIsland(IslandCatalog.desertIslandId), isTrue);
    game.switchIsland(IslandCatalog.desertIslandId);
    expect(game.canHydratePark, isTrue);
    expect(game.hydrationCooldownRemainingSeconds, 0);

    final json = game.toJson();
    final restored = GameController(startWalkthrough: false);
    addTearDown(restored.dispose);
    restored.loadFromJson(json);

    restored.switchIsland(IslandCatalog.starterIslandId);
    expect(restored.canHydratePark, isFalse);
    restored.switchIsland(IslandCatalog.desertIslandId);
    expect(restored.canHydratePark, isTrue);
  });

  test('Breeding Den and dog adoption are scoped per island', () {
    final game = GameController(startWalkthrough: false);
    addTearDown(game.dispose);
    game.addCurrency(coins: 100000);
    while (game.level < 10) {
      game.addCurrency(xp: 5000);
    }

    final denItem = HabitatCatalog.findById('breeding-den')!;
    final waterItem = HabitatCatalog.findById('water-station')!;
    expect(game.placeHabitat(denItem, 8, 8), isTrue);
    expect(game.canPurchaseBuilding(denItem), isFalse);
    expect(game.placeHabitat(waterItem, 5, 10), isTrue);
    expect(game.canPurchaseBuilding(waterItem), isFalse);

    expect(game.unlockIsland(IslandCatalog.desertIslandId), isFalse);
    _unlockStoryThroughChapter(game, 2);
    expect(game.unlockIsland(IslandCatalog.desertIslandId), isTrue);
    game.switchIsland(IslandCatalog.desertIslandId);
    // Breeding Den is 1 total globally (must be moved); Water Station is 1 per island.
    expect(game.canPurchaseBuilding(denItem), isFalse);
    expect(game.canPurchaseBuilding(waterItem), isTrue);
    expect(game.placeHabitat(waterItem, 5, 10), isTrue);
    expect(game.canPurchaseBuilding(waterItem), isFalse);

    final oasisItem = HabitatCatalog.findById('desert-oasis')!;
    expect(game.placeHabitat(oasisItem, 12, 12), isTrue);
    final oasisHab = game.currentIslandHabitats.firstWhere(
      (h) => h.habitatId == 'desert-oasis',
    );
    game.completeConstruction(oasisHab.id);

    final bulldog =
        HabitatCatalog.dogs.firstWhere((d) => d.id == 'english-bulldog');
    final shepherd =
        HabitatCatalog.dogs.firstWhere((d) => d.id == 'german-shepherd');

    expect(game.adoptDog(bulldog, oasisHab.id), isFalse);
    expect(game.adoptDog(shepherd, oasisHab.id), isTrue);
  });

  test('Legendary Island produces boosted coins and diamonds', () {
    final game = GameController(startWalkthrough: false);
    addTearDown(game.dispose);
    game.addCurrency(coins: 500000, crystals: 200);
    while (game.level < 25) {
      game.addCurrency(xp: 50000);
    }

    expect(game.unlockIsland(IslandCatalog.legendaryIslandId), isFalse);
    _unlockStoryThroughChapter(game, 6);
    expect(game.unlockIsland(IslandCatalog.legendaryIslandId), isTrue);
    game.switchIsland(IslandCatalog.legendaryIslandId);

    final realmItem = HabitatCatalog.findById('legendary-realm')!;
    expect(game.placeHabitat(realmItem, 10, 10), isTrue);
    final realmHab = game.currentIslandHabitats.firstWhere(
      (h) => h.habitatId == 'legendary-realm',
    );
    game.completeConstruction(realmHab.id);

    final astral =
        HabitatCatalog.dogs.firstWhere((d) => d.id == 'astral-hound');
    expect(game.adoptDog(astral, realmHab.id), isTrue);

    final crystalsBefore = game.crystals;
    for (int i = 0; i < 400; i++) {
      game.tickIncome();
    }

    expect(realmHab.coinsAccumulated, greaterThan(0));
    expect(realmHab.crystalsAccumulated, greaterThan(0));
    expect(game.collectCoins(realmHab.id), isTrue);
    expect(game.crystals, greaterThan(crystalsBefore));
  });
}
