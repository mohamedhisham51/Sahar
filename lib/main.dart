import 'package:material_ui/material_ui.dart';
import 'package:sahar/arabic_format.dart';
import 'package:sahar/location_service.dart';
import 'package:sahar/night_calculator.dart';
import 'package:sahar/night_illustration.dart';
import 'package:sahar/notification_service.dart';

const Color _bgTop = Color(0xFF0D1326);
const Color _bgBottom = Color(0xFF151D38);
const Color _cardSurface = Color(0xFF1B2442);
const Color _heroSurface = Color(0xFF202A4C);
const Color _warmGold = Color(0xFFF4C97A);
const Color _softCream = Color(0xFFF5EFE6);
const Color _mutedMoonlight = Color(0xFFA8B2CE);

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SaharApp());
}

class SaharApp extends StatelessWidget {
  const SaharApp({super.key});

  @override
  Widget build(BuildContext context) {
    final baseTheme = ThemeData.dark(useMaterial3: true);
    return MaterialApp(
      title: 'سَحَر',
      debugShowCheckedModeBanner: false,
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: baseTheme.copyWith(
        scaffoldBackgroundColor: _bgTop,
        colorScheme: const ColorScheme.dark(
          primary: _warmGold,
          onPrimary: _bgTop,
          surface: _cardSurface,
          onSurface: _softCream,
        ),
        textTheme: baseTheme.textTheme.apply(
          bodyColor: _softCream,
          displayColor: _softCream,
        ),
      ),
      home: const SaharHomePage(),
    );
  }
}

class SaharHomePage extends StatefulWidget {
  const SaharHomePage({super.key});

  @override
  State<SaharHomePage> createState() => _SaharHomePageState();
}

class _SaharHomePageState extends State<SaharHomePage> {
  final LocationService _locationService = LocationService();
  final NotificationService _notificationService = NotificationService();

  bool _loading = true;
  bool _isCairoFallback = false;
  bool _notificationsGranted = true;
  bool _exactAlarmsGranted = true;
  List<NightTimes> _nights = const [];

  @override
  void initState() {
    super.initState();
    _loadNights();
  }

  Future<void> _loadNights() async {
    final location = await _locationService.resolveLocation();
    final now = DateTime.now();
    final nights = NightCalculator.calculateNextNights(
      now: now,
      coordinates: location.coordinates,
    );
    final scheduleResult = await _notificationService.scheduleNights(
      nights,
      now,
    );

    if (!mounted) {
      return;
    }

    setState(() {
      _loading = false;
      _nights = nights;
      _isCairoFallback = location.isFallback;
      _notificationsGranted = scheduleResult.notificationsGranted;
      _exactAlarmsGranted = scheduleResult.exactAlarmsGranted;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [_bgTop, _bgBottom],
          ),
        ),
        child: SafeArea(
          child: _loading
              ? const Center(
                  child: CircularProgressIndicator(
                    color: _warmGold,
                    strokeWidth: 2.5,
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.fromLTRB(18, 16, 18, 28),
                  children: [
                    const Center(
                      child: Text(
                        'سَحَر',
                        style: TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.w700,
                          color: _softCream,
                          letterSpacing: 0.4,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const NightIllustration(),
                    if (_isCairoFallback) ...[
                      const SizedBox(height: 14),
                      const _NoticeBanner(
                        icon: Icons.location_off_outlined,
                        message: 'تعذّر تحديد الموقع — تُعرض مواقيت القاهرة',
                      ),
                    ],
                    if (!_notificationsGranted) ...[
                      const SizedBox(height: 10),
                      const _NoticeBanner(
                        icon: Icons.notifications_off_outlined,
                        message:
                            'يرجى السماح بالإشعارات لتفعيل تنبيه الثلث الأخير',
                      ),
                    ] else if (!_exactAlarmsGranted) ...[
                      const SizedBox(height: 10),
                      const _NoticeBanner(
                        icon: Icons.schedule_outlined,
                        message:
                            'التنبيهات الدقيقة غير مفعّلة — قد يتأخر الإشعار قليلاً',
                      ),
                    ],
                    if (_nights.isNotEmpty) ...[
                      const SizedBox(height: 18),
                      _TonightCard(night: _nights.first),
                    ],
                    if (_nights.length > 1) ...[
                      const SizedBox(height: 24),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 4),
                        child: Text(
                          'الليالي القادمة',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: _softCream,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 14),
                        child: Row(
                          children: [
                            Expanded(
                              flex: 5,
                              child: Text(
                                'التاريخ',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: _mutedMoonlight,
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 3,
                              child: Text(
                                'الثلث الأخير',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: _mutedMoonlight,
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 3,
                              child: Text(
                                'الفجر',
                                textAlign: TextAlign.end,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: _mutedMoonlight,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      for (final night in _nights.skip(1)) ...[
                        _NightRow(night: night),
                        const SizedBox(height: 8),
                      ],
                    ],
                  ],
                ),
        ),
      ),
    );
  }
}

class _NoticeBanner extends StatelessWidget {
  const _NoticeBanner({
    required this.icon,
    required this.message,
  });

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: _warmGold.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: _warmGold.withValues(alpha: 0.25),
        ),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: _warmGold),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                fontSize: 13,
                color: _softCream,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TonightCard extends StatelessWidget {
  const _TonightCard({required this.night});

  final NightTimes night;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _heroSurface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: _warmGold.withValues(alpha: 0.55),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: _warmGold.withValues(alpha: 0.10),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: _warmGold.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: const Text(
                  'الليلة',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: _warmGold,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                formatArabicDate(night.eveningDate),
                style: const TextStyle(
                  fontSize: 14,
                  color: _mutedMoonlight,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'بداية الثلث الأخير',
                      style: TextStyle(
                        fontSize: 13,
                        color: _mutedMoonlight,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      formatArabicTime(night.lastThirdStart),
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w700,
                        color: _warmGold,
                        height: 1.1,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text(
                    'الفجر',
                    style: TextStyle(
                      fontSize: 13,
                      color: _mutedMoonlight,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    formatArabicTime(night.fajr),
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: _softCream,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _NightRow extends StatelessWidget {
  const _NightRow({required this.night});

  final NightTimes night;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: _cardSurface.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: _softCream.withValues(alpha: 0.05),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 5,
            child: Text(
              formatArabicDate(night.eveningDate),
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: _softCream,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              formatArabicTime(night.lastThirdStart),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: _warmGold,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              formatArabicTime(night.fajr),
              textAlign: TextAlign.end,
              style: const TextStyle(
                fontSize: 14,
                color: _mutedMoonlight,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
