// Yousef (Task 1) | Screens 1–21 | Widgets pp. 11–32 (type p. 6) | Heading, body and label styles. | Shared with Joanne, Member 3, Member 4

import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'package:google_fonts/google_fonts.dart';



class AppTextStyles {
  // Page headings
  static final TextStyle heading = GoogleFonts.plusJakartaSans(
    fontSize: 28,
    fontWeight: FontWeight.w800,
    color: AppColors.ink,
  );

  // Application name
  static final TextStyle logo = GoogleFonts.plusJakartaSans(
    fontSize: 20,
    fontWeight: FontWeight.w800,
    color: AppColors.ink,
  );

  // Card titles
  static final TextStyle title = GoogleFonts.inter(
    fontSize: 16,
    fontWeight: FontWeight.w700,
    color: AppColors.ink,
  );

  // Normal text
  static final TextStyle body = GoogleFonts.inter(
    fontSize: 15,
    fontWeight: FontWeight.w400,
    color: AppColors.ink,
    height: 1.5,
  );

  // Descriptions
  static final TextStyle description = GoogleFonts.inter(
    fontSize: 15,
    fontWeight: FontWeight.w400,
    color: Colors.black54,
    height: 1.5,
  );

  // Input field labels
  static final TextStyle label = GoogleFonts.inter(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: AppColors.ink,
  );

  // Input field hints
  static final TextStyle hint = GoogleFonts.inter(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppColors.toggleGrey,
  );

  // Buttons
  static final TextStyle button = GoogleFonts.inter(
    fontSize: 16,
    fontWeight: FontWeight.w700,
    color: AppColors.white,
  );

  // Clickable text
  static final TextStyle link = GoogleFonts.inter(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: AppColors.primary,
  );

  // Small text
  static final TextStyle small = GoogleFonts.inter(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: Colors.black54,
  );

  // Section headings
  static final TextStyle section = GoogleFonts.inter(
    fontSize: 12,
    fontWeight: FontWeight.w700,
    letterSpacing: 1.2,
    color: AppColors.ink,
  );

  // Status labels
  static final TextStyle status = GoogleFonts.inter(
    fontSize: 12,
    fontWeight: FontWeight.w600,
    color: AppColors.ink,
  );
}