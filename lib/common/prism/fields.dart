import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prism_ui/prism_ui.dart' as p;

p.InputBorder? _border(InputBorder? source) {
  if (source == null) return null;
  if (source == InputBorder.none) return const p.NoInputBorder();
  return p.AppInputBorder(
    borderSide: source.borderSide,
    borderRadius:
        source is OutlineInputBorder &&
            source.borderRadius != const BorderRadius.all(Radius.circular(4))
        ? source.borderRadius
        : p.AppRadius.md,
  );
}

p.InputDecoration? _decoration(InputDecoration? source) {
  if (source == null) return null;
  return p.InputDecoration(
    hint:
        source.hint ??
        (source.hintStyle != null && source.hintText != null
            ? Text(
                source.hintText!,
                style: source.hintStyle,
                maxLines: source.hintMaxLines,
                overflow: TextOverflow.ellipsis,
              )
            : null),
    hintText: source.hintText,
    hintMaxLines: source.hintMaxLines,
    error: source.error,
    errorText: source.errorText,
    errorStyle: source.errorStyle,
    errorMaxLines: source.errorMaxLines,
    counter: source.counter,
    counterText: source.counterText,
    counterStyle: source.counterStyle,
    prefix: source.prefix,
    prefixText: source.prefixText,
    suffix: source.suffix,
    suffixText: source.suffixText,
    prefixIcon: source.prefixIcon,
    suffixIcon: source.suffixIcon,
    prefixIconConstraints: source.prefixIconConstraints,
    suffixIconConstraints: source.suffixIconConstraints,
    constraints: source.constraints,
    contentPadding: source.contentPadding,
    isCollapsed: source.isCollapsed,
    filled: source.filled,
    fillColor: source.fillColor,
    hoverColor: source.hoverColor,
    border: _border(source.border),
    enabledBorder: _border(source.enabledBorder),
    disabledBorder: _border(source.disabledBorder),
    focusedBorder: _border(source.focusedBorder),
    errorBorder: _border(source.errorBorder),
    focusedErrorBorder: _border(source.focusedErrorBorder),
    enabled: source.enabled,
  );
}

/// Prism uses persistent captions, not Material's floating notch. Keep the
/// caption visible even after autofill, and name the actual editable node.
Widget _label(InputDecoration? source, Widget field) {
  if (source == null || (source.label == null && source.labelText == null)) {
    return field;
  }
  return Builder(
    builder: (context) {
      final theme = p.Theme.of(context);
      final style =
          source.labelStyle ??
          source.floatingLabelStyle ??
          Theme.of(context).textTheme.labelMedium!
              .copyWith(color: theme.colorScheme.onSurfaceVariant);
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 5,
        children: [
          ExcludeSemantics(
            excluding: source.labelText != null,
            child: DefaultTextStyle(
              style: style,
              child: source.label ?? Text(source.labelText!),
            ),
          ),
          Semantics(label: source.labelText, child: field),
        ],
      );
    },
  );
}

class PiliTextField extends StatelessWidget {
  const PiliTextField({
    super.key,
    this.controller,
    this.focusNode,
    this.decoration = const InputDecoration(),
    this.keyboardType,
    this.textInputAction,
    this.inputFormatters,
    this.onChanged,
    this.onSubmitted,
    this.autofocus = false,
    this.obscureText = false,
    this.readOnly = false,
    this.autofillHints = const <String>[],
    this.minLines,
    this.maxLines = 1,
    this.maxLength,
    this.textAlign = TextAlign.start,
    this.textAlignVertical,
    this.style,
  });
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final InputDecoration? decoration;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final List<TextInputFormatter>? inputFormatters;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final bool autofocus;
  final bool obscureText;
  final bool readOnly;
  final Iterable<String>? autofillHints;
  final int? minLines;
  final int? maxLines;
  final int? maxLength;
  final TextAlign textAlign;
  final TextAlignVertical? textAlignVertical;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => _label(
    decoration,
    p.TextField(
      controller: controller,
      focusNode: focusNode,
      decoration: _decoration(decoration),
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      inputFormatters: inputFormatters,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      autofocus: autofocus,
      obscureText: obscureText,
      readOnly: readOnly,
      autofillHints: autofillHints,
      minLines: minLines,
      maxLines: maxLines,
      maxLength: maxLength,
      textAlign: textAlign,
      textAlignVertical: textAlignVertical,
      style: style,
    ),
  );
}

/// Attach the caller's key to FormFieldState, never to a wrapper. Export,
/// report and SponsorBlock read the value through that key.
Widget piliTextFormField({
  Key? key,
  TextEditingController? controller,
  String? initialValue,
  InputDecoration? decoration = const InputDecoration(),
  TextInputType? keyboardType,
  TextInputAction? textInputAction,
  List<TextInputFormatter>? inputFormatters,
  ValueChanged<String>? onChanged,
  ValueChanged<String>? onFieldSubmitted,
  FormFieldValidator<String>? validator,
  bool autofocus = false,
  int? minLines,
  int? maxLines = 1,
  int? maxLength,
}) => _label(
  decoration,
  p.TextFormField(
    key: key,
    controller: controller,
    initialValue: initialValue,
    decoration: _decoration(decoration),
    keyboardType: keyboardType,
    textInputAction: textInputAction,
    inputFormatters: inputFormatters,
    onChanged: onChanged,
    onFieldSubmitted: onFieldSubmitted,
    validator: validator,
    autofocus: autofocus,
    minLines: minLines,
    maxLines: maxLines,
    maxLength: maxLength,
  ),
);
