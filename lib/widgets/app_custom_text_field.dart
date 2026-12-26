import 'package:zemyora_doctor/utils/colors.dart';
import 'package:zemyora_doctor/utils/styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class CustomTextField extends StatelessWidget {
  final String? label;
  final String? hint;
  final Widget? prefixWidget;
  final Widget? suffixWidget;
  final bool? password;
  final int? numberOfLines;
  final TextStyle? textStyle;
  final EdgeInsetsGeometry? padding;
  final FocusNode? focusNode;
  final VoidCallback? onSuffixTap;
  final String? Function(String? value)? validator;
  final TextInputType? kbType;
  final String? initialValue;
  final TextEditingController? controller;
  final bool? obscureText;
  final bool isMandatory;
  final bool isEnabled;
  final bool readOnly;
  final bool? isTextCapital;
  final VoidCallback? onClick;
  final TextCapitalization textCapitalization;
  final int? minLines;
  final double? suffixWidgetWidth;
  final EdgeInsetsGeometry? contentPadding;
  final TextStyle? labelStyle;
  final List<TextInputFormatter>? inputFormatters;
  final TextStyle? hintStyle;
  final bool enableRoundedBorder;
  final bool autoFocus;
  final double borderRadius;
  final EdgeInsetsGeometry? prefixPadding;
  final Color? borderColor;
  final Color? enabledBorderColor;
  final Color? focusedBorderColor;
  final Color? fillColor;
  final bool filled;
  final double labelSpacing;
  final void Function(String)? onChanged;

  const CustomTextField({
    super.key,
    this.textStyle,
    this.padding,
    this.label,
    this.hint,
    this.prefixWidget,
    this.suffixWidget,
    this.password,
    this.numberOfLines,
    this.focusNode,
    this.onSuffixTap,
    this.kbType,
    this.initialValue,
    this.controller,
    this.obscureText,
    this.validator,
    this.contentPadding,
    this.labelStyle,
    this.hintStyle,
    this.isMandatory = false,
    this.isEnabled = true,
    this.readOnly = false,
    this.minLines = 1,
    this.isTextCapital = false,
    this.suffixWidgetWidth,
    this.inputFormatters,
    this.textCapitalization = TextCapitalization.none,
    this.enableRoundedBorder = false,
    this.borderRadius = 14,
    this.onClick,
    this.borderColor,
    this.enabledBorderColor,
    this.focusedBorderColor,
    this.fillColor = Colors.white,
    this.filled = true,
    this.labelSpacing = 8,
    this.prefixPadding,
    this.onChanged,
    this.autoFocus = false,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveBorderColor =
        enabledBorderColor ?? borderColor ?? const Color(0xFFE5EAE4);
    final effectiveFocusedColor =
        focusedBorderColor ?? const Color(0xFF395644);
    final radius = BorderRadius.circular(borderRadius);

    return Padding(
      padding: padding ?? const EdgeInsets.only(top: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (label != null) ...[
            RichText(
              text: TextSpan(
                text: label,
                style: labelStyle ??
                    tsS13W600.copyWith(color: const Color(0xFF1E2421)),
                children: [
                  if (isMandatory)
                    TextSpan(
                      text: ' *',
                      style: labelStyle ??
                          tsS13W600.copyWith(color: const Color(0xFF1E2421)),
                    ),
                ],
              ),
            ),
            SizedBox(height: labelSpacing),
          ],
          DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: radius,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: GestureDetector(
              onTap: (!isEnabled || readOnly)
                  ? () {
                      FocusScope.of(context).unfocus();
                      onClick?.call();
                    }
                  : null,
              child: AbsorbPointer(
                absorbing: !isEnabled,
                child: TextFormField(
                  autofocus: autoFocus,
                  validator: validator,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  cursorColor: const Color(0xFF395644),
                  controller: controller,
                  initialValue: initialValue,
                  onChanged: onChanged,
                  readOnly: readOnly,
                  onTap: readOnly ? onClick : null,
                  scrollPadding: EdgeInsets.only(
                    bottom: MediaQuery.of(context).viewInsets.bottom,
                  ),
                  keyboardType: kbType,
                  focusNode: focusNode,
                  enabled: isEnabled,
                  textCapitalization: textCapitalization,
                  inputFormatters: inputFormatters,
                  maxLines: numberOfLines ?? 1,
                  minLines: minLines,
                  obscureText: obscureText ?? password ?? false,
                  style: textStyle ??
                      tsS14W400.copyWith(
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF1E2421),
                      ),
                  decoration: InputDecoration(
                    filled: filled,
                    fillColor: fillColor ?? Colors.white,
                    contentPadding: contentPadding ??
                        const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 15,
                        ),
                    isDense: true,
                    prefixIconConstraints: const BoxConstraints(
                      minWidth: 0,
                      minHeight: 0,
                    ),
                    suffixIconConstraints: const BoxConstraints(
                      minWidth: 0,
                      minHeight: 0,
                    ),
                    prefixIcon: prefixWidget != null
                        ? Padding(
                            padding: prefixPadding ??
                                const EdgeInsets.only(left: 14, right: 8),
                            child: prefixWidget,
                          )
                        : null,
                    suffixIcon: suffixWidget != null
                        ? InkWell(
                            onTap: onSuffixTap,
                            borderRadius: radius,
                            child: SizedBox(
                              width: suffixWidgetWidth,
                              child: Padding(
                                padding: const EdgeInsets.only(right: 14),
                                child: Align(
                                  alignment: Alignment.centerRight,
                                  widthFactor: 1.0,
                                  child: suffixWidget,
                                ),
                              ),
                            ),
                          )
                        : null,
                    errorBorder: OutlineInputBorder(
                      borderSide: const BorderSide(color: Color(0xFFD64545)),
                      borderRadius: radius,
                    ),
                    focusedErrorBorder: OutlineInputBorder(
                      borderSide: const BorderSide(color: Color(0xFFD64545)),
                      borderRadius: radius,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: effectiveFocusedColor),
                      borderRadius: radius,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: effectiveBorderColor),
                      borderRadius: radius,
                    ),
                    disabledBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: effectiveBorderColor),
                      borderRadius: radius,
                    ),
                    border: OutlineInputBorder(
                      borderSide: BorderSide(color: effectiveBorderColor),
                      borderRadius: radius,
                    ),
                    hintText: hint ?? '',
                    hintStyle: hintStyle ??
                        tsS14W400.copyWith(
                          color: AppColors().colorBDBDBD,
                        ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
