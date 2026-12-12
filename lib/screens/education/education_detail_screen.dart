import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../data/user_progress_manager.dart';
import '../../models/education_model.dart';
import '../../theme/app_palette.dart';
import '../../widgets/seismic_ui.dart';

class EducationDetailScreen extends StatefulWidget {
  final EducationTopic topic;

  const EducationDetailScreen({super.key, required this.topic});

  @override
  State<EducationDetailScreen> createState() => _EducationDetailScreenState();
}

class _EducationDetailScreenState extends State<EducationDetailScreen> {
  final ScrollController _scrollController = ScrollController();
  final UserProgressManager _progress = UserProgressManager();
  int _readPercent = 0;

  @override
  void initState() {
    super.initState();
    _readPercent = _progress.moduleReadPercent(widget.topic.id);
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkFitsScreen());
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _checkFitsScreen() {
    if (!mounted || !_scrollController.hasClients) return;
    if (_scrollController.position.maxScrollExtent <= 0) {
      _updateProgress(100);
    }
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final double maxExtent = _scrollController.position.maxScrollExtent;
    if (maxExtent <= 0) {
      _updateProgress(100);
      return;
    }
    final int percent =
        ((_scrollController.offset / maxExtent) * 100).round().clamp(0, 100);
    _updateProgress(percent);
  }

