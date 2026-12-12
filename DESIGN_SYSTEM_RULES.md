# Design System Rules — SIGEMPA Malut (Figma ⇄ Flutter)

Dokumen aturan design system untuk proyek **SIGEMPA Malut** (`edukasi_gempa_malut`), mencakup token visual, komponen bersama, aset, ikon, dan alur kerja Figma → Flutter.

- **Referensi Mockup Figma:** https://www.figma.com/design/5TGIJhUL28FRTDYvIJ0XRe (frame `Splash / Gempa Bumi (Dark)`, area `Components`)

---

## 1. Framework & Build

| Aspek | Nilai |
|---|---|
| Framework | **Flutter** (Dart SDK `>=3.0.0 <4.0.0`), Material 3 (`useMaterial3: true`) |
| Platform target | Android (utama), iOS, Web, Desktop |
| Orientasi | Portrait saja (`lib/main.dart`) |
| Dependensi UI | `flutter`, `cupertino_icons`, `url_launcher` |
| Font kustom | `Anton` (`assets/fonts/Anton-Regular.ttf` terdaftar di `pubspec.yaml`), teks isi `Roboto` bawaan |
| Build & Test | `flutter analyze --no-pub`, `flutter test`, `flutter build apk` |

---

## 2. Sistem Tema Adaptif & Token Desain

Aplikasi memakai pendekatan **Adaptive Seismic Theme**:
- **Gelap penuh** (`quakeBgGradient`): **Splash**, **Simulasi Gempa 7.2 SR**, **Darurat Gempa**, dan layar hasil akhir game — memberi kesan dramatis, fokus, dan genting.
- **Adaptif (Header gelap + Isi terang hangat)**: **Beranda (Home)**, **Modul Belajar**, **Video Edukasi**, **Kuis**, **Arena Game**, **Drop & Cover**, **Detektif Zona Aman**, dan **Pre/Post-Test** — menjaga keterbacaan teks panjang bagi siswa SD.

Seluruh token didefinisikan terpusat di [lib/theme/app_palette.dart](lib/theme/app_palette.dart) dan theme global di [lib/theme/app_theme.dart](lib/theme/app_theme.dart).

```dart
// Gelap seismik
AppPalette.quakeBgTop       // #2E1C12
AppPalette.quakeBgMid       // #1E130D
AppPalette.quakeBgBottom    // #0E0906
AppPalette.quakeCardTop     // #3A2418
AppPalette.quakeCardBottom  // #1C120C
AppPalette.quakeBorder      // #3E2C20
AppPalette.quakeRay         // #FF9A4A
AppPalette.quakeGlow        // #D9622B

// Aksen seismograf & CTA merah
AppPalette.seismoRed        // #FF3B30
AppPalette.crimson          // #E5322B
AppPalette.crimsonLight     // #F0533A
AppPalette.crimsonDeep      // #C2321E
AppPalette.crimsonDark      // #7A1E12
AppPalette.titleShadowHard  // #5A1209

// Amber / lencana
AppPalette.sunny            // #FFC94D
AppPalette.sunnyBright      // #FFD166
AppPalette.sunnyDeep        // #F2A70B
AppPalette.sunnyDark        // #8A5A00
AppPalette.sunnySoft        // #FFF4D6

// Permukaan terang hangat & tipografi
AppPalette.cream            // #FFF8EF
AppPalette.outerCanvas      // #170F0A
AppPalette.cardBg           // #FFFFFF
AppPalette.navy             // #2A1A10
AppPalette.inkSoft          // #7A6656
AppPalette.lineBorder       // #F0E4D4
AppPalette.shadow3D         // #EADCC8
AppPalette.trackLight       // #F3E7D7
```

---

## 3. Komponen Bersama (`lib/widgets/seismic_ui.dart`)

Semua komponen visual bersama dipusatkan di [lib/widgets/seismic_ui.dart](lib/widgets/seismic_ui.dart) (menggantikan widget lama yang tidak terpakai dan tanpa maskot):

| Komponen / Helper | Fungsi |
|---|---|
| `SeismicScreenShell` | Pembungkus responsif (`maxWidth: 480`, `SafeArea(bottom: false)`) |
| `SeismicBackdropPainter` | Latar gradien gelap, cahaya oranye, sinar radial, siluet gedung miring/retak, dan seismograf merah berpendar |
| `SeismicWavePainter` | Gelombang seismograf untuk indikator sirene & kartu |
| `SeismicHeaderBar` | Header gelap seragam dengan tombol kembali, judul `Anton`, eyebrow amber, dan trailing badge |
| `TactileButton` | Tombol 3D bergaya game (efek tekan `translateY`, bibir bayangan gelap, pendar lembut) |
| `SeismicInfoChip` | Kartu info gelap untuk Splash (`3 Tahap`, `Berlindung`, `Cincin Api`) |
| `antonStyle(...)` | Helper `TextStyle` dengan `fontFamily: 'Anton'` |
| `warmCardDecoration(...)` / `darkCardDecoration(...)` | Dekorasi standar kartu 3D terang & gelap |

---

## 4. Aset & Ikon

- **Font:** `assets/fonts/Anton-Regular.ttf` untuk judul display utama.
- **Ilustrasi:** 100% vektor prosedural via `CustomPainter` (`SeismicBackdropPainter`, `SeismicWavePainter`, `_TitleCrackPainter`), tanpa aset PNG/SVG eksternal maupun CDN.
- **Ikon:** Menggunakan Material rounded vector icons (`Icons.*_rounded`) secara konsisten di seluruh layar — **tanpa** emoji sebagai ikon struktural dan **tanpa** maskot kura-kura.

---

## 5. Styling & Responsivitas

- **Bayangan 3D bergaya game:** `BoxShadow(blurRadius: 0, offset: Offset(0, 3–5))` dengan warna bayangan lebih gelap (`shadow3D`, `crimsonDark`, `sunnyDark`, `forest`).
- **Layar kecil:** Menggunakan `MediaQuery.sizeOf(context).height < 720` (`compact` mode di Splash) dan `SingleChildScrollView` agar aman di layar `360×640`.
- **Reduced motion:** Efek getaran pada Splash mengecek `MediaQuery.maybeDisableAnimationsOf(context)`.

---

## 6. Struktur Proyek

```text
assets/
  fonts/
    Anton-Regular.ttf
lib/
  main.dart
  theme/
    app_palette.dart
    app_theme.dart
  widgets/
    seismic_ui.dart
  models/
    education_model.dart
    emergency_model.dart
    quiz_model.dart
    video_education_model.dart
  data/
    earthquake_quiz_data.dart
    education_data.dart
    emergency_data.dart
    quiz_data.dart
    user_progress_manager.dart
    video_education_data.dart
  screens/
    splash_screen.dart
    home_screen.dart
    education/
      education_list_screen.dart
      education_detail_screen.dart
      video_list_screen.dart
      video_detail_screen.dart
    emergency/
      emergency_screen.dart
    quiz/
      quiz_screen.dart
    games/
      game_hub_screen.dart
      drop_cover_game_screen.dart
      safe_spot_game_screen.dart
      earthquake_quiz_screen.dart
      earthquake_simulation_game_screen.dart
test/
  learning_ui_test.dart
  progress_activity_test.dart
  quiz_content_test.dart
```
