import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_palette.dart';

/// Gaya teks judul display menggunakan font Anton.
TextStyle antonStyle({
  double size = 24,
  Color color = Colors.white,
  double height = 1.08,
  double letterSpacing = 0.8,
  List<Shadow>? shadows,
}) {
  return TextStyle(
    fontFamily: 'Anton',
    fontSize: size,
    color: color,
    height: height,
    letterSpacing: letterSpacing,
    shadows: shadows,
  );
}

/// Pembungkus layar mobile-first (maksimal 480px di layar lebar) dengan SafeArea.
class SeismicScreenShell extends StatelessWidget {
  final Widget child;
  final Color outerColor;
  final Color innerColor;
  final bool safeTop;

  const SeismicScreenShell({
    super.key,
    required this.child,
    this.outerColor = AppPalette.outerCanvas,
    this.innerColor = AppPalette.cream,
    this.safeTop = true,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: outerColor,
      body: SafeArea(
        top: safeTop,
        bottom: false,
        child: Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 480),
            color: innerColor,
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Latar belakang sinematik gempa: gradien arang, cahaya oranye, sinar radial,
/// siluet gedung retak miring, dan gelombang seismograf merah berpendar.
class SeismicBackdropPainter extends CustomPainter {
  final double ambient;
  final double shakeT;
  final bool shaking;
  final bool fullScreenBuildings;
  final double seismoYFactor;
  final double glowOpacity;
  final bool showGroundFade;

  const SeismicBackdropPainter({
    this.ambient = 0,
    this.shakeT = 0,
    this.shaking = false,
    this.fullScreenBuildings = true,
    this.seismoYFactor = 0.16,
    this.glowOpacity = 0.36,
    this.showGroundFade = true,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;

    // 1. Gradien coklat arang gelap.
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h),
      Paint()
        ..shader = AppPalette.quakeBgGradient.createShader(
          Rect.fromLTWH(0, 0, w, h),
        ),
    );

    // 2. Cahaya oranye lembut di belakang gedung.
    final Offset glowCenter = fullScreenBuildings
        ? Offset(w * 0.78, h * 0.56)
        : Offset(w * 0.82, h * 0.82);
    canvas.drawCircle(
      glowCenter,
      w * 0.62,
      Paint()
        ..shader = RadialGradient(
          colors: [
            AppPalette.quakeGlow.withValues(alpha: glowOpacity),
            AppPalette.quakeGlow.withValues(alpha: 0),
          ],
        ).createShader(Rect.fromCircle(center: glowCenter, radius: w * 0.62)),
    );

    canvas.save();
    if (shaking) {
      final double amp = 5.0 * (1.0 - shakeT);
      canvas.translate(
        math.sin(shakeT * math.pi * 28) * amp,
        math.cos(shakeT * math.pi * 21) * amp * 0.5,
      );
    }

    // 3. Sinar radial dramatis.
    final Offset origin = fullScreenBuildings
        ? Offset(w * 0.78, h * 0.60)
        : Offset(w * 0.84, h * 0.98);
    final double maxR = math.sqrt(w * w + h * h) * 1.15;
    const int rayCount = 28;
    final rayPaint = Paint()
      ..color = AppPalette.quakeRay.withValues(alpha: 0.055);
    final double drift = (ambient * math.pi * 2 * 0.015);
    for (int i = 0; i < rayCount; i += 2) {
      final double a0 = (i * math.pi * 2 / rayCount) + drift;
      final double a1 = ((i + 1) * math.pi * 2 / rayCount) + drift;
      final Path ray = Path()
        ..moveTo(origin.dx, origin.dy)
        ..lineTo(
          origin.dx + math.cos(a0) * maxR,
          origin.dy + math.sin(a0) * maxR,
        )
        ..lineTo(
          origin.dx + math.cos(a1) * maxR,
          origin.dy + math.sin(a1) * maxR,
        )
        ..close();
      canvas.drawPath(ray, rayPaint);
    }

    // 4. Siluet gedung miring dan retak dengan jendela kuning.
    if (fullScreenBuildings) {
      _drawCitySkyline(canvas, w, h, baseY: h * 0.92);
    } else {
      _drawCompactSkyline(canvas, w, h);
    }

    canvas.restore();

    // 5. Fade gelap bagian bawah agar kartu info & tombol kontras.
    if (showGroundFade && fullScreenBuildings) {
      final double fadeTop = h * 0.58;
      canvas.drawRect(
        Rect.fromLTWH(0, fadeTop, w, h - fadeTop),
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppPalette.quakeBgBottom.withValues(alpha: 0),
              AppPalette.quakeBgBottom.withValues(alpha: 0.84),
              AppPalette.quakeBgBottom,
            ],
            stops: const [0.0, 0.48, 1.0],
          ).createShader(Rect.fromLTWH(0, fadeTop, w, h - fadeTop)),
      );
    }

    // 6. Garis seismograf merah berpendar.
    _drawSeismograph(
      canvas,
      w,
      h * seismoYFactor,
      ambient: ambient,
      intensity: shaking ? 1.55 - 0.55 * shakeT : 1.0,
    );
  }

