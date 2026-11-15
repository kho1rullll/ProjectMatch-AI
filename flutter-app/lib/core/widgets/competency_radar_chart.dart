import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../models/student_models.dart';
import '../theme/app_colors.dart';

class _RadarAxisItem {
  final String shortLabel;
  final String fullName;
  final double studentScore;
  final double requiredScore;
  final String description;

  const _RadarAxisItem({
    required this.shortLabel,
    required this.fullName,
    required this.studentScore,
    required this.requiredScore,
    required this.description,
  });
}

class CompetencyRadarChartWidget extends StatefulWidget {
  final Map<String, double>? studentData;
  final Map<String, double>? comparisonData;
  final String comparisonTitle;
  final List<SkillRadarScore>? scoreBreakdown;
  final bool compact;

  const CompetencyRadarChartWidget({
    super.key,
    this.studentData,
    this.comparisonData,
    this.comparisonTitle = 'Syarat Lowongan',
    this.scoreBreakdown,
    this.compact = false,
  });

  @override
  State<CompetencyRadarChartWidget> createState() => _CompetencyRadarChartWidgetState();
}

class _CompetencyRadarChartWidgetState extends State<CompetencyRadarChartWidget> {
  late bool _showOverlay;
  String? _selectedSkill;

  @override
  void initState() {
    super.initState();
    _showOverlay = widget.comparisonData != null ||
        (widget.scoreBreakdown != null && widget.scoreBreakdown!.isNotEmpty);
  }

