import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:jejakpuasa_app/config/app_theme.dart';
import 'package:jejakpuasa_app/providers/auth_provider.dart';
import 'package:provider/provider.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  // Data jadwal shalat dari Aladhan API
  Map<String, String>? _prayerTimes;
  String _city = 'Menentukan lokasi...';
  String _countdown = '--:--:--';
  String _nextPrayer = '';
  bool _isLoadingLocation = true;
  Timer? _countdownTimer;
  DateTime? _nextPrayerTime;

  @override
  void initState() {
    super.initState();
    _fetchPrayerTimes();
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    super.dispose();
  }

  /// Ambil izin lokasi dan panggil Aladhan API
  Future<void> _fetchPrayerTimes() async {
    setState(() => _isLoadingLocation = true);

    try {
      // Minta izin lokasi
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.deniedForever) {
        setState(() {
          _city = 'Izin GPS ditolak';
          _isLoadingLocation = false;
        });
        return;
      }

      // Ambil posisi GPS
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.medium,
      );

      // Panggil Aladhan API dengan koordinat
      final now = DateTime.now();
      final dateStr = DateFormat('dd-MM-yyyy').format(now);
      final url = Uri.parse(
        'http://api.aladhan.com/v1/timings/$dateStr'
        '?latitude=${position.latitude}'
        '&longitude=${position.longitude}'
        '&method=11',
      );

      final response = await http.get(url).timeout(const Duration(seconds: 10));
      final data = jsonDecode(response.body);

      if (data['code'] == 200) {
        final timings = Map<String, String>.from(data['data']['timings']);
        final meta = data['data']['meta'];

        setState(() {
          _prayerTimes = timings;
          _city = meta['timezone'] ?? 'Lokasi ditemukan';
          _isLoadingLocation = false;
        });

        _calculateNextPrayer();
        _startCountdownTimer();
      }
    } catch (e) {
      setState(() {
        _city = 'Gagal memuat jadwal';
        _isLoadingLocation = false;
      });
    }
  }

  /// Hitung shalat terdekat berikutnya (Imsak atau Maghrib)
  void _calculateNextPrayer() {
    if (_prayerTimes == null) return;

    final now = DateTime.now();
    final today = DateFormat('yyyy-MM-dd').format(now);

    // Waktu yang diprioritaskan untuk puasa: Imsak dan Maghrib
    final priorityPrayers = ['Imsak', 'Fajr', 'Dhuhr', 'Asr', 'Maghrib', 'Isha'];

    for (final prayer in priorityPrayers) {
      final timeStr = _prayerTimes![prayer];
      if (timeStr == null) continue;

      final parts = timeStr.split(':');
      if (parts.length < 2) continue;

      final prayerTime = DateTime(
        now.year, now.month, now.day,
        int.parse(parts[0]), int.parse(parts[1]),
      );

      if (prayerTime.isAfter(now)) {
        setState(() {
          _nextPrayer = prayer == 'Imsak' ? 'Imsak' : prayer == 'Maghrib' ? 'Buka Puasa' : prayer;
          _nextPrayerTime = prayerTime;
        });
        return;
      }
    }
  }

  /// Update countdown setiap detik
  void _startCountdownTimer() {
    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_nextPrayerTime == null) return;

      final now = DateTime.now();
      final diff = _nextPrayerTime!.difference(now);

      if (diff.isNegative) {
        _calculateNextPrayer();
        return;
      }

      final hours = diff.inHours.toString().padLeft(2, '0');
      final minutes = (diff.inMinutes % 60).toString().padLeft(2, '0');
      final seconds = (diff.inSeconds % 60).toString().padLeft(2, '0');

      if (mounted) {
        setState(() => _countdown = '$hours:$minutes:$seconds');
      }
    });
  }

  String _getPrayerLabel(String key) {
    const labels = {
      'Imsak': 'Imsak',
      'Fajr': 'Subuh',
      'Sunrise': 'Terbit',
      'Dhuhr': 'Zuhur',
      'Asr': "Asar",
      'Maghrib': 'Buka / Maghrib',
      'Isha': 'Isya',
    };
    return labels[key] ?? key;
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final now = DateTime.now();
    final dateStr = DateFormat('EEEE, d MMMM yyyy', 'id_ID').format(now);

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('JejakPuasa'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _fetchPrayerTimes,
            tooltip: 'Perbarui jadwal',
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _fetchPrayerTimes,
        color: AppTheme.primaryGreen,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Kartu selamat datang
              _buildWelcomeCard(user?.name ?? 'Sahabat', dateStr),
              const SizedBox(height: 16),
              // Kartu countdown
              _buildCountdownCard(),
              const SizedBox(height: 16),
              // Jadwal shalat
              _buildPrayerScheduleCard(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWelcomeCard(String name, String date) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppTheme.primaryGreen, Color(0xFF6B9B84)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Assalamu\'alaikum,', style: GoogleFonts.inter(color: Colors.white70, fontSize: 14)),
                const SizedBox(height: 4),
                Text(
                  name,
                  style: GoogleFonts.inter(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.location_on, color: Colors.white70, size: 14),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        _isLoadingLocation ? 'Memuat...' : _city,
                        style: GoogleFonts.inter(color: Colors.white70, fontSize: 12),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(date, style: GoogleFonts.inter(color: Colors.white60, fontSize: 12)),
              ],
            ),
          ),
          const Text('☪️', style: TextStyle(fontSize: 48)),
        ],
      ),
    );
  }

  Widget _buildCountdownCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        children: [
          Text(
            _nextPrayer.isNotEmpty ? 'Menuju $_nextPrayer' : 'Menghitung jadwal...',
            style: GoogleFonts.inter(color: Colors.grey.shade600, fontSize: 14),
          ),
          const SizedBox(height: 12),
          Text(
            _countdown,
            style: GoogleFonts.inter(
              fontSize: 48,
              fontWeight: FontWeight.w800,
              color: AppTheme.primaryGreen,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppTheme.accentGold.withOpacity(0.3),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              'Tetap semangat berpuasa! 🌟',
              style: GoogleFonts.inter(fontSize: 13, color: AppTheme.textDark),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPrayerScheduleCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Jadwal Shalat Hari Ini',
            style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w700, color: AppTheme.textDark),
          ),
          const SizedBox(height: 16),
          if (_isLoadingLocation)
            const Center(child: CircularProgressIndicator(color: AppTheme.primaryGreen))
          else if (_prayerTimes == null)
            Center(child: Text('Gagal memuat jadwal', style: GoogleFonts.inter(color: Colors.grey)))
          else
            ...['Imsak', 'Fajr', 'Dhuhr', 'Asr', 'Maghrib', 'Isha'].map((prayer) {
                final time = _prayerTimes![prayer] ?? '--:--';
                final isNext = _nextPrayer.contains(prayer) || (prayer == 'Maghrib' && _nextPrayer == 'Buka Puasa');
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    children: [
                      Container(
                        width: 10, height: 10,
                        decoration: BoxDecoration(
                          color: isNext ? AppTheme.accentGold : AppTheme.greyLight,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          _getPrayerLabel(prayer),
                          style: GoogleFonts.inter(
                            color: isNext ? AppTheme.primaryGreen : AppTheme.textDark,
                            fontWeight: isNext ? FontWeight.w700 : FontWeight.w400,
                          ),
                        ),
                      ),
                      Text(
                        time,
                        style: GoogleFonts.inter(
                          color: isNext ? AppTheme.primaryGreen : Colors.grey.shade600,
                          fontWeight: isNext ? FontWeight.w700 : FontWeight.w400,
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
}
