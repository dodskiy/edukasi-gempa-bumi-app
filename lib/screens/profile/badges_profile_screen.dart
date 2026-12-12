import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../data/education_data.dart';
import '../../data/user_progress_manager.dart';
import '../../data/video_education_data.dart';
import '../../theme/app_palette.dart';
import '../../widgets/seismic_ui.dart';
import '../emergency/emergency_screen.dart';

/// Halaman penuh Profil & Koleksi Lencana Siswa Siaga (pengganti AlertDialog).
class BadgesProfileScreen extends StatefulWidget {
  final bool embedded;

  const BadgesProfileScreen({super.key, this.embedded = true});

  @override
  State<BadgesProfileScreen> createState() => _BadgesProfileScreenState();
}

class _BadgesProfileScreenState extends State<BadgesProfileScreen> {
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

  void _confirmReset() {
    HapticFeedback.lightImpact();
    showDialog(
      context: context,
      builder: (confirmCtx) => AlertDialog(
        backgroundColor: AppPalette.cream,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppPalette.lineBorder, width: 1.5),
        ),
        title: const Text(
          'Mulai Ulang Progres?',
          style: TextStyle(
            fontWeight: FontWeight.w900,
            fontSize: 16,
            color: AppPalette.navy,
          ),
        ),
        content: const Text(
          'Semua lencana, poin aktivitas, dan XP akan kembali ke awal (0) agar dapat dicoba lagi dari awal.',
          style: TextStyle(
            fontSize: 12.5,
            color: AppPalette.inkSoft,
            height: 1.4,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(confirmCtx),
            child: const Text(
              'Batal',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                color: AppPalette.inkSoft,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              _progress.resetProgress();
              Navigator.pop(confirmCtx);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppPalette.crimson,
              foregroundColor: Colors.white,
            ),
            child: const Text('Reset Awal'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final int unlockedCount = _progress.unlockedBadgeIds.length;
    final int totalBadges = _progress.allBadges.length;

    final Widget body = Column(
      children: [
        SeismicHeaderBar(
          eyebrow: 'PROFIL & PENCAPAIAN',
          title: 'LENCANA SIAGA',
          subtitle:
              'Pantau level siaga, progres belajar, dan kumpulkan semua lencana.',
          onBack: widget.embedded ? null : () => Navigator.pop(context),
          trailing: GestureDetector(
            onTap: () {
              HapticFeedback.lightImpact();
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const EmergencyScreen()),
              );
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: AppPalette.seismoRed,
                borderRadius: BorderRadius.circular(999),
                boxShadow: const [
                  BoxShadow(
                    color: AppPalette.crimsonDark,
                    offset: Offset(0, 2),
                    blurRadius: 0,
                  ),
                ],
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.warning_rounded, size: 14, color: Colors.white),
                  SizedBox(width: 4),
                  Text(
                    'SOS',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      letterSpacing: 0.6,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildRankCard(),
                const SizedBox(height: 16),
                _buildStatsRow(),
                const SizedBox(height: 22),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'KOLEKSI LENCANA',
                        style: antonStyle(
                          size: 19,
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
                      child: Text(
                        '$unlockedCount/$totalBadges Terbuka',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w900,
                          color: AppPalette.crimson,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ..._progress.allBadges.map(_buildBadgeCard),
                const SizedBox(height: 16),
                Center(
                  child: TextButton.icon(
                    onPressed: _confirmReset,
                    icon: const Icon(
                      Icons.refresh_rounded,
                      size: 18,
                      color: AppPalette.crimson,
                    ),
                    label: const Text(
                      'Mulai Ulang Progres (Reset Awal)',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        color: AppPalette.crimson,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );

    if (widget.embedded) return body;
    return SeismicScreenShell(child: body);
  }

  Widget _buildRankCard() {
    final double xpRatio =
        (_progress.userXp / _progress.maxXp).clamp(0.0, 1.0);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: darkCardDecoration(
        borderColor: AppPalette.sunny.withValues(alpha: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  gradient: AppPalette.sunnyGradient,
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: const [
                    BoxShadow(
                      color: AppPalette.sunnyDark,
                      offset: Offset(0, 3),
                      blurRadius: 0,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.workspace_premium_rounded,
                  color: AppPalette.navy,
                  size: 28,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'LEVEL ${_progress.userLevel}',
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w900,
                        color: AppPalette.sunny,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _progress.userRank,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '${_progress.userXp} / ${_progress.maxXp} XP',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                    color: AppPalette.sunny,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: Container(
              height: 8,
              width: double.infinity,
              color: Colors.white.withValues(alpha: 0.14),
              child: FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: xpRatio.clamp(0.04, 1.0),
                child: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [AppPalette.sunnyBright, AppPalette.crimson],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsRow() {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            icon: Icons.menu_book_rounded,
            color: AppPalette.crimson,
            value:
                '${_progress.completedModuleCount}/${EducationData.topics.length}',
            label: 'Modul',
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _buildStatCard(
            icon: Icons.play_circle_filled_rounded,
            color: AppPalette.skyDeep,
            value:
                '${_progress.watchedVideoCount}/${VideoEducationData.videos.length}',
            label: 'Video',
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _buildStatCard(
            icon: Icons.quiz_rounded,
            color: AppPalette.mintDeep,
            value: _progress.isQuizCompleted
                ? '${_progress.lastQuizScore} poin'
                : 'Belum',
            label: 'Kuis',
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required Color color,
    required String value,
    required String label,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      decoration: warmCardDecoration(radius: 16),
      child: Column(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w900,
              color: AppPalette.navy,
            ),
          ),
          const SizedBox(height: 2),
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
    );
  }

  Widget _buildBadgeCard(BadgeItem badge) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: warmCardDecoration(
        radius: 18,
        borderColor: badge.unlocked ? AppPalette.sunny : AppPalette.lineBorder,
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              gradient: badge.unlocked ? AppPalette.sunnyGradient : null,
              color: badge.unlocked ? null : AppPalette.trackLight,
              borderRadius: BorderRadius.circular(13),
              boxShadow: badge.unlocked
                  ? const [
                      BoxShadow(
                        color: AppPalette.sunnyDark,
                        offset: Offset(0, 3),
                        blurRadius: 0,
                      ),
                    ]
                  : null,
            ),
            child: Icon(
              badge.unlocked ? Icons.military_tech_rounded : Icons.lock_rounded,
              color: badge.unlocked ? AppPalette.navy : AppPalette.inkSoft,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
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
                        color: (badge.unlocked
                                ? AppPalette.sunnyDeep
                                : AppPalette.inkSoft)
                            .withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        badge.category.toUpperCase(),
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w900,
                          color: badge.unlocked
                              ? AppPalette.sunnyDark
                              : AppPalette.inkSoft,
                          letterSpacing: 0.7,
                        ),
                      ),
                    ),
                    const Spacer(),
                    if (badge.unlocked)
                      const Icon(
                        Icons.verified_rounded,
                        size: 16,
                        color: AppPalette.mintDeep,
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  badge.title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                    color: badge.unlocked ? AppPalette.navy : AppPalette.inkSoft,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  badge.unlocked ? badge.desc : badge.howToUnlock,
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: AppPalette.inkSoft,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
