import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../data/user_progress_manager.dart';
import '../../theme/app_palette.dart';
import '../../widgets/seismic_ui.dart';

class SafeSpotGameScreen extends StatefulWidget {
  const SafeSpotGameScreen({super.key});

  @override
  State<SafeSpotGameScreen> createState() => _SafeSpotGameScreenState();
}

class RoomObject {
  final String id;
  final String name;
  final IconData icon;
  final bool isSafe;
  final String explanation;
  final String advice;

  RoomObject({
    required this.id,
    required this.name,
    required this.icon,
    required this.isSafe,
    required this.explanation,
    required this.advice,
  });
}

class ScenarioData {
  final int stageNumber;
  final String title;
  final String subtitle;
  final IconData roomIcon;
  final List<RoomObject> objects;

  ScenarioData({
    required this.stageNumber,
    required this.title,
    required this.subtitle,
    required this.roomIcon,
    required this.objects,
  });

  int get totalSafe => objects.where((o) => o.isSafe).length;
}

class _SafeSpotGameScreenState extends State<SafeSpotGameScreen>
    with SingleTickerProviderStateMixin {
  static const int _scenarioDuration = 30;
  static const int _pointsPerSafeZone = 100;

  late final AnimationController _shakeController;
  late final Animation<double> _shakeAnimation;

  int _currentScenarioIndex = 0;
  int _score = 0;
  int _secondsLeft = _scenarioDuration;
  Timer? _timer;
  bool _isQuaking = true;
  bool _gameEnded = false;
  bool _isTransitioning = false;
  final Set<String> _inspectedIds = {};

  String _siagaMessage =
      'Bumi berguncang! Ketuk benda di sekitarmu dan temukan semua ZONA AMAN untuk lanjut.';
  late List<ScenarioData> _scenarios;

  @override
  void initState() {
    super.initState();
    _initScenarios();
    _shakeController = AnimationController(
      duration: const Duration(milliseconds: 140),
      vsync: this,
    );
    _shakeAnimation = Tween<double>(begin: -3.5, end: 3.5).animate(
      CurvedAnimation(parent: _shakeController, curve: Curves.easeInOut),
    );
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _shakeController.dispose();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    _secondsLeft = _scenarioDuration;
    _isQuaking = true;
    _isTransitioning = false;
    _shakeController.repeat(reverse: true);

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_secondsLeft > 1) {
        setState(() => _secondsLeft--);
      } else {
        timer.cancel();
        _shakeController.stop();
        setState(() {
          _secondsLeft = 0;
          _isQuaking = false;
        });
      }
    });
  }

  void _initScenarios() {
    _scenarios = [
      ScenarioData(
        stageNumber: 1,
        title: 'Di Dalam Ruang Kelas',
        subtitle: 'Saat jam pelajaran berlangsung, alarm gempa berbunyi!',
        roomIcon: Icons.school_rounded,
        objects: [
          RoomObject(
            id: 's1_desk',
            name: 'Kolong Meja Belajar',
            icon: Icons.desk_rounded,
            isSafe: true,
            explanation:
                'ZONA AMAN UTAMA! Merunduklah ke bawah meja (DROP), lindungi kepala (COVER), dan pegang kaki meja erat-erat (HOLD ON)!',
            advice:
                'Meja kayu yang kuat melindungi tubuhmu dari reruntuhan plafon.',
          ),
          RoomObject(
            id: 's1_bag',
            name: 'Tas Sekolah di Meja',
            icon: Icons.backpack_rounded,
            isSafe: true,
            explanation:
                'PELINDUNG KEPALA! Jika tidak sempat masuk kolong meja, pegang tas di atas kepala!',
            advice:
                'Buku-buku tebal di dalam tas menjadi bantalan pelindung kepalamu.',
          ),
          RoomObject(
            id: 's1_window',
            name: 'Kaca Jendela Besar',
            icon: Icons.window_rounded,
            isSafe: false,
            explanation:
                'AWAS SANGAT BERBAHAYA! Guncangan gempa bisa memecahkan kaca jendela seketika!',
            advice:
                'Jauhi kaca minimal 2 meter agar tidak terkena serpihan kaca tajam.',
          ),
          RoomObject(
            id: 's1_bookshelf',
            name: 'Lemari Buku Tinggi',
            icon: Icons.library_books_rounded,
            isSafe: false,
            explanation:
                'BAHAYA TERTINDIH! Lemari yang tinggi bisa tumbang ke depan saat bumi bergoyang.',
            advice: 'Jangan berdiri di depan atau samping lemari buku yang berat.',
          ),
          RoomObject(
            id: 's1_lamp',
            name: 'Lampu Gantung Plafon',
            icon: Icons.lightbulb_rounded,
            isSafe: false,
            explanation:
                'BAHAYA KEJATUHAN! Lampu gantung bisa copot dari plafon.',
            advice: 'Segera menjauh dari posisi tepat di bawah lampu gantung.',
          ),
          RoomObject(
            id: 's1_corner',
            name: 'Sudut Dinding Dekat Kolom',
            icon: Icons.account_balance_rounded,
            isSafe: true,
            explanation:
                'ZONA AMAN ALTERNATIF! Kolom beton di sudut ruangan biasanya paling kokoh.',
            advice: 'Merunduk rapat ke sudut pilar sambil melindungi kepala.',
          ),
        ],
      ),
      ScenarioData(
        stageNumber: 2,
        title: 'Di Kantin Sekolah',
        subtitle: 'Saat istirahat makan siang, tanah bergetar hebat!',
        roomIcon: Icons.restaurant_menu_rounded,
        objects: [
          RoomObject(
            id: 's2_stove',
            name: 'Kompor Gas Kantin',
            icon: Icons.local_fire_department_rounded,
            isSafe: false,
            explanation:
                'SUMBER KEBAKARAN! Api kompor yang menyala bisa memicu kebakaran saat gempa!',
            advice: 'Jauhi area dapur memasak.',
          ),
          RoomObject(
            id: 's2_table',
            name: 'Meja Makan Kayu Tebal',
            icon: Icons.table_restaurant_rounded,
            isSafe: true,
            explanation:
                'ZONA AMAN! Masuk ke kolong meja makan kantin yang kokoh.',
            advice: 'Pegang erat kaki meja agar meja tidak bergeser.',
          ),
          RoomObject(
            id: 's2_dishes',
            name: 'Rak Piring & Gelas Kaca',
            icon: Icons.restaurant_rounded,
            isSafe: false,
            explanation:
                'BAHAYA BENDA PECAH! Piring dan gelas bisa berhamburan ke lantai.',
            advice: 'Jauhi rak piring dan jangan berlari tanpa alas kaki.',
          ),
          RoomObject(
            id: 's2_tray',
            name: 'Nampan Makan Tebal',
            icon: Icons.shield_rounded,
            isSafe: true,
            explanation:
                'PELINDUNG DARURAT! Gunakan nampan keras untuk menutupi kepala.',
            advice: 'Benda pipih dan kuat bisa melindungi kepala saat evakuasi.',
          ),
          RoomObject(
            id: 's2_gas',
            name: 'Tabung Gas Elpiji',
            icon: Icons.local_gas_station_rounded,
            isSafe: false,
            explanation:
                'SANGAT BERBAHAYA! Tabung gas bisa terguling dan bocor.',
            advice: 'Hindari tabung gas dan jangan menyalakan api atau listrik.',
          ),
          RoomObject(
            id: 's2_exit_door',
            name: 'Pintu Darurat Terbuka',
            icon: Icons.door_front_door_rounded,
            isSafe: true,
            explanation:
                'JALUR EVAKUASI! Pintu terbuka mengarah ke area terbuka luar ruangan.',
            advice: 'Setelah gempa reda, keluarlah lewat pintu keluar dengan tenang.',
          ),
        ],
      ),
      ScenarioData(
        stageNumber: 3,
        title: 'Koridor Menuju Lapangan',
        subtitle: 'Gempa mulai reda, saatnya evakuasi keluar gedung!',
        roomIcon: Icons.directions_run_rounded,
        objects: [
          RoomObject(
            id: 's3_elevator',
            name: 'Lift Sekolah / Gedung',
            icon: Icons.elevator_rounded,
            isSafe: false,
            explanation:
                'JANGAN PERNAH NAIK LIFT! Listrik bisa mati dan lift bisa macet.',
            advice: 'Selalu gunakan tangga biasa saat evakuasi gempa.',
          ),
          RoomObject(
            id: 's3_stairs',
            name: 'Tangga Evakuasi Darurat',
            icon: Icons.stairs_rounded,
            isSafe: true,
            explanation:
                'JALUR AMAN! Turuni tangga dengan tenang sambil pegang railing.',
            advice: 'Jangan lari, jangan dorong, jangan panik.',
          ),
          RoomObject(
            id: 's3_pole',
            name: 'Tiang Listrik & Kabel',
            icon: Icons.bolt_rounded,
            isSafe: false,
            explanation:
                'BAHAYA LISTRIK! Tiang bisa roboh dan kabel bertegangan tinggi putus.',
            advice: 'Jauhi tiang listrik dan genangan air.',
          ),
          RoomObject(
            id: 's3_field',
            name: 'Lapangan Terbuka',
            icon: Icons.flag_rounded,
            isSafe: true,
            explanation:
                'TITIK KUMPUL TERAMAN! Lapangan terbuka bebas dari reruntuhan.',
            advice: 'Berkumpullah bersama guru sampai kondisi dinyatakan aman.',
          ),
          RoomObject(
            id: 's3_wall',
            name: 'Pagar Tembok Tua',
            icon: Icons.fence_rounded,
            isSafe: false,
            explanation:
                'BAHAYA ROBOH! Tembok tua mudah runtuh oleh getaran gempa.',
            advice: 'Berjalanlah di tengah koridor atau halaman yang lapang.',
          ),
          RoomObject(
            id: 's3_hands_head',
            name: 'Tangan Melindungi Kepala',
            icon: Icons.accessibility_new_rounded,
            isSafe: true,
            explanation:
                'POSISI AMAN! Kunci kedua tangan di belakang kepala dan tengkuk.',
            advice: 'Lakukan saat berjalan melewati lorong beratap.',
          ),
        ],
      ),
    ];
  }

  int _foundSafeCount(ScenarioData s) =>
      s.objects.where((o) => o.isSafe && _inspectedIds.contains(o.id)).length;

  void _onObjectTap(RoomObject obj) {
    if (_isTransitioning) return;
    HapticFeedback.mediumImpact();

    if (!_inspectedIds.contains(obj.id)) {
      _inspectedIds.add(obj.id);
      setState(() {
        if (obj.isSafe) {
          _score += _pointsPerSafeZone;
          _siagaMessage =
              'Benar! "${obj.name}" adalah ZONA AMAN (+$_pointsPerSafeZone poin).';
        } else {
          _siagaMessage =
              'Hati-hati! "${obj.name}" adalah AREA BAHAYA. Cari zona aman lain.';
        }
      });
    }
    _showObjectDialog(obj);
  }

  void _showObjectDialog(RoomObject obj) {
    final Color statusColor =
        obj.isSafe ? AppPalette.mintDeep : AppPalette.crimson;

    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppPalette.cream,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                ),
                child: Icon(obj.icon, size: 34, color: statusColor),
              ),
              const SizedBox(height: 12),
              Text(
                obj.name,
                textAlign: TextAlign.center,
                style: antonStyle(size: 21, color: AppPalette.navy),
              ),
              const SizedBox(height: 6),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  obj.isSafe ? 'ZONA AMAN BERLINDUNG' : 'ZONA RAWAN BAHAYA',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                    color: statusColor,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                obj.explanation,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppPalette.navy,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppPalette.lineBorder),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.lightbulb_rounded,
                      size: 18,
                      color: AppPalette.sunnyDeep,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        obj.advice,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppPalette.inkSoft,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              TactileButton(
                label: 'Paham, Lanjutkan',
                height: 46,
                gradient: obj.isSafe
                    ? AppPalette.mintGradient
                    : AppPalette.ctaGradient,
                shadowColor:
                    obj.isSafe ? AppPalette.forest : AppPalette.crimsonDark,
                onTap: () {
                  Navigator.pop(ctx);
                  _checkScenarioCompletion();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _checkScenarioCompletion() {
    if (!mounted || _isTransitioning || _gameEnded) return;
    final s = _scenarios[_currentScenarioIndex];
    if (_foundSafeCount(s) < s.totalSafe) return;

    _isTransitioning = true;
    _timer?.cancel();
    _shakeController.stop();

    if (_currentScenarioIndex >= _scenarios.length - 1) {
      setState(() => _isQuaking = false);
      _endGame();
      return;
    }

    setState(() {
      _isQuaking = false;
      _siagaMessage =
          'Semua zona aman di ${s.title} ditemukan! Pindah ke lokasi berikutnya...';
    });

    Future.delayed(const Duration(milliseconds: 1200), () {
      if (!mounted) return;
      setState(() {
        _currentScenarioIndex++;
        _siagaMessage =
            'Guncangan baru dimulai! Temukan semua zona aman di lokasi ini.';
        _startTimer();
      });
    });
  }

  void _endGame() {
    _timer?.cancel();
    _shakeController.stop();
    setState(() => _gameEnded = true);
    UserProgressManager().completeGameStep(
      badgeId: 'detektif_zona_aman',
      bonusXp: 60,
    );

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
        child: Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: AppPalette.cream,
            borderRadius: BorderRadius.circular(26),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.emoji_events_rounded,
                size: 56,
                color: AppPalette.sunnyDeep,
              ),
              const SizedBox(height: 10),
              Text(
                'MISI SELESAI',
                style: antonStyle(size: 26, color: AppPalette.crimson),
              ),
              const SizedBox(height: 6),
              Text(
                'Kamu berhasil menemukan seluruh zona aman di 3 lokasi!\nSkor: $_score • +60 XP',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppPalette.navy,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 18),
              TactileButton(
                label: 'Kembali ke Arena',
                onTap: () {
                  Navigator.pop(ctx);
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = _scenarios[_currentScenarioIndex];
    final int found = _foundSafeCount(s);

    return SeismicScreenShell(
      child: AnimatedBuilder(
        animation: _shakeAnimation,
        builder: (context, child) => Transform.translate(
          offset: Offset(_isQuaking ? _shakeAnimation.value : 0, 0),
          child: child,
        ),
        child: Column(
          children: [
            SeismicHeaderBar(
              eyebrow: 'TAHAP ${s.stageNumber} DARI ${_scenarios.length}',
              title: 'Detektif Zona Aman',
              subtitle: s.title,
              onBack: () => Navigator.pop(context),
              trailing: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: AppPalette.sunny,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '$_score poin',
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w900,
                    color: AppPalette.navy,
                  ),
                ),
              ),
              bottomChild: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Zona Aman: $found / ${s.totalSafe}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: AppPalette.sunny,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: _isQuaking
                          ? AppPalette.seismoRed
                          : AppPalette.mintDeep,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      _isQuaking ? 'Guncangan ${_secondsLeft}d' : 'Guncangan reda',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: darkCardDecoration(radius: 16),
                      child: Row(
                        children: [
                          Icon(s.roomIcon, color: AppPalette.sunny, size: 22),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              _siagaMessage,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppPalette.textWarm,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: s.objects.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 1.08,
                      ),
                      itemBuilder: (context, idx) {
                        final obj = s.objects[idx];
                        final bool seen = _inspectedIds.contains(obj.id);
                        final Color border = seen
                            ? (obj.isSafe
                                ? AppPalette.mintDeep
                                : AppPalette.crimson)
                            : AppPalette.lineBorder;
                        final Color bg = seen
                            ? (obj.isSafe
                                ? AppPalette.mintSoft
                                : AppPalette.coralSoft)
                            : Colors.white;

                        return Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: () => _onObjectTap(obj),
                            borderRadius: BorderRadius.circular(18),
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: warmCardDecoration(
                                color: bg,
                                borderColor: border,
                                radius: 18,
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Container(
                                    width: 48,
                                    height: 48,
                                    decoration: BoxDecoration(
                                      color: seen
                                          ? border.withValues(alpha: 0.16)
                                          : AppPalette.trackLight,
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    child: Icon(
                                      obj.icon,
                                      size: 26,
                                      color: seen ? border : AppPalette.navy,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    obj.name,
                                    textAlign: TextAlign.center,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w900,
                                      color: AppPalette.navy,
                                      height: 1.25,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