  void _updateProgress(int percent) {
    if (!mounted || percent <= _readPercent) return;
    final int gained =
        _progress.updateModuleReadProgress(widget.topic.id, percent);
    setState(() => _readPercent = percent);

    if (gained > 0) {
      ScaffoldMessenger.of(context)
        ..removeCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            backgroundColor: AppPalette.mintDeep,
            duration: const Duration(milliseconds: 1400),
            margin: const EdgeInsets.fromLTRB(18, 0, 18, 18),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            content: Text(
              '+$gained poin aktivitas! Terus baca, makin jago siaga.',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isComplete = _readPercent >= 100;
    final int modulePoints = _progress.moduleActivityPoints(widget.topic.id);

    return SeismicScreenShell(
      child: Column(
        children: [
          SeismicHeaderBar(
            eyebrow: widget.topic.category.toUpperCase(),
            title: widget.topic.title,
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
                  const SizedBox(width: 3),
                  Text(
                    '${_progress.activityPoints}',
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w900,
                      color: AppPalette.navy,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: warmCardDecoration(radius: 18),
              child: Column(
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.bolt_rounded,
                        color: AppPalette.crimson,
                        size: 18,
                      ),
                      const SizedBox(width: 6),
                      const Expanded(
                        child: Text(
                          'Poin Aktivitas Modul',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w900,
                            color: AppPalette.navy,
                          ),
                        ),
                      ),
                      Text(
                        '$modulePoints / 20 poin',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w900,
                          color: isComplete
                              ? AppPalette.mintDeep
                              : AppPalette.crimson,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(99),
                    child: LinearProgressIndicator(
                      value: _readPercent / 100,
                      minHeight: 8,
                      backgroundColor: AppPalette.trackLight,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        isComplete ? AppPalette.mintDeep : AppPalette.crimson,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Progres baca $_readPercent%',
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
                        isComplete ? 'Tuntas!' : 'Gulir ke bawah untuk +poin',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          color: isComplete
                              ? AppPalette.mintDeep
                              : AppPalette.sunnyDark,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              key: const ValueKey('education-detail-scroll'),
              controller: _scrollController,
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 30),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeroSummaryCard(),
                  const SizedBox(height: 14),
                  _buildMalutContextCard(),
                  const SizedBox(height: 14),
                  _buildKeyPointsCard(),
                  const SizedBox(height: 14),
                  _buildFullContentCard(),
                  if (widget.topic.remember.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    _buildRememberCard(),
                  ],
                  const SizedBox(height: 14),
                  _buildDoDontCard(),
                  const SizedBox(height: 16),
                  if (isComplete) _buildCompletionCard() else _buildReminder(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroSummaryCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: warmCardDecoration(radius: 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              gradient: AppPalette.quakeCardGradient,
              borderRadius: BorderRadius.circular(15),
            ),
            child: Icon(widget.topic.icon, color: AppPalette.sunny, size: 28),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.topic.category.toUpperCase(),
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    color: AppPalette.crimson,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  widget.topic.shortDescription,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppPalette.navy,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMalutContextCard() {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: darkCardDecoration(
        borderColor: AppPalette.sunny.withValues(alpha: 0.45),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.public_rounded, color: AppPalette.sunny, size: 18),
              SizedBox(width: 8),
              Text(
                'KONTEKS MALUKU UTARA',
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w900,
                  color: AppPalette.sunny,
                  letterSpacing: 1.4,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            widget.topic.malukuUtaraContext,
            style: const TextStyle(
              fontSize: 12.5,
              color: AppPalette.textWarm,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKeyPointsCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: warmCardDecoration(radius: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.lightbulb_rounded,
                color: AppPalette.sunnyDeep,
                size: 20,
              ),
              SizedBox(width: 8),
              Text(
                'Poin Penting',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                  color: AppPalette.navy,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ...widget.topic.keyPoints.asMap().entries.map((entry) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 22,
                    height: 22,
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
                        fontWeight: FontWeight.w600,
                        color: AppPalette.navy,
                        height: 1.45,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildFullContentCard() {
    final List<String> paragraphs = widget.topic.fullContent
        .split('\n\n')
        .map((p) => p.trim())
        .where((p) => p.isNotEmpty)
        .toList();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: warmCardDecoration(radius: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.menu_book_rounded,
                color: AppPalette.skyDeep,
                size: 20,
              ),
              SizedBox(width: 8),
              Text(
                'Baca Pelan-Pelan',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                  color: AppPalette.navy,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ...paragraphs.map(
            (p) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Text(
                p,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppPalette.navy,
                  height: 1.6,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRememberCard() {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppPalette.sunnySoft,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppPalette.sunny, width: 1.6),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.warning_amber_rounded,
            color: AppPalette.sunnyDark,
            size: 22,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Ingat, ya!',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                    color: AppPalette.navy,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  widget.topic.remember,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: AppPalette.navy,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDoDontCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: warmCardDecoration(radius: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.rule_rounded,
                color: AppPalette.mintDeep,
                size: 20,
              ),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Yang Harus & Jangan Dilakukan',
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w900,
                    color: AppPalette.navy,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ...widget.topic.doAndDonts.map((item) {
            final bool isDont = item.toLowerCase().contains('jangan') ||
                item.toLowerCase().contains('hindari');
            final Color c = isDont ? AppPalette.crimson : AppPalette.mintDeep;
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    isDont
                        ? Icons.cancel_rounded
                        : Icons.check_circle_rounded,
                    color: c,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      item,
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: AppPalette.navy,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildCompletionCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppPalette.mintSoft,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppPalette.mintDeep, width: 1.6),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.verified_rounded,
            color: AppPalette.mintDeep,
            size: 36,
          ),
          const SizedBox(height: 8),
          const Text(
            'Modul Selesai Dibaca!',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w900,
              color: AppPalette.forest,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Kamu mendapat 20 poin aktivitas penuh dari modul ini.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: AppPalette.forest,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          TactileButton(
            label: 'Kembali ke Daftar Modul',
            gradient: AppPalette.mintGradient,
            shadowColor: AppPalette.forest,
            glowColor: AppPalette.mintDeep,
            height: 46,
            onTap: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  Widget _buildReminder() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppPalette.lineBorder),
      ),
      child: const Row(
        children: [
          Icon(
            Icons.arrow_downward_rounded,
            color: AppPalette.crimson,
            size: 18,
          ),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              'Baca sampai akhir untuk melengkapi 20 poin aktivitas modul.',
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
}
