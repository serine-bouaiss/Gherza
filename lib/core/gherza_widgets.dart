import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n.dart';
import '../theme.dart';

// Shared look for Hind's pages (auth, stash, profile).
//
// Colors come from the theme (theme.dart), so light and dark mode both work:
//   context.bg      page background      context.ink     main text
//   context.muted   secondary text       context.accent  buttons, links
//   context.onAccent text on accent      context.soft    soft pink fills
//   context.card    cards, fields        context.border  card borders
//   context.danger  errors, delete
// Don't use fixed colors like Colors.white for these: they stay light in
// dark mode.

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
        backgroundColor: context.ink,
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
          style: TextStyle(fontSize: 12, color: context.muted),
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
          cursorColor: context.accent,
          style: TextStyle(fontSize: 16, color: context.ink),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: context.muted),
            filled: true,
            fillColor: context.card,
            suffixIcon: suffix,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 14,
            ),
            enabledBorder: border(context.border),
            focusedBorder: border(context.accent, 1.5),
            errorBorder: border(context.danger),
            focusedErrorBorder: border(context.danger, 1.5),
            errorStyle: TextStyle(color: context.danger),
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
              color: secondary ? context.accent : context.onAccent,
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
          foregroundColor: context.accent,
          side: BorderSide(color: context.accent),
          shape: const StadiumBorder(),
        ),
        child: child,
      );
    }
    return FilledButton(
      onPressed: tap,
      style: FilledButton.styleFrom(
        minimumSize: size,
        backgroundColor: context.accent,
        foregroundColor: context.onAccent,
        disabledBackgroundColor: context.accent.withValues(alpha: 0.7),
        disabledForegroundColor: context.onAccent,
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
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Tooltip(
        message: context.tr('back'),
        child: Material(
          color: context.soft,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: () => Navigator.of(context).maybePop(),
            child: SizedBox(
              width: 44,
              height: 44,
              child: Icon(Icons.chevron_left, color: context.ink),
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
      color: context.card,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(color: context.border),
      ),
      child: InkWell(
        borderRadius: radius,
        onTap: onTap,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}
