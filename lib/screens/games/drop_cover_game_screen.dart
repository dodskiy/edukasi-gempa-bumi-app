import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../data/user_progress_manager.dart';
import '../../theme/app_palette.dart';
import '../../widgets/seismic_ui.dart';

class DropCoverGameScreen extends StatefulWidget {
  const DropCoverGameScreen({super.key});

  @override
  State<DropCoverGameScreen> createState() => _DropCoverGameScreenState();
}

class _DropCoverQuestion {
  final String tag;
  final String text;
  final List<_DropCoverOption> options;
  final String goodMsg;
  final String badMsg;

  const _DropCoverQuestion({
    required this.tag,
    required this.text,
    required this.options,
    required this.goodMsg,
    required this.badMsg,
  });
}

class _DropCoverOption {
  final String text;
  final bool isCorrect;

  const _DropCoverOption({
    required this.text,
    required this.isCorrect,
  });
}

class _DropCoverGameScreenState extends State<DropCoverGameScreen> {
  final List<_DropCoverQuestion> _questions = const [
    _DropCoverQuestion(
      tag: 'AYO BELAJAR · DROP',
      text:
          'DROP artinya MERUNDUK. Saat gempa terjadi, apa yang harus segera kita lakukan dengan badan kita?',
      options: [
        _DropCoverOption(
          text: 'Segera merunduk dan jatuhkan badan ke bawah, jangan berdiri.',
          isCorrect: true,
        ),
        _DropCoverOption(
          text: 'Tetap berdiri tegak seperti biasa.',
          isCorrect: false,
        ),
        _DropCoverOption(
          text: 'Melompat-lompat kegirangan.',
          isCorrect: false,
        ),
      ],
      goodMsg:
          'Betul! DROP berarti merunduk. Badan kita jadi rendah dan tidak mudah jatuh.',
      badMsg:
          'Belum tepat. Ingat ya, DROP artinya kita segera merunduk ke bawah.',
    ),
    _DropCoverQuestion(
      tag: 'AYO BELAJAR · COVER',
      text:
          'Setelah merunduk, langkah selanjutnya adalah COVER, artinya BERLINDUNG. Ke mana kita berlindung supaya aman dari benda jatuh?',
      options: [
        _DropCoverOption(
          text: 'Berlindung di dekat jendela kaca yang besar.',
          isCorrect: false,
        ),
        _DropCoverOption(
          text: 'Berlindung di bawah meja yang kuat dan kokoh.',
          isCorrect: true,
        ),
        _DropCoverOption(
          text: 'Berlindung sambil lari-lari keliling ruangan.',
          isCorrect: false,
        ),
      ],
      goodMsg:
          'Tepat sekali! COVER berarti berlindung di bawah meja yang kuat.',
      badMsg:
          'Belum tepat. COVER artinya berlindung di bawah meja yang kokoh, bukan dekat kaca.',
    ),
    _DropCoverQuestion(
      tag: 'AYO BELAJAR · HOLD ON',
      text:
          'Langkah terakhir adalah HOLD ON, artinya BERPEGANGAN ERAT. Sambil berlindung di bawah meja, apa yang kita pegang, dan sampai kapan kita bertahan?',
      options: [
        _DropCoverOption(
          text:
              'Pegang kaki meja erat-erat sampai getaran benar-benar berhenti.',
          isCorrect: true,
        ),
        _DropCoverOption(
          text: 'Pegang gawai untuk main game sebentar.',
          isCorrect: false,
        ),
        _DropCoverOption(
          text: 'Langsung berdiri dan berlari begitu badan mulai merunduk.',
          isCorrect: false,
        ),
      ],
      goodMsg:
          'Hebat! HOLD ON berarti berpegangan erat dan bertahan sampai gempa berhenti.',
      badMsg:
          'Belum tepat. HOLD ON artinya berpegangan erat pada meja sampai getaran reda.',
    ),
    _DropCoverQuestion(
      tag: 'AYO URUTKAN',
      text:
          'Coba ingat lagi. Apa urutan yang BENAR dari tiga langkah menyelamatkan diri saat gempa?',
      options: [
        _DropCoverOption(
          text: 'DROP (merunduk) → COVER (berlindung) → HOLD ON (berpegangan)',
          isCorrect: true,
        ),
        _DropCoverOption(
          text: 'COVER (berlindung) → HOLD ON (berpegangan) → DROP (merunduk)',
          isCorrect: false,
        ),
        _DropCoverOption(
          text: 'HOLD ON (berpegangan) → DROP (merunduk) → COVER (berlindung)',
          isCorrect: false,
        ),
      ],
      goodMsg: 'Benar sekali! Urutannya selalu DROP → COVER → HOLD ON.',
      badMsg:
          'Belum tepat. Urutan yang benar adalah DROP dulu, baru COVER, lalu HOLD ON.',
    ),
    _DropCoverQuestion(
      tag: 'DI RUANG KELAS',
      text:
          'Alarm gempa berbunyi! Meja dan kursi di kelas mulai bergoyang. Apa yang harus kamu lakukan?',
      options: [
        _DropCoverOption(
          text: 'Merunduk di bawah meja, pegang kaki meja erat-erat.',
          isCorrect: true,
        ),
        _DropCoverOption(
          text: 'Lari mendekati jendela kaca untuk melihat keluar.',
          isCorrect: false,
        ),
        _DropCoverOption(
          text: 'Berdiri di atas kursi sambil berteriak.',
          isCorrect: false,
        ),
      ],
      goodMsg:
          'Betul! Merunduk, berlindung di bawah meja, lalu berpegangan erat.',
      badMsg:
          'Belum tepat. Ingat langkahnya: merunduk, berlindung di bawah meja, lalu berpegangan.',
    ),
    _DropCoverQuestion(
      tag: 'DI KAMAR RUMAH',
      text:
          'Kamu sedang bermain di kamar. Tiba-tiba lantai bergetar dan lampu bergoyang. Apa langkah amanmu?',
      options: [
        _DropCoverOption(
          text: 'Lari turun tangga secepat-cepatnya sambil panik.',
          isCorrect: false,
        ),
        _DropCoverOption(
          text:
              'Merunduk di samping tempat tidur, lindungi kepala dengan bantal.',
          isCorrect: true,
        ),
        _DropCoverOption(
          text: 'Bersembunyi di balik pintu lemari kaca.',
          isCorrect: false,
        ),
      ],
      goodMsg:
          'Tepat! Berlindung dekat perabot kokoh lebih aman daripada berlari.',
      badMsg:
          'Belum tepat. Berlari saat gempa mudah membuat kita jatuh, dan kaca bisa pecah.',
    ),
    _DropCoverQuestion(
      tag: 'DI DALAM MAL',
      text:
          'Kamu sedang jalan-jalan di mal bersama keluarga. Rak barang mulai bergoyang karena gempa. Apa yang kamu lakukan?',
      options: [
        _DropCoverOption(
          text: 'Naik lift supaya cepat sampai lantai dasar.',
          isCorrect: false,
        ),
        _DropCoverOption(
          text: 'Menjauh dari rak tinggi, merunduk, dan lindungi kepala.',
          isCorrect: true,
        ),
        _DropCoverOption(
          text: 'Berlari ke pintu kaca sambil mendorong orang lain.',
          isCorrect: false,
        ),
      ],
      goodMsg:
          'Keren! Menjauh dari rak lalu merunduk adalah langkah paling aman.',
      badMsg:
          'Belum tepat. Lift bisa macet saat gempa, dan mendorong orang lain berbahaya.',
    ),
  ];

