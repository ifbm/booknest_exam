import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

/// Labelled input. Pass [onToggleVisibility] to make it a password field.
class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.controller,
    required this.label,
    required this.hint,
    required this.icon,
    this.errorText,
    this.keyboardType,
    this.obscure = false,
    this.onToggleVisibility,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final String label;
  final String hint;
  final IconData icon;
  final String? errorText;
  final TextInputType? keyboardType;
  final bool obscure;
  final VoidCallback? onToggleVisibility;
  final VoidCallback? onSubmitted;

  @override
  Widget build(BuildContext context) {
    final isPassword = onToggleVisibility != null;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style:
                  const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
          const SizedBox(height: 8),
          TextField(
            controller: controller,
            obscureText: obscure,
            keyboardType: keyboardType,
            autocorrect:
                !isPassword && keyboardType != TextInputType.emailAddress,
            enableSuggestions: !isPassword,
            style: const TextStyle(fontSize: 15),
            textInputAction: onSubmitted == null
                ? TextInputAction.next
                : TextInputAction.done,
            onSubmitted:
                onSubmitted == null ? null : (_) => onSubmitted!(),
            decoration: InputDecoration(
              hintText: hint,
              errorText: errorText,
              prefixIcon: Icon(icon, size: 20),
              suffixIcon: isPassword
                  ? IconButton(
                      tooltip: obscure ? 'Show password' : 'Hide password',
                      onPressed: onToggleVisibility,
                      icon: Icon(
                          obscure
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                          size: 20,
                          color: AppColors.textSecondary),
                    )
                  : null,
            ),
          ),
        ],
      ),
    );
  }
}
