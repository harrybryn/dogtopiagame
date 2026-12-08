import 'package:flutter/material.dart';
import '../../services/audio_service.dart';
import '../../services/update_notice_service.dart';
import '../common/generic_modal.dart';
import '../common/hover_scale.dart';

class UpdateNoticeModal extends StatelessWidget {
  final VoidCallback? onClose;
  final UpdatePatch? patch;

  const UpdateNoticeModal({super.key, this.onClose, this.patch});

  @override
  Widget build(BuildContext context) {
    final activePatch = patch ?? UpdateNoticeService.patches.first;
    return GenericModal(
      title: 'WHAT\'S NEW IN DOGTOPIA',
      onClose: () {
        SoundManager.instance.playClick();
        if (onClose != null) {
          onClose!();
        } else {
          Navigator.of(context).pop();
        }
      },
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            margin: const EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(
              color: const Color(0xFF451A03),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFF59E0B), width: 1.5),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.campaign_rounded,
                  color: Color(0xFFFBBF24),
                  size: 22,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        activePatch.title,
                        style: const TextStyle(
                          color: Color(0xFFFEF3C7),
                          fontFamily: 'Lilita One',
                          fontSize: 14,
                        ),
                      ),
                      Text(
                        'Released ${activePatch.date} · Also saved in Mail',
                        style: const TextStyle(
                          color: Color(0xFFFDE68A),
                          fontFamily: 'Fredoka',
                          fontWeight: FontWeight.w700,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 2),
              itemCount: activePatch.entries.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final item = activePatch.entries[index];
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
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
                    border: Border.all(
                      color: const Color(0xFFD97706),
                      width: 1.6,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF92400E),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              item.tag,
                              style: const TextStyle(
                                color: Color(0xFFFEF3C7),
                                fontFamily: 'Lilita One',
                                fontSize: 9.5,
                                letterSpacing: 0.4,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              item.title,
                              style: const TextStyle(
                                color: Color(0xFF3B1404),
                                fontFamily: 'Lilita One',
                                fontSize: 13.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      Text(
                        item.description,
                        style: const TextStyle(
                          color: Color(0xFF78350F),
                          fontFamily: 'Fredoka',
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                          height: 1.25,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 10),
          HoverScale(
            scale: 1.04,
            onTap: () {
              SoundManager.instance.playClick();
              if (onClose != null) {
                onClose!();
              } else {
                Navigator.of(context).pop();
              }
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 10),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF10B981), Color(0xFF059669)],
                ),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFFEF3C7), width: 1.5),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x55000000),
                    blurRadius: 6,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              child: const Text(
                'GOT IT!',
                style: TextStyle(
                  color: Colors.white,
                  fontFamily: 'Lilita One',
                  fontSize: 14,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
