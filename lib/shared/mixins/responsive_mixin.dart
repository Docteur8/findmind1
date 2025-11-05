//lib/shared/mixins/responsive_mixin.dart
import 'package:flutter/widgets.dart';

mixin ResponsiveMixin {
  bool isMobile(BuildContext context) {
    return MediaQuery.of(context).size.width < 600;
  }

  bool isTablet(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    return width >= 600 && width < 1200;
  }

  bool isDesktop(BuildContext context) {
    return MediaQuery.of(context).size.width >= 1200;
  }

  T responsiveValue<T>(
    BuildContext context, {
    required T mobile,
    required T tablet,
    required T desktop,
  }) {
    if (isMobile(context)) return mobile;
    if (isTablet(context)) return tablet;
    return desktop;
  }
}