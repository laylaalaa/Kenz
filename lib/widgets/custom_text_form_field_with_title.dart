import 'package:Kenz/core/theme/glass_surface.dart';
import 'package:flutter/material.dart';

class CustomTextFormFieldWithTitle extends StatelessWidget {
  const CustomTextFormFieldWithTitle({
    super.key,
    required this.fieldLabel,
    required this.controller,
    required this.hint,
    this.suffixIcon,
    this.obscureText,
    this.validator,
  });
  final String fieldLabel, hint;
  final TextEditingController controller;
  final Widget? suffixIcon;
  final bool? obscureText;
  final String? Function(String?)? validator;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          fieldLabel,
          style: TextStyle(
            color: isDark ? const Color(0xffC084FC) : const Color(0XFF4E0189),
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 10),
        GlassSurface(
          borderRadius: BorderRadius.circular(12),
          blurIntensity: 12,
          elevated: false,
          child: TextFormField(
            obscureText: obscureText ?? false,
            controller: controller,
            style: TextStyle(color: isDark ? Colors.white : Colors.black),
            autovalidateMode: AutovalidateMode.onUserInteraction,
            validator: validator,
            decoration: InputDecoration(
              suffixIcon: suffixIcon,
              hintText: hint,
              hintStyle: TextStyle(
                color: isDark ? Colors.grey.shade500 : const Color(0xff9E9E9E),
                fontSize: 14,
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 16,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.12)
                      : Colors.black.withValues(alpha: 0.08),
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(
                  color: isDark
                      ? const Color(0xffC084FC)
                      : const Color(0xff4E0189),
                  width: 1.8,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
