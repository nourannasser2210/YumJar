import 'package:flutter/material.dart';
import 'package:yumjar/core/app_colors.dart';
import 'package:yumjar/widgets/loading_widget.dart';

class CustomButton extends StatelessWidget {
  const CustomButton(
    this.text,
    this.onPressed, {
    super.key,
    this.icon,
    this.loading = false,
    this.green = false,
  });
  final String text;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool loading, green;

  @override
  Widget build(BuildContext context) => FilledButton(
    style: FilledButton.styleFrom(
      backgroundColor: green ? AppColors.forest : AppColors.peach,
      foregroundColor: green ? Colors.white : AppColors.ink,
      minimumSize: const Size(double.infinity, 52),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
    ),
    onPressed: loading ? null : onPressed,
    child: loading
        ? const LoadingWidget()
        : Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[Icon(icon), const SizedBox(width: 8)],
              Flexible(
                child: Text(
                  text,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
  );
}
