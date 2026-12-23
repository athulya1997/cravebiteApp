import 'package:flutter/material.dart';

/// Responsive layout breakpoints and adaptive grid helpers.
class Responsive {
  Responsive._();

  static bool isTablet(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= 650;

  static int gridCount(BuildContext context, {int phone = 1, int tablet = 2}) {
    final w = MediaQuery.sizeOf(context).width;
    if (w >= 960) return tablet + 1;
    if (w >= 650) return tablet;
    return phone;
  }

  static double horizontalPadding(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    if (w >= 900) return 32;
    if (w >= 650) return 24;
    return 16;
  }
}
