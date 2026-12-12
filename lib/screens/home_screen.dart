import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data/user_progress_manager.dart';
import '../theme/app_palette.dart';
import '../widgets/seismic_ui.dart';
import 'education/learning_hub_screen.dart';
import 'emergency/emergency_screen.dart';
import 'games/earthquake_simulation_game_screen.dart';
import 'games/game_hub_screen.dart';
import 'profile/badges_profile_screen.dart';
import 'quiz/quiz_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;
  late final Animation<double> _pulseAnimation;
  final ValueNotifier<int> _learningSubTab = ValueNotifier<int>(0);
  int _currentNavIndex = 0;
  int _factIndex = 0;

  static const List<String> _earthquakeFacts = [
    'Gempa bumi belum bisa diprediksi. Menyiapkan tas siaga dan rencana evakuasi adalah cara terbaik agar tetap aman.',
    'Saat gempa, jangan gunakan lift. Setelah guncangan berhenti, keluarlah lewat tangga darurat dengan tenang.',
    'Maluku Utara berada di zona pertemuan lempeng tektonik. Latihan evakuasi rutin membuat kita lebih siap saat gempa.',
    'Ingat Drop, Cover, Hold On: merunduk, lindungi kepala, dan berpegangan pada meja kokoh sampai guncangan berhenti.',
    'Titik kumpul harus berada di area terbuka, jauh dari gedung tinggi, tiang listrik, dan pohon besar.',
    'Gempa besar di laut bisa memicu tsunami. Jika merasakan guncangan kuat di dekat pantai, segera menuju tempat lebih tinggi.',
    'Setelah gempa, hindari bangunan yang retak atau miring. Dengarkan informasi resmi BMKG sebelum kembali ke dalam gedung.',
  ];

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.07).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
    _factIndex = DateTime.now().day % _earthquakeFacts.length;
    UserProgressManager.progressNotifier.addListener(_onProgressUpdated);
  }

  void _onProgressUpdated() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    UserProgressManager.progressNotifier.removeListener(_onProgressUpdated);
    _learningSubTab.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  void _onNavTapped(int index) {
    if (_currentNavIndex == index) return;
    HapticFeedback.selectionClick();
    setState(() => _currentNavIndex = index);
  }

  void _openLearningTab(int subTab) {
    HapticFeedback.selectionClick();
    _learningSubTab.value = subTab;
    setState(() => _currentNavIndex = 1);
  }

  void _openEmergency() {
    HapticFeedback.lightImpact();
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const EmergencyScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SeismicScreenShell(
      outerColor: AppPalette.outerCanvas,
      innerColor: AppPalette.cream,
      child: Stack(
        children: [
          Positioned.fill(
            bottom: 74,
            child: IndexedStack(
              index: _currentNavIndex,
              children: [
                _buildDashboardTab(),
                LearningHubScreen(
                  embedded: true,
                  subTabNotifier: _learningSubTab,
                ),
                const GameHubScreen(embedded: true),
                const BadgesProfileScreen(embedded: true),
              ],
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _buildBottomNav(),
          ),
        ],
      ),
    );
  }

  Widget _buildDashboardTab() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildDarkHeroWithOverlap(),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSectionHeader(
                  'MENU UTAMA',
                  '4 Aktivitas',
                  null,
                ),
                const SizedBox(height: 10),
                _buildMenuGrid(),
                const SizedBox(height: 22),
                _buildSectionHeader(
                  'SIMULASI UNGGULAN',
                  'Buka Arena',
                  () => _onNavTapped(2),
                ),
                const SizedBox(height: 10),
                _buildFeaturedSimulationBanner(),
                const SizedBox(height: 22),
                _buildSectionHeader(
                  'FAKTA SIAGA',
                  'Fakta Lain',
                  () {
                    HapticFeedback.selectionClick();
                    setState(() {
                      _factIndex = (_factIndex + 1) % _earthquakeFacts.length;
                    });
                  },
                ),
                const SizedBox(height: 10),
                _buildFactCard(),
                const SizedBox(height: 20),
                _buildFooterNote(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDarkHeroWithOverlap() {
    final pm = UserProgressManager();

    return Stack(
      children: [
        // Latar gelap seismik di bagian atas yang meluas hingga belakang kartu utama.
        const Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: 238,
          child: ClipRRect(
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
            child: CustomPaint(
              painter: SeismicBackdropPainter(
                fullScreenBuildings: false,
                seismoYFactor: 0.36,
                glowOpacity: 0.38,
                showGroundFade: false,
              ),
            ),
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: const Color(0xFF1A100B),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppPalette.sunny,
                            width: 1.5,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: const Text(
                          'SG',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w900,
                            color: AppPalette.sunny,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Halo, Siswa Siaga!',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                              ),
                            ),
                            Text(
                              'SIGEMPA MALUT',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w800,
                                color: AppPalette.sunny,
                                letterSpacing: 1.6,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 6),
                      GestureDetector(
                        onTap: () => _onNavTapped(3),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: AppPalette.sunny,
                            borderRadius: BorderRadius.circular(999),
                            boxShadow: const [
                              BoxShadow(
                                color: AppPalette.sunnyDark,
                                offset: Offset(0, 3),
                                blurRadius: 0,
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.star_rounded,
                                size: 14,
                                color: AppPalette.navy,
                              ),
                              const SizedBox(width: 3),
                              Text(
                                'LV ${pm.userLevel} · ${pm.userXp} XP',
                                style: const TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w900,
                                  color: AppPalette.navy,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      GestureDetector(
                        onTap: _openEmergency,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: AppPalette.seismoRed,
                            borderRadius: BorderRadius.circular(999),
                            boxShadow: const [
                              BoxShadow(
                                color: AppPalette.crimsonDark,
                                offset: Offset(0, 3),
                                blurRadius: 0,
                              ),
                            ],
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.warning_rounded,
                                size: 14,
                                color: Colors.white,
                              ),
                              SizedBox(width: 3),
                              Text(
                                'SOS',
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w900,
                                  color: Colors.white,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'AYO BELAJAR SIAGA',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                      color: AppPalette.textEyebrow,
                      letterSpacing: 3.0,
                    ),
                  ),
                  const SizedBox(height: 3),
                  ShaderMask(
                    blendMode: BlendMode.srcIn,
                    shaderCallback: (rect) =>
                        AppPalette.titleGradient.createShader(rect),
                    child: Text(
                      'GEMPA BUMI!',
                      style: antonStyle(
                        size: 38,
                        color: Colors.white,
                        height: 1.05,
                        letterSpacing: 1.0,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Yuk belajar sambil main, biar makin siaga',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                      color: AppPalette.textWarm,
                    ),
                  ),
                ],
              ),
            ),
            // Kartu terpadu: Progress 4 Pilar + Petualangan Hari Ini.
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: _buildAdventureQuestCard(),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildAdventureQuestCard() {
    final pm = UserProgressManager();
    final int doneCount = [
      pm.isStoryRead,
      pm.isVideoWatched,
      pm.isQuizCompleted,
      pm.isGamePlayed,
    ].where((d) => d).length;
    final int pct = ((doneCount / 4) * 100).round();

    final String statusText = pm.isDailyBadgeClaimed
        ? 'Semua petualangan selesai! Lencana Juara Mitigasi didapat.'
        : pm.isGamePlayed
            ? 'Misi game selesai! Klaim Lencana Juara Mitigasimu sekarang.'
            : pm.isQuizCompleted
                ? 'Kuis selesai! Sekarang saatnya bermain game.'
                : pm.isVideoWatched
                    ? 'Video ditonton! Sekarang selesaikan kuis siaga.'
                    : pm.isStoryRead
                        ? 'Modul dibaca! Tonton video edukasi berikutnya.'
                        : 'Baca modul edukasi untuk memulai petualangan 4 pilar!';

    final String ctaLabel = pm.isDailyBadgeClaimed
        ? 'Semua Misi Tuntas'
        : pm.isGamePlayed
            ? 'Klaim Lencana (+100 XP)'
            : pm.isQuizCompleted
                ? 'Mainkan Game Sekarang'
                : pm.isVideoWatched
                    ? 'Kerjakan Kuis Siaga'
                    : pm.isStoryRead
                        ? 'Tonton Video Edukasi'
                        : 'Mulai Baca Modul';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: warmCardDecoration(
        radius: 22,
        borderColor: AppPalette.sunny,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppPalette.navy,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: const Icon(
                  Icons.explore_rounded,
                  color: AppPalette.sunny,
                  size: 18,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'PETUALANGAN HARI INI',
                      style: antonStyle(
                        size: 18,
                        color: AppPalette.navy,
                        letterSpacing: 0.7,
                      ),
                    ),
                    Text(
                      'Peringkat: ${pm.userRank}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppPalette.inkSoft,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                decoration: BoxDecoration(
                  color: AppPalette.sunnySoft,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: AppPalette.sunny),
                ),
                child: Text(
                  '$pct% · $doneCount/4',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                    color: AppPalette.crimson,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: Container(
              height: 8,
              width: double.infinity,
              color: AppPalette.trackLight,
              child: FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: (doneCount / 4).clamp(0.06, 1.0),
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
          const SizedBox(height: 10),
          Text(
            statusText,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppPalette.inkSoft,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildQuestStep(
                icon: Icons.menu_book_rounded,
                label: 'Baca\nModul',
                state: pm.isStoryRead ? _StepState.done : _StepState.current,
              ),
              _buildQuestStep(
                icon: Icons.play_circle_filled_rounded,
                label: 'Nonton\nVideo',
                state: pm.isVideoWatched
                    ? _StepState.done
                    : (pm.isStoryRead ? _StepState.current : _StepState.locked),
              ),
              _buildQuestStep(
                icon: Icons.quiz_rounded,
                label: 'Kuis',
                state: pm.isQuizCompleted
                    ? _StepState.done
                    : (pm.isVideoWatched
                        ? _StepState.current
                        : _StepState.locked),
              ),
              _buildQuestStep(
                icon: Icons.sports_esports_rounded,
                label: 'Main\nGame',
                state: pm.isGamePlayed
                    ? _StepState.done
                    : (pm.isQuizCompleted
                        ? _StepState.current
                        : _StepState.locked),
              ),
              _buildQuestStep(
                icon: Icons.military_tech_rounded,
                label: pm.isDailyBadgeClaimed
                    ? 'Lencana\nDidapat'
                    : 'Klaim\nLencana',
                state: pm.isDailyBadgeClaimed
                    ? _StepState.done
                    : (pm.isGamePlayed
                        ? _StepState.current
                        : _StepState.locked),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TactileButton(
            label: ctaLabel,
            height: 48,
            fontSize: 14,
            gradient: pm.isDailyBadgeClaimed
                ? AppPalette.mintGradient
                : AppPalette.ctaGradient,
            shadowColor: pm.isDailyBadgeClaimed
                ? AppPalette.forest
                : AppPalette.crimsonDark,
            glowColor: pm.isDailyBadgeClaimed
                ? AppPalette.mintDeep
                : AppPalette.seismoRed,
            trailingIcon: pm.isDailyBadgeClaimed
                ? Icons.check_circle_rounded
                : Icons.arrow_forward_rounded,
            onTap: _handleQuestCta,
          ),
        ],
      ),
    );
  }

  void _handleQuestCta() {
    HapticFeedback.lightImpact();
    final pm = UserProgressManager();
    if (pm.isDailyBadgeClaimed) {
      _onNavTapped(3);
      return;
    }
    if (pm.isGamePlayed) {
      pm.claimDailyBadge();
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: AppPalette.cream,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: Text(
            'LENCANA BARU TERBUKA!',
            style: antonStyle(size: 20, color: AppPalette.navy),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 76,
                height: 76,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: AppPalette.sunnyGradient,
                ),
                child: const Icon(
                  Icons.emoji_events_rounded,
                  color: AppPalette.navy,
                  size: 42,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Juara Tanggap Bencana',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  color: AppPalette.navy,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Selamat! Kamu menuntaskan rangkaian misi siaga gempa bumi dan mendapat +100 XP!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12.5,
                  color: AppPalette.inkSoft,
                  height: 1.4,
                ),
              ),
            ],
          ),
          actions: [
            ElevatedButton(
              onPressed: () {
                Navigator.pop(ctx);
                _onNavTapped(3);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppPalette.mintDeep,
                foregroundColor: Colors.white,
              ),
              child: const Text('Lihat Koleksi Lencana'),
            ),
          ],
        ),
      );
    } else if (pm.isQuizCompleted) {
      _onNavTapped(2);
    } else if (pm.isVideoWatched) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const QuizScreen()),
      );
    } else if (pm.isStoryRead) {
      _openLearningTab(1);
    } else {
      _openLearningTab(0);
    }
  }

  Widget _buildQuestStep({
    required IconData icon,
    required String label,
    required _StepState state,
  }) {
    final bool done = state == _StepState.done;
    final bool current = state == _StepState.current;

    final Widget dot = Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: done
            ? AppPalette.mintGradient
            : (current ? AppPalette.ctaGradient : null),
        color: (!done && !current) ? const Color(0xFFEBDAB0) : null,
        border: Border.all(
          color: done || current ? Colors.white : const Color(0xFFD9C38E),
          width: 2,
        ),
        boxShadow: done || current
            ? [
                BoxShadow(
                  color: (done ? AppPalette.forest : AppPalette.crimsonDark)
                      .withValues(alpha: 0.45),
                  offset: const Offset(0, 3),
                  blurRadius: 0,
                ),
              ]
            : null,
      ),
      child: Icon(
        done ? Icons.check_rounded : (current ? icon : Icons.lock_rounded),
        color: done || current ? Colors.white : const Color(0xFF8A7240),
        size: 20,
      ),
    );

    return SizedBox(
      width: 58,
      child: Column(
        children: [
          current ? ScaleTransition(scale: _pulseAnimation, child: dot) : dot,
          const SizedBox(height: 6),
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 10,
              fontWeight: current || done ? FontWeight.w900 : FontWeight.w700,
              color: current
                  ? AppPalette.crimson
                  : (done ? AppPalette.forest : const Color(0xFF8A7240)),
              height: 1.15,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFactCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: darkCardDecoration(
        borderColor: AppPalette.sunny.withValues(alpha: 0.45),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppPalette.sunny.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.bolt_rounded,
              color: AppPalette.sunny,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'TAHUKAH KAMU?',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    color: AppPalette.sunny,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _earthquakeFacts[_factIndex],
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: AppPalette.textWarm,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuGrid() {
    final pm = UserProgressManager();
    final String moduleSub = pm.completedModuleCount > 0
        ? '${pm.completedModuleCount}/4 selesai'
        : '4 modul siaga';
    final String videoSub = pm.watchedVideoCount > 0
        ? '${pm.watchedVideoCount}/4 ditonton'
        : '4 video animasi';
    final String gameSub = pm.hasPlayedDropCover
        ? 'Rekor ${pm.dropCoverBestScore}/7'
        : '4 misi seru';
    final String quizSub = pm.isQuizCompleted
        ? (pm.lastQuizScore > 0 ? '${pm.lastQuizScore} poin' : 'Selesai')
        : '12 soal siaga';

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.24,
      children: [
        _buildMenuTile(
          title: 'Modul Belajar',
          subtitle: moduleSub,
          icon: Icons.menu_book_rounded,
          gradient: AppPalette.coralGradient,
          shadowColor: AppPalette.coralDark,
          onTap: () => _openLearningTab(0),
        ),
        _buildMenuTile(
          title: 'Video Edukasi',
          subtitle: videoSub,
          icon: Icons.play_circle_filled_rounded,
          gradient: AppPalette.skyGradient,
          shadowColor: AppPalette.skyDark,
          onTap: () => _openLearningTab(1),
        ),
        _buildMenuTile(
          title: 'Arena Game',
          subtitle: gameSub,
          icon: Icons.sports_esports_rounded,
          gradient: AppPalette.sunnyGradient,
          shadowColor: AppPalette.sunnyDark,
          iconColor: AppPalette.navy,
          onTap: () => _onNavTapped(2),
        ),
        _buildMenuTile(
          title: 'Kuis Pahlawan',
          subtitle: quizSub,
          icon: Icons.quiz_rounded,
          gradient: AppPalette.mintGradient,
          shadowColor: AppPalette.forest,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const QuizScreen()),
          ),
        ),
      ],
    );
  }

  Widget _buildMenuTile({
    required String title,
    required String subtitle,
    required IconData icon,
    required LinearGradient gradient,
    required Color shadowColor,
    Color iconColor = Colors.white,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: warmCardDecoration(radius: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  gradient: gradient,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: shadowColor,
                      offset: const Offset(0, 3),
                      blurRadius: 0,
                    ),
                  ],
                ),
                child: Icon(icon, color: iconColor, size: 24),
              ),
              const Spacer(),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                  color: AppPalette.navy,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: AppPalette.inkSoft,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFeaturedSimulationBanner() {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          HapticFeedback.lightImpact();
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const EarthquakeSimulationGameScreen(),
            ),
          );
        },
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: darkCardDecoration(
            borderColor: AppPalette.seismoRed.withValues(alpha: 0.55),
          ),
          child: Row(
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  gradient: AppPalette.ctaGradient,
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: const [
                    BoxShadow(
                      color: AppPalette.crimsonDark,
                      offset: Offset(0, 3),
                      blurRadius: 0,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.apartment_rounded,
                  color: Colors.white,
                  size: 28,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppPalette.seismoRed.withValues(alpha: 0.22),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: AppPalette.seismoRed.withValues(alpha: 0.5),
                        ),
                      ),
                      child: const Text(
                        'UTAMA · +70 XP',
                        style: TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w900,
                          color: AppPalette.sunny,
                          letterSpacing: 1.0,
                        ),
                      ),
                    ),
                    const SizedBox(height: 5),
                    const Text(
                      'Simulasi Gempa 7.2 SR',
                      style: TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 3),
                    const Text(
                      'Latihan berlindung & evakuasi mandiri menuju titik kumpul aman.',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: AppPalette.textWarm,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: AppPalette.sunny,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: const Icon(
                  Icons.play_arrow_rounded,
                  color: AppPalette.navy,
                  size: 22,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFooterNote() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppPalette.lineBorder),
      ),
      child: const Row(
        children: [
          Icon(
            Icons.verified_user_rounded,
            color: AppPalette.crimson,
            size: 20,
          ),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'SIGEMPA Malut • Belajar siaga gempa, selamatkan diri dan sesama.',
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: AppPalette.inkSoft,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNav() {
    return Container(
      height: 74,
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppPalette.lineBorder, width: 1.5)),
        boxShadow: [AppPalette.navShadow],
      ),
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
      child: Row(
        children: [
          _buildNavItem(0, Icons.home_rounded, 'Beranda'),
          _buildNavItem(1, Icons.menu_book_rounded, 'Belajar'),
          _buildNavItem(2, Icons.sports_esports_rounded, 'Game'),
          _buildNavItem(3, Icons.military_tech_rounded, 'Lencana'),
        ],
      ),
    );
  }

  Widget _buildNavItem(
    int index,
    IconData icon,
    String label, {
    Color? accent,
  }) {
    final bool active = _currentNavIndex == index;
    final Color color =
        active ? (accent ?? AppPalette.crimson) : (accent ?? AppPalette.inkSoft);

    return Expanded(
      child: GestureDetector(
        onTap: () => _onNavTapped(index),
        behavior: HitTestBehavior.opaque,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 52,
              height: 32,
              decoration: BoxDecoration(
                color: active
                    ? (accent ?? AppPalette.crimson).withValues(alpha: 0.12)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(icon, size: 22, color: color),
            ),
            const SizedBox(height: 3),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: active ? FontWeight.w900 : FontWeight.w700,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(
    String title,
    String actionLabel,
    VoidCallback? onAction,
  ) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: antonStyle(
              size: 19,
              color: AppPalette.navy,
              letterSpacing: 0.8,
            ),
          ),
        ),
        if (onAction != null)
          GestureDetector(
            onTap: onAction,
            child: Text(
              actionLabel,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
                color: AppPalette.crimson,
              ),
            ),
          )
        else
          Text(
            actionLabel,
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: AppPalette.inkSoft,
            ),
          ),
      ],
    );
  }
}

enum _StepState { done, current, locked }
