import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../ui/theme/app_theme.dart';

/// Visualisasi gelas ukur laboratorium (Graduated Vessel) 2.000 ml.
/// Menampilkan skala 500/1000/1500/2000 ml, tinggi cairan aktual di UI,
/// serta opsional garis putus-putus "bayangan memori RAM" pada StatelessWidget
/// untuk memperlihatkan kontras data RAM vs tampilan layar yang membeku.
class HydrationVesselGauge extends StatelessWidget {
  const HydrationVesselGauge({
    super.key,
    required this.displayedMl,
    required this.targetMl,
    required this.accentColor,
    this.ghostMemoryMl,
    this.animate = true,
  });

  final int displayedMl;
  final int targetMl;
  final Color accentColor;
  final int? ghostMemoryMl;
  final bool animate;

  @override
  Widget build(BuildContext context) {
    final double targetRatio =
        (displayedMl / math.max(1, targetMl)).clamp(0.0, 1.0);
    final double? ghostRatio = ghostMemoryMl != null && ghostMemoryMl! > 0
        ? (ghostMemoryMl! / math.max(1, targetMl)).clamp(0.0, 1.0)
        : null;

    final int pct = (targetRatio * 100).round();
    final String semanticText = ghostMemoryMl != null && ghostMemoryMl! > 0
        ? 'Gelas ukur hidrasi: layar menampilkan $displayedMl dari $targetMl mililiter ($pct persen), sementara data di memori RAM sebesar $ghostMemoryMl mililiter.'
        : 'Gelas ukur hidrasi: $displayedMl dari $targetMl mililiter ($pct persen).';

    if (!animate) {
      return Semantics(
        label: semanticText,
        child: SizedBox(
          width: 136,
          height: 156,
          child: CustomPaint(
            painter: _BeakerPainter(
              fillRatio: targetRatio,
              ghostRatio: ghostRatio,
              accentColor: accentColor,
            ),
          ),
        ),
      );
    }

    return Semantics(
      label: semanticText,
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: targetRatio),
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
        builder: (BuildContext context, double animatedRatio, Widget? child) {
          return SizedBox(
            width: 136,
            height: 156,
            child: CustomPaint(
              painter: _BeakerPainter(
                fillRatio: animatedRatio,
                ghostRatio: ghostRatio,
                accentColor: accentColor,
              ),
            ),
          );
        },
      ),
    );
  }
}

class _BeakerPainter extends CustomPainter {
  const _BeakerPainter({
    required this.fillRatio,
    required this.accentColor,
    this.ghostRatio,
  });

  final double fillRatio;
  final double? ghostRatio;
  final Color accentColor;

  @override
  void paint(Canvas canvas, Size size) {
    const double left = 12.0;
    final double right = size.width - 36.0;
    const double top = 10.0;
    final double bottom = size.height - 10.0;
    final double vesselHeight = bottom - top;
    final double vesselWidth = right - left;

    final RRect vesselRRect = RRect.fromRectAndCorners(
      Rect.fromLTRB(left, top, right, bottom),
      topLeft: const Radius.circular(6),
      topRight: const Radius.circular(6),
      bottomLeft: const Radius.circular(18),
      bottomRight: const Radius.circular(18),
    );

    // Latar dalam tabung
    final Paint bgPaint = Paint()
      ..color = const Color(0xFFF8FAFC)
      ..style = PaintingStyle.fill;
    canvas.drawRRect(vesselRRect, bgPaint);

    // Isi cairan di dalam kliping tabung
    canvas.save();
    canvas.clipRRect(vesselRRect);

    if (fillRatio > 0.001) {
      final double liquidTop = bottom - (vesselHeight * fillRatio);
      final Rect liquidRect = Rect.fromLTRB(left, liquidTop, right, bottom);
      final Paint liquidPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            accentColor.withAlpha(190),
            accentColor,
          ],
        ).createShader(liquidRect);
      canvas.drawRect(liquidRect, liquidPaint);

      // Garis meniskus permukaan air
      final Paint meniscusPaint = Paint()
        ..color = accentColor
        ..strokeWidth = 2.0;
      canvas.drawLine(
        Offset(left, liquidTop),
        Offset(right, liquidTop),
        meniscusPaint,
      );
    }

    // Garis putus-putus indikator memori RAM (khusus StatelessWidget)
    if (ghostRatio != null && ghostRatio! > 0.001) {
      final double ghostY = bottom - (vesselHeight * ghostRatio!);
      final Paint ghostFill = Paint()
        ..color = const Color(0xFFD97706).withAlpha(24)
        ..style = PaintingStyle.fill;
      canvas.drawRect(Rect.fromLTRB(left, ghostY, right, bottom), ghostFill);

      final Paint dashPaint = Paint()
        ..color = const Color(0xFFD97706)
        ..strokeWidth = 1.6;
      double x = left + 4;
      while (x < right - 4) {
        canvas.drawLine(
          Offset(x, ghostY),
          Offset(math.min(x + 5, right - 4), ghostY),
          dashPaint,
        );
        x += 9;
      }
    }

    canvas.restore();

    // Garis graduasi skala 500, 1000, 1500, 2000 ml
    final Paint tickPaint = Paint()
      ..color = const Color(0xFF94A3B8)
      ..strokeWidth = 1.2;

    const List<int> marks = <int>[500, 1000, 1500, 2000];
    for (final int ml in marks) {
      final double ratio = ml / 2000.0;
      final double y = bottom - (vesselHeight * ratio);
      final double tickLen = (ml % 1000 == 0) ? 10.0 : 6.0;
      canvas.drawLine(
        Offset(right - tickLen, y),
        Offset(right, y),
        tickPaint,
      );

      final TextSpan span = TextSpan(
        text: '${(ml / 1000).toStringAsFixed(ml % 1000 == 0 ? 0 : 1)}L',
        style: const TextStyle(
          fontFamily: 'Roboto',
          color: AppTheme.inkMuted,
          fontSize: 10,
          fontWeight: FontWeight.w600,
        ),
      );
      final TextPainter tp = TextPainter(
        text: span,
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(right + 6, y - tp.height / 2));
    }

    // Dinding luar tabung kaca
    final Paint borderPaint = Paint()
      ..color = const Color(0xFFCBD5E1)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8;
    canvas.drawRRect(vesselRRect, borderPaint);

    // Kilau vertikal halus di sisi kiri tabung
    final Paint highlightPaint = Paint()
      ..color = Colors.white.withAlpha(140)
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(left + vesselWidth * 0.12, top + 12),
      Offset(left + vesselWidth * 0.12, bottom - 16),
      highlightPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _BeakerPainter oldDelegate) {
    return oldDelegate.fillRatio != fillRatio ||
        oldDelegate.ghostRatio != ghostRatio ||
        oldDelegate.accentColor != accentColor;
  }
}

/// Indikator 8 segmen gelas (@250 ml = 2.000 ml target harian).
class CupSegmentBar extends StatelessWidget {
  const CupSegmentBar({
    super.key,
    required this.filledCups,
    required this.accentColor,
    this.totalCups = 8,
  });

  final int filledCups;
  final int totalCups;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List<Widget>.generate(totalCups, (int index) {
        final bool active = index < filledCups;
        return Expanded(
          child: Container(
            height: 7,
            margin: EdgeInsets.only(right: index == totalCups - 1 ? 0 : 5),
            decoration: BoxDecoration(
              color: active ? accentColor : const Color(0xFFE2E8F0),
              borderRadius: BorderRadius.circular(99),
            ),
          ),
        );
      }),
    );
  }
}