  int _currentIndex = 0;
  int _score = 0;
  int _timer = 9;
  Timer? _timerInterval;
  bool _answered = false;
  int _selectedOptionIdx = -1;
  bool _isFinished = false;

  @override
  void initState() {
    super.initState();
    _loadQuestion(0);
  }

  @override
  void dispose() {
    _timerInterval?.cancel();
    super.dispose();
  }

  void _startTimer() {
    _timerInterval?.cancel();
    setState(() => _timer = 9);
    _timerInterval = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_timer > 1 && !_answered) {
        setState(() => _timer--);
      } else if (_timer <= 1 && !_answered) {
        timer.cancel();
        setState(() => _timer = 0);
        _lockOptions(-1);
      }
    });
  }

  void _loadQuestion(int idx) {
    setState(() {
      _currentIndex = idx;
      _answered = false;
      _selectedOptionIdx = -1;
    });
    _startTimer();
  }

  void _lockOptions(int selectedIdx) {
    _timerInterval?.cancel();
    final q = _questions[_currentIndex];
    final bool isCorrect =
        selectedIdx != -1 && q.options[selectedIdx].isCorrect;

    setState(() {
      _answered = true;
      _selectedOptionIdx = selectedIdx;
      if (isCorrect) _score++;
    });

    if (isCorrect) {
      HapticFeedback.lightImpact();
    } else {
      HapticFeedback.heavyImpact();
    }
  }

  void _onNextTapped() {
    HapticFeedback.lightImpact();
    if (_currentIndex < _questions.length - 1) {
      _loadQuestion(_currentIndex + 1);
    } else {
      _timerInterval?.cancel();
      UserProgressManager().recordDropCoverResult(_score);
      setState(() => _isFinished = true);
    }
  }

  void _restartGame() {
    HapticFeedback.lightImpact();
    setState(() {
      _score = 0;
      _isFinished = false;
    });
    _loadQuestion(0);
  }

  @override
  Widget build(BuildContext context) {
    if (_isFinished) {
      return _buildResultScreen();
    }

    final q = _questions[_currentIndex];
    final int total = _questions.length;
    final bool isLast = _currentIndex == total - 1;
    final bool isCorrect =
        _answered && _selectedOptionIdx != -1 && q.options[_selectedOptionIdx].isCorrect;

    return SeismicScreenShell(
      child: Column(
        children: [
          SeismicHeaderBar(
            eyebrow: 'LATIHAN REFLEKS CEPAT',
            title: 'Kuis Drop, Cover & Hold On',
            onBack: () => Navigator.pop(context),
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: AppPalette.sunny,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                '${_score * 10} poin',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                  color: AppPalette.navy,
                ),
              ),
            ),
            bottomChild: Row(
              children: [
                Text(
                  'Soal ${_currentIndex + 1} / $total',
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: AppPalette.textWarm,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(99),
                    child: LinearProgressIndicator(
                      value: (_currentIndex + 1) / total,
                      minHeight: 7,
                      backgroundColor: Colors.white.withValues(alpha: 0.16),
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        AppPalette.sunny,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: _timer <= 3
                        ? AppPalette.seismoRed
                        : Colors.white.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '${_timer}d',
                    style: const TextStyle(
                      fontSize: 11.5,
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
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: warmCardDecoration(radius: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AppPalette.crimson.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(7),
                          ),
                          child: Text(
                            q.tag,
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w900,
                              color: AppPalette.crimson,
                              letterSpacing: 0.9,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          q.text,
                          style: const TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w900,
                            color: AppPalette.navy,
                            height: 1.38,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  ...List.generate(q.options.length, (i) {
                    final opt = q.options[i];
                    final bool selected = _selectedOptionIdx == i;
                    Color bg = Colors.white;
                    Color border = AppPalette.lineBorder;
                    Color letterBg = AppPalette.trackLight;
                    Color letterFg = AppPalette.navy;

                    if (_answered) {
                      if (opt.isCorrect) {
                        bg = AppPalette.mintSoft;
                        border = AppPalette.mintDeep;
                        letterBg = AppPalette.mintDeep;
                        letterFg = Colors.white;
                      } else if (selected) {
                        bg = AppPalette.coralSoft;
                        border = AppPalette.crimson;
                        letterBg = AppPalette.crimson;
                        letterFg = Colors.white;
                      }
                    }

                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      decoration: warmCardDecoration(
                        color: bg,
                        borderColor: border,
                        radius: 16,
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: _answered ? null : () => _lockOptions(i),
                          borderRadius: BorderRadius.circular(16),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 13,
                              vertical: 13,
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 28,
                                  height: 28,
                                  decoration: BoxDecoration(
                                    color: letterBg,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    String.fromCharCode(65 + i),
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w900,
                                      color: letterFg,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    opt.text,
                                    style: const TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w700,
                                      color: AppPalette.navy,
                                      height: 1.35,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                  if (_answered) ...[
                    const SizedBox(height: 6),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color:
                            isCorrect ? AppPalette.mintSoft : AppPalette.sunnySoft,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color:
                              isCorrect ? AppPalette.mintDeep : AppPalette.sunny,
                          width: 1.5,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isCorrect ? 'Tepat sekali!' : 'Info Siaga',
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w900,
                              color: isCorrect
                                  ? AppPalette.forest
                                  : AppPalette.navy,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            isCorrect ? q.goodMsg : q.badMsg,
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: AppPalette.navy,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    TactileButton(
                      label: isLast ? 'Lihat Hasil' : 'Soal Berikutnya',
                      onTap: _onNextTapped,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultScreen() {
    final bool good = _score >= 5;
    return SeismicScreenShell(
      outerColor: AppPalette.outerCanvas,
      innerColor: AppPalette.quakeBgBottom,
      child: Stack(
        children: [
          const Positioned.fill(
            child: CustomPaint(
              painter: SeismicBackdropPainter(
                fullScreenBuildings: true,
                seismoYFactor: 0.18,
              ),
            ),
          ),
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(22),
              child: Container(
                padding: const EdgeInsets.all(22),
                decoration: warmCardDecoration(radius: 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 78,
                      height: 78,
                      decoration: BoxDecoration(
                        gradient: good
                            ? AppPalette.sunnyGradient
                            : AppPalette.skyGradient,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        good
                            ? Icons.emoji_events_rounded
                            : Icons.shield_rounded,
                        color: good ? AppPalette.navy : Colors.white,
                        size: 40,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'MISI SELESAI',
                      style: antonStyle(size: 26, color: AppPalette.crimson),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      good
                          ? 'Hebat, Kamu Jagoan Siaga!'
                          : 'Bagus! Ayo Berlatih Lagi',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                        color: AppPalette.navy,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: darkCardDecoration(radius: 16),
                      child: Column(
                        children: [
                          Text(
                            '$_score / ${_questions.length}',
                            style: antonStyle(
                              size: 36,
                              color: AppPalette.sunny,
                            ),
                          ),
                          const SizedBox(height: 2),
                          const Text(
                            'Jawaban Benar • +50 XP',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppPalette.textWarm,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    TactileButton(
                      label: 'Main Lagi',
                      onTap: _restartGame,
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppPalette.navy,
                          side: const BorderSide(
                            color: AppPalette.lineBorder,
                            width: 1.6,
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: const Text(
                          'Kembali ke Arena',
                          style: TextStyle(fontWeight: FontWeight.w900),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
