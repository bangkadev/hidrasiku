import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'services/hydration_storage.dart';
import 'ui/theme/app_theme.dart';

const String kJudulAplikasi = 'HidrasiKu';
const MaterialColor kWarnaTemaUtama = Colors.teal;
const int kTargetHarianMl = 2000;

class HidrasiKuApp extends StatelessWidget {
  const HidrasiKuApp({super.key, this.seedColorOverride});

  final Color? seedColorOverride;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: kJudulAplikasi,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(seedColorOverride ?? kWarnaTemaUtama),
      home: const HidrasiKuHomePage(),
    );
  }
}

class HidrasiKuHomePage extends StatefulWidget {
  const HidrasiKuHomePage({super.key});

  @override
  State<HidrasiKuHomePage> createState() => _HidrasiKuHomePageState();
}

class _HidrasiKuHomePageState extends State<HidrasiKuHomePage> {
  final HydrationStorage _storage = HydrationStorage();
  late Future<int> _loadProgress;

  @override
  void initState() {
    super.initState();
    _loadProgress = _storage.loadToday(DateTime.now());
  }

  void _retryLoading() {
    setState(() {
      _loadProgress = _storage.loadToday(DateTime.now());
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 72,
        titleSpacing: 16,
        title: Row(
          children: <Widget>[
            ClipRRect(
              borderRadius: BorderRadius.circular(9),
              child: Image.asset(
                'assets/images/hidrasiku_logo.png',
                width: 40,
                height: 40,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 11),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  kJudulAplikasi,
                  style: TextStyle(
                    color: AppTheme.inkPrimary,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  'Catat minum hari ini',
                  style: TextStyle(
                    color: AppTheme.inkMuted,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      body: FutureBuilder<int>(
        future: _loadProgress,
        builder: (BuildContext context, AsyncSnapshot<int> snapshot) {
          if (snapshot.hasError) {
            return _LoadErrorView(onRetry: _retryLoading);
          }

          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          return _HydrationDashboard(
            key: ValueKey<String>(_storage.dayKey(DateTime.now())),
            initialAmountMl: snapshot.data!,
            storage: _storage,
          );
        },
      ),
    );
  }
}

class _HydrationDashboard extends StatefulWidget {
  const _HydrationDashboard({
    super.key,
    required this.initialAmountMl,
    required this.storage,
  });

  final int initialAmountMl;
  final HydrationStorage storage;

  @override
  State<_HydrationDashboard> createState() => _HydrationDashboardState();
}

class _HydrationDashboardState extends State<_HydrationDashboard> {
  late int _amountMl = widget.initialAmountMl;
  late DateTime _activeDate = DateTime.now();
  bool _isSaving = false;

  Future<void> _addWater(int amountMl) async {
    final DateTime now = DateTime.now();
    final bool sameDay =
        widget.storage.dayKey(now) == widget.storage.dayKey(_activeDate);
    final int currentAmount = sameDay ? _amountMl : 0;
    await _saveProgress(currentAmount + amountMl, now);
  }

  Future<void> _saveProgress(int amountMl, DateTime date) async {
    if (_isSaving) return;

    setState(() {
      _isSaving = true;
    });

    try {
      final bool saved = await widget.storage.saveToday(amountMl, date);
      if (!mounted) return;

      setState(() {
        if (saved) {
          _amountMl = amountMl;
          _activeDate = date;
        }
        _isSaving = false;
      });

      if (!saved) {
        _showSaveError('Penyimpanan tidak menerima perubahan.');
      }
    } on PlatformException catch (error) {
      _showSaveError(error.message ?? 'Penyimpanan tidak tersedia.');
    } on MissingPluginException catch (error) {
      _showSaveError(error.message ?? 'Fitur penyimpanan tidak tersedia.');
    }
  }

  void _showSaveError(String details) {
    debugPrint('Gagal menyimpan catatan hidrasi: $details');
    if (!mounted) return;

    setState(() {
      _isSaving = false;
    });

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Catatan belum tersimpan. Silakan coba lagi.'),
        ),
      );
  }

  Future<void> _confirmReset() async {
    final bool? shouldReset = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Hapus catatan hari ini?'),
          content: const Text('Jumlah minum hari ini akan kembali ke 0 ml.'),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Batal'),
            ),
            FilledButton(
              key: const Key('confirm_reset'),
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Hapus catatan'),
            ),
          ],
        );
      },
    );

