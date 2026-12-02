import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../app/theme/app_flow_tokens.dart';

/// Clean, high-contrast input field styled with [HabitFlowTokens] and Urbanist
/// typography.
///
/// Uses a solid surface fill with a crisp hairline border at rest, transitioning
/// to an accent border and focus ring when active, and supports password
/// visibility toggling.
class LoginTextField extends StatefulWidget {
  final TextEditingController controller;
  final FocusNode? focusNode;
  final String hintText;
  final IconData prefixIcon;
  final TextInputType keyboardType;
  final bool isPassword;
  final String? Function(String?)? validator;
  final TextInputAction textInputAction;
  final ValueChanged<String>? onFieldSubmitted;
  final Iterable<String>? autofillHints;
  final bool enabled;

  const LoginTextField({
    super.key,
    required this.controller,
    required this.hintText,
    required this.prefixIcon,
    this.focusNode,
    this.keyboardType = TextInputType.text,
    this.isPassword = false,
    this.validator,
    this.textInputAction = TextInputAction.next,
    this.onFieldSubmitted,
    this.autofillHints,
    this.enabled = true,
  });

  @override
  State<LoginTextField> createState() => _LoginTextFieldState();
}

class _LoginTextFieldState extends State<LoginTextField> {
  bool _obscureText = true;
  bool _hasFocus = false;
  late final FocusNode _internalFocusNode;
  bool _ownsFocusNode = false;

  FocusNode get _effectiveFocusNode => widget.focusNode ?? _internalFocusNode;

  @override
  void initState() {
    super.initState();
    if (widget.focusNode == null) {
      _internalFocusNode = FocusNode();
      _ownsFocusNode = true;
    }
    _effectiveFocusNode.addListener(_onFocusChanged);
    _hasFocus = _effectiveFocusNode.hasFocus;
  }

  void _onFocusChanged() {
    if (mounted) {
      setState(() => _hasFocus = _effectiveFocusNode.hasFocus);
    }
  }

  @override
  void dispose() {
    _effectiveFocusNode.removeListener(_onFocusChanged);
    if (_ownsFocusNode) {
      _internalFocusNode.dispose();
    }
    super.dispose();
  }

  OutlineInputBorder _buildBorder(Color color, {double width = 1.5}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(14.r),
      borderSide: BorderSide(color: color, width: width),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.flowTokens;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final errorColor =
        isDark ? const Color(0xFFF28B82) : const Color(0xFFD94F4F);

    final fillColor = _hasFocus
        ? (isDark ? tokens.raised : tokens.surface)
        : tokens.field;

    final idleBorderColor = tokens.hairline;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14.r),
        boxShadow: [
          if (_hasFocus)
            BoxShadow(
              color: tokens.accent.withValues(alpha: isDark ? 0.22 : 0.16),
              blurRadius: 0,
              spreadRadius: 3,
            ),
        ],
      ),
      child: TextFormField(
        controller: widget.controller,
        focusNode: _effectiveFocusNode,
        enabled: widget.enabled,
        validator: widget.validator,
        keyboardType: widget.keyboardType,
        textInputAction: widget.textInputAction,
        autofillHints: widget.autofillHints,
        onFieldSubmitted: widget.onFieldSubmitted,
        obscureText: widget.isPassword ? _obscureText : false,
        cursorColor: tokens.accent,
        style: GoogleFonts.urbanist(
          fontSize: 15.sp,
          fontWeight: FontWeight.w500,
          color: tokens.text,
        ),
        decoration: InputDecoration(
          filled: true,
          fillColor: fillColor,
          hintText: widget.hintText,
          hintStyle: GoogleFonts.urbanist(
            fontSize: 15.sp,
            fontWeight: FontWeight.w500,
            color: tokens.mutedText,
          ),
          errorStyle: GoogleFonts.urbanist(
            fontSize: 12.sp,
            color: errorColor,
            fontWeight: FontWeight.w600,
          ),
          border: _buildBorder(idleBorderColor, width: 1.2),
          enabledBorder: _buildBorder(idleBorderColor, width: 1.2),
          disabledBorder: _buildBorder(
            idleBorderColor.withValues(alpha: 0.5),
            width: 1.2,
          ),
          focusedBorder: _buildBorder(tokens.accent, width: 1.5),
          errorBorder: _buildBorder(errorColor, width: 1.5),
          focusedErrorBorder: _buildBorder(errorColor, width: 1.5),
          contentPadding: EdgeInsets.symmetric(
            horizontal: 16.w,
            vertical: 16.h,
          ),
          prefixIconConstraints: BoxConstraints(
            minWidth: 46.w,
            minHeight: 24.h,
          ),
          prefixIcon: Padding(
            padding: EdgeInsets.only(left: 14.w, right: 10.w),
            child: Icon(
              widget.prefixIcon,
              size: 19.r,
              color: _hasFocus ? tokens.accent : tokens.mutedText,
            ),
          ),
          suffixIcon: widget.isPassword
              ? IconButton(
                  onPressed: () => setState(() => _obscureText = !_obscureText),
                  tooltip: _obscureText ? 'Show password' : 'Hide password',
                  icon: Icon(
                    _obscureText
                        ? Icons.visibility_off_rounded
                        : Icons.visibility_rounded,
                    size: 20.r,
                    color: tokens.mutedText,
                  ),
                )
              : null,
        ),
      ),
    );
  }
}
