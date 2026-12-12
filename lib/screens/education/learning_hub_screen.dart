import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../data/education_data.dart';
import '../../data/user_progress_manager.dart';
import '../../data/video_education_data.dart';
import '../../models/education_model.dart';
import '../../models/video_education_model.dart';
import '../../theme/app_palette.dart';
import '../../widgets/seismic_ui.dart';
import 'education_detail_screen.dart';
import 'video_detail_screen.dart';

/// Tab Belajar terpadu: menyatukan Modul Belajar dan Video Edukasi dalam satu halaman.
class LearningHubScreen extends StatefulWidget {
  final bool embedded;
  final ValueNotifier<int>? subTabNotifier;

  const LearningHubScreen({
    super.key,
    this.embedded = true,
    this.subTabNotifier,
  });

  @override
  State<LearningHubScreen> createState() => _LearningHubScreenState();
}

class _LearningHubScreenState extends State<LearningHubScreen> {
  final UserProgressManager _progress = UserProgressManager();
  int _selectedSubTab = 0; // 0 = Modul, 1 = Video

  @override
  void initState() {
    super.initState();
    _selectedSubTab = widget.subTabNotifier?.value ?? 0;
    widget.subTabNotifier?.addListener(_onExternalSubTabChanged);
    UserProgressManager.progressNotifier.addListener(_onProgressUpdated);
  }

  void _onExternalSubTabChanged() {
    final int next = widget.subTabNotifier?.value ?? 0;
    if (mounted && next != _selectedSubTab) {
      setState(() => _selectedSubTab = next);
    }
  }

