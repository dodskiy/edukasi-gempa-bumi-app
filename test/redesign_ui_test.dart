import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:edukasi_gempa_malut/data/user_progress_manager.dart';
import 'package:edukasi_gempa_malut/data/video_education_data.dart';
import 'package:edukasi_gempa_malut/screens/education/video_detail_screen.dart';
import 'package:edukasi_gempa_malut/screens/emergency/emergency_screen.dart';
import 'package:edukasi_gempa_malut/screens/games/earthquake_quiz_screen.dart';
import 'package:edukasi_gempa_malut/screens/games/safe_spot_game_screen.dart';
import 'package:edukasi_gempa_malut/screens/splash_screen.dart';
import 'package:edukasi_gempa_malut/theme/app_theme.dart';

void main() {
  setUp(() {
    UserProgressManager().resetProgress();
  });

  Future<void> setPhoneSize(WidgetTester tester, Size size) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = size;
    addTearDown(tester.view.reset);
  }

  Widget wrap(Widget child) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: child,
    );
  }

  testWidgets('SplashScreen tampil lengkap di layar normal dan kecil',
      (tester) async {
    await setPhoneSize(tester, const Size(360, 640));
    await tester.pumpWidget(wrap(const SplashScreen()));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('EDUKASI BENCANA'), findsOneWidget);
    expect(find.text('GEMPA\nBUMI'), findsWidgets);
    expect(find.text('BERBASIS GAME INTERAKTIF'), findsOneWidget);
    expect(find.text('3 Tahap'), findsOneWidget);
    expect(find.text('Berlindung'), findsOneWidget);
    expect(find.text('Cincin Api'), findsOneWidget);
    expect(find.text('MULAI BERMAIN'), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Biarkan timer auto-shake selesai sebelum dispose.
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('EmergencyScreen dark mode + sirene berfungsi tanpa error',
      (tester) async {
    await setPhoneSize(tester, const Size(390, 844));
    await tester.pumpWidget(wrap(const EmergencyScreen()));
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('DARURAT GEMPA'), findsOneWidget);
    expect(find.text('Yuk latihan bunyi sirene'), findsOneWidget);

    await tester.tap(find.text('Coba sekarang'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Sirene latihan sedang bunyi!'), findsOneWidget);

    await tester.tap(find.text('Selesai latihan'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(tester.takeException(), isNull);
  });

  testWidgets('SafeSpotGameScreen, VideoDetailScreen, dan EarthquakeQuizScreen tampil bersih',
      (tester) async {
    await setPhoneSize(tester, const Size(390, 844));

    await tester.pumpWidget(wrap(const SafeSpotGameScreen()));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Detektif Zona Aman'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(
      wrap(VideoDetailScreen(video: VideoEducationData.videos.first)),
    );
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Putar & Kumpulkan Poin'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(
      wrap(const EarthquakeQuizScreen(mode: EarthquakeQuizMode.preTest)),
    );
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Pre-Test'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
