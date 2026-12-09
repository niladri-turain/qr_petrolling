import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../widgets/app_back_button.dart';
import '../../widgets/demo_otp_card.dart';
import '../../widgets/otp_input_field.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/resend_otp_timer.dart';

class OtpPage extends StatefulWidget {
  final String mobile;

  const OtpPage({super.key, required this.mobile});

  @override
  State<OtpPage> createState() => _OtpPageState();
}

class _OtpPageState extends State<OtpPage> {
  final _otpCtrl = TextEditingController();
  final _random = Random();

  late String _generatedOtp;
  Timer? _timer;
  int _secondsLeft = AppConstants.otpResendSeconds;
  String? _error;
  bool _verifying = false;

  @override
  void initState() {
    super.initState();
    _issueOtp();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _otpCtrl.dispose();
    super.dispose();
  }

  /// Static flow: create a random 4-digit OTP and show it like an SMS.
  /// TODO: replace with the real send/resend OTP API.
  void _issueOtp() {
    _generatedOtp = (1000 + _random.nextInt(9000)).toString();
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    setState(() => _secondsLeft = AppConstants.otpResendSeconds);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_secondsLeft <= 1) {
        t.cancel();
        setState(() => _secondsLeft = 0);
      } else {
        setState(() => _secondsLeft--);
      }
    });
  }

  void _resend() {
    _otpCtrl.clear();
    setState(() => _error = null);
    _issueOtp();
  }

  Future<void> _verify() async {
    final otp = _otpCtrl.text;
    if (otp.length < AppConstants.otpLength) {
      setState(() => _error = 'Enter the 4-digit code');
      return;
    }

    setState(() => _verifying = true);
    await Future.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;

    if (otp != _generatedOtp) {
      setState(() {
        _verifying = false;
        _error = 'Incorrect code. Please try again.';
      });
      _otpCtrl.clear();
      return;
    }

    Navigator.pushNamedAndRemoveUntil(context, AppRoutes.dashboard, (_) => false);
  }

  String get _formattedMobile {
    final m = widget.mobile;
    if (m.length != 10) return '${AppStrings.countryCode} $m';
    return '${AppStrings.countryCode} ${m.substring(0, 5)} ${m.substring(5)}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, c) => SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(28, 16, 28, 24),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: c.maxHeight - 40),
              child: IntrinsicHeight(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const AppBackButton(),
                    const SizedBox(height: 32),
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        color: AppColors.iconBg,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Icon(Icons.smartphone_rounded, size: 30, color: AppColors.link),
                    ),
                    const SizedBox(height: 16),
                    const Text('Verify your number', style: AppTextStyles.h1),
                    const SizedBox(height: 8),
                    Text.rich(
                      TextSpan(
                        text: 'Enter the 4-digit code sent to ',
                        children: [
                          TextSpan(
                            text: _formattedMobile,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                      style: AppTextStyles.body,
                    ),
                    const SizedBox(height: 32),
                    OtpInputField(
                      controller: _otpCtrl,
                      length: AppConstants.otpLength,
                      hasError: _error != null,
                      onChanged: (_) {
                        if (_error != null) setState(() => _error = null);
                      },
                      onCompleted: (_) => _verify(),
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 12),
                      Text(_error!, style: const TextStyle(fontSize: 13, color: AppColors.error)),
                    ],
                    const SizedBox(height: 24),
                    ResendOtpTimer(secondsLeft: _secondsLeft, onResend: _resend),
                    const SizedBox(height: 20),
                    DemoOtpCard(otp: _generatedOtp),
                    const Spacer(),
                    const SizedBox(height: 24),
                    PrimaryButton(
                      label: 'Verify & Continue',
                      isLoading: _verifying,
                      onPressed: _verify,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