  @override
  void didUpdateWidget(covariant CompetencyRadarChartWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.comparisonData == null && widget.comparisonData != null) {
      _showOverlay = true;
    } else if ((oldWidget.scoreBreakdown == null || oldWidget.scoreBreakdown!.isEmpty) &&
        (widget.scoreBreakdown != null && widget.scoreBreakdown!.isNotEmpty)) {
      _showOverlay = true;
    }
  }

  double _pickScore(Map<String, double>? map, List<String> keys, double fallback) {
    if (map == null || map.isEmpty) return fallback;
    for (final k in keys) {
      if (map.containsKey(k)) return map[k]!.clamp(0.0, 100.0);
    }
    return fallback;
  }

  List<_RadarAxisItem> _buildAxes() {
    if (widget.scoreBreakdown != null && widget.scoreBreakdown!.isNotEmpty) {
      return widget.scoreBreakdown!.take(5).map((item) {
        final lower = item.skill.toLowerCase();
        String shortLabel = item.skill;
        if (lower.contains('ai') || lower.contains('ml')) {
          shortLabel = 'AI & ML';
        } else if (lower.contains('frontend')) {
          shortLabel = 'Frontend';
        } else if (lower.contains('backend')) {
          shortLabel = 'Backend';
        } else if (lower.contains('database') || lower.contains('cloud')) {
          shortLabel = 'Database';
        } else if (lower.contains('architecture') || lower.contains('arsitektur')) {
          shortLabel = 'Arsitektur';
        }
        return _RadarAxisItem(
          shortLabel: shortLabel,
          fullName: item.skill,
          studentScore: item.studentScore.clamp(0.0, 100.0),
          requiredScore: item.requiredScore.clamp(0.0, 100.0),
          description: item.description.isNotEmpty
              ? item.description
              : 'Evaluasi kesesuaian repositori GitHub pada dimensi ${item.skill}.',
        );
      }).toList();
    }

    final s = widget.studentData;
    final c = widget.comparisonData;
    return [
      _RadarAxisItem(
        shortLabel: 'AI & ML',
        fullName: 'AI & Machine Learning',
        studentScore: _pickScore(s, ['AI_ML', 'AI & Machine Learning'], 78),
        requiredScore: _pickScore(c, ['AI_ML', 'AI & Machine Learning'], 80),
        description: 'Penguasaan NLP, machine learning, dan integrasi inferensi model.',
      ),
      _RadarAxisItem(
        shortLabel: 'Frontend',
        fullName: 'Frontend Engineering',
        studentScore: _pickScore(s, ['Frontend', 'Frontend Engineering'], 82),
        requiredScore: _pickScore(c, ['Frontend', 'Frontend Engineering'], 85),
        description: 'Pengembangan antarmuka responsif Web & Mobile dengan clean UI.',
      ),
      _RadarAxisItem(
        shortLabel: 'Backend',
        fullName: 'Backend Services',
        studentScore: _pickScore(s, ['Backend', 'Backend Services'], 84),
        requiredScore: _pickScore(c, ['Backend', 'Backend Services'], 85),
        description: 'Perancangan REST API, autentikasi JWT/RBAC, dan integrasi data.',
      ),
      _RadarAxisItem(
        shortLabel: 'Database',
        fullName: 'Database & Cloud',
        studentScore: _pickScore(s, ['Database_Cloud', 'Database & Cloud'], 79),
        requiredScore: _pickScore(c, ['Database_Cloud', 'Database & Cloud'], 75),
        description: 'Manajemen basis data relasional, indexing vektor, dan deployment.',
      ),
      _RadarAxisItem(
        shortLabel: 'Arsitektur',
        fullName: 'Software Architecture',
        studentScore: _pickScore(s, ['Software_Architecture', 'Software Architecture'], 80),
        requiredScore: _pickScore(c, ['Software_Architecture', 'Software Architecture'], 80),
        description: 'Desain modular three-tier, clean code, dan skalabilitas aplikasi.',
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final axes = _buildAxes();
    final avgStudent = axes.isEmpty
        ? 0
        : (axes.map((e) => e.studentScore).reduce((a, b) => a + b) / axes.length).round();

    return Container(
      padding: EdgeInsets.all(widget.compact ? 16 : 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.borderLight),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryDark.withValues(alpha: 0.05),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Radar Kompetensi GitHub 5-Dimensi',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textHeadingLight,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  'Rata-rata $avgStudent%',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primaryDark,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Ketuk kategori skill di bawah untuk melihat rincian drill-down',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 11,
              color: AppColors.textMuted,
            ),
          ),
          if (widget.comparisonData != null ||
              (widget.scoreBreakdown != null && widget.scoreBreakdown!.isNotEmpty)) ...[
            const SizedBox(height: 10),
            GestureDetector(
              onTap: () => setState(() => _showOverlay = !_showOverlay),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: _showOverlay ? AppColors.primarySolid : AppColors.bgLightSubtle,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  _showOverlay
                      ? '✓ Overlay ${widget.comparisonTitle} Aktif'
                      : '+ Tampilkan Overlay ${widget.comparisonTitle}',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: _showOverlay ? Colors.white : AppColors.textBodyLight,
                  ),
                ),
              ),
            ),
          ],
          const SizedBox(height: 14),

          // Custom Radar Chart Canvas
          SizedBox(
            height: widget.compact ? 210 : 236,
            width: double.infinity,
            child: CustomPaint(
              painter: _RadarChartPainter(
                axes: axes,
                showOverlay: _showOverlay,
              ),
            ),
          ),

          // Legend
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildLegendDot(color: AppColors.primary, label: 'Portofolio Anda'),
              if (_showOverlay) ...[
                const SizedBox(width: 16),
                _buildLegendDot(color: AppColors.accentLime, label: widget.comparisonTitle),
              ],
            ],
          ),
          const SizedBox(height: 14),
          const Divider(height: 1, color: AppColors.borderLight),
          const SizedBox(height: 12),

          // Drill-Down Cards
          Text(
            'DRILL-DOWN KATEGORI SKILL',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 10.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.6,
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(height: 8),
          ...axes.map((item) {
            final isSelected = _selectedSkill == item.shortLabel;
            final gap = (item.requiredScore - item.studentScore).round();
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: InkWell(
                onTap: () => setState(
                  () => _selectedSkill = isSelected ? null : item.shortLabel,
                ),
                borderRadius: BorderRadius.circular(14),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.primaryLight.withValues(alpha: 0.55)
                        : AppColors.canvasLight,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isSelected ? AppColors.primary : AppColors.borderLight,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              item.fullName,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textHeadingLight,
                              ),
                            ),
                          ),
                          if (_showOverlay) ...[
                            Text(
                              'Target ${item.requiredScore.round()}%  ',
                              style: GoogleFonts.jetBrainsMono(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w600,
                                color: AppColors.accentLimeDark,
                              ),
                            ),
                          ],
                          Text(
                            '${item.studentScore.round()}%',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Icon(
                            isSelected ? LucideIcons.chevronUp : LucideIcons.chevronDown,
                            size: 14,
                            color: AppColors.textMuted,
                          ),
                        ],
                      ),
                      if (isSelected) ...[
                        const SizedBox(height: 8),
                        const Divider(height: 1, color: AppColors.borderLight),
                        const SizedBox(height: 8),
                        Text(
                          item.description,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11.5,
                            color: AppColors.textBodyLight,
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          !_showOverlay || gap <= 0
                              ? '✓ Kompetensi memenuhi atau melampaui standar target.'
                              : 'Rekomendasi: tingkatkan sekitar +$gap% melalui proyek terkait.',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: (!_showOverlay || gap <= 0)
                                ? AppColors.accentLimeDark
                                : AppColors.warning,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildLegendDot({required Color color, required String label}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: AppColors.textBodyLight,
            ),
          ),
        ),
      ],
    );
  }
}

