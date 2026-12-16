import 'package:flutter/material.dart';
import 'package:yumjar/core/app_assets.dart';
import 'package:yumjar/widgets/custom_button.dart';

class AppErrorWidget extends StatelessWidget {
  const AppErrorWidget(this.message, this.retry, {super.key});
  final String message;
  final VoidCallback retry;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Image.asset(AppAssets.networkError, width: 112),
      Text(message, textAlign: TextAlign.center),
      const SizedBox(height: 12),
      CustomButton('Retry', retry, icon: Icons.refresh),
    ],
  );
}

Future<bool> trySave(
  BuildContext context,
  Future<void> Function() action,
) async {
  try {
    await action();
    return true;
  } catch (_) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Could not save on this device. Check storage and try again.',
          ),
        ),
      );
    }
    return false;
  }
}
