import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../data/user_progress_manager.dart';
import '../../theme/app_palette.dart';
import '../../widgets/seismic_ui.dart';
import '../quiz/quiz_screen.dart';
import 'drop_cover_game_screen.dart';
import 'earthquake_simulation_game_screen.dart';
import 'safe_spot_game_screen.dart';

class GameHubScreen extends StatefulWidget {
  final bool embedded;

  const GameHubScreen({super.key, this.embedded = false});

  @override
  State<GameHubScreen> createState() => _GameHubScreenState();
}

class _GameHubScreenState extends State<GameHubScreen> {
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

  @override
  Widget build(BuildContext context) {
    final Widget body = Column(
      children: [
        SeismicHeaderBar(
          eyebrow: 'PILIH MISI SERUMU',
          title: 'Arena Game Siaga Gempa',
          subtitle:
              'Uji kecepatan refleks dan ketepatan keputusanmu menghadapi gempa bumi.',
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
          ),
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSummaryStrip(),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'SEMUA GAME (4)',
                          style: antonStyle(size: 18, color: AppPalette.navy),
                        ),
                      ),
                      const Text(
                        'Diurutkan: Populer',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: AppPalette.inkSoft,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _buildGameCard(
                    isFeatured: true,
                    badge: 'Simulasi Utama',
                    badgeColor: AppPalette.crimson,
                    icon: Icons.apartment_rounded,
                    gradient: AppPalette.ctaGradient,
                    title: 'Simulasi Gempa 7.2 SR',
                    description:
                        'Selamatkan diri saat gempa 7.2 SR, lalu pandu evakuasi keluar gedung menuju titik aman!',
                    difficulty: 'Menantang',
                    reward: '+70 poin',
                    onTap: () => _open(const EarthquakeSimulationGameScreen()),
                  ),
                  _buildGameCard(
                    badge: 'Latihan Refleks',
                    badgeColor: AppPalette.skyDeep,
                    icon: Icons.shield_rounded,
                    gradient: AppPalette.skyGradient,
                    title: 'Cepat Tanggap: Drop, Cover, Hold',
                    description:
                        'Uji respon tubuhmu secepat kilat saat alarm gempa berbunyi di sekolah, kamar, atau mal!',
                    difficulty: 'Sedang',
                    reward: '+50 poin',
                    onTap: () => _open(const DropCoverGameScreen()),
                  ),
                  _buildGameCard(
                    badge: 'Eksplorasi Interaktif',
                    badgeColor: AppPalette.sunnyDark,
                    icon: Icons.travel_explore_rounded,
                    gradient: AppPalette.sunnyGradient,
                    iconColor: AppPalette.navy,
                    title: 'Misi Zona Aman: Detektif Gempa',
                    description:
                        'Bumi berguncang! Temukan tempat aman dan jauhi benda berbahaya di kelas, kantin, & lorong!',
                    difficulty: 'Seru & Edukatif',
                    reward: '+60 poin',
                    onTap: () => _open(const SafeSpotGameScreen()),
                  ),
                  _buildGameCard(
                    badge: 'Kuis Pengetahuan',
                    badgeColor: AppPalette.mintDeep,
                    icon: Icons.quiz_rounded,
                    gradient: AppPalette.mintGradient,
                    title: 'Kuis Pahlawan Siaga Gempa',
                    description:
                        'Jawab 12 soal seru dan kumpulkan poin untuk membuktikan kamu pahlawan siaga sejati!',
                    difficulty: 'Mudah',
                    reward: '+50 poin',
                    onTap: () => _open(const QuizScreen()),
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

  void _open(Widget page) {
    HapticFeedback.lightImpact();
    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }

  Widget _buildSummaryStrip() {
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
            child: const Icon(
              Icons.sports_esports_rounded,
              color: AppPalette.sunny,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'BELAJAR SERU SAMBIL BERMAIN',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    color: AppPalette.sunny,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'Rekor Drop & Cover: ${_progress.dropCoverBestScore}/7 • ${_progress.unlockedBadgeIds.length} Lencana terbuka',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppPalette.textWarm,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGameCard({
    bool isFeatured = false,
    required String badge,
    required Color badgeColor,
    required IconData icon,
    required LinearGradient gradient,
    Color iconColor = Colors.white,
    required String title,
    required String description,
    required String difficulty,
    required String reward,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: warmCardDecoration(
        borderColor: isFeatured
            ? AppPalette.crimson.withValues(alpha: 0.45)
            : AppPalette.lineBorder,
        radius: 20,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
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
                        gradient: gradient,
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
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: badgeColor.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  badge.toUpperCase(),
                                  style: TextStyle(
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w900,
                                    color: badgeColor,
                                    letterSpacing: 0.7,
                                  ),
                                ),
                              ),
                              if (isFeatured)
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
                Row(
                  children: [
                    Expanded(
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppPalette.trackLight,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              difficulty,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: AppPalette.navy,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppPalette.sunnySoft,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: AppPalette.sunny),
                            ),
                            child: Text(
                              reward,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w900,
                                color: AppPalette.sunnyDark,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        gradient: AppPalette.ctaGradient,
                        borderRadius: BorderRadius.circular(11),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Main',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(width: 4),
                          Icon(
                            Icons.play_arrow_rounded,
                            color: Colors.white,
                            size: 16,
                          ),
                        ],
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
}
