import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import '../theme/app_colors.dart';

class JobUtils {
  JobUtils._();

  static String getPlatformDisplayName(String? platform) {
    switch ((platform ?? '').toLowerCase()) {
      case 'linkedin':
        return 'LinkedIn';
      case 'freelancer':
        return 'Freelancer.com';
      case 'kalibrr':
        return 'Kalibrr';
      case 'remotive':
        return 'Remotive';
      case 'manual':
        return 'Mitra Kampus';
      default:
        return (platform == null || platform.isEmpty) ? 'PLATFORM' : platform.toUpperCase();
    }
  }

  static Color getPlatformTextColor(String? platform) {
    switch ((platform ?? '').toLowerCase()) {
      case 'linkedin':
        return const Color(0xFF1D4ED8);
      case 'freelancer':
        return const Color(0xFF0369A1);
      case 'kalibrr':
        return const Color(0xFFB45309);
      case 'remotive':
        return const Color(0xFF047857);
      default:
        return AppColors.textBodyLight;
    }
  }

  static Color getPlatformBgColor(String? platform) {
    switch ((platform ?? '').toLowerCase()) {
      case 'linkedin':
        return const Color(0xFFEFF6FF);
      case 'freelancer':
        return const Color(0xFFF0F9FF);
      case 'kalibrr':
        return const Color(0xFFFFFBEB);
      case 'remotive':
        return const Color(0xFFECFDF5);
      default:
        return AppColors.bgLightSubtle;
    }
  }

  static String formatJobType(String? jobType) {
    switch ((jobType ?? '').toLowerCase()) {
      case 'part_time':
        return 'Part-Time';
      case 'freelance':
        return 'Freelance';
      default:
        return (jobType ?? 'Freelance').replaceAll('_', ' ');
    }
  }

  static Future<void> openExternalUrl(BuildContext context, String rawUrl) async {
    final trimmed = rawUrl.trim();
    if (!trimmed.startsWith('http://') && !trimmed.startsWith('https://')) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Tautan eksternal tidak valid atau belum tersedia.',
              style: GoogleFonts.plusJakartaSans(fontSize: 12),
            ),
            backgroundColor: AppColors.error,
          ),
        );
      }
      return;
    }

    final uri = Uri.tryParse(trimmed);
    if (uri == null) return;

    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Tidak dapat membuka browser untuk $trimmed',
            style: GoogleFonts.plusJakartaSans(fontSize: 12),
          ),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  static String formatShortTime(String isoString) {
    final dt = DateTime.tryParse(isoString)?.toLocal();
    if (dt == null) return '';
    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    final dd = dt.day.toString().padLeft(2, '0');
    final mo = dt.month.toString().padLeft(2, '0');
    return '$dd/$mo $hh:$mm';
  }
}

