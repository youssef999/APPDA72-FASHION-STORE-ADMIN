import 'package:get/get.dart';

/// Admin navigation helpers — replace stack (no page pile-up) with shared transitions.
abstract final class AppNav {
  /// Sidebar / in-panel jumps: swap the current admin page without stacking.
  static void go(String route) {
    if (Get.currentRoute == route) return;
    Get.offAllNamed(route);
  }
}