    if (shouldReset == true) {
      await _saveProgress(0, DateTime.now());
    }
  }

  @override
  Widget build(BuildContext context) {
    final double progress =
        (_amountMl / kTargetHarianMl).clamp(0.0, 1.0).toDouble();
    final int percent = (progress * 100).round();
    final int remainingMl =
        (kTargetHarianMl - _amountMl).clamp(0, kTargetHarianMl).toInt();

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                _formatDate(_activeDate),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppTheme.inkMuted,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: <Widget>[
                      const Text(
                        'PROGRES MINUM HARI INI',
                        style: TextStyle(
                          color: AppTheme.inkMuted,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.6,
                        ),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: 176,
                        height: 176,
                        child: Stack(
                          alignment: Alignment.center,
                          children: <Widget>[
                            SizedBox.expand(
                              child: CircularProgressIndicator(
                                value: progress,
                                strokeWidth: 12,
                                backgroundColor: AppTheme.hairlineBorder,
                                semanticsLabel: 'Progres target minum',
                              ),
                            ),
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                Text(
                                  '${_formatMl(_amountMl)} ml',
                                  key: const Key('today_amount'),
                                  style: const TextStyle(
                                    color: AppTheme.inkPrimary,
                                    fontSize: 25,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                const Text(
                                  'diminum',
                                  style: TextStyle(
                                    color: AppTheme.inkMuted,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Target harian: ${_formatMl(kTargetHarianMl)} ml',
                        style: const TextStyle(
                          color: AppTheme.inkSecondary,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _amountMl >= kTargetHarianMl
                            ? 'Target hari ini tercapai!'
                            : 'Sisa ${_formatMl(remainingMl)} ml • $percent% tercapai',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: _amountMl >= kTargetHarianMl
                              ? Theme.of(context).colorScheme.primary
                              : AppTheme.inkMuted,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'Tambah minum',
                style: TextStyle(
                  color: AppTheme.inkPrimary,
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Pilih jumlah yang baru saja kamu minum.',
                style: TextStyle(
                  color: AppTheme.inkSecondary,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: <Widget>[
                  Expanded(
                    child: _QuickAddButton(
                      key: const Key('add_250'),
                      amountMl: 250,
                      label: '1 gelas',
                      icon: Icons.local_drink_outlined,
                      isPrimary: true,
                      isSaving: _isSaving,
                      onPressed: () => _addWater(250),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _QuickAddButton(
                      key: const Key('add_500'),
                      amountMl: 500,
                      label: '1 botol',
                      icon: Icons.water_drop_outlined,
                      isPrimary: false,
                      isSaving: _isSaving,
                      onPressed: () => _addWater(500),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              const Text(
                'Ukuran gelas dan botol adalah perkiraan.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppTheme.inkMuted,
                  fontSize: 11,
                ),
              ),
              if (_amountMl > 0) ...<Widget>[
                const SizedBox(height: 18),
                OutlinedButton.icon(
                  key: const Key('reset_today'),
                  onPressed: _isSaving ? null : _confirmReset,
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Reset catatan hari ini'),
                ),
              ],
              const SizedBox(height: 14),
              const Text(
                'Target harian saat ini 2.000 ml (nilai contoh).',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppTheme.inkMuted,
                  fontSize: 11,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String _formatMl(int amount) {
    return amount.toString().replaceAllMapped(
          RegExp(r'\B(?=(\d{3})+(?!\d))'),
          (Match match) => '.',
        );
  }

  static String _formatDate(DateTime date) {
    const List<String> weekdays = <String>[
      'Senin',
      'Selasa',
      'Rabu',
      'Kamis',
      'Jumat',
      'Sabtu',
      'Minggu',
    ];
    const List<String> months = <String>[
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];

    return '${weekdays[date.weekday - 1]}, ${date.day} '
        '${months[date.month - 1]} ${date.year}';
  }
}

class _QuickAddButton extends StatelessWidget {
  const _QuickAddButton({
    super.key,
    required this.amountMl,
    required this.label,
    required this.icon,
    required this.isPrimary,
    required this.isSaving,
    required this.onPressed,
  });

  final int amountMl;
  final String label;
  final IconData icon;
  final bool isPrimary;
  final bool isSaving;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final Widget content = Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        Icon(icon, size: 20),
        const SizedBox(width: 8),
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              '+$amountMl ml',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            Text(label, style: const TextStyle(fontSize: 12)),
          ],
        ),
      ],
    );

    final ButtonStyle style = ButtonStyle(
      minimumSize: const WidgetStatePropertyAll<Size>(Size.fromHeight(64)),
      padding: const WidgetStatePropertyAll<EdgeInsetsGeometry>(
        EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      ),
      shape: WidgetStatePropertyAll<OutlinedBorder>(
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );

    if (isPrimary) {
      return FilledButton(
        onPressed: isSaving ? null : onPressed,
        style: style,
        child: content,
      );
    }

    return OutlinedButton(
      onPressed: isSaving ? null : onPressed,
      style: style,
      child: content,
    );
  }
}

class _LoadErrorView extends StatelessWidget {
  const _LoadErrorView({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const Icon(
              Icons.cloud_off_outlined,
              size: 40,
              color: AppTheme.inkMuted,
            ),
            const SizedBox(height: 12),
            const Text(
              'Catatan minum belum bisa dibuka.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppTheme.inkPrimary,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Coba muat ulang catatan.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppTheme.inkSecondary),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: onRetry,
              child: const Text('Coba lagi'),
            ),
          ],
        ),
      ),
    );
  }
}
