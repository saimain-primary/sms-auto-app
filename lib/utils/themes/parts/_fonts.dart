part of '../app_resources.dart';

extension FigmaDimention on double {
  double toFigmaHeight(double fontSize) {
    return this / fontSize;
  }
}

class _Fonts {
  final TextStyle headline = GoogleFonts.sofiaSans(
    fontSize: 18.sp,
    fontWeight: FontWeight.w700,
    height: 21.6.toFigmaHeight(18),
  );

  final TextStyle body1 = GoogleFonts.sofiaSans(
    fontSize: 16.sp,
    fontWeight: FontWeight.w500,
    height: 19.6.toFigmaHeight(16),
  );

  final TextStyle body1Bold = GoogleFonts.sofiaSans(
    fontSize: 16.sp,
    fontWeight: FontWeight.w700,
    height: 19.6.toFigmaHeight(16),
  );

  final TextStyle body2 = GoogleFonts.sofiaSans(
    fontSize: 14.sp,
    fontWeight: FontWeight.w500,
    height: 16.0.toFigmaHeight(14),
  );

  final TextStyle body2Bold = GoogleFonts.sofiaSans(
    fontSize: 14.sp,
    fontWeight: FontWeight.w700,
    height: 16.0.toFigmaHeight(14),
  );

  final TextStyle buttonText = GoogleFonts.sofiaSans(
    fontSize: 16.sp,
    fontWeight: FontWeight.w700,
    height: 19.0.toFigmaHeight(16),
  );
}