  void _drawCitySkyline(
    Canvas canvas,
    double w,
    double h, {
    required double baseY,
  }) {
    final double rightStart = w * 0.40;
    final fillA = Paint()..color = AppPalette.buildingFill;
    final fillB = Paint()..color = AppPalette.buildingFillAlt;
    final stroke = Paint()
      ..color = AppPalette.buildingStroke
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    final crack = Paint()
      ..color = const Color(0xFF090503)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Gedung C kecil di kiri kelompok gedung
    final rectC = Rect.fromLTWH(rightStart - 10, baseY - 120, 42, 130);
    canvas.drawRect(rectC, fillA);
    canvas.drawRect(rectC, stroke);
    _drawWindows(canvas, rectC.left + 8, rectC.top + 16, 2, 4, seed: 2);

    // Gedung A miring ke kiri
    canvas.save();
    final Offset pivotA = Offset(rightStart + 64, baseY);
    canvas.translate(pivotA.dx, pivotA.dy);
    canvas.rotate(-0.15);
    const rectA = Rect.fromLTWH(-40, -290, 82, 310);
    canvas.drawRect(rectA, fillA);
    canvas.drawRect(rectA, stroke);
    _drawWindows(canvas, rectA.left + 12, rectA.top + 18, 4, 12, seed: 1);
    final crackA = Path()
      ..moveTo(-40, -195)
      ..lineTo(-14, -182)
      ..lineTo(-22, -162)
      ..lineTo(10, -145);
    canvas.drawPath(crackA, crack);
    canvas.restore();

    // Gedung B tinggi miring ke kanan dengan puncak patah
    canvas.save();
    final Offset pivotB = Offset(w * 0.85, baseY);
    canvas.translate(pivotB.dx, pivotB.dy);
    canvas.rotate(0.18);
    final bPath = Path()
      ..moveTo(-46, -340)
      ..lineTo(-24, -365)
      ..lineTo(-4, -342)
      ..lineTo(14, -372)
      ..lineTo(48, -348)
      ..lineTo(48, 25)
      ..lineTo(-46, 25)
      ..close();
    canvas.drawPath(bPath, fillB);
    canvas.drawPath(bPath, stroke);
    _drawWindows(canvas, -34, -320, 4, 14, seed: 3);
    final crackB = Path()
      ..moveTo(48, -255)
      ..lineTo(22, -234)
      ..lineTo(30, -214)
      ..lineTo(-4, -190)
      ..lineTo(4, -168);
    canvas.drawPath(crackB, crack);
    canvas.restore();

    // Serpihan puing kecil
    final debrisPaint = Paint()..color = const Color(0xFF5A3F2E);
    canvas.drawCircle(Offset(w * 0.67, baseY - 315), 2.8, debrisPaint);
    canvas.drawCircle(Offset(w * 0.94, baseY - 375), 2.4, debrisPaint);
    canvas.save();
    canvas.translate(w * 0.61, baseY - 275);
    canvas.rotate(0.45);
    canvas.drawRect(const Rect.fromLTWH(-3, -3, 6, 6), debrisPaint);
    canvas.restore();
  }

