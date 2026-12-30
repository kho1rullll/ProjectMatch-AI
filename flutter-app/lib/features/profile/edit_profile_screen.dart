import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../core/data/mock_stage4_data.dart';
import '../../core/theme/app_colors.dart';

/// Halaman Edit Profil (`12A - Edit Profil`).
///
/// Khusus untuk memperbarui data identitas mahasiswa, bio singkat, preferensi
/// toggle `Status Siap Kolaborasi`, dan tautan LinkedIn/Portofolio.
class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _nimController;
  late final TextEditingController _angkatanController;
  late final TextEditingController _prodiController;
  late final TextEditingController _emailController;
  late final TextEditingController _bioController;
  late final TextEditingController _portfolioController;
  late bool _readyToCollaborate;

  @override
  void initState() {
    super.initState();
    final store = MockStage4Controller.instance;
    _nameController = TextEditingController(text: store.fullName);
    _nimController = TextEditingController(text: store.nim);
    _angkatanController = TextEditingController(text: store.angkatan);
    _prodiController = TextEditingController(text: store.programStudi);
    _emailController = TextEditingController(text: store.email);
    _bioController = TextEditingController(text: store.bio);
    _portfolioController = TextEditingController(text: store.portfolioLink);
    _readyToCollaborate = store.readyToCollaborate;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _nimController.dispose();
    _angkatanController.dispose();
    _prodiController.dispose();
    _emailController.dispose();
    _bioController.dispose();
    _portfolioController.dispose();
    super.dispose();
  }

  void _resetFields() {
    FocusScope.of(context).unfocus();
    setState(() {
      _nameController.text = MockStage4Controller.defaultFullName;
      _angkatanController.text = MockStage4Controller.defaultAngkatan;
      _prodiController.text = MockStage4Controller.defaultProgramStudi;
      _emailController.text = MockStage4Controller.defaultEmail;
      _bioController.text = MockStage4Controller.defaultBio;
      _portfolioController.text = MockStage4Controller.defaultPortfolioLink;
      _readyToCollaborate = true;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Formulir dikembalikan ke data awal.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _saveChanges() {
    FocusScope.of(context).unfocus();
    MockStage4Controller.instance.updateProfile(
      fullName: _nameController.text,
      angkatan: _angkatanController.text,
      programStudi: _prodiController.text,
      email: _emailController.text,
      bio: _bioController.text,
      readyToCollaborate: _readyToCollaborate,
      portfolioLink: _portfolioController.text,
    );
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Perubahan profil berhasil disimpan.'),
          behavior: SnackBarBehavior.floating,
          margin: EdgeInsets.fromLTRB(16, 0, 16, 94),
        ),
      );
    Navigator.of(context).maybePop();
  }

  String _previewInitials(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'RP';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scaffoldBg =
        isDark ? AppColors.backgroundDark : AppColors.backgroundLight;
    final cardBg = isDark ? AppColors.cardDark : AppColors.cardLight;
    final inputFill =
        isDark ? AppColors.surfaceDarkElevated : const Color(0xFFF3F6FC);
    final borderColor =
        isDark ? AppColors.borderDark : AppColors.borderLightSubtle;
    final headingColor =
        isDark ? AppColors.textHeadingDark : AppColors.textHeadingLight;
    final bodyColor = isDark ? AppColors.textBodyDark : AppColors.textBodyLight;
    final mutedColor = isDark ? AppColors.textMutedDark : AppColors.textMuted;
    final primaryBlue =
        isDark ? AppColors.royalBlueAdaptive : AppColors.royalBlue;
    final topPadding = MediaQuery.of(context).padding.top;
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      backgroundColor: scaffoldBg,
      body: Column(
        children: [
          // ===================================================================
          // BLUE CURVED HEADER (12A)
          // ===================================================================
          Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              gradient: AppColors.figCraftRoyalGradient,
              borderRadius: BorderRadius.vertical(
                bottom: Radius.circular(28),
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: Stack(
              children: [
                Positioned(
                  right: -46,
                  top: -54,
                  child: IgnorePointer(
                    child: Container(
                      width: 190,
                      height: 190,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0xFF60A5FA).withValues(alpha: 0.18),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(20, topPadding + 12, 20, 18),
                  child: SizedBox(
                    height: 40,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Material(
                            color: Colors.white.withValues(alpha: 0.14),
                            shape: const CircleBorder(),
                            child: InkWell(
                              onTap: () => Navigator.of(context).maybePop(),
                              customBorder: const CircleBorder(),
                              child: Container(
                                width: 36,
                                height: 36,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.28),
                                  ),
                                ),
                                child: const Icon(
                                  LucideIcons.chevronLeft,
                                  size: 18,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ),
                        Text(
                          'Edit Profil',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: _resetFields,
                            style: TextButton.styleFrom(
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            child: Text(
                              'Reset',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Colors.white.withValues(alpha: 0.92),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // ===================================================================
          // SCROLLABLE FORM BODY
          // ===================================================================
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(
                parent: AlwaysScrollableScrollPhysics(),
              ),
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top Avatar Card
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: cardBg,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: borderColor),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 24,
                          backgroundColor: const Color(0xFF1D4ED8),
                          child: Text(
                            _previewInitials(_nameController.text),
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _nameController.text.trim().isEmpty
                                    ? MockStage4Controller.defaultFullName
                                    : _nameController.text.trim(),
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: headingColor,
                                ),
                              ),
                              const SizedBox(height: 2),
                              GestureDetector(
                                onTap: () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Avatar inisial otomatis digunakan pada mode demo.',
                                      ),
                                      behavior: SnackBarBehavior.floating,
                                    ),
                                  );
                                },
                                child: Text(
                                  'Ubah foto profil',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: primaryBlue,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 11,
                            vertical: 4.5,
                          ),
                          decoration: BoxDecoration(
                            color: isDark
                                ? AppColors.royalBlueSoftDark
                                : AppColors.royalBlueSoft,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: primaryBlue.withValues(alpha: 0.25),
                            ),
                          ),
                          child: Text(
                            'Mahasiswa',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: primaryBlue,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),

                  // Identity & Bio Card
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: cardBg,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: borderColor),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _FieldLabel('Nama Lengkap', headingColor),
                        const SizedBox(height: 6),
                        _StyledField(
                          controller: _nameController,
                          fillColor: inputFill,
                          borderColor: borderColor,
                          textColor: headingColor,
                          onChanged: (_) => setState(() {}),
                        ),
                        const SizedBox(height: 12),

                        // NIM (read-only + lock) & Angkatan
                        Row(
                          children: [
                            Expanded(
                              flex: 6,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _FieldLabel('NIM', headingColor),
                                  const SizedBox(height: 6),
                                  _StyledField(
                                    controller: _nimController,
                                    fillColor: isDark
                                        ? AppColors.surfaceDarkElevated
                                            .withValues(alpha: 0.7)
                                        : const Color(0xFFEDF1F7),
                                    borderColor: borderColor,
                                    textColor: bodyColor,
                                    readOnly: true,
                                    suffixIcon: Icon(
                                      LucideIcons.lock,
                                      size: 15,
                                      color: mutedColor,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              flex: 4,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _FieldLabel('Angkatan', headingColor),
                                  const SizedBox(height: 6),
                                  _StyledField(
                                    controller: _angkatanController,
                                    fillColor: inputFill,
                                    borderColor: borderColor,
                                    textColor: headingColor,
                                    keyboardType: TextInputType.number,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        _FieldLabel('Program Studi', headingColor),
                        const SizedBox(height: 6),
                        _StyledField(
                          controller: _prodiController,
                          fillColor: inputFill,
                          borderColor: borderColor,
                          textColor: headingColor,
                        ),
                        const SizedBox(height: 12),

                        _FieldLabel('Email Kampus', headingColor),
                        const SizedBox(height: 6),
                        _StyledField(
                          controller: _emailController,
                          fillColor: inputFill,
                          borderColor: borderColor,
                          textColor: headingColor,
                          keyboardType: TextInputType.emailAddress,
                        ),
                        const SizedBox(height: 12),

                        _FieldLabel('Bio Singkat', headingColor),
                        const SizedBox(height: 6),
                        _StyledField(
                          controller: _bioController,
                          fillColor: inputFill,
                          borderColor: borderColor,
                          textColor: headingColor,
                          maxLines: 3,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),

                  // Preferensi Profil Publik Card
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: cardBg,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: borderColor),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Preferensi Profil Publik',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                            color: headingColor,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Status Siap Kolaborasi',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: headingColor,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Tampilkan badge hijau di profil publik',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 11.5,
                                      color: mutedColor,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Switch.adaptive(
                              value: _readyToCollaborate,
                              activeTrackColor: primaryBlue,
                              onChanged: (val) =>
                                  setState(() => _readyToCollaborate = val),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Divider(height: 1, color: borderColor),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: _FieldLabel(
                                'Tautan LinkedIn / Portofolio',
                                headingColor,
                              ),
                            ),
                            Text(
                              'Opsional',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 11,
                                color: mutedColor,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        _StyledField(
                          controller: _portfolioController,
                          fillColor: inputFill,
                          borderColor: borderColor,
                          textColor: headingColor,
                          prefixIcon: Icon(
                            LucideIcons.link2,
                            size: 15,
                            color: mutedColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ===================================================================
          // STICKY BOTTOM CTA: SIMPAN PERUBAHAN
          // ===================================================================
          Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(20, 12, 20, bottomPadding + 14),
            decoration: BoxDecoration(
              color: cardBg,
              border: Border(top: BorderSide(color: borderColor)),
            ),
            child: SizedBox(
              height: 50,
              child: ElevatedButton(
                onPressed: _saveChanges,
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryBlue,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
                child: Text(
                  'Simpan Perubahan',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String text;
  final Color color;

  const _FieldLabel(this.text, this.color);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: GoogleFonts.plusJakartaSans(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        color: color,
      ),
    );
  }
}

class _StyledField extends StatelessWidget {
  final TextEditingController controller;
  final Color fillColor;
  final Color borderColor;
  final Color textColor;
  final bool readOnly;
  final int maxLines;
  final TextInputType? keyboardType;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final ValueChanged<String>? onChanged;

  const _StyledField({
    required this.controller,
    required this.fillColor,
    required this.borderColor,
    required this.textColor,
    this.readOnly = false,
    this.maxLines = 1,
    this.keyboardType,
    this.prefixIcon,
    this.suffixIcon,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      readOnly: readOnly,
      maxLines: maxLines,
      keyboardType: keyboardType,
      onChanged: onChanged,
      style: GoogleFonts.plusJakartaSans(
        fontSize: 13,
        fontWeight: FontWeight.w500,
        color: textColor,
        height: 1.4,
      ),
      decoration: InputDecoration(
        filled: true,
        fillColor: fillColor,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 13,
          vertical: 11,
        ),
        prefixIcon: prefixIcon,
        prefixIconConstraints: const BoxConstraints(minWidth: 38, minHeight: 36),
        suffixIcon: suffixIcon,
        suffixIconConstraints: const BoxConstraints(minWidth: 38, minHeight: 36),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: BorderSide(color: borderColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: BorderSide(color: borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: BorderSide(
            color: readOnly ? borderColor : AppColors.royalBlue,
            width: readOnly ? 1 : 1.4,
          ),
        ),
      ),
    );
  }
}
