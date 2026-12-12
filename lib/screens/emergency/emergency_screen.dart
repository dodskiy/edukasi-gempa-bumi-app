import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../data/emergency_data.dart';
import '../../models/emergency_model.dart';
import '../../theme/app_palette.dart';
import '../../widgets/seismic_ui.dart';

class EmergencyScreen extends StatefulWidget {
  const EmergencyScreen({super.key});

  @override
  State<EmergencyScreen> createState() => _EmergencyScreenState();
}

class _EmergencyScreenState extends State<EmergencyScreen>
    with SingleTickerProviderStateMixin {
  bool _isSirenActive = false;
  Timer? _sirenFlashTimer;
  bool _flashColorState = false;
  late final AnimationController _waveController;

  @override
  void initState() {
    super.initState();
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
  }

  void _toggleSiren() {
    setState(() {
      _isSirenActive = !_isSirenActive;
    });

    if (_isSirenActive) {
      HapticFeedback.heavyImpact();
      _waveController.repeat();
      _sirenFlashTimer =
          Timer.periodic(const Duration(milliseconds: 350), (timer) {
        if (!mounted) return;
        setState(() {
          _flashColorState = !_flashColorState;
        });
        HapticFeedback.vibrate();
      });
    } else {
      _sirenFlashTimer?.cancel();
      _waveController.stop();
      _flashColorState = false;
    }
  }

  @override
  void dispose() {
    _sirenFlashTimer?.cancel();
    _waveController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SeismicScreenShell(
      outerColor: AppPalette.outerCanvas,
      innerColor: AppPalette.quakeBgBottom,
      child: Column(
        children: [
          SeismicHeaderBar(
            eyebrow: 'KONTAK & SIRENE SIAGA',
            title: 'DARURAT GEMPA',
            subtitle:
                'Latihan respon cepat sirene dan nomor penting wilayah Maluku Utara.',
            onBack: () => Navigator.pop(context),
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: AppPalette.seismoRed.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: AppPalette.seismoRed.withValues(alpha: 0.6),
                ),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.emergency_rounded,
                    size: 14,
                    color: AppPalette.sunny,
                  ),
                  SizedBox(width: 5),
                  Text(
                    'SOS 112',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      letterSpacing: 0.6,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: ListView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
              children: [
                _buildSirenCard(),
                const SizedBox(height: 22),
                Row(
                  children: [
                    Container(
                      width: 4,
                      height: 18,
                      decoration: BoxDecoration(
                        color: AppPalette.seismoRed,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'KALAU BUTUH BANTUAN, HUBUNGI',
                        style: antonStyle(
                          size: 17,
                          color: Colors.white,
                          letterSpacing: 0.9,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ...EmergencyData.contacts.map(_buildContactCard),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSirenCard() {
    final bool flash = _isSirenActive && _flashColorState;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: flash
              ? [const Color(0xFF6B1810), const Color(0xFF330C08)]
              : [AppPalette.quakeCardTop, AppPalette.quakeCardBottom],
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: _isSirenActive
              ? AppPalette.seismoRed
              : Colors.white.withValues(alpha: 0.14),
          width: _isSirenActive ? 2 : 1.4,
        ),
        boxShadow: [
          AppPalette.darkCardShadow,
          if (_isSirenActive)
            BoxShadow(
              color: AppPalette.seismoRed.withValues(alpha: 0.32),
              blurRadius: 22,
              offset: const Offset(0, 8),
            ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: _isSirenActive
                      ? AppPalette.seismoRed
                      : AppPalette.seismoRed.withValues(alpha: 0.18),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppPalette.seismoRed.withValues(alpha: 0.7),
                    width: 1.5,
                  ),
                ),
                child: Icon(
                  _isSirenActive
                      ? Icons.notifications_active_rounded
                      : Icons.campaign_rounded,
                  size: 28,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _isSirenActive ? 'MODE LATIHAN AKTIF' : 'SIMULASI SIRENE',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w900,
                        color: _isSirenActive
                            ? AppPalette.sunny
                            : AppPalette.coral,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      _isSirenActive
                          ? 'Sirene latihan sedang bunyi!'
                          : 'Yuk latihan bunyi sirene',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 34,
            width: double.infinity,
            child: AnimatedBuilder(
              animation: _waveController,
              builder: (context, _) => CustomPaint(
                painter: SeismicWavePainter(
                  color: _isSirenActive
                      ? AppPalette.seismoRed
                      : AppPalette.sunny.withValues(alpha: 0.45),
                  phase: _waveController.value,
                  amplitude: _isSirenActive ? 1.0 : 0.35,
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            _isSirenActive
                ? 'Ayo merunduk, lindungi kepala, dan berpegangan seperti latihan.'
                : 'Tekan tombol di bawah untuk menguji getaran sirene peringatan gempa.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12.5,
              color: AppPalette.textMutedDark,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 16),
          TactileButton(
            label: _isSirenActive ? 'Selesai latihan' : 'Coba sekarang',
            leadingIcon:
                _isSirenActive ? Icons.stop_rounded : Icons.play_arrow_rounded,
            trailingIcon: null,
            gradient: _isSirenActive
                ? AppPalette.sunnyGradient
                : AppPalette.ctaGradient,
            shadowColor:
                _isSirenActive ? AppPalette.sunnyDark : AppPalette.crimsonDark,
            glowColor:
                _isSirenActive ? AppPalette.sunny : AppPalette.seismoRed,
            textColor: _isSirenActive ? AppPalette.navy : Colors.white,
            height: 50,
            onTap: _toggleSiren,
          ),
        ],
      ),
    );
  }

  Widget _buildContactCard(EmergencyContact contact) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: darkCardDecoration(borderColor: AppPalette.quakeBorder),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              gradient: AppPalette.ctaGradient,
              borderRadius: BorderRadius.circular(13),
              boxShadow: const [
                BoxShadow(
                  color: AppPalette.crimsonDark,
                  offset: Offset(0, 3),
                  blurRadius: 0,
                ),
              ],
            ),
            child: Icon(contact.icon, color: Colors.white, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  contact.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 13.5,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 5),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppPalette.sunny.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: AppPalette.sunny.withValues(alpha: 0.4),
                    ),
                  ),
                  child: Text(
                    '${contact.phoneNumber} • ${contact.region}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      color: AppPalette.sunny,
                      fontSize: 11.5,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  contact.description,
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: AppPalette.textMutedDark,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Material(
            color: Colors.white.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(12),
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () {
                Clipboard.setData(ClipboardData(text: contact.phoneNumber));
                ScaffoldMessenger.of(context)
                  ..removeCurrentSnackBar()
                  ..showSnackBar(
                    SnackBar(
                      behavior: SnackBarBehavior.floating,
                      backgroundColor: AppPalette.crimson,
                      content: Text('Nomor ${contact.name} sudah disalin!'),
                      duration: const Duration(seconds: 2),
                    ),
                  );
              },
              child: Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.14),
                  ),
                ),
                child: const Icon(
                  Icons.copy_rounded,
                  color: AppPalette.sunny,
                  size: 18,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
