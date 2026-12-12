import 'dart:math';
import 'package:flutter/material.dart';
import '../../theme/app_palette.dart';

/// State interpolasi kontinu (60/120fps berbasis dt nyata) untuk karakter siswa 2D.
class Student2DPoseState {
  double timeSec = 0.0;
  double walkPhase = 0.0;
  double walkBlend = 0.0; // 0 = diam, 1 = berjalan penuh
  double facingX = 0.0; // -1 = kiri, 0 = depan/belakang, +1 = kanan
  double facingBack = 0.0; // 0 = menghadap kamera, 1 = membelakangi kamera
  double crouchT = 0.0; // 0 = berdiri, 1 = merunduk (DROP)
  double coverT = 0.0; // 0 = belum tutup kepala, 1 = tangan lindungi kepala (COVER)
  double holdT = 0.0; // 0 = belum pegang, 1 = genggam kaki meja (HOLD ON)
  double quakeReactT = 0.0; // 0 = tenang, 1 = terhuyung panik saat gempa
  double hurtFlashT = 0.0; // 0..1 efek kaget terkena pecahan

  /// Mendekati nilai target secara eksponensial bebas frame-rate.
  static double damp(double current, double target, double lambda, double dt) {
    if (dt <= 0) return current;
    return current + (target - current) * (1.0 - exp(-lambda * dt));
  }

  void step({
    required double dtSec,
    required bool walking,
    required double targetFacingX,
    required bool isFacingUp,
    required int shelterIndex, // 0:none, 1:drop, 2:cover, 3:holdOn
    required bool quakeActive,
    required bool hurtActive,
    bool reduceMotion = false,
  }) {
    final dt = dtSec.clamp(0.0, 0.05);
    timeSec += dt;

    walkBlend = damp(walkBlend, walking ? 1.0 : 0.0, 14.0, dt);
    if (walkBlend > 0.01) {
      final freq = quakeActive ? 13.5 : 10.5;
      walkPhase = (walkPhase + dt * freq * (0.35 + 0.65 * walkBlend)) % (2 * pi);
    }

    facingX = damp(facingX, targetFacingX, 14.0, dt);
    facingBack = damp(facingBack, isFacingUp ? 1.0 : 0.0, 14.0, dt);

    final targetCrouch = shelterIndex >= 1 ? 1.0 : 0.0;
    final targetCover = shelterIndex >= 2 ? 1.0 : 0.0;
    final targetHold = shelterIndex >= 3 ? 1.0 : 0.0;

    crouchT = damp(crouchT, targetCrouch, 11.5, dt);
    coverT = damp(coverT, targetCover, 11.0, dt);
    holdT = damp(holdT, targetHold, 11.0, dt);

    final exposedInQuake = quakeActive && shelterIndex == 0 && !reduceMotion;
    quakeReactT = damp(quakeReactT, exposedInQuake ? 1.0 : 0.0, 9.0, dt);
    hurtFlashT = damp(hurtFlashT, hurtActive ? 1.0 : 0.0, 16.0, dt);
  }

  Student2DPoseSnapshot snapshot() => Student2DPoseSnapshot(
        timeSec: timeSec,
        walkPhase: walkPhase,
        walkBlend: walkBlend,
        facingX: facingX,
        facingBack: facingBack,
        crouchT: crouchT,
        coverT: coverT,
        holdT: holdT,
        quakeReactT: quakeReactT,
        hurtFlashT: hurtFlashT,
      );
}

class Student2DPoseSnapshot {
  final double timeSec;
  final double walkPhase;
  final double walkBlend;
  final double facingX;
  final double facingBack;
  final double crouchT;
  final double coverT;
  final double holdT;
  final double quakeReactT;
  final double hurtFlashT;

  const Student2DPoseSnapshot({
    required this.timeSec,
    required this.walkPhase,
    required this.walkBlend,
    required this.facingX,
    required this.facingBack,
    required this.crouchT,
    required this.coverT,
    required this.holdT,
    required this.quakeReactT,
    required this.hurtFlashT,
  });
}

/// Renderer karakter kartun 2D Siswa SD (Merah-Putih) bersendi lengkap (hip-knee-ankle,
/// spine-neck-head, shoulder-elbow-hand) dengan outline vektor halus dan cel-shading.
class Student2DRig {
  // Palet Seragam SD Indonesia & Kulit Ramah Anak
  static const Color _inkOutline = Color(0xFF2A1A14);
  static const Color _skin = Color(0xFFF8CBA2);
  static const Color _skinShade = Color(0xFFE5AE80);
  static const Color _skinBack = Color(0xFFD99F72);

  static const Color _shirt = Color(0xFFFFFDF8);
  static const Color _shirtShade = Color(0xFFECE2D0);
  static const Color _sdRed = Color(0xFFD2302C);
  static const Color _sdRedDark = Color(0xFF9E1F1D);
  static const Color _sdRedHighlight = Color(0xFFE84A43);

  static const Color _belt = Color(0xFF2D2522);
  static const Color _sock = Color(0xFFFAF6EE);
  static const Color _shoe = Color(0xFF262A3B);
  static const Color _shoeSole = Color(0xFFF3EEE4);

  static const Color _bagMain = Color(0xFF2B5B84);
  static const Color _bagDark = Color(0xFF1D3F5E);
  static const Color _bagAccent = Color(0xFFFFC94D);

  static const Color _hair = Color(0xFF2E1E18);
  static const Color _hairHighlight = Color(0xFF4D342A);

