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

class UpdateNoticeService {
  static final UpdateNoticeService instance = UpdateNoticeService._internal();
  UpdateNoticeService._internal();

  static const String currentUpdateId = '2026-12-07-v2';
  static const String currentUpdateTitle = 'Island & Gameplay Update';
  static const String currentUpdateDate = 'December 7, 2026';

  static const String _prefPopupSeenPrefix = 'dogtopia_update_popup_seen_';
  static const String _prefMailReadPrefix = 'dogtopia_update_mail_read_';

  final ValueNotifier<int> unreadNotifier = ValueNotifier<int>(1);

  bool _initialized = false;
  bool _popupSeen = false;
  bool _mailRead = false;

  bool get isPopupSeen => _popupSeen;
  bool get isMailRead => _mailRead;
  int get unreadCount => _mailRead ? 0 : 1;

  static const List<UpdateNoticeEntry> entries = [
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
  ];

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
