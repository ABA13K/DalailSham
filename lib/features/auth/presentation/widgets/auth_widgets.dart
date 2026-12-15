import 'package:dali_alsham/core/icons/app_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/widgets/animated_cta_button.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../cubit/auth_cubit.dart';

/// Text field shared by the login and register forms.
class AuthTextField extends StatefulWidget {
  const AuthTextField({
    super.key,
    required this.controller,
    required this.label,
    this.validator,
    this.keyboardType,
    this.textInputAction,
    this.autofillHints,
    this.obscure = false,
    this.maxLines = 1,
    this.prefixIcon,
    this.suffixIcon,
    this.focusNode,
    this.onSubmitted,
    this.onChanged,
    this.inputFormatters,
    this.enabled = true,
    this.autovalidateMode = AutovalidateMode.onUserInteraction,
  });

  final TextEditingController controller;
  final String label;
  final String? Function(String?)? validator;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final bool obscure;
  final int maxLines;
  final IconData? prefixIcon;

  /// Replaces the built-in password visibility toggle when given.
  final Widget? suffixIcon;
  final FocusNode? focusNode;
  final ValueChanged<String>? onSubmitted;
  final ValueChanged<String>? onChanged;
  final List<TextInputFormatter>? inputFormatters;
  final bool enabled;
  final AutovalidateMode autovalidateMode;

  @override
  State<AuthTextField> createState() => _AuthTextFieldState();
}

class _AuthTextFieldState extends State<AuthTextField> {
  bool _hidden = true;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final obscure = widget.obscure;

    return TextFormField(
      controller: widget.controller,
      focusNode: widget.focusNode,
      enabled: widget.enabled,
      validator: widget.validator,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      autofillHints: widget.autofillHints,
      autocorrect: !obscure,
      enableSuggestions: !obscure,
      maxLines: widget.obscure ? 1 : widget.maxLines,
      obscureText: obscure && _hidden,
      autovalidateMode: widget.autovalidateMode,
      onFieldSubmitted: widget.onSubmitted,
      onChanged: widget.onChanged,
      inputFormatters: widget.inputFormatters,
      decoration: InputDecoration(
        labelText: widget.label,
        prefixIcon: widget.prefixIcon == null ? null : Icon(widget.prefixIcon!),
        suffixIcon:
            widget.suffixIcon ??
            (obscure
                ? IconButton(
                    tooltip: _hidden ? l10n.showPassword : l10n.hidePassword,
                    icon: Icon(
                      _hidden
                          ? AppIcons.visibility_off_rounded
                          : AppIcons.visibility_rounded,
                    ),
                    onPressed: () => setState(() => _hidden = !_hidden),
                  )
                : null),
      ),
    );
  }
}

/// Submit button that locks itself while [AuthCubit] is talking to the API.
class AuthSubmitButton extends StatelessWidget {
  const AuthSubmitButton({
    super.key,
    required this.label,
    required this.onTap,
    this.loading,
  });

  final String label;
  final VoidCallback onTap;

  /// Overrides the cubit's own submitting flag when the screen tracks it.
  final bool? loading;

  @override
  Widget build(BuildContext context) {
    final isSubmitting =
        loading ??
        context.select<AuthCubit, bool>((cubit) => cubit.state.isSubmitting);

    return AnimatedCtaButton(
      label: label,
      onPressed: onTap,
      busy: isSubmitting,
    );
  }
}
