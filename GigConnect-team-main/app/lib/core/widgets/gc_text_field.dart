import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_theme.dart';
import '../theme/tokens.g.dart';

/// FormField from branding/guidelines.md §7: label above, white field, red error line.
class GcTextField extends StatefulWidget {
  const GcTextField({
    super.key,
    required this.label,
    this.controller,
    this.hint,
    this.helper,
    this.errorText,
    this.validator,
    this.keyboardType,
    this.textInputAction,
    this.autofillHints,
    this.obscure = false,
    this.inputFormatters,
    this.onChanged,
    this.onSubmitted,
    this.maxLines = 1,
    this.maxLength,
    this.enabled = true,
    this.leadingIcon,
    this.prefixText,
    this.suffixText,
    this.optional = false,
  });

  final String label;
  final TextEditingController? controller;
  final String? hint;
  final String? helper;

  /// An error from the server, shown like a validation error.
  final String? errorText;
  final FormFieldValidator<String>? validator;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final bool obscure;
  final List<TextInputFormatter>? inputFormatters;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  /// More than 1 makes a text area ("About me").
  final int maxLines;

  /// Shows a counter and stops typing at the limit.
  final int? maxLength;

  /// False shows the value greyed and read-only (a verified name).
  final bool enabled;

  /// An icon inside the field, before the value (design/ui-rules.md, UI-08).
  final IconData? leadingIcon;

  /// A unit inside the field, before or after the value: "RM", "per hour", "+60".
  final String? prefixText;
  final String? suffixText;

  /// Shows "Optional" at the right of the label.
  final bool optional;

  @override
  State<GcTextField> createState() => _GcTextFieldState();
}

class _GcTextFieldState extends State<GcTextField> {
  late bool _hidden = widget.obscure;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                widget.label,
                style: context.text.label.copyWith(color: GcColors.textMuted),
              ),
            ),
            if (widget.optional)
              Text(
                'Optional',
                style: context.text.caption.copyWith(color: GcColors.textMuted),
              ),
          ],
        ),
        const SizedBox(height: GcSpace.s8),
        TextFormField(
          controller: widget.controller,
          validator: widget.validator,
          keyboardType: widget.keyboardType,
          textInputAction: widget.textInputAction,
          autofillHints: widget.autofillHints,
          obscureText: _hidden,
          inputFormatters: widget.inputFormatters,
          onChanged: widget.onChanged,
          onFieldSubmitted: widget.onSubmitted,
          maxLines: widget.maxLines,
          maxLength: widget.maxLength,
          enabled: widget.enabled,
          style: widget.enabled
              ? context.text.body
              : context.text.body.copyWith(color: GcColors.textMuted),
          decoration: gcInputDecoration(
            context,
            hint: widget.hint,
            helper: widget.helper,
            errorText: widget.errorText,
            prefix: widget.leadingIcon != null
                ? Icon(widget.leadingIcon, color: GcColors.textMuted)
                : widget.prefixText != null
                ? _unit(context, widget.prefixText!, leading: true)
                : null,
            suffix: widget.suffixText != null
                ? _unit(context, widget.suffixText!, leading: false)
                : widget.obscure
                ? IconButton(
                    tooltip: _hidden ? 'Show password' : 'Hide password',
                    icon: Icon(
                      _hidden
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      color: GcColors.textMuted,
                    ),
                    onPressed: () => setState(() => _hidden = !_hidden),
                  )
                : null,
          ),
        ),
      ],
    );
  }

  /// A unit shown inside the field whether or not it has a value.
  Widget _unit(BuildContext context, String text, {required bool leading}) =>
      Padding(
        padding: EdgeInsets.only(
          left: leading ? GcSpace.s16 : GcSpace.s8,
          right: leading ? GcSpace.s8 : GcSpace.s16,
        ),
        child: Text(
          text,
          style: (leading ? context.text.body : context.text.bodySm).copyWith(
            color: GcColors.textMuted,
          ),
        ),
      );
}

/// Shared by text fields and the university drop-down.
InputDecoration gcInputDecoration(
  BuildContext context, {
  String? hint,
  String? helper,
  String? errorText,
  Widget? prefix,
  Widget? suffix,
}) {
  OutlineInputBorder border(Color colour, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(GcRadius.r12),
        borderSide: BorderSide(color: colour, width: width),
      );
  return InputDecoration(
    filled: true,
    fillColor: GcColors.surface,
    // A field under the mouse stays white; focus is shown by the border.
    hoverColor: Colors.transparent,
    hintText: hint,
    hintStyle: context.text.body.copyWith(color: GcColors.placeholder),
    helperText: helper,
    helperStyle: context.text.bodySm.copyWith(color: GcColors.textMuted),
    errorText: errorText,
    errorStyle: context.text.label.copyWith(color: GcColors.danger),
    errorMaxLines: 3,
    prefixIcon: prefix,
    // Lets a unit be as narrow as its text; an icon keeps the usual 48.
    prefixIconConstraints: const BoxConstraints(minWidth: 48, minHeight: 0),
    suffixIcon: suffix,
    suffixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
    contentPadding: const EdgeInsets.symmetric(
      horizontal: GcSpace.s16,
      vertical: GcSpace.s16,
    ),
    counterStyle: context.text.label.copyWith(color: GcColors.textMuted),
    enabledBorder: border(GcColors.placeholder),
    disabledBorder: border(GcColors.actionDisabled),
    focusedBorder: border(GcColors.text, 2),
    errorBorder: border(GcColors.danger),
    focusedErrorBorder: border(GcColors.danger, 2),
  );
}