  static double _lerp(double a, double b, double t) => a + (b - a) * t;

  static Offset _lerpOffset(Offset a, Offset b, double t) =>
      Offset(_lerp(a.dx, b.dx, t), _lerp(a.dy, b.dy, t));

  static Offset _polar(Offset origin, double length, double angleRad) =>
      Offset(
        origin.dx + sin(angleRad) * length,
        origin.dy + cos(angleRad) * length,
      );

  /// Menggambar karakter siswa 2D dengan titik tumpu kaki berada di (0, 0).
  static void paint(
    Canvas canvas,
    Student2DPoseSnapshot p, {
    required bool underDesk,
  }) {
    final t = p.timeSec;
    final wb = p.walkBlend;
    final cr = Curves.easeInOutCubic.transform(p.crouchT.clamp(0.0, 1.0));
    final cv = Curves.easeOutBack.transform(p.coverT.clamp(0.0, 1.0)).clamp(0.0, 1.08);
    final hd = Curves.easeInOutCubic.transform(p.holdT.clamp(0.0, 1.0));
    final qr = p.quakeReactT.clamp(0.0, 1.0);

    // Arah profil horizontal: jika sedang merunduk, menghadap serong agar pose
    // membungkuk, menutup kepala, dan memegang kaki meja terbaca sangat jelas.
    final double rawSide = p.facingX;
    final double crouchSide = rawSide.abs() > 0.25 ? rawSide.sign : 0.85;
    final double side = _lerp(rawSide, crouchSide, cr * 0.85);
    final double dir = side >= 0 ? 1.0 : -1.0;
    final double profileAmt = side.abs().clamp(0.0, 1.0);

    // Napas halus, langkah jalan, & goyangan terhuyung saat gempa
    final double breath = sin(t * 2.6) * (1.0 - wb * 0.6);
    final double strideBounce = (sin(p.walkPhase * 2).abs()) * 2.2 * wb * (1.0 - cr);
    final double quakeSwayX =
        (sin(t * 11.0) * 2.1 + cos(t * 17.0) * 0.9) * qr * (1.0 - cr);
    final double holdTremorX = sin(t * 24.0) * 0.55 * hd;

    // 1. Bayangan lembut berlapis di lantai (tanpa MaskFilter.blur agar ringan di 60/120fps)
    final double shadowW = _lerp(18.5, 25.0, cr) + strideBounce * 0.4;
    final double shadowH = _lerp(6.4, 8.5, cr);
    final Offset shadowCenter = Offset(quakeSwayX * 0.3, 1.5);
    canvas.drawOval(
      Rect.fromCenter(
        center: shadowCenter,
        width: shadowW * 1.18,
        height: shadowH * 1.22,
      ),
      Paint()..color = const Color(0x161A110B),
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: shadowCenter,
        width: shadowW * 0.88,
        height: shadowH * 0.88,
      ),
      Paint()..color = const Color(0x281A110B),
    );

    canvas.save();
    // Skala sedikit mengecil saat meringkuk masuk ke bawah kolong meja
    final double scale = _lerp(1.0, underDesk ? 0.84 : 0.90, cr);
    canvas.translate(quakeSwayX + holdTremorX, 0);
    canvas.scale(scale, scale);

    // ── SOLVER TITIK SENDI KERANGKA 2D ──────────────────────────────
    // Panggul (Hip) turun mulus saat DROP dan sedikit menekuk saat terhuyung gempa
    final double standHipY = -15.5 - strideBounce + qr * 1.6;
    const double crouchHipY = -7.2;
    final double hipY = _lerp(standHipY, crouchHipY, cr);
    final double hipX = _lerp(0.0, -dir * 3.8, cr);
    final Offset hip = Offset(hipX, hipY);

    // Kemiringan tulang punggung (tegak -> sedikit condong saat jalan -> membungkuk saat DROP)
    final double walkLean = dir * profileAmt * 0.12 * wb;
    final double quakeTilt = sin(t * 9.5) * 0.16 * qr;
    final double standSpineAngle = walkLean + quakeTilt;
    final double crouchSpineAngle = dir * (0.92 + 0.12 * p.coverT);
    final double spineAngle = _lerp(standSpineAngle, crouchSpineAngle, cr);
    final double torsoLen = _lerp(13.2, 11.6, cr);

    // Bahu / Pangkal Leher
    final Offset shoulderCenter = Offset(
      hip.dx + sin(spineAngle) * torsoLen,
      hip.dy - cos(spineAngle) * torsoLen + breath * 0.35,
    );

    // Leher & Kepala
    final double headTilt = _lerp(
      quakeTilt * 0.8 - walkLean * 0.3,
      dir * (0.45 + 0.22 * p.coverT),
      cr,
    );
    final Offset neckTop = Offset(
      shoulderCenter.dx + sin(spineAngle * 0.7) * 2.2,
      shoulderCenter.dy - cos(spineAngle * 0.7) * 2.2,
    );
    final Offset headCenter = Offset(
      neckTop.dx + sin(headTilt) * 6.6,
      neckTop.dy - cos(headTilt) * 6.6,
    );

