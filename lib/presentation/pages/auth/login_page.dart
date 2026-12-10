import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/validators.dart';
import '../../../providers/auth_provider.dart';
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

  @override
  void dispose() {
    _mobileCtrl.dispose();
    super.dispose();
  }

  Future<void> _sendOtp() async {
    final mobile = _mobileCtrl.text.trim();
    final error = Validators.mobile(mobile);
    setState(() => _error = error);
    if (error != null) return;

    FocusScope.of(context).unfocus();
    final auth = context.read<AuthProvider>();
    final ok = await auth.requestOtp(mobile);
    if (!mounted) return;
    if (!ok) {
      setState(() => _error = auth.error ?? 'Could not send OTP. Please try again.');
      return;
    }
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
                          isLoading: context.watch<AuthProvider>().isLoading,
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
