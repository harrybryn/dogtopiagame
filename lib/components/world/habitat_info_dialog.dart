import 'package:flutter/material.dart';
import '../../models/habitat_model.dart';
import '../../models/habitat_catalog.dart';
import '../common/generic_modal.dart';

class HabitatInfoDialog extends StatelessWidget {
  final HabitatModel habitat;
  final Function(HabitatModel)? onOpenCare;

  const HabitatInfoDialog({
    super.key,
    required this.habitat,
    this.onOpenCare,
  });

  static ({String chapterTag, String storyLore, String sanctuaryRole}) _loreFor(
    String habitatId,
    HabitatCatalogItem? catItem,
  ) {
    switch (habitatId) {
      case 'garden-park':
        return (
          chapterTag: 'CHAPTER 1 • MEADOW SANCTUARY',
          storyLore:
              'When Lord Umbra shattered the united sky-realm, Meadow Sanctuary was the first island to hold onto its warmth. Beneath the old oak fence, Biscuit the English Bulldog guarded the cracked Paw-Crest until Elder Barnaby found you—the Keeper meant to rekindle the garden’s emerald light.',
          sanctuaryRole:
              'Home to loyal Toy & Companion breeds. Keep it hydrated to boost Paw Coin collection.',
        );
      case 'desert-oasis':
        return (
          chapterTag: 'CHAPTER 2 • SUNLIT DESERT',
          storyLore:
              'After the Shattering, the Sunlit Desert’s ancient sandstone shrine sank beneath dry golden dunes. Only the Desert Oasis spring kept a single ember of life glowing, waiting for Anubis the Pharaoh Hound and a Keeper brave enough to unseal the buried Sun Medallion.',
          sanctuaryRole:
              'A warm-climate haven for Desert Guardians. Stores up to 4 companions thriving in desert heat.',
        );
      case 'snowy-peak':
        return (
          chapterTag: 'CHAPTER 3 • FROSTY PEAK',
          storyLore:
              'High above the clouds, Umbra’s winter gale froze the ancient Glacier Seal around Frosty Peak. Aurora the Arctic Husky and the smiling Samoyeds huddled inside this frost haven, keeping the Frost Medallion’s heartbeat alive until the hearth fires returned.',
          sanctuaryRole:
              'An alpine frost shelter built for snow runners and cold-weather guardians.',
        );
      case 'forest-meadow':
        return (
          chapterTag: 'CHAPTER 4 • EMERALD FOREST',
          storyLore:
              'Deep within the Whispering Hollow, shadow mist tangled the roots of the ancient canopy. Koda the Japanese Shiba and sharp-nosed Forest Beagles patrolled this mossy clearing, protecting the hidden Forest Medallion from Umbra’s creeping gloom.',
          sanctuaryRole:
              'A woodland clearing where keen-nosed trackers and forest sentinels gather.',
        );
      case 'beach-cove':
        return (
          chapterTag: 'CHAPTER 5 • CRYSTAL BEACH',
          storyLore:
              'When the Shattering split the sky-seas, the Sunken Compass drifted into Crystal Beach’s coral lagoon. Sunny the Golden Retriever and fearless Labradors dove along this sunny cove each tide, guiding lost islanders back toward the Astral Sky.',
          sanctuaryRole:
              'A breezy shoreline sanctuary for coastal swimmers and tide-runners.',
        );
      case 'legendary-realm':
        return (
          chapterTag: 'CHAPTER 6 • ASTRAL PEAK',
          storyLore:
              'At the crown of the six floating islands stands the Astral Realm, where the Beacon of the Six Paws once united every dog in harmony. Here the Astral Hound and Chronos Dog weave starlight and time itself to mend the sky-realm forever.',
          sanctuaryRole:
              'Sacred high-altitude sanctuary reserved for Dogtopia’s mythic celestial guardians.',
        );
      case 'breeding-den':
        return (
          chapterTag: 'SANCTUARY FACILITY • HEARTSTONE DEN',
          storyLore:
              'Built around a warm Hearthstone crystal, the Breeding Den was blessed by Elder Barnaby so Dogtopia’s bravest Adult companions can pass their courage, coat, and spirit to a new generation of puppies.',
          sanctuaryRole:
              'Unites two Adult (Lv.12+) dogs of the same breed to raise new sanctuary companions.',
        );
      case 'water-station':
        return (
          chapterTag: 'SANCTUARY FACILITY • SKY-SPRING WELL',
          storyLore:
              'Before the Shattering, sky-rivers flowed freely across every island. Elder Barnaby’s engineers crafted this Water Station to draw pure cloud-spring water back up to the surface, keeping every pup hydrated and full of energy.',
          sanctuaryRole:
              'Keeps island habitats hydrated (+15% coin rate) and triggers 2X Hydration Rush.',
        );
      case 'dogfood-factory':
        return (
          chapterTag: 'SANCTUARY FACILITY • GOLDEN BAKERY',
          storyLore:
              'The aroma of toasted oats and honey biscuits from this bakery is said to have guided hungry pups out of Umbra’s fog. Every batch of kibble baked here fuels a companion’s journey from playful Puppy to mighty Adult.',
          sanctuaryRole:
              'Bakes 6 recipes of nourishing kibble to level up and evolve your dogs.',
        );
      case 'golden-palm':
        return (
          chapterTag: 'SANCTUARY DECOR • SUNLIT OASIS',
          storyLore:
              'Grown from a seed carried out of the Sunlit Desert before the Shattering, the Golden Palm’s sunlit fronds cast cool oasis shade for tired pups resting between island adventures.',
          sanctuaryRole:
              'Adds desert-oasis charm and shade along your sanctuary pathways.',
        );
      case 'bone-sign':
        return (
          chapterTag: 'SANCTUARY DECOR • KEEPER’S MARK',
          storyLore:
              'Carved by Elder Barnaby himself in the earliest days of Meadow Sanctuary, this cheerful bone signpost welcomes lost sky-pups home and marks every island as safe ground.',
          sanctuaryRole:
              'A welcoming landmark celebrating the bond between Keepers and companions.',
        );
      default:
        return (
          chapterTag: 'SANCTUARY LANDMARK',
          storyLore:
              catItem?.desc ??
              'A handcrafted Dogtopia landmark placed to bring warmth, pride, and harmony back to the shattered sky-islands.',
          sanctuaryRole:
              catItem?.tagline ?? 'Adds charm and story spirit to your sanctuary.',
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final catItem = HabitatCatalog.findById(habitat.habitatId);
    final lore = _loreFor(habitat.habitatId, catItem);
    final isCompact = MediaQuery.sizeOf(context).height < 520;
    final statusLabel = habitat.type == 'habitat'
        ? '${habitat.dogs.length} / 4 Dogs Resident'
        : (habitat.type == 'decor'
            ? 'Sanctuary Decor'
            : 'Care & Resource Facility');

    return GenericModal(
      title: habitat.name.toUpperCase(),
      scrollable: false,
      onClose: () => Navigator.of(context).pop(),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ── Left Column: Large Artwork + Summary + Companions ──
          Expanded(
            flex: 4,
            child: SingleChildScrollView(
              child: Container(
                padding: EdgeInsets.all(isCompact ? 10 : 14),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFFFFFFFF),
                      Color(0xFFFFFBF2),
                      Color(0xFFFAECD5),
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  border:
                      Border.all(color: const Color(0xFF92400E), width: 1.6),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (catItem != null)
                      Container(
                        width: double.infinity,
                        height: isCompact ? 96 : 150,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFEF3C7),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: const Color(0xFFD97706),
                            width: 1.2,
                          ),
                        ),
                        child: Image.asset(
                          catItem.assetImage,
                          fit: BoxFit.contain,
                          filterQuality: FilterQuality.high,
                        ),
                      ),
                    SizedBox(height: isCompact ? 8 : 10),
                    Text(
                      habitat.name,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: const Color(0xFF3B1404),
                        fontFamily: 'Lilita One',
                        fontSize: isCompact ? 14.5 : 17,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      statusLabel,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Color(0xFFB45309),
                        fontFamily: 'Fredoka',
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      catItem?.element ?? 'Island Sanctuary',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Color(0xFF059669),
                        fontFamily: 'Fredoka',
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (habitat.type == 'habitat') ...[
                      const SizedBox(height: 10),
                      const Text(
                        'RESIDENT COMPANIONS',
                        style: TextStyle(
                          color: Color(0xFF78350F),
                          fontFamily: 'Lilita One',
                          fontSize: 11.5,
                          letterSpacing: 0.4,
                        ),
                      ),
                      const SizedBox(height: 6),
                      if (habitat.dogs.isEmpty)
                        const Text(
                          'No dogs resident yet. Adopt a pup from the Shop!',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Color(0xFF78350F),
                            fontFamily: 'Fredoka',
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        )
                      else
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          alignment: WrapAlignment.center,
                          children: habitat.dogs.map((dog) {
                            return Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: const Color(0xFFD97706),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.pets,
                                    color: Colors.amber,
                                    size: 13,
                                  ),
                                  const SizedBox(width: 4),
                                  Flexible(
                                    child: Text(
                                      '${dog.name} • Lv.${dog.level}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: Color(0xFF3B1404),
                                        fontFamily: 'Lilita One',
                                        fontSize: 11,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                    ],
                  ],
                ),
              ),
            ),
          ),
          SizedBox(width: isCompact ? 10 : 14),

          // ── Right Column: Text-Based Dogtopia Story Description ──
          Expanded(
            flex: 6,
            child: SingleChildScrollView(
              child: Container(
                padding: EdgeInsets.all(isCompact ? 12 : 16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFFFBF2), Color(0xFFFAECD5)],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  border:
                      Border.all(color: const Color(0xFF92400E), width: 1.6),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'DOGTOPIA CHRONICLE',
                      style: TextStyle(
                        color: Color(0xFF78350F),
                        fontFamily: 'Lilita One',
                        fontSize: 13,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF3B1404),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        lore.chapterTag,
                        style: const TextStyle(
                          color: Color(0xFFFEF08A),
                          fontFamily: 'Lilita One',
                          fontSize: 10.5,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                    SizedBox(height: isCompact ? 8 : 12),
                    Text(
                      lore.storyLore,
                      style: TextStyle(
                        color: const Color(0xFF3B1404),
                        fontFamily: 'Fredoka',
                        fontSize: isCompact ? 12 : 13.5,
                        fontWeight: FontWeight.w600,
                        height: 1.45,
                      ),
                    ),
                    SizedBox(height: isCompact ? 10 : 14),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 9,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFEF3C7),
                        borderRadius: BorderRadius.circular(11),
                        border: Border.all(
                          color: const Color(0xFFD97706),
                          width: 1.2,
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.auto_stories_rounded,
                            size: 16,
                            color: Color(0xFFB45309),
                          ),
                          const SizedBox(width: 7),
                          Expanded(
                            child: Text(
                              lore.sanctuaryRole,
                              style: TextStyle(
                                color: const Color(0xFF78350F),
                                fontFamily: 'Fredoka',
                                fontSize: isCompact ? 11.5 : 12.5,
                                fontWeight: FontWeight.w700,
                                height: 1.35,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