    // ── KAKI BELAKANG & KAKI DEPAN (2 SEGMEN: PAHA -> LUTUT -> PERGELANGAN) ──
    final _LegJoints backLeg = _solveLeg(
      hip: hip + Offset(-dir * _lerp(2.5, 1.2, profileAmt), 0.4),
      phase: p.walkPhase + pi,
      walkBlend: wb,
      crouchT: cr,
      quakeReactT: qr,
      dir: dir,
      isFront: false,
      timeSec: t,
    );
    final _LegJoints frontLeg = _solveLeg(
      hip: hip + Offset(dir * _lerp(2.5, 1.4, profileAmt), 0.6),
      phase: p.walkPhase,
      walkBlend: wb,
      crouchT: cr,
      quakeReactT: qr,
      dir: dir,
      isFront: true,
      timeSec: t,
    );

    // ── LENGAN BELAKANG & LENGAN DEPAN (BAHU -> SIKU -> TANGAN) ──
    final _ArmJoints backArm = _solveArm(
      shoulder: shoulderCenter + Offset(-dir * _lerp(5.2, 1.8, profileAmt), 1.4),
      headCenter: headCenter,
      phase: p.walkPhase, // berlawanan dengan kaki belakang
      walkBlend: wb,
      crouchT: cr,
      coverT: cv,
      holdT: hd,
      quakeReactT: qr,
      dir: dir,
      isFront: false,
      timeSec: t,
    );
    final _ArmJoints frontArm = _solveArm(
      shoulder: shoulderCenter + Offset(dir * _lerp(5.2, 2.2, profileAmt), 1.6),
      headCenter: headCenter,
      phase: p.walkPhase + pi, // berlawanan dengan kaki depan
      walkBlend: wb,
      crouchT: cr,
      coverT: cv,
      holdT: hd,
      quakeReactT: qr,
      dir: dir,
      isFront: true,
      timeSec: t,
    );

    // ── URUTAN GAMBAR LAYER 2D (PAINTER'S ALGORITHM) ──
    final bool backView = p.facingBack > 0.55 && cr < 0.35;

    if (!backView) {
      // Tampak depan / serong: tas di belakang punggung dulu
      _drawBackpack(canvas, hip, shoulderCenter, spineAngle, dir, profileAmt, cr, backView: false);
    }

    // Lengan belakang & kaki belakang
    _drawArm(canvas, backArm, isFront: false);
    _drawLeg(canvas, backLeg, dir: dir, isFront: false);

    // Badan (celana merah SD + sabuk + kemeja putih + kerah + dasi merah)
    _drawTorso(
      canvas,
      hip: hip,
      shoulder: shoulderCenter,
      spineAngle: spineAngle,
      dir: dir,
      profileAmt: profileAmt,
      crouchT: cr,
      backView: backView,
    );

    if (backView) {
      // Tampak belakang: tas digambar di atas punggung kemeja
      _drawBackpack(canvas, hip, shoulderCenter, spineAngle, dir, profileAmt, cr, backView: true);
    }

    // Kaki depan
    _drawLeg(canvas, frontLeg, dir: dir, isFront: true);

    // Kepala, rambut dengan ayunan sekunder, & ekspresi wajah
    _drawHeadAndFace(
      canvas,
      neckTop: neckTop,
      headCenter: headCenter,
      headTilt: headTilt,
      side: side,
      backView: backView,
      pose: p,
      crouchT: cr,
    );

    // Lengan depan (digambar paling atas sehingga gerakan COVER menutup kepala
    // & HOLD ON memegang kaki meja terlihat jelas di depan kepala/badan)
    _drawArm(canvas, frontArm, isFront: true);

    // Bila sedang COVER, lengan belakang yang melindungi belakang kepala juga
    // digambar telapak tangannya di atas rambut agar pelukan kepala utuh
    if (p.coverT > 0.35 && p.holdT < 0.7) {
      _drawHand(canvas, backArm.wrist, isFront: false, gripping: false);
    }

    // Aura busur pelindung hijau saat HOLD ON sempurna
    if (p.holdT > 0.25) {
      final pulse = (sin(t * 5.0) * 0.5 + 0.5).clamp(0.0, 1.0);
      final alpha = (0.35 + pulse * 0.28) * p.holdT.clamp(0.0, 1.0);
      canvas.drawArc(
        Rect.fromCircle(
          center: Offset(hip.dx + dir * 3.0, hip.dy - 9.0),
          radius: 17.5 + pulse * 1.4,
        ),
        pi * 0.85,
        pi * 1.30,
        false,
        Paint()
          ..color = AppPalette.mintDeep.withValues(alpha: alpha)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0
          ..strokeCap = StrokeCap.round,
      );
    }

    // Kilatan merah tipis bila baru terkena pecahan kaca (tanpa MaskFilter.blur)
    if (p.hurtFlashT > 0.05) {
      final Offset flashCenter = Offset(hip.dx, hip.dy - 10);
      canvas.drawCircle(
        flashCenter,
        19,
        Paint()
          ..color = AppPalette.crimson.withValues(alpha: p.hurtFlashT * 0.12),
      );
      canvas.drawCircle(
        flashCenter,
        12,
        Paint()
          ..color = AppPalette.crimson.withValues(alpha: p.hurtFlashT * 0.22),
      );
    }