  void _drawCompactSkyline(Canvas canvas, double w, double h) {
    final fillA = Paint()..color = AppPalette.buildingFill;
    final fillB = Paint()..color = AppPalette.buildingFillAlt;
    final stroke = Paint()
      ..color = AppPalette.buildingStroke
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    canvas.save();
    canvas.translate(w * 0.77, h + 6);
    canvas.rotate(-0.12);
    const r1 = Rect.fromLTWH(-18, -96, 36, 106);
    canvas.drawRect(r1, fillA);
    canvas.drawRect(r1, stroke);
    _drawWindows(canvas, -11, -82, 2, 4, seed: 1, dx: 13, dy: 16);
    canvas.restore();

    canvas.save();
    canvas.translate(w * 0.90, h + 8);
    canvas.rotate(0.15);
    final p2 = Path()
      ..moveTo(-22, -112)
      ..lineTo(-8, -124)
      ..lineTo(6, -114)
      ..lineTo(20, -128)
      ..lineTo(26, -118)
      ..lineTo(26, 12)
      ..lineTo(-22, 12)
      ..close();
    canvas.drawPath(p2, fillB);
    canvas.drawPath(p2, stroke);
    _drawWindows(canvas, -13, -98, 2, 5, seed: 3, dx: 14, dy: 16);
    canvas.restore();
  }

  void _drawWindows(
    Canvas canvas,
    double x0,
    double y0,
    int cols,
    int rows, {
    required int seed,
    double dx = 16,
    double dy = 20,
  }) {
    final lit = Paint()..color = AppPalette.windowLit.withValues(alpha: 0.85);
    final dim = Paint()..color = const Color(0xFF2C1E16);
    for (int r = 0; r < rows; r++) {
      for (int c = 0; c < cols; c++) {
        final bool isLit =
            ((r * 7 + c * 3 + seed) % 5 == 0) || ((r + c + seed) % 7 == 0);
        canvas.drawRect(
          Rect.fromLTWH(x0 + c * dx, y0 + r * dy, 7.5, 10.5),
          isLit ? lit : dim,
        );
      }
    }
  }

