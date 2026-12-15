import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/validators.dart';
import 'verified_badge.dart';

/// Mobile number field with a fixed +91 country code (10 digits).
class PhoneInputField extends StatefulWidget {
  final TextEditingController controller;
  final String? errorText;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  const PhoneInputField({
    super.key,
    required this.controller,
    this.errorText,
    this.onChanged,
    this.onSubmitted,
  });

  @override
  State<PhoneInputField> createState() => _PhoneInputFieldState();
}

class _PhoneInputFieldState extends State<PhoneInputField> {
  final _focus = FocusNode();
  bool _isValid = false;

  @override
  void initState() {
    super.initState();
    _focus.addListener(_refresh);
    widget.controller.addListener(_onTextChanged);
    _isValid = Validators.isValidMobile(widget.controller.text);
  }

  void _refresh() => setState(() {});

  /// Live validation: rebuild only when valid/invalid actually flips.
  void _onTextChanged() {
    final valid = Validators.isValidMobile(widget.controller.text);
    if (valid == _isValid) return;
    setState(() => _isValid = valid);
    // Number complete and valid: put the keyboard away.
    if (valid) FocusManager.instance.primaryFocus?.unfocus();
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onTextChanged);
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hasError = widget.errorText != null;
    final borderColor = hasError
        ? AppColors.error
        : _isValid
            ? AppColors.accent
            : _focus.hasFocus
            ? AppColors.link
            : AppColors.inputBorder;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Mobile number', style: AppTextStyles.label),
        const SizedBox(height: 8),
        AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          height: 56,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: borderColor, width: 1.5),
          ),
          child: Row(
            children: [
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 14),
                child: Text(
                  AppStrings.countryCode,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              Container(width: 1, height: 56, color: AppColors.border),
              Expanded(
                child: TextField(
                  controller: widget.controller,
                  focusNode: _focus,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.done,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(10),
                  ],
                  onChanged: widget.onChanged,
                  onSubmitted: widget.onSubmitted,
                  style: const TextStyle(
                    fontSize: 16,
                    letterSpacing: 0.5,
                    color: AppColors.textPrimary,
                  ),
                  decoration: const InputDecoration(
                    hintText: '98765 43210',
                    hintStyle: TextStyle(color: AppColors.textHint),
                    filled: false,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(horizontal: 14),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(right: 10),
                child: VerifiedBadge(visible: _isValid && !hasError),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: Text(
            widget.errorText ??
                (_isValid
                    ? 'Valid number. Tap Send OTP to continue.'
                    : "We'll send a 4-digit verification code by SMS."),
            key: ValueKey('${hasError}_$_isValid'),
            style: AppTextStyles.caption.copyWith(
              color: hasError
                  ? AppColors.error
                  : _isValid
                      ? AppColors.successText
                      : null,
            ),
          ),
        ),
      ],
    );
  }
}
