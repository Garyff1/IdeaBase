import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../animations/app_motion.dart';
import '../navigation/app_navigation.dart';
import '../repositories/app_settings_repository.dart';
import '../widgets/creative_background.dart';

/// Splash / 启动页
/// 纯黑背景，「创意库」80sp 从中心缩放出现（scale 0→1 + opacity）
/// 600ms overshoot curve → 向上压缩消失 → 过渡到首页
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  late final Animation<double> _scaleAnim;
  late final Animation<double> _opacityAnim;
  late final Animation<double> _compressAnim;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _scaleAnim = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0, 0.7, curve: Curves.easeOutBack),
      ),
    );

    _opacityAnim = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0, 0.5, curve: Curves.easeOut),
      ),
    );

    _compressAnim = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.7, 1.0, curve: Curves.easeInCubic),
      ),
    );

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        Navigator.of(context).pushReplacement(
          PageRouteBuilder(
            pageBuilder: (_, __, ___) => const AppNavigation(),
            transitionDuration: AppMotion.slow,
            transitionsBuilder: (_, anim, __, child) {
              return FadeTransition(
                opacity: anim,
                child: ScaleTransition(
                  scale: Tween<double>(begin: 1.05, end: 1).animate(
                    CurvedAnimation(parent: anim, curve: Curves.easeOut),
                  ),
                  child: child,
                ),
              );
            },
          ),
        );
      }
    });

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<AppSettingsRepository>();
    return Scaffold(
      backgroundColor: const Color(0xFF000000),
      body: CreativeBackground(
        enabled: settings.dynamicBackgroundEnabled,
        intensity: 0.85,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            final compress = _compressAnim.value;
            final scaleY = 1 - compress * 0.3;
            final opacity = _opacityAnim.value * (1 - compress);

            return Opacity(
              opacity: opacity,
              child: Transform(
                alignment: Alignment.center,
                transform: Matrix4.diagonal3Values(1.0, scaleY, 1.0)
                  ..setTranslationRaw(0, -compress * 300, 0),
                child: Center(
                  child: Transform.scale(
                    scale: _scaleAnim.value,
                    child: const Text(
                      '创意库',
                      style: TextStyle(
                        fontSize: 80,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        letterSpacing: 0,
                        height: 1,
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
