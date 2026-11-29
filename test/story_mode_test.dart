import 'package:flutter_test/flutter_test.dart';
import 'package:dogtopia/models/food_recipe_model.dart';
import 'package:dogtopia/models/island_model.dart';
import 'package:dogtopia/models/story_model.dart';
import 'package:dogtopia/state/game_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Story Mode', () {
    test('covers all 6 islands in order', () {
      expect(StoryCatalog.chapters.length, IslandCatalog.islands.length);
      for (int i = 0; i < IslandCatalog.islands.length; i++) {
        expect(
          StoryCatalog.chapters[i].islandId,
          IslandCatalog.islands[i].id,
        );
        expect(StoryCatalog.chapters[i].objectives, isNotEmpty);
        expect(StoryCatalog.chapters[i].introLines, isNotEmpty);
        expect(StoryCatalog.chapters[i].outroLines, isNotEmpty);
      }
    });

    test('tracks Chapter 1 objectives, awards completion, and persists', () {
      final game = GameController(startWalkthrough: false);
      addTearDown(game.dispose);

      expect(game.activeStoryChapter.id, 'ch1_meadow');
      expect(game.completedStoryChaptersCount, 0);

      // Perform gameplay actions that advance Chapter 1 objectives
      final garden = game.placedHabitats.firstWhere((h) => h.dogs.isNotEmpty);
      final dog = garden.dogs.first;
      game.feedDog(garden.id, dog.id);
      game.feedDog(garden.id, dog.id);

      final factory = game.placedHabitats.firstWhere((h) => h.isFactory);
      game.startBakingFood(factory.id, FoodRecipeModel.recipes.first);

      game.careAction('pet');
      game.careAction('play');

      garden.coinsAccumulated = 50;
      game.collectCoins(garden.id);
      garden.coinsAccumulated = 50;
      game.collectCoins(garden.id);

      final ch1 = StoryCatalog.chapters.first;
      for (final obj in ch1.objectives) {
        expect(
          game.isStoryObjectiveReady(obj),
          isTrue,
          reason: 'Expected ${obj.id} to be ready',
        );
        expect(game.claimStoryObjective(obj.id), isTrue);
      }

      expect(game.isStoryChapterCompleted(ch1), isTrue);
      expect(game.completedStoryChaptersCount, 1);
      expect(game.activeStoryChapter.id, 'ch2_desert');
      expect(game.pendingStoryCutscene?.chapter.id, 'ch1_meadow');
      expect(game.pendingStoryCutscene?.isOutro, isTrue);

      // Verify persistence round-trip
      final saved = game.toJson();
      final restored = GameController(startWalkthrough: false);
      addTearDown(restored.dispose);
      restored.loadFromJson(saved);

      expect(restored.isStoryChapterCompleted(ch1), isTrue);
      expect(restored.activeStoryChapter.id, 'ch2_desert');
    });
  });
}
