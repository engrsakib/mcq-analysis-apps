import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/src/painting/text_style.dart';
import 'package:google_fonts/google_fonts.dart';

import 'SColor.dart';

class STextTheme{

  static TextStyle headLine() {
    return TextStyle(
      fontFamily: 'LemonMilk',
      color: SColor.primary,
      fontSize: 16,
      fontWeight: FontWeight.w400,
    );
  }

  static TextStyle subHeadLine() {
    return GoogleFonts.roboto(
      color: SColor.textSecondary,
      fontSize: 14,
      fontWeight: FontWeight.w400,
    );
  }

  static TextStyle buttonTextStyle() {
    return GoogleFonts.roboto(
      color: SColor.surface,
      fontSize: 16,
      fontWeight: FontWeight.w600,
    );
  }

  static TextStyle gridTitle() {
    return TextStyle(
      fontFamily: 'LemonMilk',
      color: Colors.white,
      fontSize: 16,
      fontWeight: FontWeight.w600,
    );
  }

  static TextStyle gridSubtitle() {
    return TextStyle(
      fontFamily: 'LemonMilk',
      color: Colors.white70,
      fontSize: 12,
      fontWeight: FontWeight.w500,
    );
  }

}