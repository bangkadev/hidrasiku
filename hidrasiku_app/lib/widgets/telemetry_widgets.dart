import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../ui/theme/app_theme.dart';

class ExperimentGuideCard extends StatelessWidget {
  const ExperimentGuideCard({
    super.key,
    required this.step,
    required this.title,
    required this.description,
  });

  final String step;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: scheme.primaryContainer.withAlpha(90),
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: scheme.primary.withAlpha(45)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: scheme.primary,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(
              step,
              style: TextStyle(
                color: scheme.onPrimary,
                fontSize: 13,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  style: const TextStyle(
                    color: AppTheme.inkPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: const TextStyle(
                    color: AppTheme.inkSecondary,
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Satu kotak indikator telemetri bergaya instrumen presisi (angka tabular).
class TelemetryTile extends StatelessWidget {
  const TelemetryTile({
    super.key,
    required this.label,
    required this.value,
    required this.caption,
    this.valueKey,
    this.accentColor,
    this.highlightWarning = false,
  });

  final String label;
  final String value;
  final String caption;
  final Key? valueKey;
  final Color? accentColor;
  final bool highlightWarning;

  @override
  Widget build(BuildContext context) {
    final Color borderColor = highlightWarning
        ? const Color(0xFFF59E0B)
        : (accentColor != null
            ? accentColor!.withAlpha(70)
            : AppTheme.hairlineBorder);
    final Color bgColor =
        highlightWarning ? const Color(0xFFFFFBEB) : AppTheme.surfaceWhite;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: borderColor, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            label.toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.7,
              color: AppTheme.inkMuted,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            value,
            key: valueKey,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: highlightWarning
                  ? const Color(0xFFB45309)
                  : (accentColor ?? AppTheme.inkPrimary),
              fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 2),
          Text(
            caption,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 11,
              color: AppTheme.inkSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

/// Panel konsol log bergaya terminal gelap minimalis.
class TerminalLogConsole extends StatelessWidget {
  const TerminalLogConsole({
    super.key,
    required this.logs,
    this.height = 180,
    this.title = 'debug_console — stdout',
  });

  final List<String> logs;
  final double height;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.terminalBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.terminalBorder, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: AppTheme.terminalBorder, width: 1),
              ),
            ),
            child: Row(
              children: <Widget>[
                _dot(const Color(0xFF475569)),
                const SizedBox(width: 5),
                _dot(const Color(0xFF475569)),
                const SizedBox(width: 5),
                _dot(const Color(0xFF475569)),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 11,
                      color: Color(0xFF94A3B8),
                    ),
                  ),
                ),
                Text(
                  '${logs.length} baris',
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 10.5,
                    color: Color(0xFF64748B),
                  ),
                ),
                const SizedBox(width: 8),
                Tooltip(
                  message: 'Salin seluruh log konsol ke clipboard',
                  child: InkWell(
                    key: const Key('copy_logs_btn'),
                    onTap: logs.isEmpty
                        ? null
                        : () {
                            Clipboard.setData(
                              ClipboardData(text: logs.reversed.join('\n')),
                            );
                            ScaffoldMessenger.of(context)
                              ..hideCurrentSnackBar()
                              ..showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Log eksperimen berhasil disalin ke clipboard.',
                                  ),
                                  behavior: SnackBarBehavior.floating,
                                  duration: Duration(seconds: 2),
                                ),
                              );
                          },
                    borderRadius: BorderRadius.circular(5),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 3,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Icon(
                            Icons.copy_rounded,
                            size: 12,
                            color: logs.isEmpty
                                ? const Color(0xFF475569)
                                : const Color(0xFF94A3B8),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Salin',
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w600,
                              color: logs.isEmpty
                                  ? const Color(0xFF475569)
                                  : const Color(0xFFCBD5E1),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            height: height,
            child: logs.isEmpty
                ? const Center(
                    child: Text(
                      'Menunggu interaksi tombol...',
                      style: TextStyle(
                        fontFamily: 'monospace',
                        color: Color(0xFF64748B),
                        fontSize: 11.5,
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(11),
                    itemCount: logs.length,
                    itemBuilder: (BuildContext context, int index) {
                      final String line = logs[index];
                      final bool isStateless = line.contains('KONDISI-A');
                      final bool isStateful = line.contains('KONDISI-B');
                      final Color lineColor = isStateless
                          ? const Color(0xFFFBBF24)
                          : (isStateful
                              ? const Color(0xFF38BDF8)
                              : const Color(0xFF94A3B8));
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Text(
                          line,
                          style: TextStyle(
                            color: lineColor,
                            fontFamily: 'monospace',
                            fontSize: 11,
                            height: 1.38,
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  static Widget _dot(Color color) {
    return Container(
      width: 7,
      height: 7,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

/// Label chip status kecil di bagian atas panel instrumen.
class StatusPill extends StatelessWidget {
  const StatusPill({
    super.key,
    required this.label,
    required this.backgroundColor,
    required this.foregroundColor,
    this.icon,
  });

  final String label;
  final Color backgroundColor;
  final Color foregroundColor;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (icon != null) ...<Widget>[
            Icon(icon, size: 13, color: foregroundColor),
            const SizedBox(width: 5),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: foregroundColor,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }
}
