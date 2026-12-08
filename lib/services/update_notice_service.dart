import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UpdateNoticeEntry {
  final String title;
  final String description;
  final String tag;

  const UpdateNoticeEntry({
    required this.title,
    required this.description,
    required this.tag,
  });
}

class UpdatePatch {
  final String id;
  final String title;
  final String date;
  final String summary;
  final List<UpdateNoticeEntry> entries;

  const UpdatePatch({
    required this.id,
    required this.title,
    required this.date,
    required this.summary,
    required this.entries,
  });
}

class UpdateNoticeService {
  static final UpdateNoticeService instance = UpdateNoticeService._internal();
  UpdateNoticeService._internal();

  static const String currentUpdateId = '2026-12-08-v3';
  static const String currentUpdateTitle = 'Island Rules, Factory & Story Update';
  static const String currentUpdateDate = 'December 8, 2026';

  static const String _prefPopupSeenPrefix = 'dogtopia_update_popup_seen_';
  static const String _prefMailReadPrefix = 'dogtopia_update_mail_read_';

  final ValueNotifier<int> unreadNotifier = ValueNotifier<int>(1);

  bool _initialized = false;
  bool _popupSeen = false;
  bool _mailRead = false;

  bool get isPopupSeen => _popupSeen;
  bool get isMailRead => _mailRead;
  int get unreadCount => _mailRead ? 0 : 1;

  static const List<UpdatePatch> patches = [
    UpdatePatch(
      id: currentUpdateId,
      title: currentUpdateTitle,
      date: currentUpdateDate,
      summary: 'Tap READ to view the latest gameplay, factory & story updates',
      entries: [
        UpdateNoticeEntry(
          tag: 'BREEDING DEN',
          title: '1 Unique Breeding Den & Cross-Island Move',
          description:
              'Only 1 Breeding Den can be owned globally across all islands. Move it to another island with the new island picker & placement preview—moving is locked while dogs are inside or breeding is active.',
        ),
        UpdateNoticeEntry(
          tag: 'WATER STATION',
          title: '1 Water Station per Island',
          description:
              'Each island can now have 1 Water Station with its own independent hydration & rush cooldown.',
        ),
        UpdateNoticeEntry(
          tag: 'ISLAND UNLOCKS',
          title: 'Story Chapter Gate for New Islands',
          description:
              'Unlocking a new island now requires completing the previous island\'s Story Chapter in addition to reaching the required player level.',
        ),
        UpdateNoticeEntry(
          tag: 'DOGFOOD FACTORY',
          title: 'Baking Timer & Claimable Kibble Bubble',
          description:
              'The Dogfood Factory now floats a live baking countdown bubble while cooking and a floating claimable Kibble bubble as soon as baking finishes.',
        ),
        UpdateNoticeEntry(
          tag: 'WORLD & OBSTACLES',
          title: 'Cross-Island Moving & Obstacle Speed Up',
          description:
              'Habitats, facilities, and decor can now be moved between unlocked islands. Obstacle clearing uses the unified construction progress bar and supports Diamond Speed Up.',
        ),
        UpdateNoticeEntry(
          tag: 'STORY & SHOP',
          title: 'Live Dog Level Story Progress & Adoption Tabs',
          description:
              'Fixed "Train a Young Companion" (and Adult) story missions to track your dog\'s level live as you feed, and restored Dog Adoptions island filter tabs.',
        ),
      ],
    ),
    UpdatePatch(
      id: '2026-12-07-v2',
      title: 'Island & Gameplay Update',
      date: 'December 7, 2026',
      summary: 'Tap READ to view all previous island & gameplay updates',
      entries: [
        UpdateNoticeEntry(
          tag: 'WATER STATION',
          title: 'Independent Cooldown per Island',
          description:
              'Each island now has its own Water Station cooldown and hydration rush. Hydrating one island will no longer trigger cooldowns on your other islands.',
        ),
        UpdateNoticeEntry(
          tag: 'BREEDING & SHOP',
          title: 'Island-Specific Breeding Den & Adoption',
          description:
              'You can now build one Breeding Den per island. Both breeding selection and dog adoption in the store are filtered to the breeds assigned to your current island.',
        ),
        UpdateNoticeEntry(
          tag: 'LEGENDARY',
          title: 'Legendary Island Coins & Diamonds',
          description:
              'Legendary Island habitats now generate 3x more Paw Coins and also produce Star Crystals (Diamonds) over time when populated with dogs.',
        ),
        UpdateNoticeEntry(
          tag: 'SYNC & PWA',
          title: 'Live Friend Sync & Auto-Refresh',
          description:
              'Visiting a friend always fetches their latest island data, and reopening or resuming the game/PWA automatically syncs updates without needing to reinstall.',
        ),
        UpdateNoticeEntry(
          tag: 'SHOP & UI',
          title: 'Direct Resource Shop & Placement Fixes',
          description:
              'Tapping (+) beside Diamonds, Coins, or Kibble opens that exact purchase tab. Moving objects is smoother, the Islands icon stays visible, and web app audio is improved.',
        ),
      ],
    ),
  ];

  static List<UpdateNoticeEntry> get entries => patches.first.entries;

  Future<void> init() async {
    if (_initialized) return;
    _initialized = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      _popupSeen =
          prefs.getBool('$_prefPopupSeenPrefix$currentUpdateId') ?? false;
      _mailRead =
          prefs.getBool('$_prefMailReadPrefix$currentUpdateId') ?? false;
      unreadNotifier.value = unreadCount;
    } catch (e) {
      debugPrint('UpdateNoticeService.init error: $e');
    }
  }

  Future<void> markPopupSeen() async {
    if (_popupSeen) return;
    _popupSeen = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('$_prefPopupSeenPrefix$currentUpdateId', true);
    } catch (e) {
      debugPrint('UpdateNoticeService.markPopupSeen error: $e');
    }
  }

  Future<void> markMailRead() async {
    if (_mailRead) return;
    _mailRead = true;
    unreadNotifier.value = 0;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('$_prefMailReadPrefix$currentUpdateId', true);
    } catch (e) {
      debugPrint('UpdateNoticeService.markMailRead error: $e');
    }
  }
}
