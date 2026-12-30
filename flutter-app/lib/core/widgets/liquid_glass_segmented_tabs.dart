import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_colors.dart';

/// Segmented Tab Bar Liquid Glass dengan animasi sliding white pill (`190 ms`)
/// sesuai desain FigCraft `07/07D/07E`, `11/11B/11C/11D`, dan `12C/12D/12E`.
///
/// Menggunakan permukaan kaca semi-transparan ringan (`useBlur: false`) agar
/// tetap 60fps di semua layar dan konsisten dengan arsitektur performa.
class LiquidGlassSegmentedTabs extends StatelessWidget {
  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int> onChanged;
  final double height;
  final Duration duration;

  const LiquidGlassSegmentedTabs({
    super.key,
    required this.labels,
    required this.selectedIndex,
    required this.onChanged,
    this.height = 42,
    this.duration = const Duration(milliseconds: 190),
  });

  @override
  Widget build(BuildContext context) {
    final count = labels.length;
    if (count == 0) return const SizedBox.shrink();

    final safeIndex = selectedIndex.clamp(0, count - 1);

    return Container(
      height: height,
      padding: const EdgeInsets.all(3.5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.26),
          width: 1,
        ),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final segmentWidth = constraints.maxWidth / count;

          return Stack(
            children: [
              // Animated Sliding White Pill (190 ms)
              AnimatedPositioned(
                duration: duration,
                curve: Curves.easeOutCubic,
                left: safeIndex * segmentWidth,
                top: 0,
                bottom: 0,
                width: segmentWidth,
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(999),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF0F172A).withValues(alpha: 0.14),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                ),
              ),

              // Segment Buttons
              Row(
                children: List.generate(count, (index) {
                  final isSelected = index == safeIndex;
                  return Expanded(
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () => onChanged(index),
                        borderRadius: BorderRadius.circular(999),
                        splashColor: Colors.white.withValues(alpha: 0.12),
                        highlightColor: Colors.transparent,
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            child: AnimatedDefaultTextStyle(
                              duration: duration,
                              curve: Curves.easeOutCubic,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12.2,
                                fontWeight: isSelected
                                    ? FontWeight.w700
                                    : FontWeight.w600,
                                color: isSelected
                                    ? AppColors.royalBlue
                                    : Colors.white.withValues(alpha: 0.92),
                              ),
                              child: Text(
                                labels[index],
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                softWrap: false,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ],
          );
        },
      ),
    );
  }
}
