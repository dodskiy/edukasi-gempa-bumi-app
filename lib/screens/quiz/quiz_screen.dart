import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../data/quiz_data.dart';
import '../../data/user_progress_manager.dart';
import '../../models/quiz_model.dart';
import '../../theme/app_palette.dart';
import '../../widgets/seismic_ui.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  static const int _pointsPerCorrect = 10;
  static const List<IconData> _badgeIcons = [
    Icons.emoji_events_rounded,
    Icons.military_tech_rounded,
    Icons.workspace_premium_rounded,
    Icons.thumb_up_alt_rounded,
  ];
  static final RegExp _emojiPattern = RegExp(
    r'[\u{1F000}-\u{1FAFF}\u{2600}-\u{27BF}\u{2B00}-\u{2BFF}\u{FE0F}\u{200D}]',
    unicode: true,
  );

  String _clean(String text) => text.replaceAll(_emojiPattern, '').trim();

  int _currentIndex = 0;
  int _score = 0;
  int? _selectedOptionIndex;
  bool _isAnswered = false;
  bool _showHint = false;

  String _siagaMessage =
      'Baca soal dengan teliti, lalu pilih jawaban yang paling tepat.';

  void _answerQuestion(int index) {
    if (_isAnswered) return;

    final question = QuizData.questions[_currentIndex];
    final bool isCorrect = index == question.correctOptionIndex;

    HapticFeedback.lightImpact();
    setState(() {
      _selectedOptionIndex = index;
      _isAnswered = true;
      if (isCorrect) {
        _score += _pointsPerCorrect;
        _siagaMessage =
            'Benar! Jawabanmu tepat (+$_pointsPerCorrect poin aktivitas).';
      } else {
        _siagaMessage =
            'Belum tepat. Jawaban yang benar sudah ditandai warna hijau.';
      }
    });
  }

  void _nextQuestion() {
    if (_currentIndex < QuizData.questions.length - 1) {
      setState(() {
        _currentIndex++;
        _selectedOptionIndex = null;
        _isAnswered = false;
        _showHint = false;
        _siagaMessage = 'Soal baru! Baca dengan teliti sebelum menjawab.';
      });
    } else {
      _showResultDialog();
    }
  }

  QuizBadge _getBadge(int percent) {
    for (final b in QuizData.badges) {
      if (percent >= b.minScore) return b;
    }
    return QuizData.badges.last;
  }

  IconData _badgeIcon(QuizBadge badge) {
    final idx = QuizData.badges.indexOf(badge);
    if (idx < 0) return _badgeIcons.first;
    if (idx >= _badgeIcons.length) return _badgeIcons.last;
    return _badgeIcons[idx];
  }

  void _showResultDialog() {
    final int maxScore = QuizData.questions.length * _pointsPerCorrect;
    UserProgressManager().completeQuiz(score: _score, maxScore: maxScore);
    final int percent = maxScore == 0 ? 0 : ((_score / maxScore) * 100).round();
    final badge = _getBadge(percent);
    final int correctCount = _score ~/ _pointsPerCorrect;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(26),
          ),
          child: Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: AppPalette.cream,
              borderRadius: BorderRadius.circular(26),
              border: Border.all(color: AppPalette.lineBorder, width: 2),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 82,
                  height: 82,
                  decoration: BoxDecoration(
                    gradient: AppPalette.sunnyGradient,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 3),
                    boxShadow: const [
                      BoxShadow(
                        color: AppPalette.sunnyDark,
                        offset: Offset(0, 4),
                        blurRadius: 0,
                      ),
                    ],
                  ),
                  child: Icon(
                    _badgeIcon(badge),
                    size: 42,
                    color: AppPalette.navy,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  _clean(badge.title),
                  textAlign: TextAlign.center,
                  style: antonStyle(
                    size: 24,
                    color: AppPalette.navy,
                    height: 1.15,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  _clean(badge.description),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: AppPalette.inkSoft,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: darkCardDecoration(
                    borderColor: AppPalette.sunny.withValues(alpha: 0.45),
                    radius: 18,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '$_score',
                        style: antonStyle(
                          size: 36,
                          color: AppPalette.sunny,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '/ $maxScore poin',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: AppPalette.textWarm,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Benar $correctCount dari ${QuizData.questions.length} soal',
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color: AppPalette.navy,
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          Navigator.pop(ctx);
                          setState(() {
                            _currentIndex = 0;
                            _score = 0;
                            _selectedOptionIndex = null;
                            _isAnswered = false;
                            _showHint = false;
                            _siagaMessage =
                                'Baca soal dengan teliti, lalu pilih jawaban yang paling tepat.';
                          });
                        },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppPalette.navy,
                          side: const BorderSide(
                            color: AppPalette.lineBorder,
                            width: 1.8,
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: const Text(
                          'Ulangi',
                          style: TextStyle(fontWeight: FontWeight.w900),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pop(ctx);
                          Navigator.pop(context);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppPalette.crimson,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: const Text(
                          'Selesai',
                          style: TextStyle(fontWeight: FontWeight.w900),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final question = QuizData.questions[_currentIndex];
    final int total = QuizData.questions.length;
    final bool isLast = _currentIndex == total - 1;
    final bool isCorrect =
        _isAnswered && _selectedOptionIndex == question.correctOptionIndex;

    return SeismicScreenShell(
      child: Column(
        children: [
          SeismicHeaderBar(
            eyebrow: 'Misi Kuis Siaga',
            title: 'Kuis Siaga Gempa',
            onBack: () => Navigator.pop(context),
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
                    '$_score poin',
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w900,
                      color: AppPalette.navy,
                    ),
                  ),
                ],
              ),
            ),
            bottomChild: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'Soal ${_currentIndex + 1} dari $total',
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        color: AppPalette.textWarm,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '${(((_currentIndex + 1) / total) * 100).round()}%',
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w900,
                        color: AppPalette.sunny,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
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
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 26),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildCoachStrip(isCorrect),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: warmCardDecoration(radius: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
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
                                'PERTANYAAN ${_currentIndex + 1}',
                                style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w900,
                                  color: AppPalette.crimson,
                                  letterSpacing: 0.8,
                                ),
                              ),
                            ),
                            const Spacer(),
                            if (!_isAnswered)
                              GestureDetector(
                                onTap: () =>
                                    setState(() => _showHint = !_showHint),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.lightbulb_outline_rounded,
                                      size: 16,
                                      color: _showHint
                                          ? AppPalette.sunnyDark
                                          : AppPalette.inkSoft,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      _showHint ? 'Tutup Hint' : 'Lihat Hint',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w800,
                                        color: _showHint
                                            ? AppPalette.sunnyDark
                                            : AppPalette.inkSoft,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          _clean(question.question),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            color: AppPalette.navy,
                            height: 1.38,
                          ),
                        ),
                        if (_showHint && !_isAnswered) ...[
                          const SizedBox(height: 10),
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppPalette.sunnySoft,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppPalette.sunny),
                            ),
                            child: Text(
                              _clean(question.hint),
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppPalette.navy,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  ...List.generate(question.options.length, (i) {
                    return _buildOptionCard(question, i);
                  }),
                  if (_isAnswered) ...[
                    const SizedBox(height: 6),
                    _buildFeedbackBox(question, isCorrect),
                    const SizedBox(height: 14),
                    TactileButton(
                      label: isLast ? 'Lihat Poin & Lencana' : 'Soal Berikutnya',
                      onTap: _nextQuestion,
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

  Widget _buildCoachStrip(bool isCorrect) {
    final Color bg = _isAnswered
        ? (isCorrect ? AppPalette.mintSoft : AppPalette.coralSoft)
        : Colors.white;
    final Color border = _isAnswered
        ? (isCorrect ? AppPalette.mintDeep : AppPalette.crimson)
        : AppPalette.lineBorder;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: border, width: 1.4),
      ),
      child: Row(
        children: [
          Icon(
            _isAnswered
                ? (isCorrect ? Icons.check_circle_rounded : Icons.info_rounded)
                : Icons.campaign_rounded,
            size: 18,
            color: _isAnswered
                ? (isCorrect ? AppPalette.mintDeep : AppPalette.crimson)
                : AppPalette.crimson,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              _siagaMessage,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppPalette.navy,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOptionCard(QuizQuestion question, int i) {
    final bool selected = _selectedOptionIndex == i;
    final bool rightOption = i == question.correctOptionIndex;

    Color bg = Colors.white;
    Color border = AppPalette.lineBorder;
    Color badgeBg = AppPalette.trackLight;
    Color badgeFg = AppPalette.navy;

    if (_isAnswered) {
      if (rightOption) {
        bg = AppPalette.mintSoft;
        border = AppPalette.mintDeep;
        badgeBg = AppPalette.mintDeep;
        badgeFg = Colors.white;
      } else if (selected) {
        bg = AppPalette.coralSoft;
        border = AppPalette.crimson;
        badgeBg = AppPalette.crimson;
        badgeFg = Colors.white;
      }
    }

    final String letter = String.fromCharCode(65 + i);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: warmCardDecoration(
        color: bg,
        borderColor: border,
        shadowColor: border == AppPalette.lineBorder
            ? AppPalette.shadow3D
            : border.withValues(alpha: 0.4),
        radius: 16,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: _isAnswered ? null : () => _answerQuestion(i),
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 13),
            child: Row(
              children: [
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: badgeBg,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    letter,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w900,
                      color: badgeFg,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    _clean(question.options[i]),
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
  }

  Widget _buildFeedbackBox(QuizQuestion question, bool isCorrect) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isCorrect ? AppPalette.mintSoft : AppPalette.sunnySoft,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isCorrect ? AppPalette.mintDeep : AppPalette.sunny,
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isCorrect ? 'Tepat sekali!' : 'Penjelasan Siaga',
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w900,
              color: isCorrect ? AppPalette.forest : AppPalette.navy,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _clean(question.explanation),
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: AppPalette.navy,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}
