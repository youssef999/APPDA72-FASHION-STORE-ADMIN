import 'package:flutter/material.dart';
import '../../../core/theme/app_motion.dart';

/// Light fade-in when a route body first mounts — keyed by [route] so it
/// does not replay on unrelated rebuilds of the same page.
class RouteEnterFade extends StatefulWidget {
  final String route;
  final Widget child;

  const RouteEnterFade({super.key, required this.route, required this.child});

  @override
  State<RouteEnterFade> createState() => _RouteEnterFadeState();
}

class _RouteEnterFadeState extends State<RouteEnterFade>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppMotion.enter,
  );
  late final Animation<double> _opacity = CurvedAnimation(
    parent: _controller,
    curve: AppMotion.enterCurve,
  );
  late final Animation<Offset> _slide = Tween<Offset>(
    begin: const Offset(0, 0.012),
    end: Offset.zero,
  ).animate(_opacity);

  @override
  void initState() {
    super.initState();
    _controller.forward();
  }

  @override
  void didUpdateWidget(covariant RouteEnterFade oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.route != widget.route) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _opacity,
      child: SlideTransition(position: _slide, child: widget.child),
    );
  }
}
