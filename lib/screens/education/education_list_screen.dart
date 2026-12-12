import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../data/education_data.dart';
import '../../data/user_progress_manager.dart';
import '../../models/education_model.dart';
import '../../theme/app_palette.dart';
import '../../widgets/seismic_ui.dart';
import 'education_detail_screen.dart';
import 'video_list_screen.dart';

class EducationListScreen extends StatefulWidget {
  const EducationListScreen({super.key});

  @override
  State<EducationListScreen> createState() => _EducationListScreenState();
}

class _EducationListScreenState extends State<EducationListScreen> {
  final UserProgressManager _progress = UserProgressManager();

  @override
  void initState() {
    super.initState();
    UserProgressManager.progressNotifier.addListener(_onProgressUpdated);
  }

  void _onProgressUpdated() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    UserProgressManager.progressNotifier.removeListener(_onProgressUpdated);
    super.dispose();
  }

  EducationTopic _getTopicById(String id) {
    return EducationData.topics.firstWhere(
      (t) => t.id == id,
      orElse: () => EducationData.topics.first,
    );
  }

  @override
  Widget build(BuildContext context) {
    return SeismicScreenShell(
      child: Column(
        children: [
          SeismicHeaderBar(
            eyebrow: 'BACA & KUMPULKAN POIN AKTIVITAS',
            title: 'Modul Belajar Siaga Gempa',
            subtitle:
                'Pahami penyebab gempa dan cara siaga menghadapinya di Maluku Utara.',
            onBack: () {
              HapticFeedback.lightImpact();
              Navigator.pop(context);
            },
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
                  const SizedBox(width: 4),
                  Text(
                    '${_progress.activityPoints} poin',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                      color: AppPalette.navy,
                    ),
                  ),
                ],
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
                  _buildActivitySummary(),
                  const SizedBox(height: 14),
                  _buildVideoPromoBanner(context),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'SEMUA MODUL (${EducationData.topics.length})',
                          style: antonStyle(
                            size: 18,
                            color: AppPalette.navy,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppPalette.sunnySoft,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: AppPalette.sunny),
                        ),
                        child: const Text(
                          '20 poin / modul',
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w900,
                            color: AppPalette.sunnyDark,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _buildArticleCard(
                    context: context,
                    isNew: true,
                    icon: Icons.public_rounded,
                    accentGradient: AppPalette.skyGradient,
                    tagText: 'Kenali Daerahmu',
                    tagColor: AppPalette.skyDeep,
                    readTime: '3 menit baca',
                    title: 'Kenapa Maluku Utara Sering Gempa?',
                    description:
                        'Maluku Utara berada di antara tiga lempeng bumi yang besar.',
                    topic: _getTopicById('malut_geology'),
                  ),
                  _buildArticleCard(
                    context: context,
                    isNew: false,
                    icon: Icons.security_rounded,
                    accentGradient: AppPalette.coralGradient,
                    tagText: 'Langkah Cepat',
                    tagColor: AppPalette.crimson,
                    readTime: '2 menit baca',
                    title: 'Saat Gempa: Drop, Cover, Hold On',
                    description:
                        'Merunduk, berlindung, lalu berpegangan erat.',
                    topic: _getTopicById('saat_gempa'),
                  ),
                  _buildArticleCard(
                    context: context,
                    isNew: false,
                    icon: Icons.backpack_rounded,
                    accentGradient: AppPalette.mintGradient,
                    tagText: 'Ayo Bersiap',
                    tagColor: AppPalette.mintDeep,
                    readTime: '3 menit baca',
                    title: 'Siap Sebelum Gempa',
                    description:
                        'Menyiapkan kelas, rumah, dan tas siaga sebelum gempa datang.',
                    topic: _getTopicById('pra_gempa'),
                  ),
                  _buildArticleCard(
                    context: context,
                    isNew: false,
                    icon: Icons.directions_walk_rounded,
                    accentGradient: AppPalette.sunnyGradient,
                    iconColor: AppPalette.navy,
                    tagText: 'Ayo Evakuasi',
                    tagColor: AppPalette.sunnyDark,
                    readTime: '2 menit baca',
                    title: 'Setelah Gempa: Keluar dengan Aman',
                    description:
                        'Keluar dengan tertib dan waspada gempa susulan.',
                    topic: _getTopicById('pasca_gempa'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActivitySummary() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: warmCardDecoration(radius: 18),
      child: Row(
        children: [
          _summaryCell(
            icon: Icons.bolt_rounded,
            color: AppPalette.crimson,
            value: '${_progress.activityPoints}',
            label: 'Poin',
          ),
          _divider(),
          _summaryCell(
            icon: Icons.menu_book_rounded,
            color: AppPalette.skyDeep,
            value:
                '${_progress.completedModuleCount}/${EducationData.topics.length}',
            label: 'Modul',
          ),
          _divider(),
          _summaryCell(
            icon: Icons.play_circle_filled_rounded,
            color: AppPalette.mintDeep,
            value: '${_progress.watchedVideoCount}/4',
            label: 'Video',
          ),
        ],
      ),
    );
  }

  Widget _summaryCell({
    required IconData icon,
    required Color color,
    required String value,
    required String label,
  }) {
    return Expanded(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 17, color: color),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w900,
                  color: AppPalette.navy,
                ),
              ),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  color: AppPalette.inkSoft,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _divider() {
    return Container(
      width: 1,
      height: 28,
      color: AppPalette.lineBorder,
    );
  }

  Widget _buildVideoPromoBanner(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          HapticFeedback.lightImpact();
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const VideoListScreen()),
          );
        },
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: darkCardDecoration(
            borderColor: AppPalette.sunny.withValues(alpha: 0.45),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  gradient: AppPalette.ctaGradient,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(
                  Icons.play_arrow_rounded,
                  color: Colors.white,
                  size: 26,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Video Edukasi Online',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Tonton 4 video & kumpulkan poin aktivitas',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: AppPalette.textMutedDark,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppPalette.sunny,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildArticleCard({
    required BuildContext context,
    required bool isNew,
    required IconData icon,
    required LinearGradient accentGradient,
    Color iconColor = Colors.white,
    required String tagText,
    required Color tagColor,
    required String readTime,
    required String title,
    required String description,
    required EducationTopic topic,
  }) {
    final int percent = _progress.moduleReadPercent(topic.id);
    final int earned = _progress.moduleActivityPoints(topic.id);
    final bool done = _progress.isModuleCompleted(topic.id);

    final String progressLabel = done
        ? 'Selesai dibaca'
        : percent > 0
            ? 'Dibaca $percent%'
            : 'Belum dibaca';

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: warmCardDecoration(radius: 20),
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
                      width: 58,
                      height: 58,
                      decoration: BoxDecoration(
                        gradient: accentGradient,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Icon(icon, color: iconColor, size: 28),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: 6,
                            runSpacing: 4,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: tagColor.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  tagText.toUpperCase(),
                                  style: TextStyle(
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w900,
                                    color: tagColor,
                                    letterSpacing: 0.7,
                                  ),
                                ),
                              ),
                              if (isNew)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 7,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppPalette.sunny,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: const Text(
                                    'BARU',
                                    style: TextStyle(
                                      fontSize: 9,
                                      fontWeight: FontWeight.w900,
                                      color: AppPalette.navy,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 5),
                          Text(
                            title,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w900,
                              color: AppPalette.navy,
                              height: 1.25,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            description,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppPalette.inkSoft,
                              height: 1.35,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: percent / 100,
                    minHeight: 7,
                    backgroundColor: AppPalette.trackLight,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      done ? AppPalette.mintDeep : AppPalette.crimson,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '$progressLabel • $readTime',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppPalette.inkSoft,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      done ? '+$earned poin' : '+20 poin',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w900,
                        color: done ? AppPalette.mintDeep : AppPalette.crimson,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: done
                        ? AppPalette.mintSoft
                        : AppPalette.crimson.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    done
                        ? 'Baca Ulang Modul'
                        : percent > 0
                            ? 'Lanjut Baca Modul'
                            : 'Baca & Kumpulkan Poin',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w900,
                      color: done ? AppPalette.mintDeep : AppPalette.crimson,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
