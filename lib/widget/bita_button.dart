// lib/widget/bita_button.dart

import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class BitaButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final bool ghost;
  final bool loading;

  const BitaButton(
    this.label, {
    super.key,
    this.onTap,
    this.ghost = false,
    this.loading = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: loading ? null : onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 15),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          gradient: ghost ? null : BitaTheme.primaryButton,
          border: ghost
              ? Border.all(color: BitaTheme.purpleDim, width: 1)
              : null,
        ),
        child: loading
            ? const Center(
                child: SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    color: BitaTheme.purpleLight,
                    strokeWidth: 2,
                  ),
                ),
              )
            : Text(
                label,
                textAlign: TextAlign.center,
                style: BitaTheme.buttonText.copyWith(
                  color: ghost ? BitaTheme.textMuted : BitaTheme.textPrim,
                ),
              ),
      ),
    );
  }
}
