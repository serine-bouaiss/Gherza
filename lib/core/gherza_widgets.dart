import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../l10n.dart';
import '../state/app_state.dart';
import '../theme.dart';

// Shared look for Hind's pages (auth, stash, profile).
//
// Hind's pages import this file but it was not in the folder she sent, so it
// was rebuilt from how the pages use it. The colors come from the app theme
// (theme.dart) so these pages match the rest of the app.
// If Hind has her own version, it can replace this file: the names are the same.

class GherzaColors {
  static const cream = AppColors.cream; // page background
  static const ink = AppColors.ink; // main text
  static const inkSoft = Color(0xFF7A6571); // secondary text
  static const primary = AppColors.dustyPink; // buttons, links
  static const blush = AppColors.blush; // soft pink fills
  static const rose = AppColors.rose;
  static const border = Color(0xFFF0DCE6);
  static const danger = Color(0xFFB3261E); // errors, delete
}

bool isValidEmail(String v) =>
    RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v.trim());

/// Short message at the bottom of the screen (with an optional Undo action).
void showGherzaSnack(
  BuildContext context,
  String message, {
  SnackBarAction? action,
}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        action: action,
        // Without this, a snack with an action stays until it is dismissed.
        persist: false,
        behavior: SnackBarBehavior.floating,
        backgroundColor: GherzaColors.ink,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
}

/// Label above a white rounded text field.
class GherzaField extends StatelessWidget {
  const GherzaField({
    super.key,
    required this.label,
    required this.controller,
    this.hint,
    this.keyboardType,
    this.textInputAction,
    this.autofillHints,
    this.validator,
    this.obscure = false,
    this.onSubmitted,
    this.suffix,
    this.inputFormatters,
  });

  final String label;
  final TextEditingController controller;
  final String? hint;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final FormFieldValidator<String>? validator;
  final bool obscure;
  final ValueChanged<String>? onSubmitted;
  final Widget? suffix;
  final List<TextInputFormatter>? inputFormatters;

  @override
  Widget build(BuildContext context) {
    OutlineInputBorder border(Color c, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: c, width: width),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: GherzaColors.inkSoft),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          textInputAction: textInputAction,
          autofillHints: autofillHints,
          validator: validator,
          obscureText: obscure,
          onFieldSubmitted: onSubmitted,
          inputFormatters: inputFormatters,
          cursorColor: GherzaColors.primary,
          style: const TextStyle(fontSize: 16, color: GherzaColors.ink),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: GherzaColors.inkSoft),
            filled: true,
            fillColor: Colors.white,
            suffixIcon: suffix,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 14,
            ),
            enabledBorder: border(GherzaColors.border),
            focusedBorder: border(GherzaColors.primary, 1.5),
            errorBorder: border(GherzaColors.danger),
            focusedErrorBorder: border(GherzaColors.danger, 1.5),
            errorStyle: const TextStyle(color: GherzaColors.danger),
          ),
        ),
      ],
    );
  }
}

/// Full-width pill button: pink (main) or pink outline (secondary).
/// Shows a spinner and ignores taps while [loading].
class GherzaButton extends StatelessWidget {
  const GherzaButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
    this.secondary = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  final bool secondary;

  @override
  Widget build(BuildContext context) {
    final child = loading
        ? SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              color: secondary ? GherzaColors.primary : Colors.white,
            ),
          )
        : Text(
            label,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          );
    final tap = loading ? null : onPressed;
    const size = Size.fromHeight(52);

    if (secondary) {
      return OutlinedButton(
        onPressed: tap,
        style: OutlinedButton.styleFrom(
          minimumSize: size,
          foregroundColor: GherzaColors.primary,
          side: const BorderSide(color: GherzaColors.primary),
          shape: const StadiumBorder(),
        ),
        child: child,
      );
    }
    return FilledButton(
      onPressed: tap,
      style: FilledButton.styleFrom(
        minimumSize: size,
        backgroundColor: GherzaColors.primary,
        foregroundColor: Colors.white,
        disabledBackgroundColor: GherzaColors.primary.withValues(alpha: 0.7),
        disabledForegroundColor: Colors.white,
        shape: const StadiumBorder(),
      ),
      child: child,
    );
  }
}

/// Round back arrow at the top-left of a page.
class GherzaBackButton extends StatelessWidget {
  const GherzaBackButton({super.key});

  @override
  Widget build(BuildContext context) {
    // Rebuild when the language changes (for the tooltip).
    context.select<AppState, String>((s) => s.lang);
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Tooltip(
        message: context.tr('back'),
        child: Material(
          color: GherzaColors.blush,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: () => Navigator.of(context).maybePop(),
            child: const SizedBox(
              width: 44,
              height: 44,
              child: Icon(Icons.chevron_left, color: GherzaColors.ink),
            ),
          ),
        ),
      ),
    );
  }
}

/// White rounded card with a soft pink border.
class GherzaCard extends StatelessWidget {
  const GherzaCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(16);
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: const BorderSide(color: GherzaColors.border),
      ),
      child: InkWell(
        borderRadius: radius,
        onTap: onTap,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}
