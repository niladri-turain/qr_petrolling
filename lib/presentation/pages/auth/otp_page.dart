import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/l10n_extensions.dart';
import '../../../providers/auth_provider.dart';
import '../../widgets/app_back_button.dart';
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
  String? _error;

  @override
  void dispose() {
    _otpCtrl.dispose();
    super.dispose();
  }

  void _toast(String msg) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _resend() async {
    _otpCtrl.clear();
    setState(() => _error = null);
    final auth = context.read<AuthProvider>();
    final ok = await auth.resendOtp();
    if (!mounted) return;
    _toast(
      ok ? context.l10n.otpResent : (auth.errorText(context.l10n) ?? context.l10n.otpResendFailed),
    );
  }

  Future<void> _verify() async {
    final auth = context.read<AuthProvider>();
    if (auth.isLoading) return;
    final otp = _otpCtrl.text;
    if (otp.length < AppConstants.otpLength) {
      setState(() => _error = context.l10n.enterOtp);
      return;
    }

    FocusScope.of(context).unfocus();
    final ok = await auth.verifyOtp(otp);
    if (!mounted) return;

    if (!ok) {
      setState(() => _error = auth.errorText(context.l10n) ?? context.l10n.otpIncorrect);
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
    final auth = context.watch<AuthProvider>();
    final (sentBefore, sentAfter) = splitMessage(context.l10n.otpSentTo);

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
                    Text(context.l10n.verifyNumber, style: AppTextStyles.h1),
                    const SizedBox(height: 8),
                    Text.rich(
                      TextSpan(
                        text: sentBefore,
                        children: [
                          TextSpan(
                            text: _formattedMobile,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          TextSpan(text: sentAfter),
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
                    ResendOtpTimer(secondsLeft: auth.secondsLeft, onResend: _resend),
                    const Spacer(),
                    const SizedBox(height: 24),
                    PrimaryButton(
                      label: context.l10n.verifyContinue,
                      isLoading: auth.isLoading,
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
