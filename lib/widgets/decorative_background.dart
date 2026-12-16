import 'package:flutter/material.dart';
import 'package:yumjar/core/app_assets.dart';
import 'package:yumjar/core/app_colors.dart';

class DecorativeBackground extends StatelessWidget {
  const DecorativeBackground({
    super.key,
    required this.child,
    this.waves = true,
  });
  final Widget child;
  final bool waves;

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      if (Theme.of(context).brightness == Brightness.dark)
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xff253d32), Color(0xff121c18)],
            ),
          ),
        )
      else
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xffffdfc5),
                AppColors.cream,
                AppColors.cream,
                Color(0xffffeddc),
              ],
              stops: [0, .22, .72, 1],
            ),
          ),
        ),
      Positioned(
        top: 0,
        right: -8,
        child: Image.asset(AppAssets.leafCorner, width: 92),
      ),
      if (waves && Theme.of(context).brightness == Brightness.light)
        Positioned(
          bottom: 0,
          right: 0,
          left: 0,
          child: Image.asset(
            AppAssets.backgroundWaves,
            height: 125,
            fit: BoxFit.fill,
          ),
        ),
      SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 540),
            child: child,
          ),
        ),
      ),
    ],
  );
}

class Brand extends StatelessWidget {
  const Brand({super.key, this.large = false});
  final bool large;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Image.asset(AppAssets.logo, width: large ? 190 : 92),
      Text.rich(
        TextSpan(
          text: 'Yum',
          children: const [
            TextSpan(
              text: 'Jar',
              style: TextStyle(color: AppColors.peach),
            ),
          ],
        ),
        style: TextStyle(
          height: 1,
          fontFamily: 'Fredoka',
          fontFamilyFallback: const ['Roboto', 'Arial'],
          fontSize: large ? 52 : 34,
          fontWeight: FontWeight.w700,
          color: Theme.of(context).colorScheme.primary,
          letterSpacing: -1.5,
        ),
      ),
    ],
  );
}
