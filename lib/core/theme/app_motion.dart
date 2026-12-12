import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Shared motion tokens — short, ease-out for Flutter Web admin feel.
abstract final class AppMotion {
  static const Duration page = Duration(milliseconds: 140);
  static const Duration sidebar = Duration(milliseconds: 160);
  static const Duration enter = Duration(milliseconds: 180);
  static const Duration micro = Duration(milliseconds: 120);

  static const Curve curve = Curves.easeOutCubic;
  static const Curve enterCurve = Curves.easeOutCubic;

  static const Transition pageTransition = Transition.fadeIn;
}
