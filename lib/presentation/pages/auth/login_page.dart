import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../widgets/app_logo.dart';
import '../../widgets/phone_input_field.dart';
import '../../widgets/primary_button.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _mobileCtrl = TextEditingController();
  String? _error;
  bool _loading = false;

  @override
  void dispose() {
    _mobileCtrl.dispose();
    super.dispose();
  }

  /// Indian mobile: 10 digits starting with 6-9.
  String? _validate(String v) {
    if (v.isEmpty) return 'Please enter your mobile number';
    if (!RegExp(r'^[6-9]\d{9}$').hasMatch(v)) return 'Enter a valid 10-digit mobile number';
    return null;
  }

  Future<void> _sendOtp() async {
    final mobile = _mobileCtrl.text.trim();
    final error = _validate(mobile);
    setState(() => _error = error);
    if (error != null) return;

    FocusScope.of(context).unfocus();
    setState(() => _loading = true);
    // Static flow for now: simulate the API call.
    // TODO: replace with context.read<AuthProvider>().sendOtp(mobile).
    await Future.delayed(const Duration(milliseconds: 800));
    if (!mounted) return;
    setState(() => _loading = false);
    Navigator.pushNamed(context, AppRoutes.otp, arguments: mobile);
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        body: SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: MediaQuery.sizeOf(context).height),
            child: IntrinsicHeight(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const _LoginHeader(),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(28, 36, 28, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Welcome, Guard', style: AppTextStyles.h1),
                        const SizedBox(height: 8),
                        const Text(
                          "Sign in with your registered mobile number to see today's patrol tasks.",
                          style: AppTextStyles.body,
                        ),
                        const SizedBox(height: 28),
                        PhoneInputField(
                          controller: _mobileCtrl,
                          errorText: _error,
                          onChanged: (_) {
                            if (_error != null) setState(() => _error = null);
                          },
                          onSubmitted: (_) => _sendOtp(),
                        ),
                        const SizedBox(height: 28),
                        PrimaryButton(
                          label: 'Send OTP',
                          trailingIcon: Icons.arrow_forward_rounded,
                          isLoading: _loading,
                          onPressed: _sendOtp,
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  const _SecureFooter(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LoginHeader extends StatelessWidget {
  const _LoginHeader();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 300,
      decoration: const BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(36)),
      ),
      child: const SafeArea(
        bottom: false,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppLogo(size: 80, animated: true),
              SizedBox(height: 16),
              Text(
                AppStrings.appName,
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: Colors.white),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SecureFooter extends StatelessWidget {
  const _SecureFooter();

  @override
  Widget build(BuildContext context) {
    return const SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(28, 24, 28, 24),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.shield_outlined, size: 16, color: AppColors.textSecondary),
            SizedBox(width: 8),
            Flexible(
              child: Text(
                'Access is managed by your admin',
                style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