  void _drawSeismograph(
    Canvas canvas,
    double w,
    double cy, {
    required double ambient,
    required double intensity,
  }) {
    final double pulse = 1.0 + math.sin(ambient * math.pi * 2 * 2) * 0.08;
    final double amp = intensity * pulse;
    final List<Offset> pts = [
      Offset(0, cy),
      Offset(w * 0.15, cy),
      Offset(w * 0.17, cy - 4 * amp),
      Offset(w * 0.19, cy + 4 * amp),
      Offset(w * 0.22, cy),
      Offset(w * 0.43, cy),
      Offset(w * 0.45, cy - 9 * amp),
      Offset(w * 0.47, cy + 10 * amp),
      Offset(w * 0.49, cy - 26 * amp),
      Offset(w * 0.515, cy + 28 * amp),
      Offset(w * 0.54, cy - 36 * amp),
      Offset(w * 0.565, cy + 38 * amp),
      Offset(w * 0.59, cy - 20 * amp),
      Offset(w * 0.615, cy + 18 * amp),
      Offset(w * 0.64, cy - 8 * amp),
      Offset(w * 0.665, cy + 7 * amp),
      Offset(w * 0.70, cy),
      Offset(w * 0.83, cy),
      Offset(w * 0.85, cy - 5 * amp),
      Offset(w * 0.87, cy + 5 * amp),
      Offset(w * 0.89, cy),
      Offset(w, cy),
    ];

    final Path p = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (int i = 1; i < pts.length; i++) {
      p.lineTo(pts[i].dx, pts[i].dy);
    }

    canvas.drawPath(
      p,
      Paint()
        ..color = AppPalette.seismoRed.withValues(alpha: 0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 7
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );
    canvas.drawPath(
      p,
      Paint()
        ..color = AppPalette.seismoRed
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant SeismicBackdropPainter oldDelegate) {
    return oldDelegate.ambient != ambient ||
        oldDelegate.shakeT != shakeT ||
        oldDelegate.shaking != shaking ||
        oldDelegate.fullScreenBuildings != fullScreenBuildings ||
        oldDelegate.seismoYFactor != seismoYFactor;
  }
}

/// Garis seismograf ringkas untuk kartu atau indikator sirene.
class SeismicWavePainter extends CustomPainter {
  final Color color;
  final double phase;
  final double amplitude;

  const SeismicWavePainter({
    this.color = AppPalette.seismoRed,
    this.phase = 0,
    this.amplitude = 1.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double cy = size.height / 2;
    final Path p = Path()..moveTo(0, cy);
    const int steps = 44;
    for (int i = 1; i <= steps; i++) {
      final double nx = i / steps;
      final double env = math.exp(-math.pow((nx - 0.5) * 4.2, 2));
      final double y = cy +
          math.sin((nx * 8 + phase) * math.pi * 2) * (cy * 0.82 * amplitude) * env;
      p.lineTo(nx * w, y);
    }
    canvas.drawPath(
      p,
      Paint()
        ..color = color.withValues(alpha: 0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );
    canvas.drawPath(
      p,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant SeismicWavePainter oldDelegate) =>
      oldDelegate.phase != phase ||
      oldDelegate.amplitude != amplitude ||
      oldDelegate.color != color;
}

/// Header gelap seragam untuk layar fitur (Materi, Video, Kuis, Arena Game).
class SeismicHeaderBar extends StatelessWidget {
  final String eyebrow;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onBack;
  final Widget? bottomChild;

  const SeismicHeaderBar({
    super.key,
    required this.eyebrow,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onBack,
    this.bottomChild,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
      child: Stack(
        children: [
          const Positioned.fill(
            child: CustomPaint(
              painter: SeismicBackdropPainter(
                fullScreenBuildings: false,
                seismoYFactor: 0.62,
                glowOpacity: 0.34,
                showGroundFade: false,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    if (onBack != null) ...[
                      Material(
                        color: Colors.white.withValues(alpha: 0.12),
                        shape: const CircleBorder(),
                        child: InkWell(
                          onTap: onBack,
                          customBorder: const CircleBorder(),
                          child: Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.2),
                              ),
                            ),
                            child: const Icon(
                              Icons.arrow_back_rounded,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                    ],
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            eyebrow,
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w900,
                              color: AppPalette.sunny,
                              letterSpacing: 1.6,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            title,
                            style: antonStyle(
                              size: 23,
                              color: Colors.white,
                              height: 1.1,
                              letterSpacing: 0.7,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (trailing != null) trailing!,
                  ],
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    subtitle!,
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                      color: AppPalette.textWarm,
                      height: 1.35,
                    ),
                  ),
                ],
                if (bottomChild != null) ...[
                  const SizedBox(height: 12),
                  bottomChild!,
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Tombol 3D bergaya game konsisten dengan tombol MULAI BERMAIN di Splash.
class TactileButton extends StatefulWidget {
  final String label;
  final VoidCallback? onTap;
  final LinearGradient gradient;
  final Color shadowColor;
  final Color glowColor;
  final Color textColor;
  final IconData? leadingIcon;
  final IconData? trailingIcon;
  final bool showPlayBadge;
  final double height;
  final double fontSize;
  final double radius;

  const TactileButton({
    super.key,
    required this.label,
    required this.onTap,
    this.gradient = AppPalette.ctaGradient,
    this.shadowColor = AppPalette.crimsonDark,
    this.glowColor = AppPalette.seismoRed,
    this.textColor = Colors.white,
    this.leadingIcon,
    this.trailingIcon = Icons.arrow_forward_rounded,
    this.showPlayBadge = false,
    this.height = 54,
    this.fontSize = 15.5,
    this.radius = 16,
  });

  @override
  State<TactileButton> createState() => _TactileButtonState();
}

class _TactileButtonState extends State<TactileButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final bool disabled = widget.onTap == null;
    return Opacity(
      opacity: disabled ? 0.55 : 1.0,
      child: GestureDetector(
        onTapDown: disabled ? null : (_) => setState(() => _pressed = true),
        onTapUp: disabled ? null : (_) => setState(() => _pressed = false),
        onTapCancel: disabled ? null : () => setState(() => _pressed = false),
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 85),
          width: double.infinity,
          height: widget.height,
          transform: Matrix4.translationValues(0, _pressed ? 3 : 0, 0),
          decoration: BoxDecoration(
            gradient: widget.gradient,
            borderRadius: BorderRadius.circular(widget.radius),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.25),
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: widget.shadowColor,
                offset: Offset(0, _pressed ? 1 : 5),
                blurRadius: 0,
              ),
              BoxShadow(
                color: widget.glowColor.withValues(alpha: 0.28),
                offset: const Offset(0, 10),
                blurRadius: 20,
              ),
            ],
          ),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (widget.showPlayBadge) ...[
                    Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.22),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.5),
                        ),
                      ),
                      child: Icon(
                        Icons.play_arrow_rounded,
                        color: widget.textColor,
                        size: 18,
                      ),
                    ),
                    const SizedBox(width: 10),
                  ] else if (widget.leadingIcon != null) ...[
                    Icon(widget.leadingIcon, color: widget.textColor, size: 20),
                    const SizedBox(width: 8),
                  ],
                  Flexible(
                    child: Text(
                      widget.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: widget.fontSize,
                        fontWeight: FontWeight.w900,
                        color: widget.textColor,
                        letterSpacing: 0.9,
                      ),
                    ),
                  ),
                  if (widget.trailingIcon != null) ...[
                    const SizedBox(width: 8),
                    Icon(widget.trailingIcon, color: widget.textColor, size: 20),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Kartu info gelap (dipakai di Splash dan panel ringkasan gelap).
class SeismicInfoChip extends StatelessWidget {
  final IconData icon;
  final String title;
  final String caption;

  const SeismicInfoChip({
    super.key,
    required this.icon,
    required this.title,
    required this.caption,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 11),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xD93A2418), Color(0xD91C120C)],
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 19, color: AppPalette.sunny),
          const SizedBox(height: 6),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w900,
              color: Colors.white,
              height: 1.15,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            caption,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w500,
              color: AppPalette.textMutedDark,
              height: 1.3,
            ),
          ),
        ],
      ),
    );
  }
}

/// Dekorasi standar kartu putih hangat 3D.
BoxDecoration warmCardDecoration({
  Color color = AppPalette.cardBg,
  Color borderColor = AppPalette.lineBorder,
  Color shadowColor = AppPalette.shadow3D,
  double radius = 20,
}) {
  return BoxDecoration(
    color: color,
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(color: borderColor, width: 1.5),
    boxShadow: [
      BoxShadow(
        color: shadowColor,
        offset: const Offset(0, 4),
        blurRadius: 0,
      ),
    ],
  );
}

/// Dekorasi standar kartu gelap seismik.
BoxDecoration darkCardDecoration({
  Color borderColor = const Color(0x22FFFFFF),
  double radius = 20,
}) {
  return BoxDecoration(
    gradient: AppPalette.quakeCardGradient,
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(color: borderColor, width: 1.4),
    boxShadow: const [AppPalette.darkCardShadow],
  );
}
