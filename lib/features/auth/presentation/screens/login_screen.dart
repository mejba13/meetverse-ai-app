import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/animated_logo.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/router/route_names.dart';
import '../providers/auth_provider.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    await ref.read(authStateProvider.notifier).login(
      email: _emailController.text.trim(),
      password: _passwordController.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authStateProvider);
    final reduceMotion = MediaQuery.of(context).disableAnimations;

    ref.listen(authStateProvider, (prev, next) {
      if (next.hasError) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(next.error.toString()), backgroundColor: AppColors.error),
        );
      }
    });

    Widget anim(Widget child, int index) {
      if (reduceMotion) return child;
      final delay = Duration(milliseconds: index * 100);
      return child.animate().fadeIn(duration: 300.ms, delay: delay).slideY(begin: 0.05, end: 0, duration: 300.ms, delay: delay);
    }

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 40),
                // Logo
                Center(
                  child: reduceMotion
                      ? const AnimatedLogo(size: 80)
                      : const AnimatedLogo(size: 80)
                          .animate()
                          .scaleXY(begin: 0.5, end: 1.0, duration: 500.ms, curve: Curves.easeOutBack)
                          .fadeIn(duration: 400.ms),
                ),
                const SizedBox(height: 20),
                // Title
                anim(
                  Text('MeetVerse', style: Theme.of(context).textTheme.displaySmall?.copyWith(color: AppColors.lime, fontWeight: FontWeight.w700)),
                  2,
                ),
                const SizedBox(height: 4),
                anim(
                  Text('AI-Powered Meetings', style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: AppColors.textSecondary)),
                  3,
                ),
                const SizedBox(height: 48),

                anim(Text('Welcome back', style: Theme.of(context).textTheme.headlineLarge), 4),
                AppSpacing.smallGap,
                anim(
                  Text('Sign in to continue', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary)),
                  4,
                ),
                const SizedBox(height: 32),

                anim(
                  AppTextField(
                    label: 'Email',
                    hint: 'you@example.com',
                    controller: _emailController,
                    validator: Validators.email,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    prefixIcon: Icons.email_outlined,
                  ),
                  5,
                ),
                AppSpacing.itemGap,
                anim(
                  AppTextField(
                    label: 'Password',
                    hint: 'Enter your password',
                    controller: _passwordController,
                    validator: Validators.password,
                    obscureText: true,
                    textInputAction: TextInputAction.done,
                    prefixIcon: Icons.lock_outlined,
                    onSubmitted: (_) => _login(),
                  ),
                  6,
                ),
                AppSpacing.smallGap,
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () {},
                    child: const Text('Forgot Password?'),
                  ),
                ),
                AppSpacing.sectionGap,
                anim(
                  AppButton(
                    label: 'Sign In',
                    onPressed: _login,
                    isLoading: authState.isLoading,
                  ),
                  7,
                ),
                AppSpacing.itemGap,
                // Divider
                Row(
                  children: [
                    const Expanded(child: Divider(color: AppColors.border)),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text('or', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.textTertiary)),
                    ),
                    const Expanded(child: Divider(color: AppColors.border)),
                  ],
                ),
                AppSpacing.itemGap,
                anim(
                  AppButton(
                    label: 'Continue with Google',
                    onPressed: () {},
                    variant: AppButtonVariant.secondary,
                    icon: Icons.g_mobiledata,
                  ),
                  8,
                ),
                AppSpacing.smallGap,
                anim(
                  AppButton(
                    label: 'Continue with GitHub',
                    onPressed: () {},
                    variant: AppButtonVariant.secondary,
                    icon: Icons.code,
                  ),
                  9,
                ),
                const SizedBox(height: 32),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text("Don't have an account?", style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary)),
                    TextButton(
                      onPressed: () => context.go(RouteNames.register),
                      child: const Text('Sign Up'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
