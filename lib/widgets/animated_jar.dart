import 'package:flutter/material.dart';
import 'dart:math';
import 'package:yumjar/core/app_assets.dart';

class AnimatedJar extends StatelessWidget {
  const AnimatedJar({
    super.key,
    required this.onShake,
    required this.animation,
  });
  final VoidCallback? onShake;
  final Animation<double> animation;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: 'Shake jar',
    child: GestureDetector(
      onTap: onShake,
      child: AnimatedBuilder(
        animation: animation,
        child: Image.asset(AppAssets.jarMain, fit: BoxFit.contain),
        builder: (_, child) {
          final v = animation.value;
          final lift = Curves.easeOut.transform(
            ((v - .52) / .48).clamp(0.0, 1.0),
          );
          return Stack(
            alignment: Alignment.center,
            children: [
              Transform.rotate(
                angle: .16 * sin(v * pi * 10) * (1 - v),
                alignment: Alignment.bottomCenter,
                child: child,
              ),
              if (lift > 0)
                FractionalTranslation(
                  translation: Offset(.4 * lift, -1.25 * lift),
                  child: Transform.rotate(
                    angle: .28 * lift,
                    child: Opacity(
                      opacity: sin(pi * lift).clamp(0, 1),
                      child: Image.asset(AppAssets.paperNote, width: 96),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    ),
  );
}
