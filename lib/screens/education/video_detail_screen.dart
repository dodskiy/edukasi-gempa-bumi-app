import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../data/user_progress_manager.dart';
import '../../models/video_education_model.dart';
import '../../theme/app_palette.dart';
import '../../widgets/seismic_ui.dart';

class VideoDetailScreen extends StatefulWidget {
  final VideoEducationModel video;

  const VideoDetailScreen({super.key, required this.video});

  @override
  State<VideoDetailScreen> createState() => _VideoDetailScreenState();
}

class _VideoDetailScreenState extends State<VideoDetailScreen> {
  final UserProgressManager _progress = UserProgressManager();

  Future<void> _openYouTubeVideo() async {
    HapticFeedback.lightImpact();
    final Uri url = Uri.parse(widget.video.youtubeUrl);
    try {
      bool launched =
          await launchUrl(url, mode: LaunchMode.externalApplication);
      if (!launched) {
        launched = await launchUrl(url, mode: LaunchMode.platformDefault);
      }
      if (!mounted || !launched) return;

      final int gained =
          _progress.completeVideoWatched(videoId: widget.video.id);
      setState(() {});
      if (gained > 0) {
        ScaffoldMessenger.of(context)
          ..removeCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              behavior: SnackBarBehavior.floating,
              backgroundColor: AppPalette.mintDeep,
              margin: const EdgeInsets.fromLTRB(18, 0, 18, 18),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              content: Text(
                'Mantap! +$gained poin aktivitas dari video ini.',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Tidak dapat memutar video: $e'),
          backgroundColor: AppPalette.crimson,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool watched = _progress.isVideoCompleted(widget.video.id);
    final int points = _progress.videoActivityPoints(widget.video.id);

    return SeismicScreenShell(
      child: Column(
        children: [
          SeismicHeaderBar(
            eyebrow: 'VIDEO EDUKASI GEMPA BUMI',
            title: 'Putar & Kumpulkan Poin',
            onBack: () => Navigator.pop(context),
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: AppPalette.sunny,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                '${_progress.activityPoints} poin',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                  color: AppPalette.navy,
                ),
              ),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildPreviewCard(),
                  const SizedBox(height: 16),
                  Text(
                    widget.video.title,
                    style: antonStyle(
                      size: 22,
                      color: AppPalette.navy,
                      height: 1.15,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppPalette.coralSoft,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          widget.video.category,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w900,
                            color: AppPalette.crimson,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppPalette.lineBorder),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.timer_outlined,
                              size: 13,
                              color: AppPalette.inkSoft,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              widget.video.duration,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: AppPalette.inkSoft,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _buildRewardBanner(watched, points),
                  const SizedBox(height: 14),
                  TactileButton(
                    label: watched
                        ? 'Putar Ulang di YouTube'
                        : 'Tonton Video Sekarang (+10 Poin)',
                    showPlayBadge: true,
                    gradient: watched
                        ? AppPalette.mintGradient
                        : AppPalette.ctaGradient,
                    shadowColor:
                        watched ? AppPalette.forest : AppPalette.crimsonDark,
                    glowColor:
                        watched ? AppPalette.mintDeep : AppPalette.seismoRed,
                    onTap: _openYouTubeVideo,
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'RANGKUMAN ISI VIDEO',
                    style: antonStyle(size: 18, color: AppPalette.navy),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(15),
                    decoration: warmCardDecoration(radius: 20),
                    child: Text(
                      widget.video.fullSummary,
                      style: const TextStyle(
                        fontSize: 13,
                        height: 1.6,
                        color: AppPalette.navy,
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'POIN PEMBELAJARAN PENTING',
                    style: antonStyle(size: 18, color: AppPalette.navy),
                  ),
                  const SizedBox(height: 10),
                  ...widget.video.learningPoints.asMap().entries.map((entry) {
                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(12),
                      decoration: warmCardDecoration(radius: 16),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 24,
                            height: 24,
                            decoration: const BoxDecoration(
                              color: AppPalette.crimson,
                              shape: BoxShape.circle,
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              '${entry.key + 1}',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              entry.value,
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: AppPalette.navy,
                                height: 1.45,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPreviewCard() {
    return GestureDetector(
      onTap: _openYouTubeVideo,
      child: Container(
        height: 170,
        width: double.infinity,
        decoration: darkCardDecoration(
          borderColor: AppPalette.sunny.withValues(alpha: 0.45),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            const Positioned.fill(
              child: CustomPaint(
                painter: SeismicBackdropPainter(
                  fullScreenBuildings: false,
                  seismoYFactor: 0.5,
                  glowOpacity: 0.35,
                  showGroundFade: false,
                ),
              ),
            ),
            Container(
              width: 66,
              height: 66,
              decoration: BoxDecoration(
                gradient: AppPalette.ctaGradient,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2.5),
                boxShadow: const [
                  BoxShadow(
                    color: AppPalette.crimsonDark,
                    offset: Offset(0, 4),
                    blurRadius: 0,
                  ),
                ],
              ),
              child: const Icon(
                Icons.play_arrow_rounded,
                color: Colors.white,
                size: 38,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRewardBanner(bool watched, int points) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: watched ? AppPalette.mintSoft : AppPalette.sunnySoft,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: watched ? AppPalette.mintDeep : AppPalette.sunny,
        ),
      ),
      child: Row(
        children: [
          Icon(
            watched ? Icons.check_circle_rounded : Icons.bolt_rounded,
            color: watched ? AppPalette.mintDeep : AppPalette.sunnyDark,
            size: 20,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              watched
                  ? 'Video sudah ditonton (+$points poin aktivitas).'
                  : 'Tonton video untuk mendapatkan +10 poin aktivitas.',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: watched ? AppPalette.forest : AppPalette.navy,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