    canvas.restore();
  }

  // ── SOLVER KAKI 2 SEGMEN (BERDIRI / JALAN / TERHUYUNG / MERUNDUK) ──
  static _LegJoints _solveLeg({
    required Offset hip,
    required double phase,
    required double walkBlend,
    required double crouchT,
    required double quakeReactT,
    required double dir,
    required bool isFront,
    required double timeSec,
  }) {
    const double thighLen = 7.4;
    const double shinLen = 7.2;

    // Siklus jalan: paha mengayun maju-mundur, lutut menekuk saat kaki diangkat ke depan
    final double swing = sin(phase) * walkBlend;
    final double lift = max(0.0, -cos(phase)) * walkBlend;

    // Kuda-kuda melebar sedikit saat gempa agar karakter tampak menahan guncangan
    final double quakeSpread = (isFront ? 0.22 : -0.18) * quakeReactT;
    final double standThighAngle =
        dir * (swing * 0.52 + quakeSpread); // + = maju searah dir
    final double standKneeBend =
        dir * (-lift * 0.68 - 0.16 * quakeReactT); // lutut menekuk ke belakang

    final Offset standKnee = _polar(hip, thighLen, standThighAngle);
    final Offset standAnkle =
        _polar(standKnee, shinLen, standThighAngle + standKneeBend);
    final double standFootAngle = swing * 0.22 * dir;

    // Pose berlutut / merunduk (DROP): paha maju ke depan, betis terlipat ke belakang di lantai
    final double sideSpread = isFront ? 0.0 : -dir * 1.4;
    final Offset crouchKnee = Offset(
      hip.dx + dir * (isFront ? 7.4 : 6.0) + sideSpread,
      -2.6 + (isFront ? 0.4 : -0.3),
    );
    final Offset crouchAnkle = Offset(
      hip.dx - dir * (isFront ? 2.4 : 3.6) + sideSpread,
      -2.0 + (isFront ? 0.3 : -0.3),
    );
    final double crouchFootAngle = -dir * 0.85;

    return _LegJoints(
      hip: hip,
      knee: _lerpOffset(standKnee, crouchKnee, crouchT),
      ankle: _lerpOffset(standAnkle, crouchAnkle, crouchT),
      footAngle: _lerp(standFootAngle, crouchFootAngle, crouchT),
    );
  }

  // ── SOLVER LENGAN 2 SEGMEN (IDLE / JALAN / WASPADA GEMPA / DROP / COVER / HOLD ON) ──
  static _ArmJoints _solveArm({
    required Offset shoulder,
    required Offset headCenter,
    required double phase,
    required double walkBlend,
    required double crouchT,
    required double coverT,
    required double holdT,
    required double quakeReactT,
    required double dir,
    required bool isFront,
    required double timeSec,
  }) {
    const double upperLen = 6.4;
    const double lowerLen = 6.2;

    // 1. Pose berdiri & berjalan (ayunan lengan natural + siku menekuk maju)
    final double swing = sin(phase) * walkBlend;
    final double quakeFlail =
        (sin(timeSec * 14.0 + (isFront ? 0.0 : 2.1)) * 0.28 + 0.55) *
            quakeReactT;

    final double upperAngle = dir *
        (swing * 0.48 +
            (isFront ? 0.06 : -0.06) +
            (isFront ? 1.0 : -0.85) * quakeFlail);
    final double elbowBend =
        dir * (0.28 + max(0.0, swing) * 0.35 + 0.45 * quakeReactT);

    final Offset standElbow = _polar(shoulder, upperLen, upperAngle);
    final Offset standWrist =
        _polar(standElbow, lowerLen, upperAngle + elbowBend);

    // 2. Pose DROP (tangan menumpu ke lutut/lantai menjaga keseimbangan saat merunduk)
    final Offset dropElbow = Offset(
      shoulder.dx + dir * (isFront ? 1.6 : 0.8),
      shoulder.dy + 5.6,
    );
    final Offset dropWrist = Offset(
      shoulder.dx + dir * (isFront ? 5.6 : 4.2),
      -2.2,
    );

    // 3. Pose COVER (siku terangkat di samping wajah, telapak tangan melindungi belakang kepala & tengkuk)
    final Offset coverElbow = Offset(
      headCenter.dx + dir * (isFront ? 4.8 : 3.2),
      headCenter.dy + (isFront ? 3.2 : 2.0),
    );
    final Offset coverWrist = Offset(
      headCenter.dx - dir * (isFront ? 2.6 : 3.8),
      headCenter.dy - (isFront ? 5.8 : 6.6),
    );

    // 4. Pose HOLD ON:
    // Lengan belakang tetap melindungi kepala/tengkuk, lengan depan merentang menggenggam kaki meja!
    final Offset holdElbow = isFront
        ? Offset(shoulder.dx + dir * 4.8, shoulder.dy + 3.4)
        : coverElbow;
    final Offset holdWrist = isFront
        ? Offset(shoulder.dx + dir * 10.6, -5.8)
        : coverWrist;

    Offset elbow = _lerpOffset(standElbow, dropElbow, crouchT);
    Offset wrist = _lerpOffset(standWrist, dropWrist, crouchT);

    final double cvClamped = coverT.clamp(0.0, 1.0);
    elbow = _lerpOffset(elbow, coverElbow, cvClamped);
    wrist = _lerpOffset(wrist, coverWrist, cvClamped);

    elbow = _lerpOffset(elbow, holdElbow, holdT);
    wrist = _lerpOffset(wrist, holdWrist, holdT);

    return _ArmJoints(
      shoulder: shoulder,
      elbow: elbow,
      wrist: wrist,
      gripping: isFront && holdT > 0.5,
    );
  }

  // ── GAMBAR KAKI, CELANA MERAH SD, KAUS KAKI PUTIH & SEPATU ──
  static void _drawLeg(
    Canvas canvas,
    _LegJoints leg, {
    required double dir,
    required bool isFront,
  }) {
    final Color shortsColor = isFront ? _sdRed : _sdRedDark;
    final Color skinColor = isFront ? _skin : _skinBack;

    // Betis bawah (kulit) + outline
    _drawCapsuleLimb(
      canvas,
      leg.knee,
      leg.ankle,
      width: 3.6,
      fill: skinColor,
      outline: _inkOutline,
    );

    // Kaus kaki putih sekolah (setengah bawah betis)
    final Offset sockTop = _lerpOffset(leg.knee, leg.ankle, 0.48);
    _drawCapsuleLimb(
      canvas,
      sockTop,
      leg.ankle,
      width: 3.8,
      fill: _sock,
      outline: _inkOutline,
    );

    // Paha berlapis celana pendek merah SD
    final Offset shortsHem = _lerpOffset(leg.hip, leg.knee, 0.86);
    _drawCapsuleLimb(
      canvas,
      leg.hip,
      shortsHem,
      width: 5.4,
      fill: shortsColor,
      outline: _inkOutline,
    );

    // Sepatu sekolah hitam bersol putih
    canvas.save();
    canvas.translate(leg.ankle.dx, leg.ankle.dy);
    canvas.rotate(leg.footAngle * 0.45);

    final Rect shoeRect = Rect.fromLTWH(
      dir >= 0 ? -2.4 : -4.4,
      -1.6,
      6.8,
      3.5,
    );
    final RRect shoeRRect =
        RRect.fromRectAndRadius(shoeRect, const Radius.circular(1.8));
    canvas.drawRRect(shoeRRect, Paint()..color = _shoe);

    // Sol putih tipis di bawah sepatu
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(shoeRect.left, shoeRect.bottom - 1.1, shoeRect.width, 1.1),
        const Radius.circular(0.8),
      ),
      Paint()..color = _shoeSole,
    );
    canvas.drawRRect(
      shoeRRect,
      Paint()
        ..color = _inkOutline
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.9,
    );
    canvas.restore();
  }

  // ── GAMBAR BADAN: CELANA MERAH, SABUK, KEMEJA PUTIH, KERAH & DASI SD ──
  static void _drawTorso(
    Canvas canvas, {
    required Offset hip,
    required Offset shoulder,
    required double spineAngle,
    required double dir,
    required double profileAmt,
    required double crouchT,
    required bool backView,
  }) {
    canvas.save();
    canvas.translate(hip.dx, hip.dy);
    canvas.rotate(spineAngle);

    final double w = _lerp(13.8, 11.4, profileAmt * 0.55);
    final double h = (shoulder - hip).distance + 1.2;

    // Bagian panggul celana merah SD
    final RRect pelvisRRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: const Offset(0, -0.8), width: w * 0.96, height: 6.0),
      const Radius.circular(3.0),
    );
    canvas.drawRRect(pelvisRRect, Paint()..color = _sdRed);
    // Highlight celana
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(-w * 0.38, -3.0, w * 0.35, 3.5),
        const Radius.circular(1.5),
      ),
      Paint()..color = _sdRedHighlight.withValues(alpha: 0.45),
    );
    canvas.drawRRect(
      pelvisRRect,
      Paint()
        ..color = _inkOutline
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0,
    );

    // Badan kemeja putih SD
    final Rect shirtRect = Rect.fromLTWH(-w / 2, -h, w, h - 1.6);
    final RRect shirtRRect =
        RRect.fromRectAndRadius(shirtRect, const Radius.circular(4.4));
    canvas.drawRRect(shirtRRect, Paint()..color = _shirt);

    // Cel-shading lembut di sisi belakang badan kemeja
    final Rect shadeRect = dir >= 0
        ? Rect.fromLTWH(-w / 2, -h, w * 0.36, h - 1.6)
        : Rect.fromLTWH(w / 2 - w * 0.36, -h, w * 0.36, h - 1.6);
    canvas.save();
    canvas.clipRRect(shirtRRect);
    canvas.drawRect(shadeRect, Paint()..color = _shirtShade);
    canvas.restore();

    // Sabuk hitam kecil + kepala sabuk kuning di pinggang
    final Rect beltRect = Rect.fromLTWH(-w / 2 + 0.4, -3.2, w - 0.8, 2.2);
    canvas.drawRect(beltRect, Paint()..color = _belt);
    if (!backView) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(dir * profileAmt * 1.8, -2.1),
            width: 2.8,
            height: 2.0,
          ),
          const Radius.circular(0.5),
        ),
        Paint()..color = AppPalette.sunny,
      );
    }

    // Outline kemeja
    canvas.drawRRect(
      shirtRRect,
      Paint()
        ..color = _inkOutline
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.05,
    );

    // Detail depan seragam SD: kerah putih, dasi merah, & saku badge merah-putih
    if (!backView) {
      final double frontX = dir * profileAmt * 2.2;

      // Dasi merah SD
      final Path tie = Path()
        ..moveTo(frontX - 1.3, -h + 1.4)
        ..lineTo(frontX + 1.3, -h + 1.4)
        ..lineTo(frontX + 2.0, -h + 7.2)
        ..lineTo(frontX, -h + 9.2)
        ..lineTo(frontX - 2.0, -h + 7.2)
        ..close();
      canvas.drawPath(tie, Paint()..color = _sdRed);
      canvas.drawPath(
        tie,
        Paint()
          ..color = _inkOutline
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.7,
      );

      // Kerah kemeja kiri & kanan
      final Path collarL = Path()
        ..moveTo(frontX - 3.6, -h + 0.5)
        ..lineTo(frontX - 0.3, -h + 1.8)
        ..lineTo(frontX - 2.2, -h + 3.8)
        ..close();
      final Path collarR = Path()
        ..moveTo(frontX + 3.6, -h + 0.5)
        ..lineTo(frontX + 0.3, -h + 1.8)
        ..lineTo(frontX + 2.2, -h + 3.8)
        ..close();
      canvas.drawPath(collarL, Paint()..color = Colors.white);
      canvas.drawPath(collarR, Paint()..color = Colors.white);
      final collarStroke = Paint()
        ..color = _inkOutline
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.7;
      canvas.drawPath(collarL, collarStroke);
      canvas.drawPath(collarR, collarStroke);

      // Saku dada kecil dengan emblem SD
      if (profileAmt < 0.75) {
        final double pocketX = frontX + 2.6;
        final RRect pocket = RRect.fromRectAndRadius(
          Rect.fromLTWH(pocketX, -h + 4.5, 3.2, 3.4),
          const Radius.circular(0.8),
        );
        canvas.drawRRect(pocket, Paint()..color = Colors.white);
        canvas.drawRRect(
          pocket,
          Paint()
            ..color = const Color(0xFFB8AA96)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 0.6,
        );
        canvas.drawCircle(
          Offset(pocketX + 1.6, -h + 6.2),
          0.9,
          Paint()..color = _sdRed,
        );
      }
    }

    canvas.restore();
  }

  // ── GAMBAR TAS RANSEL SEKOLAH ──
  static void _drawBackpack(
    Canvas canvas,
    Offset hip,
    Offset shoulder,
    double spineAngle,
    double dir,
    double profileAmt,
    double crouchT, {
    required bool backView,
  }) {
    canvas.save();
    canvas.translate(hip.dx, hip.dy);
    canvas.rotate(spineAngle);

    final double h = (shoulder - hip).distance;
    final Rect bagRect = backView
        ? Rect.fromCenter(
            center: Offset(0, -h * 0.56),
            width: 11.4,
            height: 11.2,
          )
        : Rect.fromLTWH(
            dir >= 0 ? -9.8 : 3.2,
            -h + 1.2,
            6.6,
            10.6,
          );

    final RRect bagRRect =
        RRect.fromRectAndRadius(bagRect, const Radius.circular(3.0));
    canvas.drawRRect(bagRRect, Paint()..color = _bagMain);

    // Kantong bawah & pita reflektor kuning siaga
    canvas.save();
    canvas.clipRRect(bagRRect);
    canvas.drawRect(
      Rect.fromLTWH(
        bagRect.left,
        bagRect.bottom - 4.4,
        bagRect.width,
        4.4,
      ),
      Paint()..color = _bagDark,
    );
    canvas.drawRect(
      Rect.fromLTWH(
        bagRect.left + 1.0,
        bagRect.bottom - 5.2,
        bagRect.width - 2.0,
        1.5,
      ),
      Paint()..color = _bagAccent,
    );
    canvas.restore();

    canvas.drawRRect(
      bagRRect,
      Paint()
        ..color = _inkOutline
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.95,
    );

    canvas.restore();
  }

  // ── GAMBAR LENGAN BERSENDI (LENGAN KEMEJA PENDEK + SIKU + LENGAN BAWAH + TANGAN) ──
  static void _drawArm(
    Canvas canvas,
    _ArmJoints arm, {
    required bool isFront,
  }) {
    final Color skinColor = isFront ? _skin : _skinBack;
    final Color sleeveColor = isFront ? _shirt : _shirtShade;

    // Lengan atas bawah (kulit dari bahu ke siku)
    _drawCapsuleLimb(
      canvas,
      arm.shoulder,
      arm.elbow,
      width: 3.4,
      fill: skinColor,
      outline: _inkOutline,
    );

    // Lengan bawah (siku ke pergelangan tangan)
    _drawCapsuleLimb(
      canvas,
      arm.elbow,
      arm.wrist,
      width: 3.2,
      fill: skinColor,
      outline: _inkOutline,
    );

    // Lengan baju pendek kemeja putih SD menutupi 65% lengan atas
    final Offset sleeveHem = _lerpOffset(arm.shoulder, arm.elbow, 0.68);
    _drawCapsuleLimb(
      canvas,
      arm.shoulder,
      sleeveHem,
      width: 4.5,
      fill: sleeveColor,
      outline: _inkOutline,
    );

    // Telapak tangan
    _drawHand(canvas, arm.wrist, isFront: isFront, gripping: arm.gripping);
  }

  static void _drawHand(
    Canvas canvas,
    Offset wrist, {
    required bool isFront,
    required bool gripping,
  }) {
    final Color skinColor = isFront ? _skin : _skinBack;
    final double r = gripping ? 2.5 : 2.2;
    canvas.drawCircle(wrist, r, Paint()..color = skinColor);
    canvas.drawCircle(
      wrist,
      r,
      Paint()
        ..color = _inkOutline
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.85,
    );
    if (gripping) {
      // Garis jari menggenggam kaki meja
      canvas.drawArc(
        Rect.fromCircle(center: wrist, radius: 1.5),
        0.2,
        pi,
        false,
        Paint()
          ..color = _inkOutline.withValues(alpha: 0.65)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.7,
      );
    }
  }

  // ── GAMBAR KEPALA, RAMBUT 2D BERAYUN & EKSPRESI WAJAH ──
  static void _drawHeadAndFace(
    Canvas canvas, {
    required Offset neckTop,
    required Offset headCenter,
    required double headTilt,
    required double side,
    required bool backView,
    required Student2DPoseSnapshot pose,
    required double crouchT,
  }) {
    // Leher
    _drawCapsuleLimb(
      canvas,
      neckTop + const Offset(0, 1.5),
      headCenter + const Offset(0, 4.5),
      width: 3.8,
      fill: _skinShade,
      outline: _inkOutline,
    );

    canvas.save();
    canvas.translate(headCenter.dx, headCenter.dy);
    canvas.rotate(headTilt * 0.65);

    const double headRx = 7.8;
    const double headRy = 7.5;
    final double faceShiftX = (side * 2.1).clamp(-2.4, 2.4);

    // Telinga
    if (side <= 0.45) {
      _drawEar(canvas, const Offset(-headRx + 0.4, 0.5));
    }
    if (side >= -0.45) {
      _drawEar(canvas, const Offset(headRx - 0.4, 0.5));
    }

    // Bentuk kepala bulat-oval halus + cel-shade dagu
    final Rect headRect =
        Rect.fromCenter(center: Offset.zero, width: headRx * 2, height: headRy * 2);
    canvas.drawOval(headRect, Paint()..color = _skin);

    canvas.save();
    canvas.clipPath(Path()..addOval(headRect));
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(-faceShiftX * 0.6, 2.2),
        width: headRx * 2.1,
        height: headRy * 1.9,
      ),
      Paint()..color = _skinShade.withValues(alpha: 0.25),
    );
    canvas.restore();

    canvas.drawOval(
      headRect,
      Paint()
        ..color = _inkOutline
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.05,
    );

    if (backView) {
      // Rambut penuh dari belakang
      final Path backHair = Path()
        ..addOval(
          Rect.fromCenter(
            center: const Offset(0, -1.2),
            width: headRx * 2.12,
            height: headRy * 1.92,
          ),
        );
      canvas.drawPath(backHair, Paint()..color = _hair);
      canvas.drawPath(
        backHair,
        Paint()
          ..color = _inkOutline
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.0,
      );
      canvas.restore();
      return;
    }

    // ── EKSPRESI WAJAH DINAMIS ──
    final bool eyesClosed =
        crouchT > 0.55 || ((pose.timeSec % 3.6) > 3.46 && pose.quakeReactT < 0.3);
    final bool panicked = pose.quakeReactT > 0.35 && crouchT < 0.5;

    // Pipi merona hangat
    final Paint blushPaint =
        Paint()..color = AppPalette.coral.withValues(alpha: 0.45);
    if (side > -0.65) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(-4.6 + faceShiftX, 2.3),
          width: 2.8,
          height: 1.7,
        ),
        blushPaint,
      );
    }
    if (side < 0.65) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(4.6 + faceShiftX, 2.3),
          width: 2.8,
          height: 1.7,
        ),
        blushPaint,
      );
    }

    // Mata kiri & kanan (menyesuaikan perspektif menoleh)
    for (int i = 0; i < 2; i++) {
      final bool isLeftEye = i == 0;
      if (isLeftEye && side > 0.72) continue;
      if (!isLeftEye && side < -0.72) continue;

      final double baseEx = isLeftEye ? -3.0 : 3.0;
      final double ex = baseEx + faceShiftX;
      const double ey = -0.2;

      if (eyesClosed) {
        // Mata terpejam fokus / berkedip
        canvas.drawArc(
          Rect.fromCenter(center: Offset(ex, ey + 0.4), width: 3.2, height: 2.2),
          0.15,
          pi - 0.3,
          false,
          Paint()
            ..color = _inkOutline
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.15
            ..strokeCap = StrokeCap.round,
        );
      } else {
        // Sklera putih + iris gelap + kilau mata 2D hidup
        final double ew = panicked ? 3.5 : 3.0;
        final double eh = panicked ? 4.3 : 3.7;
        canvas.drawOval(
          Rect.fromCenter(center: Offset(ex, ey), width: ew, height: eh),
          Paint()..color = Colors.white,
        );
        final double pupilJitter =
            panicked ? sin(pose.timeSec * 22.0) * 0.25 : 0.0;
        canvas.drawCircle(
          Offset(ex + faceShiftX * 0.12 + pupilJitter, ey + 0.15),
          panicked ? 1.45 : 1.55,
          Paint()..color = _inkOutline,
        );
        canvas.drawCircle(
          Offset(ex - 0.45, ey - 0.65),
          0.55,
          Paint()..color = Colors.white,
        );

        // Alis ekspresif
        final double browTilt =
            panicked ? (isLeftEye ? -0.35 : 0.35) : 0.0;
        canvas.save();
        canvas.translate(ex, ey - 2.6);
        canvas.rotate(browTilt);
        canvas.drawLine(
          const Offset(-1.5, 0),
          const Offset(1.5, 0),
          Paint()
            ..color = _hair
            ..strokeWidth = 1.05
            ..strokeCap = StrokeCap.round,
        );
        canvas.restore();
      }
    }

    // Mulut
    if (panicked) {
      // Mulut terbuka kaget "O"
      final RRect mouth = RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(faceShiftX, 3.4),
          width: 2.8,
          height: 3.3,
        ),
        const Radius.circular(1.4),
      );
      canvas.drawRRect(mouth, Paint()..color = const Color(0xFF9E2B25));
      canvas.drawRRect(
        mouth,
        Paint()
          ..color = _inkOutline
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.7,
      );
    } else if (crouchT > 0.5) {
      // Mulut rapat fokus bertahan
      canvas.drawLine(
        Offset(faceShiftX - 1.6, 3.3),
        Offset(faceShiftX + 1.6, 3.3),
        Paint()
          ..color = _inkOutline
          ..strokeWidth = 1.05
          ..strokeCap = StrokeCap.round,
      );
    } else {
      // Senyum ceria anak SD
      canvas.drawArc(
        Rect.fromCenter(
          center: Offset(faceShiftX, 2.7),
          width: 4.4,
          height: 3.0,
        ),
        0.15,
        pi - 0.3,
        false,
        Paint()
          ..color = _inkOutline
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.05
          ..strokeCap = StrokeCap.round,
      );
    }

    // ── RAMBUT KARTUN 2D BERLAPIS DENGAN FOLLOW-THROUGH BOUNCE ──
    final double hairBounce =
        sin(pose.walkPhase * 2 - 0.6) * 0.7 * pose.walkBlend;
    canvas.save();
    canvas.translate(0, hairBounce * 0.45);

    final Path hairCap = Path()
      ..moveTo(-headRx - 0.5, -1.2)
      ..quadraticBezierTo(-headRx - 0.8, -headRy - 2.4, 0, -headRy - 2.2)
      ..quadraticBezierTo(headRx + 0.8, -headRy - 2.4, headRx + 0.5, -1.2)
      // Poni lembut melengkung 2D (bukan gerigi kaku)
      ..quadraticBezierTo(
          headRx * 0.55 + faceShiftX * 0.3, -3.6, 2.2 + faceShiftX * 0.35, -2.0)
      ..quadraticBezierTo(
          0.2 + faceShiftX * 0.35, -4.4, -2.2 + faceShiftX * 0.35, -2.1)
      ..quadraticBezierTo(
          -headRx * 0.55 + faceShiftX * 0.3, -3.8, -headRx - 0.5, -1.2)
      ..close();

    canvas.drawPath(hairCap, Paint()..color = _hair);

    // Kilau lengkung rambut 2D
    canvas.drawArc(
      Rect.fromCenter(
        center: const Offset(-0.5, -3.6),
        width: headRx * 1.25,
        height: 4.2,
      ),
      pi * 1.12,
      pi * 0.72,
      false,
      Paint()
        ..color = _hairHighlight
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..strokeCap = StrokeCap.round,
    );

    // Jambul kecil anak SD yang ikut membal halus
    final Path ahoge = Path()
      ..moveTo(0.5, -headRy - 1.8)
      ..quadraticBezierTo(
        2.5 - side * 1.2,
        -headRy - 4.8 + hairBounce,
        4.4 - side * 1.4,
        -headRy - 2.8 + hairBounce,
      );
    canvas.drawPath(
      ahoge,
      Paint()
        ..color = _hair
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..strokeCap = StrokeCap.round,
    );

    canvas.drawPath(
      hairCap,
      Paint()
        ..color = _inkOutline
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0,
    );
    canvas.restore();

    // Tetesan keringat beranimasi saat panik gempa
    if (panicked) {
      final double dropCycle = (pose.timeSec * 2.4) % 1.0;
      final double dropY = -4.5 + dropCycle * 3.2;
      final double dropAlpha = (1.0 - (dropCycle - 0.5).abs() * 1.6).clamp(0.2, 1.0);
      final double sx = (side >= 0 ? -1.0 : 1.0) * (headRx + 1.2);
      final Path sweat = Path()
        ..moveTo(sx, dropY - 2.2)
        ..quadraticBezierTo(sx + 1.6, dropY + 0.2, sx, dropY + 1.4)
        ..quadraticBezierTo(sx - 1.6, dropY + 0.2, sx, dropY - 2.2)
        ..close();
      canvas.drawPath(
        sweat,
        Paint()..color = const Color(0xFF4CC9F0).withValues(alpha: dropAlpha),
      );
      canvas.drawPath(
        sweat,
        Paint()
          ..color = _inkOutline.withValues(alpha: dropAlpha * 0.7)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.6,
      );
    }

    canvas.restore();
  }

  static void _drawEar(Canvas canvas, Offset center) {
    canvas.drawCircle(center, 1.9, Paint()..color = _skin);
    canvas.drawCircle(
      center,
      1.9,
      Paint()
        ..color = _inkOutline
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.85,
    );
  }

  /// Menggambar segmen anggota badan berbentuk kapsul dengan outline 2D bersih.
  static void _drawCapsuleLimb(
    Canvas canvas,
    Offset a,
    Offset b, {
    required double width,
    required Color fill,
    required Color outline,
  }) {
    canvas.drawLine(
      a,
      b,
      Paint()
        ..color = outline
        ..strokeWidth = width + 1.65
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawLine(
      a,
      b,
      Paint()
        ..color = fill
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round,
    );
  }
}

class _LegJoints {
  final Offset hip;
  final Offset knee;
  final Offset ankle;
  final double footAngle;

  const _LegJoints({
    required this.hip,
    required this.knee,
    required this.ankle,
    required this.footAngle,
  });
}

class _ArmJoints {
  final Offset shoulder;
  final Offset elbow;
  final Offset wrist;
  final bool gripping;

  const _ArmJoints({
    required this.shoulder,
    required this.elbow,
    required this.wrist,
    required this.gripping,
  });
}