class _RadarChartPainter extends CustomPainter {
  final List<_RadarAxisItem> axes;
  final bool showOverlay;

  const _RadarChartPainter({
    required this.axes,
    required this.showOverlay,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (axes.length < 3) return;

    final center = Offset(size.width / 2, size.height / 2 + 4);
    final radius = (math.min(size.width, size.height) / 2) - 34;
    final count = axes.length;
    final angleStep = (2 * math.pi) / count;
    const startAngle = -math.pi / 2;

    final gridPaint = Paint()
      ..color = AppColors.borderLight
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    // 4 concentric rings (25, 50, 75, 100)
    for (int ring = 1; ring <= 4; ring++) {
      final r = radius * (ring / 4);
      final path = Path();
      for (int i = 0; i < count; i++) {
        final angle = startAngle + i * angleStep;
        final pt = Offset(center.dx + r * math.cos(angle), center.dy + r * math.sin(angle));
        if (i == 0) {
          path.moveTo(pt.dx, pt.dy);
        } else {
          path.lineTo(pt.dx, pt.dy);
        }
      }
      path.close();
      canvas.drawPath(path, gridPaint);
    }

    // Spokes & Labels
    for (int i = 0; i < count; i++) {
      final angle = startAngle + i * angleStep;
      final endPt = Offset(
        center.dx + radius * math.cos(angle),
        center.dy + radius * math.sin(angle),
      );
      canvas.drawLine(center, endPt, gridPaint);

      final labelRadius = radius + 18;
      final labelCenter = Offset(
        center.dx + labelRadius * math.cos(angle),
        center.dy + labelRadius * math.sin(angle),
      );

      final tp = TextPainter(
        text: TextSpan(
          text: axes[i].shortLabel,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 10.5,
            fontWeight: FontWeight.w700,
            color: AppColors.textHeadingLight,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      double dx = labelCenter.dx - tp.width / 2;
      double dy = labelCenter.dy - tp.height / 2;
      if (math.cos(angle) > 0.35) dx = labelCenter.dx - 4;
      if (math.cos(angle) < -0.35) dx = labelCenter.dx - tp.width + 4;
      tp.paint(canvas, Offset(dx.clamp(0.0, size.width - tp.width), dy.clamp(0.0, size.height - tp.height)));
    }

    // Draw comparison overlay polygon first (behind student or layered cleanly)
    if (showOverlay) {
      _drawPolygon(
        canvas: canvas,
        center: center,
        radius: radius,
        values: axes.map((e) => e.requiredScore).toList(),
        strokeColor: AppColors.accentLime,
        fillColor: AppColors.accentLimeGlow.withValues(alpha: 0.22),
      );
    }

    // Draw student polygon
    _drawPolygon(
      canvas: canvas,
      center: center,
      radius: radius,
      values: axes.map((e) => e.studentScore).toList(),
      strokeColor: AppColors.primary,
      fillColor: AppColors.primary.withValues(alpha: 0.34),
    );
  }

  void _drawPolygon({
    required Canvas canvas,
    required Offset center,
    required double radius,
    required List<double> values,
    required Color strokeColor,
    required Color fillColor,
  }) {
    final count = values.length;
    final angleStep = (2 * math.pi) / count;
    const startAngle = -math.pi / 2;

    final path = Path();
    final points = <Offset>[];
    for (int i = 0; i < count; i++) {
      final norm = (values[i].clamp(0.0, 100.0)) / 100.0;
      final r = radius * norm;
      final angle = startAngle + i * angleStep;
      final pt = Offset(center.dx + r * math.cos(angle), center.dy + r * math.sin(angle));
      points.add(pt);
      if (i == 0) {
        path.moveTo(pt.dx, pt.dy);
      } else {
        path.lineTo(pt.dx, pt.dy);
      }
    }
    path.close();

    canvas.drawPath(
      path,
      Paint()
        ..color = fillColor
        ..style = PaintingStyle.fill,
    );

    canvas.drawPath(
      path,
      Paint()
        ..color = strokeColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2,
    );

    final dotPaint = Paint()..color = strokeColor;
    for (final pt in points) {
      canvas.drawCircle(pt, 3.6, dotPaint);
      canvas.drawCircle(
        pt,
        1.8,
        Paint()..color = Colors.white,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _RadarChartPainter oldDelegate) =>
      oldDelegate.showOverlay != showOverlay || oldDelegate.axes != axes;
}

