import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_strings.dart';
import '../../providers/onboarding_provider.dart';
import '../../widgets/harty_button.dart';
import '../../widgets/harty_text_field.dart';

class NicknameScreen extends ConsumerStatefulWidget {
  const NicknameScreen({super.key});

  @override
  ConsumerState<NicknameScreen> createState() => _NicknameScreenState();
}

class _NicknameScreenState extends ConsumerState<NicknameScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nicknameController = TextEditingController();

  String? _emailError;
  String? _passwordError;
  String? _nicknameError;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _nicknameController.dispose();
    super.dispose();
  }

  bool _validate() {
    bool valid = true;

    final email = _emailController.text.trim();
    if (email.isEmpty || !RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(email)) {
      _emailError = AppStrings.emailValidation;
      valid = false;
    } else {
      _emailError = null;
    }

    if (_passwordController.text.length < 6) {
      _passwordError = AppStrings.passwordValidation;
      valid = false;
    } else {
      _passwordError = null;
    }

    final nickname = _nicknameController.text.trim();
    if (nickname.length < 2 || nickname.length > 20) {
      _nicknameError = AppStrings.nicknameValidation;
      valid = false;
    } else {
      _nicknameError = null;
    }

    setState(() {});
    return valid;
  }

  void _handleNext() {
    if (!_validate()) return;

    ref.read(onboardingProvider.notifier).setCredentials(
          email: _emailController.text.trim(),
          password: _passwordController.text,
          nickname: _nicknameController.text.trim(),
        );
    context.go('/onboarding/topics');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/login'),
        ),
        title: const Text(AppStrings.onboardingStep1),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 24),
              Text(
                AppStrings.nicknameTitle,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      height: 1.4,
                    ),
              ),
              const SizedBox(height: 32),
              HartyTextField(
                controller: _emailController,
                hintText: AppStrings.emailHint,
                keyboardType: TextInputType.emailAddress,
                errorText: _emailError,
              ),
              const SizedBox(height: 12),
              HartyTextField(
                controller: _passwordController,
                hintText: AppStrings.passwordHint,
                obscureText: true,
                errorText: _passwordError,
              ),
              const SizedBox(height: 12),
              HartyTextField(
                controller: _nicknameController,
                hintText: AppStrings.nicknameHint,
                errorText: _nicknameError,
              ),
              const Spacer(),
              HartyButton(
                text: AppStrings.nextButton,
                onPressed: _handleNext,
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}
