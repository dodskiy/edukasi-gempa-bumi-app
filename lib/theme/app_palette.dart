import 'package:flutter/material.dart';

/// Palet warna bersama SIGEMPA Malut (Adaptive Seismic System).
///
/// Menggabungkan atmosfer sinematik gelap dari Splash Screen (coklat arang,
/// sinar radial, seismograf merah, lencana kuning) dengan permukaan terang
/// hangat (krem & putih) agar nyaman dibaca siswa pada modul dan kuis.
class AppPalette {
  const AppPalette._();

  // ---- Gelap seismik (Splash, Dark Hero, Simulasi, Darurat) ----------
  static const Color quakeBgTop = Color(0xFF2E1C12);
  static const Color quakeBgMid = Color(0xFF1E130D);
  static const Color quakeBgBottom = Color(0xFF0E0906);
  static const Color quakeCardTop = Color(0xFF3A2418);
  static const Color quakeCardBottom = Color(0xFF1C120C);
  static const Color quakeSurface = Color(0xFF23160F);
  static const Color quakeBorder = Color(0xFF3E2C20);
  static const Color quakeRay = Color(0xFFFF9A4A);
  static const Color quakeGlow = Color(0xFFD9622B);
  static const Color buildingFill = Color(0xFF130C09);
  static const Color buildingFillAlt = Color(0xFF160E0A);
  static const Color buildingStroke = Color(0xFF3E2C20);
  static const Color windowLit = Color(0xFFFFB547);

  // ---- Aksen seismograf & CTA merah ---------------------------------
  static const Color seismoRed = Color(0xFFFF3B30);
  static const Color crimson = Color(0xFFE5322B);
  static const Color crimsonLight = Color(0xFFF0533A);
  static const Color crimsonDeep = Color(0xFFC2321E);
  static const Color crimsonDark = Color(0xFF7A1E12);
  static const Color titleShadowHard = Color(0xFF5A1209);
  static const Color coral = Color(0xFFFF7A3D);
  static const Color coralDeep = Color(0xFFE5322B);
  static const Color coralDark = Color(0xFF9E2414);
  static const Color coralSoft = Color(0xFFFFECE8);

  // ---- Kuning amber / lencana ----------------------------------------
  static const Color sunny = Color(0xFFFFC94D);
  static const Color sunnyBright = Color(0xFFFFD166);
  static const Color sunnyDeep = Color(0xFFF2A70B);
  static const Color sunnyDark = Color(0xFF8A5A00);
  static const Color sunnySoft = Color(0xFFFFF4D6);

  // ---- Biru bahari & hijau siaga (untuk kategori & status benar) -----
  static const Color sky = Color(0xFF5BC0EB);
  static const Color skyDeep = Color(0xFF1F7FB8);
  static const Color skyDark = Color(0xFF145A85);
  static const Color skySoft = Color(0xFFE8F6FD);
  static const Color skyMist = Color(0xFFF4FBFF);

  static const Color mint = Color(0xFF5ED39A);
  static const Color mintDeep = Color(0xFF2E8B57);
  static const Color forest = Color(0xFF1D5E3A);
  static const Color mintSoft = Color(0xFFE6F9EE);

  static const Color grape = Color(0xFFA78BFA);
  static const Color grapeDeep = Color(0xFF6D28D9);
  static const Color grapeSoft = Color(0xFFF2ECFF);

  // ---- Permukaan terang hangat & tipografi ---------------------------
  static const Color cream = Color(0xFFFFF8EF);
  static const Color outerCanvas = Color(0xFF170F0A);
  static const Color cardBg = Color(0xFFFFFFFF);
  static const Color navy = Color(0xFF2A1A10);
  static const Color inkSoft = Color(0xFF7A6656);
  static const Color lineBorder = Color(0xFFF0E4D4);
  static const Color shadow3D = Color(0xFFEADCC8);
  static const Color trackLight = Color(0xFFF3E7D7);
  static const Color textWarm = Color(0xFFE9DCCF);
  static const Color textEyebrow = Color(0xFFF6E7D8);
  static const Color textMutedDark = Color(0xFFCDB9A6);
  static const Color textHintDark = Color(0xFFA8927F);

  // ---- Gradien siap pakai -------------------------------------------
  static const LinearGradient quakeBgGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [quakeBgTop, quakeBgMid, quakeBgBottom],
    stops: [0.0, 0.55, 1.0],
  );

  static const LinearGradient headerGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [quakeBgTop, Color(0xFF170F0A)],
  );

  static const LinearGradient quakeCardGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [quakeCardTop, quakeCardBottom],
  );

  static const LinearGradient titleGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [sunnyBright, coral, crimson],
    stops: [0.0, 0.5, 1.0],
  );

  static const LinearGradient ctaGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [crimsonLight, crimsonDeep],
  );

  static const LinearGradient coralGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [coral, crimson],
  );

  static const LinearGradient sunnyGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [sunnyBright, sunnyDeep],
  );

  static const LinearGradient skyGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [sky, skyDeep],
  );

  static const LinearGradient mintGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [mint, mintDeep],
  );

  // ---- Bayangan standar ---------------------------------------------
  static const BoxShadow card3DShadow = BoxShadow(
    color: shadow3D,
    offset: Offset(0, 4),
    blurRadius: 0,
  );

  static const BoxShadow softShadow = BoxShadow(
    color: Color(0x1F2A1A10),
    blurRadius: 20,
    offset: Offset(0, 10),
  );

  static const BoxShadow darkCardShadow = BoxShadow(
    color: Color(0xFF0A0604),
    offset: Offset(0, 4),
    blurRadius: 0,
  );

  static const BoxShadow navShadow = BoxShadow(
    color: Color(0x142A1A10),
    blurRadius: 18,
    offset: Offset(0, -6),
  );
}
