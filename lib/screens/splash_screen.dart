import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_palette.dart';
import '../widgets/seismic_ui.dart';
import 'home_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _shake;
  late final AnimationController _ambient;
  bool _shaking = false;
  Timer? _autoShake;

  @override
  void initState() {
    super.initState();
    _shake = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    );
    _ambient = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat();

    _autoShake = Timer(const Duration(milliseconds: 900), () {
      if (mounted) _guncang();
    });
  }

  @override
  void dispose() {
    _autoShake?.cancel();
    _shake.dispose();
    _ambient.dispose();
    super.dispose();
  }

  void _guncang() {
    if (_shaking) return;
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) return;
    HapticFeedback.heavyImpact();
    setState(() => _shaking = true);
    _shake.forward(from: 0).whenComplete(() {
      if (mounted) setState(() => _shaking = false);
    });
  }

  void _masuk() {
    HapticFeedback.lightImpact();
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 420),
        pageBuilder: (_, __, ___) => const HomeScreen(),
        transitionsBuilder: (_, animation, __, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          );
          return FadeTransition(
            opacity: curved,
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.97, end: 1).animate(curved),
              child: child,
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Size size = MediaQuery.sizeOf(context);
    final bool compact = size.height < 720;

    return Scaffold(
      backgroundColor: AppPalette.quakeBgBottom,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _guncang,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Stack(
              children: [
                Positioned.fill(
                  child: RepaintBoundary(
                    child: AnimatedBuilder(
                      animation: Listenable.merge([_ambient, _shake]),
                      builder: (context, _) => CustomPaint(
                        painter: SeismicBackdropPainter(
                          ambient: _ambient.value,
                          shakeT: _shake.value,
                          shaking: _shaking,
                          fullScreenBuildings: true,
                          seismoYFactor: compact ? 0.17 : 0.19,
                          glowOpacity: 0.38,
                        ),
                      ),
                    ),
                  ),
                ),
                SafeArea(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      return SingleChildScrollView(
                        physics: const ClampingScrollPhysics(),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: constraints.maxHeight,
                          ),
                          child: IntrinsicHeight(
                            child: Padding(
                              padding: EdgeInsets.fromLTRB(
                                24,
                                compact ? 14 : 22,
                                24,
                                compact ? 16 : 24,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _buildTopBar(),
                                  SizedBox(height: compact ? 42 : 76),
                                  _buildTitleBlock(compact),
                                  const Spacer(),
                                  SizedBox(height: compact ? 18 : 26),
                                  _buildInfoChips(),
                                  const SizedBox(height: 16),
                                  TactileButton(
                                    label: 'MULAI BERMAIN',
                                    showPlayBadge: true,
                                    height: compact ? 52 : 58,
                                    fontSize: 16.5,
                                    onTap: _masuk,
                                  ),
                                  const SizedBox(height: 10),
                                  _buildHint(),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: const Color(0xFF1A100B),
            shape: BoxShape.circle,
            border: Border.all(color: AppPalette.sunny, width: 1.6),
          ),
          alignment: Alignment.center,
          child: const Text(
            'SG',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w900,
              color: AppPalette.sunny,
              letterSpacing: 0.5,
            ),
          ),
        ),
        const SizedBox(width: 10),
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'SIGEMPA MALUT',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w900,
                color: Colors.white,
                letterSpacing: 1.6,
              ),
            ),
            SizedBox(height: 1),
            Text(
              'PROYEK GAME EDUKASI',
              style: TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.w800,
                color: AppPalette.sunny,
                letterSpacing: 2.0,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildTitleBlock(bool compact) {
    final double displaySize = compact ? 84 : 104;
    final double displayHeight = compact ? 0.94 : 0.93;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 4,
              height: 20,
              decoration: BoxDecoration(
                color: AppPalette.seismoRed,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 10),
            Text(
              'EDUKASI BENCANA',
              style: TextStyle(
                fontSize: compact ? 14.5 : 16.5,
                fontWeight: FontWeight.w900,
                color: AppPalette.textEyebrow,
                letterSpacing: compact ? 3.8 : 4.8,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        _HeadlineCrackDisplay(
          fontSize: displaySize,
          lineHeight: displayHeight,
        ),
        const SizedBox(height: 14),
        Transform.rotate(
          angle: 0.032,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: AppPalette.sunny,
              borderRadius: BorderRadius.circular(9),
              boxShadow: const [
                BoxShadow(
                  color: AppPalette.sunnyDark,
                  offset: Offset(0, 3),
                  blurRadius: 0,
                ),
              ],
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.sports_esports_rounded,
                  size: 18,
                  color: AppPalette.navy,
                ),
                SizedBox(width: 8),
                Flexible(
                  child: Text(
                    'BERBASIS GAME INTERAKTIF',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w900,
                      color: AppPalette.navy,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Text.rich(
          TextSpan(
            style: TextStyle(
              fontSize: compact ? 14.5 : 16,
              fontWeight: FontWeight.w500,
              color: AppPalette.textWarm,
              height: 1.4,
            ),
            children: const [
              TextSpan(text: 'Bagi Siswa di Wilayah Rawan Gempa\n'),
              TextSpan(
                text: 'Maluku Utara',
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  color: AppPalette.sunny,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInfoChips() {
    return const Row(
      children: [
        Expanded(
          child: SeismicInfoChip(
            icon: Icons.layers_rounded,
            title: '3 Tahap',
            caption: 'Sebelum, saat & sesudah',
          ),
        ),
        SizedBox(width: 10),
        Expanded(
          child: SeismicInfoChip(
            icon: Icons.verified_user_rounded,
            title: 'Berlindung',
            caption: 'Drop · Cover · Hold On',
          ),
        ),
        SizedBox(width: 10),
        Expanded(
          child: SeismicInfoChip(
            icon: Icons.local_fire_department_rounded,
            title: 'Cincin Api',
            caption: 'Malut di jalur gempa',
          ),
        ),
      ],
    );
  }

  Widget _buildHint() {
    return const Center(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.touch_app_rounded,
            size: 14,
            color: AppPalette.textHintDark,
          ),
          SizedBox(width: 6),
          Flexible(
            child: Text(
              'Ketuk layar untuk merasakan simulasi getaran',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11.5,
                fontStyle: FontStyle.italic,
                fontWeight: FontWeight.w500,
                color: AppPalette.textHintDark,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeadlineCrackDisplay extends StatelessWidget {
  final double fontSize;
  final double lineHeight;

  const _HeadlineCrackDisplay({
    required this.fontSize,
    required this.lineHeight,
  });

  @override
  Widget build(BuildContext context) {
    final TextStyle base = antonStyle(
      size: fontSize,
      height: lineHeight,
      letterSpacing: 1.0,
    );

    return Stack(
      children: [
        // Ghost offset merah memberi efek guncangan.
        Transform.translate(
          offset: const Offset(-4, 3),
          child: Text(
            'GEMPA\nBUMI',
            style: base.copyWith(
              color: AppPalette.seismoRed.withValues(alpha: 0.35),
            ),
          ),
        ),
        // Bayangan 3D gelap + pendar merah.
        Text(
          'GEMPA\nBUMI',
          style: base.copyWith(
            color: AppPalette.titleShadowHard,
            shadows: [
              const Shadow(
                color: AppPalette.titleShadowHard,
                offset: Offset(0, 5),
                blurRadius: 0,
              ),
              Shadow(
                color: const Color(0xFFFF4A2A).withValues(alpha: 0.42),
                blurRadius: 24,
              ),
            ],
          ),
        ),
        // Isi gradien kuning -> oranye -> merah.
        ShaderMask(
          blendMode: BlendMode.srcIn,
          shaderCallback: (bounds) =>
              AppPalette.titleGradient.createShader(bounds),
          child: Text('GEMPA\nBUMI', style: base.copyWith(color: Colors.white)),
        ),
        // Garis retak seismik melintang di teks.
        Positioned.fill(
          child: IgnorePointer(
            child: CustomPaint(painter: _TitleCrackPainter()),
          ),
        ),
      ],
    );
  }
}

class _TitleCrackPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;

    final mainCrack = Path()
      ..moveTo(w * 0.22, 0)
      ..lineTo(w * 0.30, h * 0.19)
      ..lineTo(w * 0.24, h * 0.29)
      ..lineTo(w * 0.39, h * 0.45)
      ..lineTo(w * 0.35, h * 0.56)
      ..lineTo(w * 0.47, h * 0.71)
      ..lineTo(w * 0.43, h * 0.83)
      ..lineTo(w * 0.52, h);

    final branch = Path()
      ..moveTo(w * 0.39, h * 0.45)
      ..lineTo(w * 0.56, h * 0.49)
      ..lineTo(w * 0.65, h * 0.46);

    final paint = Paint()
      ..color = AppPalette.quakeBgMid
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(mainCrack, paint);
    canvas.drawPath(branch, paint..strokeWidth = 2.4);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