  void _onProgressUpdated() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    widget.subTabNotifier?.removeListener(_onExternalSubTabChanged);
    UserProgressManager.progressNotifier.removeListener(_onProgressUpdated);
    super.dispose();
  }

  void _switchSubTab(int index) {
    if (_selectedSubTab == index) return;
    HapticFeedback.selectionClick();
    setState(() => _selectedSubTab = index);
    if (widget.subTabNotifier != null && widget.subTabNotifier!.value != index) {
      widget.subTabNotifier!.value = index;
    }
  }

  @override
  Widget build(BuildContext context) {
    final Widget body = Column(
      children: [
        SeismicHeaderBar(
          eyebrow: 'BELAJAR SIAGA GEMPA',
          title: 'PUSAT BELAJAR',
          subtitle:
              'Baca modul singkat dan tonton video animasi mitigasi Maluku Utara.',
          onBack: widget.embedded ? null : () => Navigator.pop(context),
          trailing: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: AppPalette.sunny,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.bolt_rounded,
                  size: 14,
                  color: AppPalette.navy,
                ),
                const SizedBox(width: 3),
                Text(
                  '${_progress.activityPoints} XP',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                    color: AppPalette.navy,
                  ),
                ),
              ],
            ),
          ),
          bottomChild: _buildSubTabSwitcher(),
        ),
        Expanded(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
            child: _selectedSubTab == 0
                ? _buildModulesSection()
                : _buildVideosSection(),
          ),
        ),
      ],
    );

    if (widget.embedded) return body;
    return SeismicScreenShell(child: body);
  }

  Widget _buildSubTabSwitcher() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.28),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
      ),
      child: Row(
        children: [
          _buildSubTabButton(
            index: 0,
            icon: Icons.menu_book_rounded,
            label: 'Modul (${EducationData.topics.length})',
          ),
          const SizedBox(width: 6),
          _buildSubTabButton(
            index: 1,
            icon: Icons.play_circle_filled_rounded,
            label: 'Video (${VideoEducationData.videos.length})',
          ),
        ],
      ),
    );
  }

  Widget _buildSubTabButton({
    required int index,
    required IconData icon,
    required String label,
  }) {
    final bool active = _selectedSubTab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => _switchSubTab(index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            color: active ? AppPalette.sunny : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 16,
                color: active ? AppPalette.navy : AppPalette.textWarm,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w900,
                  color: active ? AppPalette.navy : AppPalette.textWarm,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildModulesSection() {
    final int done = _progress.completedModuleCount;
    final int total = EducationData.topics.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildProgressStrip(
          icon: Icons.auto_stories_rounded,
          eyebrow: 'PROGRES MODUL',
          title: '$done dari $total modul selesai dibaca',
          badge: '20 poin / modul',
        ),
        const SizedBox(height: 16),
        ...EducationData.topics.asMap().entries.map((entry) {
          final int idx = entry.key;
          final EducationTopic topic = entry.value;
          return _buildTopicCard(topic, idx);
        }),
      ],
    );
  }

  Widget _buildTopicCard(EducationTopic topic, int idx) {
    final int percent = _progress.moduleReadPercent(topic.id);
    final bool completed = _progress.isModuleCompleted(topic.id);

    final List<LinearGradient> gradients = [
      AppPalette.skyGradient,
      AppPalette.coralGradient,
      AppPalette.mintGradient,
      AppPalette.sunnyGradient,
    ];
    final List<IconData> icons = [
      Icons.public_rounded,
      Icons.security_rounded,
      Icons.backpack_rounded,
      Icons.directions_walk_rounded,
    ];

    final LinearGradient gradient = gradients[idx % gradients.length];
    final IconData icon = icons[idx % icons.length];
    final bool darkIcon = idx % gradients.length == 3;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: warmCardDecoration(
        radius: 20,
        borderColor: completed ? AppPalette.mintDeep : AppPalette.lineBorder,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () {
            HapticFeedback.lightImpact();
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => EducationDetailScreen(topic: topic),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        gradient: gradient,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        icon,
                        color: darkIcon ? AppPalette.navy : Colors.white,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            topic.title,
                            style: const TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w900,
                              color: AppPalette.navy,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            topic.shortDescription,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: AppPalette.inkSoft,
                              height: 1.35,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
                    Icon(
                      completed
                          ? Icons.check_circle_rounded
                          : Icons.chevron_right_rounded,
                      color:
                          completed ? AppPalette.mintDeep : AppPalette.inkSoft,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: Container(
                          height: 6,
                          color: AppPalette.trackLight,
                          child: FractionallySizedBox(
                            alignment: Alignment.centerLeft,
                            widthFactor: (percent / 100).clamp(0.0, 1.0),
                            child: Container(
                              color: completed
                                  ? AppPalette.mintDeep
                                  : AppPalette.crimson,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      completed ? 'Selesai (+20 poin)' : '$percent%',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: completed
                            ? AppPalette.mintDeep
                            : AppPalette.inkSoft,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildVideosSection() {
    final int watched = _progress.watchedVideoCount;
    final int total = VideoEducationData.videos.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildProgressStrip(
          icon: Icons.ondemand_video_rounded,
          eyebrow: 'PROGRES VIDEO',
          title: '$watched dari $total video sudah ditonton',
          badge: '10 poin / video',
        ),
        const SizedBox(height: 16),
        ...VideoEducationData.videos.map(_buildVideoCard),
      ],
    );
  }

  Widget _buildVideoCard(VideoEducationModel video) {
    final bool watched = _progress.isVideoCompleted(video.id);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: warmCardDecoration(
        radius: 20,
        borderColor: watched ? AppPalette.mintDeep : AppPalette.lineBorder,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () {
            HapticFeedback.lightImpact();
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => VideoDetailScreen(video: video),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    gradient: watched
                        ? AppPalette.mintGradient
                        : AppPalette.skyGradient,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    watched
                        ? Icons.check_circle_rounded
                        : Icons.play_arrow_rounded,
                    color: Colors.white,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color:
                                    AppPalette.skyDeep.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                video.category,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w900,
                                  color: AppPalette.skyDeep,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            video.duration,
                            style: const TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: AppPalette.inkSoft,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        video.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                          color: AppPalette.navy,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        watched ? 'Sudah ditonton (+10 poin)' : 'Ketuk untuk putar',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: watched
                              ? AppPalette.mintDeep
                              : AppPalette.inkSoft,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: AppPalette.inkSoft,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProgressStrip({
    required IconData icon,
    required String eyebrow,
    required String title,
    required String badge,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: darkCardDecoration(
        borderColor: AppPalette.sunny.withValues(alpha: 0.4),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: AppPalette.sunny.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: AppPalette.sunny, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  eyebrow,
                  style: const TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w900,
                    color: AppPalette.sunny,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: AppPalette.sunny.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              badge,
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                color: AppPalette.sunny,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
