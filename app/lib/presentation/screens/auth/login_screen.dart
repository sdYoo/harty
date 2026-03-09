import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/harty_button.dart';
import '../../widgets/harty_text_field.dart';
import '../../widgets/harty_logo.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen>
    with SingleTickerProviderStateMixin {
  final _emailController = TextEditingController(text: 'test@harty.com');
  final _passwordController = TextEditingController(text: 'Test1234');
  late AnimationController _animController;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeAnim = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOut,
    );
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.15),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOutCubic,
    ));
    _animController.forward();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _animController.dispose();
    super.dispose();
  }

  void _handleLogin() {
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    if (email.isEmpty || password.isEmpty) return;

    ref.read(authProvider.notifier).login(
          email: email,
          password: password,
        );
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SingleChildScrollView(
        child: SizedBox(
          height: screenHeight,
          child: Stack(
            children: [
              // 상단 배경 그라데이션
              _buildTopBackground(screenHeight),

              // 메인 콘텐츠
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 28),
                  child: FadeTransition(
                    opacity: _fadeAnim,
                    child: SlideTransition(
                      position: _slideAnim,
                      child: Column(
                        children: [
                          SizedBox(height: screenHeight * 0.08),

                          // 로고 + 브랜드
                          _buildBrandSection(),

                          SizedBox(height: screenHeight * 0.06),

                          // 로그인 폼 카드
                          _buildFormCard(authState),

                          const SizedBox(height: 24),

                          // 회원가입 링크
                          _buildSignupLink(),

                          const Spacer(),

                          // 하단 의료 고지
                          _buildDisclaimer(),

                          const SizedBox(height: 16),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopBackground(double screenHeight) {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      height: screenHeight * 0.42,
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFEEF0FF),
              Color(0xFFF5F6FF),
              AppColors.surface,
            ],
            stops: [0.0, 0.6, 1.0],
          ),
        ),
        child: CustomPaint(
          painter: _BubblePainter(),
        ),
      ),
    );
  }

  Widget _buildBrandSection() {
    return Column(
      children: [
        const HartyLogo(size: 72),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '하티',
              style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                    color: AppColors.hartyBlue,
                    fontWeight: FontWeight.w800,
                    fontSize: 32,
                    letterSpacing: -0.5,
                  ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          AppStrings.loginSubtitle,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: AppColors.textSecondary,
                height: 1.6,
                fontSize: 15,
              ),
        ),
      ],
    );
  }

  Widget _buildFormCard(dynamic authState) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 24,
            offset: const Offset(0, 4),
          ),
          BoxShadow(
            color: AppColors.hartyBlue.withValues(alpha: 0.04),
            blurRadius: 40,
            offset: const Offset(0, 8),
          ),
        ],
        border: Border.all(
          color: AppColors.border.withValues(alpha: 0.5),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppStrings.loginTitle,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w700,
                  fontSize: 17,
                ),
          ),
          const SizedBox(height: 20),

          // 이메일 필드
          HartyTextField(
            controller: _emailController,
            hintText: AppStrings.emailHint,
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: 12),

          // 비밀번호 필드
          HartyTextField(
            controller: _passwordController,
            hintText: AppStrings.passwordHint,
            obscureText: true,
          ),

          // 에러 메시지
          if (authState.error != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.warmCoral.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline_rounded,
                    size: 16,
                    color: AppColors.warmCoral,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      authState.error!,
                      style: const TextStyle(
                        color: AppColors.warmCoral,
                        fontSize: 13,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 20),

          // 로그인 버튼
          HartyButton(
            text: AppStrings.loginButton,
            onPressed: _handleLogin,
            isLoading: authState.isLoading,
          ),
        ],
      ),
    );
  }

  Widget _buildSignupLink() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          AppStrings.noAccount,
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: 14,
          ),
        ),
        TextButton(
          onPressed: () => context.go('/onboarding/nickname'),
          style: TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: const Text(
            AppStrings.goToSignup,
            style: TextStyle(
              color: AppColors.hartyBlue,
              fontWeight: FontWeight.w700,
              fontSize: 14,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDisclaimer() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Icon(
            Icons.medical_information_outlined,
            size: 14,
            color: AppColors.textHint,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              AppStrings.medicalDisclaimer,
              style: TextStyle(
                color: AppColors.textHint,
                fontSize: 11,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// 배경 장식용 원형 버블
class _BubblePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;

    // 큰 원 (좌상단)
    paint.color = AppColors.hartyBlue.withValues(alpha: 0.04);
    canvas.drawCircle(
      Offset(size.width * 0.1, size.height * 0.2),
      80,
      paint,
    );

    // 중간 원 (우상단)
    paint.color = AppColors.healingGreen.withValues(alpha: 0.04);
    canvas.drawCircle(
      Offset(size.width * 0.85, size.height * 0.15),
      60,
      paint,
    );

    // 작은 원 (중앙)
    paint.color = AppColors.warmCoral.withValues(alpha: 0.03);
    canvas.drawCircle(
      Offset(size.width * 0.6, size.height * 0.35),
      40,
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
